import { exports, env } from "cloudflare:workers";
import { evictDurableObject, runDurableObjectAlarm, runInDurableObject } from "cloudflare:test";
import { describe, expect, it } from "vitest";

const questionIds = Array.from({ length: 7 }, (_, index) => `live-question-${index + 1}`);
const hostAnswers = [0, 1, 2, 3, 0, 1, 2];
const friendAnswers = [0, 1, 2, 3, 0, 1, 3];

async function createRoom() {
  const response = await exports.default.fetch("https://mindmatch.test/v1/rooms", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ questionIds, hostAnswers }),
  });
  expect(response.status).toBe(201);
  return response.json();
}

async function openSocket(code, token) {
  const response = await exports.default.fetch(
    new Request(`https://mindmatch.test/v1/rooms/${code}/socket`, {
      headers: { upgrade: "websocket", authorization: `Bearer ${token}` },
    }),
  );
  expect(response.status).toBe(101);
  const socket = response.webSocket;
  expect(socket).toBeDefined();
  socket.accept();
  return socket;
}

function nextMessage(socket, expectedType) {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      socket.removeEventListener("message", listener);
      reject(new Error(`Timed out waiting for ${expectedType}`));
    }, 5_000);
    const listener = (event) => {
      const message = JSON.parse(event.data);
      if (message.type !== expectedType) return;
      clearTimeout(timer);
      socket.removeEventListener("message", listener);
      resolve(message);
    };
    socket.addEventListener("message", listener);
  });
}

describe("MINDMATCH realtime room integration", () => {
  it("creates a private room, joins friends, scores on the server, and never broadcasts raw answers", async () => {
    const created = await createRoom();
    expect(created.roomCode).toMatch(/^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{10}$/);
    expect(created.hostToken).toHaveLength(43);
    expect(created.snapshot.status).toBe("waiting");
    expect(created.snapshot.questionIds).toEqual(questionIds);
    expect(JSON.stringify(created.snapshot)).not.toContain("hostAnswers");

    const hostSocket = await openSocket(created.roomCode, created.hostToken);
    const participantJoinedEvent = nextMessage(hostSocket, "participant_joined");

    const joinResponse = await exports.default.fetch(
      `https://mindmatch.test/v1/rooms/${created.roomCode}/join`,
      {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ name: "  Friend One  " }),
      },
    );
    expect(joinResponse.status).toBe(201);
    const joined = await joinResponse.json();
    expect(joined.participantToken).toHaveLength(43);
    expect(joined.participantId).toBeTruthy();
    expect(joined.snapshot.participants.some((person) => person.id === joined.participantId)).toBe(true);
    expect(joined.snapshot.participants.map((person) => person.name)).toEqual(["Host", "Friend One"]);
    expect(joined.snapshot.questionIds).toEqual(questionIds);
    expect(JSON.stringify(joined.snapshot)).not.toContain("answers");
    const joinedNotification = await participantJoinedEvent;
    expect(joinedNotification.snapshot.participants.map((person) => person.name)).toEqual(["Host", "Friend One"]);

    const startedEvent = nextMessage(hostSocket, "room_started");
    hostSocket.send(JSON.stringify({ type: "start_room" }));
    expect((await startedEvent).snapshot.status).toBe("active");

    const friendSocket = await openSocket(created.roomCode, joined.participantToken);
    const hostOnlyEvent = nextMessage(friendSocket, "protocol_error");
    friendSocket.send(JSON.stringify({ type: "start_room" }));
    expect((await hostOnlyEvent).code).toBe("host_only");

    const invalidOrderEvent = nextMessage(friendSocket, "protocol_error");
    friendSocket.send(JSON.stringify({
      type: "submit_answers",
      requestId: "invalid-order-1",
      questionIds: [...questionIds].reverse(),
      answers: friendAnswers,
    }));
    const invalidOrder = await invalidOrderEvent;
    expect(invalidOrder.code).toBe("invalid_answers");
    expect(invalidOrder.requestId).toBe("invalid-order-1");

    const resultsEvent = nextMessage(friendSocket, "results_updated");
    const answersAckEvent = nextMessage(friendSocket, "answers_ack");
    friendSocket.send(JSON.stringify({
      type: "submit_answers",
      requestId: "submission-1",
      questionIds,
      answers: friendAnswers,
    }));
    const ack = await answersAckEvent;
    expect(ack.requestId).toBe("submission-1");
    const results = await resultsEvent;
    const friend = results.snapshot.participants.find((person) => person.name === "Friend One");
    expect(friend.score).toBe(86);
    expect(friend.hasSubmitted).toBe(true);
    expect(JSON.stringify(results)).not.toContain('"answers"');

    const duplicateEvent = nextMessage(friendSocket, "protocol_error");
    friendSocket.send(JSON.stringify({
      type: "submit_answers",
      requestId: "submission-duplicate",
      questionIds,
      answers: friendAnswers,
    }));
    const duplicate = await duplicateEvent;
    expect(duplicate.code).toBe("duplicate_or_unknown_submission");
    expect(duplicate.requestId).toBe("submission-duplicate");

    friendSocket.close();
    hostSocket.close();
  });

  it("keeps accepting answer submissions from older app versions without request IDs", async () => {
    const created = await createRoom();
    const joinedResponse = await exports.default.fetch(
      `https://mindmatch.test/v1/rooms/${created.roomCode}/join`,
      {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ name: "Legacy Friend" }),
      },
    );
    expect(joinedResponse.status).toBe(201);
    const joined = await joinedResponse.json();
    const hostSocket = await openSocket(created.roomCode, created.hostToken);
    const friendSocket = await openSocket(created.roomCode, joined.participantToken);
    const started = nextMessage(friendSocket, "room_started");
    hostSocket.send(JSON.stringify({ type: "start_room" }));
    expect((await started).snapshot.status).toBe("active");

    const results = nextMessage(friendSocket, "results_updated");
    friendSocket.send(JSON.stringify({
      type: "submit_answers",
      questionIds,
      answers: friendAnswers,
    }));
    const snapshot = (await results).snapshot;
    const friend = snapshot.participants.find((person) => person.id === joined.participantId);
    expect(friend.hasSubmitted).toBe(true);
    expect(friend.score).toBe(86);
    friendSocket.close();
    hostSocket.close();
  });

  it("enforces durable fixed-window limits independently of Worker isolates", async () => {
    const limiter = env.RATE_LIMITER.getByName("integration-rate-limit");
    expect(await limiter.limit("create", 2, 60_000)).toBe(true);
    expect(await limiter.limit("create", 2, 60_000)).toBe(true);
    expect(await limiter.limit("create", 2, 60_000)).toBe(false);
    expect(await limiter.limit("join", 1, 60_000)).toBe(true);
    expect(await limiter.limit("join", 1, 60_000)).toBe(false);
  });

  it("never exceeds the participant limit when many joins race", async () => {
    const created = await createRoom();
    const room = env.ROOMS.getByName(created.roomCode);
    const attempts = await Promise.all(
      Array.from({ length: 110 }, (_, index) => room.joinRoom({ name: `Racer ${index}` }))
    );

    const joined = attempts.filter((result) => !result.error);
    const rejected = attempts.filter((result) => result.error === "room_full");
    expect(joined).toHaveLength(100);
    expect(rejected).toHaveLength(10);
    expect((await room.snapshot()).participants).toHaveLength(101);
  });

  it("rejects invalid credentials and duplicate names", async () => {
    const created = await createRoom();
    const unauthorized = await exports.default.fetch(
      new Request(`https://mindmatch.test/v1/rooms/${created.roomCode}/socket`, {
        headers: { upgrade: "websocket", authorization: "Bearer invalid-token" },
      }),
    );
    expect(unauthorized.status).toBe(401);

    const join = (name) => exports.default.fetch(
      `https://mindmatch.test/v1/rooms/${created.roomCode}/join`,
      {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ name }),
      },
    );
    expect((await join("Alex")).status).toBe(201);
    expect((await join(" alex ")).status).toBe(409);
  });

  it("persists room state and hibernatable socket identity across Durable Object eviction", async () => {
    const created = await createRoom();
    const stub = env.ROOMS.getByName(created.roomCode);
    const originalSocket = await openSocket(created.roomCode, created.hostToken);
    originalSocket.close();

    await evictDurableObject(stub);
    const reconnectedSocket = await openSocket(created.roomCode, created.hostToken);
    const startedEvent = nextMessage(reconnectedSocket, "room_started");
    reconnectedSocket.send(JSON.stringify({ type: "start_room" }));
    expect((await startedEvent).snapshot.status).toBe("active");
    expect((await stub.snapshot()).status).toBe("active");
    reconnectedSocket.close();
  });

  it("restores a participant socket identity after disconnect and Durable Object eviction", async () => {
    const created = await createRoom();
    const joinedResponse = await exports.default.fetch(
      `https://mindmatch.test/v1/rooms/${created.roomCode}/join`,
      {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ name: "Reconnect Friend" }),
      },
    );
    expect(joinedResponse.status).toBe(201);
    const joined = await joinedResponse.json();
    const stub = env.ROOMS.getByName(created.roomCode);

    const firstSocket = await openSocket(created.roomCode, joined.participantToken);
    firstSocket.close();
    await evictDurableObject(stub);

    const participantSocket = await openSocket(created.roomCode, joined.participantToken);
    const hostSocket = await openSocket(created.roomCode, created.hostToken);
    const started = nextMessage(participantSocket, "room_started");
    hostSocket.send(JSON.stringify({ type: "start_room" }));
    expect((await started).snapshot.status).toBe("active");

    const results = nextMessage(participantSocket, "results_updated");
    const answerAck = nextMessage(participantSocket, "answers_ack");
    participantSocket.send(JSON.stringify({
      type: "submit_answers",
      requestId: "eviction-submission-1",
      questionIds,
      answers: friendAnswers,
    }));
    expect((await answerAck).requestId).toBe("eviction-submission-1");
    const snapshot = (await results).snapshot;
    const participant = snapshot.participants.find((person) => person.id === joined.participantId);
    expect(participant).toBeDefined();
    expect(participant.hasSubmitted).toBe(true);
    expect(participant.score).toBe(86);

    participantSocket.close();
    hostSocket.close();
  });

  it("enforces create limits per client IP at the Worker boundary", async () => {
    const makeRequest = (ip) => exports.default.fetch("https://mindmatch.test/v1/rooms", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "cf-connecting-ip": ip,
      },
      body: JSON.stringify({ questionIds, hostAnswers }),
    });

    for (let index = 0; index < 8; index += 1) {
      expect((await makeRequest("198.51.100.42")).status).toBe(201);
    }
    expect((await makeRequest("198.51.100.42")).status).toBe(429);
    expect((await makeRequest("198.51.100.43")).status).toBe(201);
  });

  it("purges expired room state when its Durable Object alarm fires", async () => {
    const created = await createRoom();
    const stub = env.ROOMS.getByName(created.roomCode);
    await runInDurableObject(stub, async (_instance, state) => {
      state.storage.sql.exec("UPDATE room SET expires_at = ?", Date.now() - 1);
      await state.storage.setAlarm(Date.now() + 60_000);
    });
    expect(await runDurableObjectAlarm(stub)).toBe(true);
    expect(await stub.snapshot()).toBeNull();
  });

  it("rejects request bodies above the configured size limit", async () => {
    const response = await exports.default.fetch("https://mindmatch.test/v1/rooms", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "content-length": "33000",
      },
      body: "x".repeat(33_000),
    });
    expect(response.status).toBe(413);
  });
});
