import { DurableObject } from "cloudflare:workers";
import { MindMatchRateLimiter } from "./rate-limiter.js";

export { MindMatchRateLimiter };
import {
  calculateMatchPercent,
  generateRoomCode,
  MAX_MESSAGE_BYTES,
  MAX_ROOM_PARTICIPANTS,
  normalizeParticipantName,
  ROOM_TTL_MS,
  validateAnswerSubmission,
  validateCreatePayload,
  validateRoomCode,
} from "./validation.js";

const json = (body, status = 200) =>
  Response.json(body, { status, headers: { "cache-control": "no-store" } });

const encoder = new TextEncoder();

function randomToken() {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

async function hashToken(token) {
  const digest = await crypto.subtle.digest("SHA-256", encoder.encode(token));
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

async function readJson(request) {
  const declared = Number(request.headers.get("content-length") || 0);
  if (declared > MAX_MESSAGE_BYTES) return { error: "payload_too_large" };
  if (!request.body) return { error: "invalid_json" };
  const reader = request.body.getReader();
  const chunks = [];
  let total = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.byteLength;
      if (total > MAX_MESSAGE_BYTES) {
        await reader.cancel();
        return { error: "payload_too_large" };
      }
      chunks.push(value);
    }
  } catch {
    return { error: "invalid_json" };
  }
  const bytes = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.byteLength;
  }
  try {
    return { value: JSON.parse(new TextDecoder().decode(bytes)) };
  } catch {
    return { error: "invalid_json" };
  }
}

async function allowRequest(request, env, bucket, limit) {
  const ip = request.headers.get("cf-connecting-ip") || "unknown";
  const digest = await crypto.subtle.digest("SHA-256", encoder.encode(ip));
  const key = Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
  return env.RATE_LIMITER.getByName(key).limit(bucket, limit, 60_000);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "GET" && url.pathname === "/v1/health") {
      return json({ ok: true, service: "mindmatch-rooms", protocol: 3 });
    }

    if (request.method === "POST" && url.pathname === "/v1/rooms") {
      if (!(await allowRequest(request, env, "create", 8))) return json({ error: "rate_limited" }, 429);
      const body = await readJson(request);
      if (body.error) return json({ error: body.error }, body.error === "payload_too_large" ? 413 : 400);
      if (!validateCreatePayload(body.value)) return json({ error: "invalid_room_payload" }, 400);

      for (let attempt = 0; attempt < 5; attempt += 1) {
        const code = generateRoomCode(crypto.getRandomValues(new Uint8Array(10)));
        const created = await env.ROOMS.getByName(code).createRoom({
          code,
          questionIds: body.value.questionIds,
          hostAnswers: body.value.hostAnswers,
        });
        if (created.error === "room_code_collision") continue;
        if (created.error) return json({ error: created.error }, 400);
        return json({
          roomCode: code,
          hostToken: created.token,
          expiresAt: created.expiresAt,
          snapshot: created.snapshot,
        }, 201);
      }
      return json({ error: "room_creation_unavailable" }, 503);
    }

    const joinMatch = url.pathname.match(/^\/v1\/rooms\/([A-Z2-9]+)\/join$/);
    if (request.method === "POST" && joinMatch) {
      if (!(await allowRequest(request, env, "join", 30))) return json({ error: "rate_limited" }, 429);
      const code = joinMatch[1];
      if (!validateRoomCode(code)) return json({ error: "invalid_room_code" }, 400);
      const body = await readJson(request);
      if (body.error) return json({ error: body.error }, body.error === "payload_too_large" ? 413 : 400);
      const name = normalizeParticipantName(body.value?.name);
      if (!name) return json({ error: "invalid_name" }, 400);

      const joined = await env.ROOMS.getByName(code).joinRoom({ name });
      if (joined.error) {
        const status = joined.error === "room_not_found" || joined.error === "room_expired" ? 404 : 409;
        return json({ error: joined.error }, status);
      }
      return json({
        roomCode: code,
        participantId: joined.participantId,
        participantToken: joined.token,
        expiresAt: joined.expiresAt,
        snapshot: joined.snapshot,
      }, 201);
    }

    const socketMatch = url.pathname.match(/^\/v1\/rooms\/([A-Z2-9]+)\/socket$/);
    if (request.method === "GET" && socketMatch) {
      if (!(await allowRequest(request, env, "socket", 20))) {
        return json({ error: "rate_limited" }, 429);
      }
      const code = socketMatch[1];
      if (!validateRoomCode(code)) return json({ error: "invalid_room_code" }, 400);
      if (request.headers.get("upgrade")?.toLowerCase() !== "websocket") {
        return json({ error: "websocket_upgrade_required" }, 426);
      }
      return env.ROOMS.getByName(code).fetch(request);
    }

    return json({ error: "not_found" }, 404);
  },
};

export class MindMatchRoom extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    ctx.blockConcurrencyWhile(async () => {
      ctx.storage.sql.exec(`
        CREATE TABLE IF NOT EXISTS room (
          singleton INTEGER PRIMARY KEY CHECK (singleton = 1),
          code TEXT NOT NULL UNIQUE,
          status TEXT NOT NULL,
          question_ids TEXT NOT NULL,
          host_answers TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          expires_at INTEGER NOT NULL
        )
      `);
      ctx.storage.sql.exec(`
        CREATE TABLE IF NOT EXISTS participants (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          role TEXT NOT NULL CHECK (role IN ('host', 'participant')),
          token_hash TEXT NOT NULL UNIQUE,
          answers TEXT,
          score INTEGER,
          joined_at INTEGER NOT NULL
        )
      `);
      ctx.storage.sql.exec(
        "CREATE UNIQUE INDEX IF NOT EXISTS participants_unique_name ON participants(lower(name))"
      );
      ctx.storage.sql.exec(`
        CREATE TABLE IF NOT EXISTS round_answers (
          question_index INTEGER NOT NULL,
          participant_id TEXT NOT NULL,
          answer INTEGER NOT NULL CHECK (answer BETWEEN 0 AND 3),
          submitted_at INTEGER NOT NULL,
          PRIMARY KEY (question_index, participant_id)
        )
      `);
      ctx.storage.sql.exec(`
        CREATE TABLE IF NOT EXISTS reveal_confirmations (
          question_index INTEGER NOT NULL,
          participant_id TEXT NOT NULL,
          confirmed_at INTEGER NOT NULL,
          PRIMARY KEY (question_index, participant_id)
        )
      `);
    });
  }

  roomRow() {
    return this.ctx.storage.sql.exec("SELECT * FROM room WHERE singleton = 1").toArray()[0] || null;
  }

  async createRoom({ code, questionIds, hostAnswers }) {
    hostAnswers = Array.isArray(hostAnswers) ? hostAnswers : [];
    if (!validateCreatePayload({ questionIds, hostAnswers: hostAnswers.length ? hostAnswers : undefined })) return { error: "invalid_room_payload" };
    const token = randomToken();
    const tokenHash = await hashToken(token);
    // No await between the collision check and insert: concurrent creates cannot overwrite a room.
    if (this.roomRow()) return { error: "room_code_collision" };
    const now = Date.now();
    const expiresAt = now + ROOM_TTL_MS;
    this.ctx.storage.sql.exec(
      "INSERT INTO room (singleton, code, status, question_ids, host_answers, created_at, expires_at) VALUES (1, ?, 'waiting', ?, ?, ?, ?)",
      code, JSON.stringify(questionIds), JSON.stringify(hostAnswers), now, expiresAt
    );
    const legacyHostAnswers = Array.isArray(hostAnswers) ? hostAnswers : [];
    this.ctx.storage.sql.exec(
      "INSERT INTO participants (id, name, role, token_hash, answers, score, joined_at) VALUES ('host', 'Host', 'host', ?, ?, ?, ?)",
      tokenHash, legacyHostAnswers.length ? JSON.stringify(legacyHostAnswers) : null,
      legacyHostAnswers.length ? 100 : null, now
    );
    await this.ctx.storage.setAlarm(expiresAt);
    return { token, expiresAt, snapshot: this.snapshot() };
  }

  async joinRoom({ name }) {
    const room = this.roomRow();
    if (!room) {
      await this.ctx.storage.setAlarm(Date.now() + 60_000);
      return { error: "room_not_found" };
    }
    if (room.expires_at <= Date.now()) return { error: "room_expired" };
    if (room.status !== "waiting") return { error: "room_already_started" };
    const cleanName = normalizeParticipantName(name);
    if (!cleanName) return { error: "invalid_name" };

    const id = crypto.randomUUID();
    const token = randomToken();
    const tokenHash = await hashToken(token);

    // Token hashing yields to the event loop. Re-check room state and capacity
    // after the await so concurrent joins cannot overfill the room or join
    // after the host has started/closed it. Keep these checks and INSERT
    // synchronous so no other event can interleave between them.
    const currentRoom = this.roomRow();
    if (!currentRoom || currentRoom.expires_at <= Date.now()) return { error: "room_expired" };
    if (currentRoom.status !== "waiting") return { error: "room_already_started" };
    const count = this.ctx.storage.sql.exec("SELECT COUNT(*) AS count FROM participants").one().count;
    // Mind Duel is strictly one host versus one guest.
    if (count >= MAX_ROOM_PARTICIPANTS + 1) return { error: "room_full" };
    const duplicate = this.ctx.storage.sql.exec(
      "SELECT id FROM participants WHERE lower(name) = lower(?) LIMIT 1", cleanName
    ).toArray()[0];
    if (duplicate) return { error: "name_taken" };

    try {
      this.ctx.storage.sql.exec(
        "INSERT INTO participants (id, name, role, token_hash, answers, score, joined_at) VALUES (?, ?, 'participant', ?, NULL, NULL, ?)",
        id, cleanName, tokenHash, Date.now()
      );
    } catch {
      return { error: "name_taken" };
    }
    const snapshot = this.snapshot();
    this.broadcast({ type: "participant_joined", snapshot });
    return { token, participantId: id, expiresAt: room.expires_at, snapshot };
  }

  snapshot() {
    const room = this.roomRow();
    if (!room) return null;
    const participants = this.ctx.storage.sql.exec(
      "SELECT id, name, role, answers, score, joined_at FROM participants ORDER BY joined_at ASC"
    ).toArray().map((participant) => ({
      id: participant.id,
      name: participant.name,
      role: participant.role,
      hasSubmitted: participant.answers !== null,
      score: participant.score,
      joinedAt: participant.joined_at,
    }));
    const questionIds = JSON.parse(room.question_ids);
    const revealed = this.ctx.storage.sql.exec(
      "SELECT question_index, participant_id, answer FROM round_answers ORDER BY question_index ASC"
    ).toArray();
    const byQuestion = new Map();
    for (const item of revealed) {
      const group = byQuestion.get(item.question_index) || {};
      group[item.participant_id] = item.answer;
      byQuestion.set(item.question_index, group);
    }
    const revealedQuestions = [];
    for (let index = 0; index < questionIds.length; index += 1) {
      const pair = byQuestion.get(index);
      if (!pair || pair.host === undefined || !Object.keys(pair).some((key) => key !== "host")) break;
      const confirmations = this.ctx.storage.sql.exec(
        "SELECT COUNT(*) AS count FROM reveal_confirmations WHERE question_index = ?",
        index
      ).toArray()[0].count;
      if (confirmations < 2) break;
      const guestId = Object.keys(pair).find((key) => key !== "host");
      revealedQuestions.push({
        questionIndex: index,
        hostAnswer: pair.host,
        participantAnswer: pair[guestId],
      });
    }
    const currentQuestionIndex = revealedQuestions.length;
    let pendingRevealQuestionIndex = null;
    for (let index = 0; index < questionIds.length; index += 1) {
      const pair = byQuestion.get(index);
      if (!pair || pair.host === undefined || !Object.keys(pair).some((key) => key !== "host")) continue;
      const confirmations = this.ctx.storage.sql.exec(
        "SELECT COUNT(*) AS count FROM reveal_confirmations WHERE question_index = ?",
        index
      ).toArray()[0].count;
      if (confirmations < 2) {
        pendingRevealQuestionIndex = index;
        break;
      }
    }
    const finalAnswers = currentQuestionIndex === questionIds.length
      ? this.ctx.storage.sql.exec(
          "SELECT participant_id, answer FROM round_answers ORDER BY question_index ASC"
        ).toArray()
      : [];
    const scores = {};
    if (currentQuestionIndex === questionIds.length) {
      const host = finalAnswers.filter((item) => item.participant_id === "host").map((item) => item.answer);
      const guest = finalAnswers.filter((item) => item.participant_id !== "host").map((item) => item.answer);
      const score = calculateMatchPercent(host, guest);
      scores.host = score;
      scores.participant = score;
    }
    return {
      roomCode: room.code,
      status: room.status,
      questionIds,
      currentQuestionIndex,
      revealedQuestions,
      pendingRevealQuestionIndex,
      finalReport: currentQuestionIndex === questionIds.length ? { score: scores.host, total: questionIds.length } : null,
      createdAt: room.created_at,
      expiresAt: room.expires_at,
      participants,
      completedCount: participants.filter((participant) => participant.hasSubmitted).length,
      participantLimit: MAX_ROOM_PARTICIPANTS,
    };
  }

  async fetch(request) {
    const room = this.roomRow();
    if (!room) return json({ error: "room_not_found" }, 404);
    if (room.expires_at <= Date.now()) return json({ error: "room_expired" }, 410);
    if (room.status === "closed") return json({ error: "room_closed" }, 410);
    const authorization = request.headers.get("authorization") || "";
    const token = authorization.startsWith("Bearer ") ? authorization.slice(7) : "";
    if (!token || token.length > 128) return json({ error: "unauthorized" }, 401);
    const tokenHash = await hashToken(token);
    const participant = this.ctx.storage.sql.exec(
      "SELECT id, role FROM participants WHERE token_hash = ? LIMIT 1", tokenHash
    ).toArray()[0];
    if (!participant) return json({ error: "unauthorized" }, 401);

    const [client, server] = Object.values(new WebSocketPair());
    this.ctx.acceptWebSocket(server);
    server.serializeAttachment({ participantId: participant.id, role: participant.role });
    const snapshot = this.snapshot();
    const ownCurrentAnswer = this.ctx.storage.sql.exec(
      "SELECT answer FROM round_answers WHERE question_index = ? AND participant_id = ?",
      snapshot.currentQuestionIndex,
      participant.id
    ).toArray()[0];
    server.send(JSON.stringify({
      type: "room_snapshot",
      snapshot,
      myCurrentQuestionIndex: snapshot.currentQuestionIndex,
      myCurrentAnswer: ownCurrentAnswer?.answer ?? null,
    }));
    return new Response(null, { status: 101, webSocket: client });
  }

  async webSocketMessage(socket, raw) {
    const participant = socket.deserializeAttachment();
    await this.onSocketMessage(socket, participant, raw);
  }

  webSocketClose() {}

  webSocketError() {}

  async onSocketMessage(socket, participant, raw) {
    try {
      const now = Date.now();
      const windowStart = participant.messageWindowStart || now;
      const messageCount = now - windowStart >= 60_000
        ? 1
        : (participant.messageCount || 0) + 1;
      participant.messageWindowStart = now - windowStart >= 60_000 ? now : windowStart;
      participant.messageCount = messageCount;
      socket.serializeAttachment(participant);
      if (messageCount > 60) {
        this.send(socket, { type: "protocol_error", code: "message_rate_limited" });
        socket.close(1008, "Message rate limit exceeded");
        return;
      }
      if (typeof raw !== "string" || encoder.encode(raw).byteLength > MAX_MESSAGE_BYTES) {
        this.send(socket, { type: "protocol_error", code: "invalid_message" });
        return;
      }
      const message = JSON.parse(raw);
      if (!message || typeof message !== "object" || typeof message.type !== "string") {
        this.send(socket, { type: "protocol_error", code: "invalid_message" });
        return;
      }
      const room = this.roomRow();
      if (!room || room.expires_at <= Date.now() || room.status === "closed") {
        this.send(socket, { type: "room_closed" });
        socket.close(1000, "Room closed");
        return;
      }

      if (message.type === "ping") {
        this.send(socket, { type: "pong", at: Date.now() });
        return;
      }

      if (message.type === "start_room") {
        if (participant.role !== "host") {
          this.send(socket, { type: "protocol_error", code: "host_only" });
          return;
        }
        if (room.status !== "waiting") {
          this.send(socket, { type: "protocol_error", code: "invalid_room_state" });
          return;
        }
        const participantCount = this.ctx.storage.sql.exec("SELECT COUNT(*) AS count FROM participants").one().count;
        if (participantCount !== 2) {
          this.send(socket, { type: "protocol_error", code: "waiting_for_opponent" });
          return;
        }
        this.ctx.storage.sql.exec("UPDATE room SET status = 'active' WHERE singleton = 1");
        this.broadcast({ type: "room_started", snapshot: this.snapshot() });
        return;
      }

      if (message.type === "submit_question") {
        if (JSON.parse(room.host_answers).length > 0) {
          this.send(socket, { type: "protocol_error", code: "legacy_batch_protocol_required" });
          return;
        }
        const requestId = typeof message.requestId === "string" &&
          /^[A-Za-z0-9_-]{1,64}$/.test(message.requestId) ? message.requestId : null;
        const reject = (code) => this.send(socket, { type: "protocol_error", code, ...(requestId ? { requestId } : {}) });
        if (!requestId) { reject("invalid_request_id"); return; }
        if (room.status !== "active") { reject("room_not_active"); return; }
        const ids = JSON.parse(room.question_ids);
        const index = message.questionIndex;
        const answer = message.answer;
        if (!Number.isInteger(index) || index < 0 || index >= ids.length ||
            !Number.isInteger(answer) || answer < 0 || answer > 3) {
          reject("invalid_question_answer"); return;
        }
        const count = this.ctx.storage.sql.exec(
          "SELECT COUNT(*) AS count FROM participants"
        ).one().count;
        if (count !== 2) { reject("waiting_for_opponent"); return; }
        const rows = this.ctx.storage.sql.exec(
          "SELECT participant_id, answer FROM round_answers WHERE question_index = ?",
          index
        ).toArray();
        const currentIndex = this.ctx.storage.sql.exec(
          "SELECT COUNT(*) AS count FROM (SELECT question_index FROM round_answers GROUP BY question_index HAVING COUNT(DISTINCT participant_id) = 2) AS completed_questions"
        ).one().count;
        if (index < currentIndex) {
          const oldPair = this.ctx.storage.sql.exec(
            "SELECT participant_id, answer FROM round_answers WHERE question_index = ?",
            index
          ).toArray();
          const ownAnswer = oldPair.find((item) => item.participant_id === participant.participantId);
          const oldHost = oldPair.find((item) => item.participant_id === "host");
          const oldGuest = oldPair.find((item) => item.participant_id !== "host");
          if (ownAnswer && ownAnswer.answer !== answer) {
            reject("answer_already_locked");
            return;
          }
          if (oldHost && oldGuest) {
            const reveal = {
              type: "question_revealed",
              questionIndex: index,
              hostAnswer: oldHost.answer,
              participantAnswer: oldGuest.answer,
              snapshot: this.snapshot(),
            };
            this.send(socket, reveal);
            this.send(socket, { type: "question_answer_ack", requestId, questionIndex: index });
            return;
          }
          reject("out_of_order_question"); return;
        }
        if (index > currentIndex) { reject("out_of_order_question"); return; }
        const existing = rows.find((row) => row.participant_id === participant.participantId);
        if (existing && existing.answer !== answer) { reject("answer_already_locked"); return; }
        if (!existing) {
          this.ctx.storage.sql.exec(
            "INSERT INTO round_answers (question_index, participant_id, answer, submitted_at) VALUES (?, ?, ?, ?)",
            index, participant.participantId, answer, Date.now()
          );
        }
        this.send(socket, { type: "question_answer_ack", requestId, questionIndex: index });
        const pair = this.ctx.storage.sql.exec(
          "SELECT participant_id, answer FROM round_answers WHERE question_index = ?",
          index
        ).toArray();
        if (pair.length === 2) {
          const host = pair.find((item) => item.participant_id === "host");
          const guest = pair.find((item) => item.participant_id !== "host");
          if (!host || !guest) { reject("invalid_round_state"); return; }
          const reveal = {
            type: "question_revealed",
            questionIndex: index,
            hostAnswer: host.answer,
            participantAnswer: guest.answer,
            snapshot: this.snapshot(),
          };
          this.broadcast(reveal);
        } else {
          this.broadcast({
            type: "question_waiting",
            questionIndex: index,
            answeredCount: 1,
            snapshot: this.snapshot(),
          });
        }
        return;
      }

      if (message.type === "confirm_reveal") {
        const requestId = typeof message.requestId === "string" &&
          /^[A-Za-z0-9_-]{1,64}$/.test(message.requestId) ? message.requestId : null;
        const reject = (code) => this.send(socket, { type: "protocol_error", code, ...(requestId ? { requestId } : {}) });
        const index = message.questionIndex;
        if (!requestId || !Number.isInteger(index) || index < 0) {
          reject("invalid_reveal_confirmation");
          return;
        }
        if (room.status !== "active") {
          reject("room_not_active");
          return;
        }
        const pair = this.ctx.storage.sql.exec(
          "SELECT participant_id, answer FROM round_answers WHERE question_index = ?",
          index
        ).toArray();
        if (pair.length !== 2) {
          reject("reveal_not_ready");
          return;
        }
        const confirmationCount = this.ctx.storage.sql.exec(
          "SELECT COUNT(*) AS count FROM reveal_confirmations WHERE question_index = ?",
          index
        ).toArray()[0].count;
        const snapshotBefore = this.snapshot();
        if (snapshotBefore.pendingRevealQuestionIndex !== index ||
            (confirmationCount >= 2)) {
          reject("reveal_already_confirmed");
          return;
        }
        try {
          this.ctx.storage.sql.exec(
            "INSERT INTO reveal_confirmations (question_index, participant_id, confirmed_at) VALUES (?, ?, ?)",
            index, participant.participantId, Date.now()
          );
        } catch {
          const actualCount = this.ctx.storage.sql.exec(
            "SELECT COUNT(*) AS count FROM reveal_confirmations WHERE question_index = ?",
            index
          ).toArray()[0].count;
          this.send(socket, {
            type: "reveal_confirmation_ack",
            requestId,
            questionIndex: index,
            confirmedCount: actualCount,
          });
          return;
        }
        const confirmedCount = this.ctx.storage.sql.exec(
          "SELECT COUNT(*) AS count FROM reveal_confirmations WHERE question_index = ?",
          index
        ).toArray()[0].count;
        this.send(socket, {
          type: "reveal_confirmation_ack",
          requestId,
          questionIndex: index,
          confirmedCount,
        });
        if (confirmedCount < 2) return;

        const ids = JSON.parse(room.question_ids);
        const nextIndex = index + 1;
        if (nextIndex === ids.length) {
          const answers = this.ctx.storage.sql.exec(
            "SELECT participant_id, answer FROM round_answers ORDER BY question_index ASC"
          ).toArray();
          const hostAnswers = answers.filter((item) => item.participant_id === "host").map((item) => item.answer);
          const guestAnswers = answers.filter((item) => item.participant_id !== "host").map((item) => item.answer);
          const score = calculateMatchPercent(hostAnswers, guestAnswers);
          this.ctx.storage.sql.exec(
            "UPDATE room SET status = 'completed' WHERE singleton = 1"
          );
          this.ctx.storage.sql.exec(
            "UPDATE participants SET score = ?, answers = '[]' WHERE role IN ('host','participant')",
            score
          );
          const snapshot = this.snapshot();
          this.broadcast({ type: "round_completed", snapshot });
        } else {
          const snapshot = this.snapshot();
          this.broadcast({
            type: "question_advanced",
            currentQuestionIndex: nextIndex,
            snapshot,
          });
        }
        return;
      }

      if (message.type === "submit_answers") {
        const requestId = typeof message.requestId === "string" &&
          /^[A-Za-z0-9_-]{1,64}$/.test(message.requestId)
          ? message.requestId
          : null;
        const hasRequestId = message.requestId !== undefined && message.requestId !== null;
        const rejectSubmission = (code) => this.send(socket, {
          type: "protocol_error",
          code,
          ...(requestId ? { requestId } : {}),
        });
        // Older installed app versions do not send request IDs; keep their protocol compatible.
        if (hasRequestId && !requestId) {
          rejectSubmission("invalid_request_id");
          return;
        }
        if (participant.role !== "participant") {
          rejectSubmission("participant_only");
          return;
        }
        if (room.status !== "active") {
          rejectSubmission("room_not_active");
          return;
        }
        const ids = JSON.parse(room.question_ids);
        const hostAnswers = JSON.parse(room.host_answers);
        if (!hostAnswers.length) {
          rejectSubmission("per_question_protocol_required");
          return;
        }
        if (!validateAnswerSubmission(message, ids)) {
          rejectSubmission("invalid_answers");
          return;
        }
        const current = this.ctx.storage.sql.exec(
          "SELECT answers FROM participants WHERE id = ?", participant.participantId
        ).toArray()[0];
        if (!current || current.answers !== null) {
          rejectSubmission("duplicate_or_unknown_submission");
          return;
        }
        const score = calculateMatchPercent(hostAnswers, message.answers);
        this.ctx.storage.sql.exec(
          "UPDATE participants SET answers = ?, score = ? WHERE id = ? AND answers IS NULL",
          JSON.stringify(message.answers), score, participant.participantId
        );
        // Acknowledge only after the Durable Object storage write succeeds.
        if (requestId) this.send(socket, { type: "answers_ack", requestId });
        const snapshot = this.snapshot();
        this.broadcast({
          type: "answer_progress",
          completedCount: snapshot.completedCount,
          participantCount: snapshot.participants.length,
        });
        this.broadcast({ type: "results_updated", snapshot });
        return;
      }

      if (message.type === "leave_room") {
        if (room.status === "active") {
          this.send(socket, { type: "protocol_error", code: "cannot_leave_active_round" });
          return;
        }
        if (participant.role === "host") {
          this.send(socket, { type: "protocol_error", code: "host_must_close_room" });
          return;
        }
        this.ctx.storage.sql.exec("DELETE FROM participants WHERE id = ?", participant.participantId);
        this.broadcast({ type: "participant_left", snapshot: this.snapshot() });
        socket.close(1000, "Left room");
        return;
      }

      if (message.type === "close_room") {
        if (participant.role !== "host") {
          this.send(socket, { type: "protocol_error", code: "host_only" });
          return;
        }
        this.ctx.storage.sql.exec("UPDATE room SET status = 'closed' WHERE singleton = 1");
        this.broadcast({ type: "room_closed" });
        for (const peer of this.ctx.getWebSockets()) peer.close(1000, "Room closed");
        await this.ctx.storage.setAlarm(Date.now() + 60_000);
        return;
      }

      this.send(socket, { type: "protocol_error", code: "unknown_command" });
    } catch {
      this.send(socket, { type: "protocol_error", code: "invalid_message" });
    }
  }

  send(socket, message) {
    if (socket.readyState === WebSocket.OPEN) socket.send(JSON.stringify(message));
  }

  broadcast(message) {
    const encoded = JSON.stringify(message);
    for (const socket of this.ctx.getWebSockets()) {
      if (socket.readyState === WebSocket.OPEN) socket.send(encoded);
    }
  }

  async alarm() {
    const room = this.roomRow();
    const expired = !room || room.expires_at <= Date.now() || room.status === "closed";
    if (!expired) {
      await this.ctx.storage.setAlarm(room.expires_at);
      return;
    }
    this.broadcast({ type: "room_expired" });
    for (const socket of this.ctx.getWebSockets()) socket.close(1000, "Room expired");
    this.ctx.storage.sql.exec("DELETE FROM participants");
    this.ctx.storage.sql.exec("DELETE FROM room");
  }
}
