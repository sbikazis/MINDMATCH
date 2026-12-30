import { exports, env } from "cloudflare:workers";
import { evictDurableObject, runDurableObjectAlarm, runInDurableObject } from "cloudflare:test";
import { describe, expect, it } from "vitest";

const questionIds = Array.from({ length: 7 }, (_, index) => `live-question-${index + 1}`);
const hostAnswers = [0, 1, 2, 3, 0, 1, 2];
const friendAnswers = [0, 1, 2, 3, 0, 1, 3];
const initialSnapshots = new WeakMap();

async function createRoom({ legacy = false } = {}) {
  const response = await exports.default.fetch("https://mindmatch.test/v1/rooms", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify(legacy ? { questionIds, hostAnswers } : { questionIds }),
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
  const initialSnapshot = await new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      socket.removeEventListener("message", listener);
      reject(new Error("Timed out waiting for initial room snapshot"));
    }, 5_000);
    const listener = (event) => {
      const message = JSON.parse(event.data);
      if (message.type !== "room_snapshot") return;
      clearTimeout(timer);
      socket.removeEventListener("message", listener);
      resolve(message);
    };
    socket.addEventListener("message", listener);
  });
  initialSnapshots.set(socket, initialSnapshot);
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
  it("reveals each question only after both players answer and returns one shared final report", async () => {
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
    expect(joined.snapshot.participants.map((person) => person.name)).toEqual(["Host", "Friend One"]);
    await participantJoinedEvent;
    const friendSocket = await openSocket(created.roomCode, joined.participantToken);

    const startedEvent = nextMessage(hostSocket, "room_started");
    hostSocket.send(JSON.stringify({ type: "start_room" }));
    expect((await startedEvent).snapshot.status).toBe("active");

    for (let index = 0; index < questionIds.length; index += 1) {
      const hostReveal = nextMessage(hostSocket, "question_revealed");
      const friendReveal = nextMessage(friendSocket, "question_revealed");
      hostSocket.send(JSON.stringify({
        type: "submit_question",
        requestId: `host-${index}`,
        questionIndex: index,
        answer: hostAnswers[index],
      }));
      const room = env.ROOMS.getByName(created.roomCode);
      const waitingSnapshot = await room.snapshot();
      expect(waitingSnapshot.revealedQuestions).toHaveLength(index);
      if (index === 0) {
        const hostReconnect = await openSocket(created.roomCode, created.hostToken);
        const friendReconnect = await openSocket(created.roomCode, joined.participantToken);
        const hostPrivateSnapshot = initialSnapshots.get(hostReconnect);
        const friendPrivateSnapshot = initialSnapshots.get(friendReconnect);
        expect(hostPrivateSnapshot.myCurrentAnswer).toBe(hostAnswers[index]);
        expect(friendPrivateSnapshot.myCurrentAnswer).toBeNull();
        hostReconnect.close();
        friendReconnect.close();
        const retryAck = nextMessage(hostSocket, "question_answer_ack");
        hostSocket.send(JSON.stringify({
          type: "submit_question",
          requestId: "host-retry-same",
          questionIndex: 0,
          answer: hostAnswers[0],
        }));
        expect((await retryAck).questionIndex).toBe(0);

        const outOfOrderEvent = nextMessage(hostSocket, "protocol_error");
        hostSocket.send(JSON.stringify({
          type: "submit_question",
          requestId: "host-out-of-order",
          questionIndex: 1,
          answer: hostAnswers[1],
        }));
        expect((await outOfOrderEvent).code).toBe("out_of_order_question");

        const conflictingEvent = nextMessage(hostSocket, "protocol_error");
        hostSocket.send(JSON.stringify({
          type: "submit_question",
          requestId: "host-conflict",
          questionIndex: 0,
          answer: (hostAnswers[0] + 1) % 4,
        }));
        expect((await conflictingEvent).code).toBe("answer_already_locked");
      }
      friendSocket.send(JSON.stringify({
        type: "submit_question",
        requestId: `friend-${index}`,
        questionIndex: index,
        answer: friendAnswers[index],
      }));
      const [hostEvent, friendEvent] = await Promise.all([hostReveal, friendReveal]);
      expect(hostEvent.hostAnswer).toBe(hostAnswers[index]);
      expect(hostEvent.participantAnswer).toBe(friendAnswers[index]);
      expect(friendEvent).toEqual(hostEvent);
      const beforeConfirmation = await env.ROOMS.getByName(created.roomCode).snapshot();
      expect(beforeConfirmation.currentQuestionIndex).toBe(index);
      expect(beforeConfirmation.pendingRevealQuestionIndex).toBe(index);
      if (index === 0) {
        const replayReveal = nextMessage(hostSocket, "question_revealed");
        const replayAck = nextMessage(hostSocket, "question_answer_ack");
        hostSocket.send(JSON.stringify({
          type: "submit_question",
          requestId: "host-replay-after-reveal",
          questionIndex: 0,
          answer: hostAnswers[0],
        }));
        expect((await replayReveal).questionIndex).toBe(0);
        expect((await replayAck).questionIndex).toBe(0);

        const replayConflict = nextMessage(hostSocket, "protocol_error");
        hostSocket.send(JSON.stringify({
          type: "submit_question",
          requestId: "host-conflict-after-reveal",
          questionIndex: 0,
          answer: (hostAnswers[0] + 1) % 4,
        }));
        expect((await replayConflict).code).toBe("answer_already_locked");
      }
      const hostConfirmAck = nextMessage(hostSocket, "reveal_confirmation_ack");
      const friendConfirmAck = nextMessage(friendSocket, "reveal_confirmation_ack");
      hostSocket.send(JSON.stringify({
        type: "confirm_reveal",
        requestId: `host-confirm-${index}`,
        questionIndex: index,
      }));
      friendSocket.send(JSON.stringify({
        type: "confirm_reveal",
        requestId: `friend-confirm-${index}`,
        questionIndex: index,
      }));
      await Promise.all([hostConfirmAck, friendConfirmAck]);
      const confirmedSnapshot = await env.ROOMS.getByName(created.roomCode).snapshot();
      expect(confirmedSnapshot.currentQuestionIndex).toBe(index + 1);
    }

    const snapshot = await env.ROOMS.getByName(created.roomCode).snapshot();
    expect(snapshot.status).toBe("completed");
    expect(snapshot.currentQuestionIndex).toBe(questionIds.length);
    expect(snapshot.finalReport.score).toBe(86);
    expect(snapshot.finalReport.total).toBe(7);
    hostSocket.close();
    friendSocket.close();
  });

  it("keeps accepting answer submissions from older app versions without request IDs", async () => {
    const created = await createRoom({ legacy: true });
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

    const legacyProtocolError = nextMessage(hostSocket, "protocol_error");
    hostSocket.send(JSON.stringify({
      type: "submit_question",
      requestId: "legacy-mix-attempt",
      questionIndex: 0,
      answer: hostAnswers[0],
    }));
    expect((await legacyProtocolError).code).toBe("legacy_batch_protocol_required");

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
    expect(joined).toHaveLength(1);
    expect(rejected).toHaveLength(109);
    expect((await room.snapshot()).participants).toHaveLength(2);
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
    await exports.default.fetch(
      `https://mindmatch.test/v1/rooms/${created.roomCode}/join`,
      {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ name: "Eviction Friend" }),
      },
    );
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
    const created = await createRoom({ legacy: true });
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
