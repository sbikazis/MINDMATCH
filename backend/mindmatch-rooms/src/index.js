import { DurableObject } from "cloudflare:workers";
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

// Best-effort per-isolate guard; production must add a Cloudflare-enforced limiter.
const rateBuckets = new Map();
function allowRequest(request, bucket, limit) {
  const ip = request.headers.get("cf-connecting-ip") || "unknown";
  const key = bucket + ":" + ip;
  const now = Date.now();
  const current = rateBuckets.get(key);
  if (!current || now - current.startedAt >= 60_000) {
    rateBuckets.set(key, { startedAt: now, count: 1 });
    return true;
  }
  current.count += 1;
  return current.count <= limit;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "GET" && url.pathname === "/v1/health") {
      return json({ ok: true, service: "mindmatch-rooms", protocol: 1 });
    }

    if (request.method === "POST" && url.pathname === "/v1/rooms") {
      if (!allowRequest(request, "create", 8)) return json({ error: "rate_limited" }, 429);
      const body = await readJson(request);
      if (body.error) return json({ error: body.error }, body.error === "payload_too_large" ? 413 : 400);
      if (!validateCreatePayload(body.value)) return json({ error: "invalid_room_payload" }, 400);

      for (let attempt = 0; attempt < 5; attempt += 1) {
        const code = generateRoomCode(crypto.getRandomValues(new Uint8Array(10)));
        const room = env.ROOMS.getByName(code);
        try {
          const created = await room.createRoom({
            code,
            questionIds: body.value.questionIds,
            hostAnswers: body.value.hostAnswers,
          });
          return json({
            roomCode: code,
            hostToken: created.token,
            expiresAt: created.expiresAt,
            snapshot: created.snapshot,
          }, 201);
        } catch (error) {
          if (error?.message !== "room_code_collision") throw error;
        }
      }
      return json({ error: "room_creation_unavailable" }, 503);
    }

    const joinMatch = url.pathname.match(/^\/v1\/rooms\/([A-Z2-9]+)\/join$/);
    if (request.method === "POST" && joinMatch) {
      if (!allowRequest(request, "join", 30)) return json({ error: "rate_limited" }, 429);
      const code = joinMatch[1];
      if (!validateRoomCode(code)) return json({ error: "invalid_room_code" }, 400);
      const body = await readJson(request);
      if (body.error) return json({ error: body.error }, body.error === "payload_too_large" ? 413 : 400);
      const name = normalizeParticipantName(body.value?.name);
      if (!name) return json({ error: "invalid_name" }, 400);
      try {
        const joined = await env.ROOMS.getByName(code).joinRoom({ name });
        return json({
          roomCode: code,
          participantToken: joined.token,
          expiresAt: joined.expiresAt,
          snapshot: joined.snapshot,
        }, 201);
      } catch (error) {
        const message = error?.message || "";
        if (message === "room_not_found" || message === "room_expired") return json({ error: message }, 404);
        if (message === "room_full" || message === "room_already_started" || message === "name_taken") {
          return json({ error: message }, 409);
        }
        throw error;
      }
    }

    const socketMatch = url.pathname.match(/^\/v1\/rooms\/([A-Z2-9]+)\/socket$/);
    if (request.method === "GET" && socketMatch) {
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
    this.sockets = new Set();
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
    });
  }

  roomRow() {
    return this.ctx.storage.sql.exec("SELECT * FROM room WHERE singleton = 1").toArray()[0] || null;
  }

  async createRoom({ code, questionIds, hostAnswers }) {
    if (!validateCreatePayload({ questionIds, hostAnswers })) throw new Error("invalid_room_payload");
    const token = randomToken();
    const tokenHash = await hashToken(token);
    // No await between the collision check and insert: concurrent creates cannot overwrite a room.
    if (this.roomRow()) throw new Error("room_code_collision");
    const now = Date.now();
    const expiresAt = now + ROOM_TTL_MS;
    this.ctx.storage.sql.exec(
      "INSERT INTO room (singleton, code, status, question_ids, host_answers, created_at, expires_at) VALUES (1, ?, 'waiting', ?, ?, ?, ?)",
      code, JSON.stringify(questionIds), JSON.stringify(hostAnswers), now, expiresAt
    );
    this.ctx.storage.sql.exec(
      "INSERT INTO participants (id, name, role, token_hash, answers, score, joined_at) VALUES ('host', 'Host', 'host', ?, ?, 100, ?)",
      tokenHash, JSON.stringify(hostAnswers), now
    );
    await this.ctx.storage.setAlarm(expiresAt);
    return { token, expiresAt, snapshot: this.snapshot() };
  }

  async joinRoom({ name }) {
    const room = this.roomRow();
    if (!room) {
      await this.ctx.storage.setAlarm(Date.now() + 60_000);
      throw new Error("room_not_found");
    }
    if (room.expires_at <= Date.now()) throw new Error("room_expired");
    if (room.status !== "waiting") throw new Error("room_already_started");
    const cleanName = normalizeParticipantName(name);
    if (!cleanName) throw new Error("invalid_name");
    const count = this.ctx.storage.sql.exec("SELECT COUNT(*) AS count FROM participants").one().count;
    if (count >= MAX_ROOM_PARTICIPANTS + 1) throw new Error("room_full");
    const duplicate = this.ctx.storage.sql.exec(
      "SELECT id FROM participants WHERE lower(name) = lower(?) LIMIT 1", cleanName
    ).toArray()[0];
    if (duplicate) throw new Error("name_taken");

    const id = crypto.randomUUID();
    const token = randomToken();
    const tokenHash = await hashToken(token);
    try {
      this.ctx.storage.sql.exec(
        "INSERT INTO participants (id, name, role, token_hash, answers, score, joined_at) VALUES (?, ?, 'participant', ?, NULL, NULL, ?)",
        id, cleanName, tokenHash, Date.now()
      );
    } catch {
      throw new Error("name_taken");
    }
    return { token, expiresAt: room.expires_at, snapshot: this.snapshot() };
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
      hasSubmitted: participant.role === "host" || participant.answers !== null,
      score: participant.score,
      joinedAt: participant.joined_at,
    }));
    return {
      roomCode: room.code,
      status: room.status,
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
    const authorization = request.headers.get("authorization") || "";
    const token = authorization.startsWith("Bearer ") ? authorization.slice(7) : "";
    if (!token || token.length > 128) return json({ error: "unauthorized" }, 401);
    const tokenHash = await hashToken(token);
    const participant = this.ctx.storage.sql.exec(
      "SELECT id, role FROM participants WHERE token_hash = ? LIMIT 1", tokenHash
    ).toArray()[0];
    if (!participant) return json({ error: "unauthorized" }, 401);

    const pair = new WebSocketPair();
    const client = pair[0];
    const server = pair[1];
    server.accept();
    this.sockets.add(server);
    server.addEventListener("message", (event) => {
      void this.onSocketMessage(server, participant, event.data);
    });
    server.addEventListener("close", () => this.sockets.delete(server));
    server.addEventListener("error", () => this.sockets.delete(server));
    server.send(JSON.stringify({ type: "room_snapshot", snapshot: this.snapshot() }));
    return new Response(null, { status: 101, webSocket: client });
  }

  async onSocketMessage(socket, participant, raw) {
    try {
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
        this.ctx.storage.sql.exec("UPDATE room SET status = 'active' WHERE singleton = 1");
        this.broadcast({ type: "room_started", snapshot: this.snapshot() });
        return;
      }

      if (message.type === "submit_answers") {
        if (participant.role !== "participant") {
          this.send(socket, { type: "protocol_error", code: "participant_only" });
          return;
        }
        if (room.status !== "active") {
          this.send(socket, { type: "protocol_error", code: "room_not_active" });
          return;
        }
        const ids = JSON.parse(room.question_ids);
        const hostAnswers = JSON.parse(room.host_answers);
        if (!validateAnswerSubmission(message, ids)) {
          this.send(socket, { type: "protocol_error", code: "invalid_answers" });
          return;
        }
        const current = this.ctx.storage.sql.exec(
          "SELECT answers FROM participants WHERE id = ?", participant.id
        ).toArray()[0];
        if (!current || current.answers !== null) {
          this.send(socket, { type: "protocol_error", code: "duplicate_or_unknown_submission" });
          return;
        }
        const score = calculateMatchPercent(hostAnswers, message.answers);
        this.ctx.storage.sql.exec(
          "UPDATE participants SET answers = ?, score = ? WHERE id = ? AND answers IS NULL",
          JSON.stringify(message.answers), score, participant.id
        );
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
        if (participant.role === "host") {
          this.send(socket, { type: "protocol_error", code: "host_must_close_room" });
          return;
        }
        this.ctx.storage.sql.exec("DELETE FROM participants WHERE id = ?", participant.id);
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
        for (const peer of this.sockets) peer.close(1000, "Room closed");
        this.sockets.clear();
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
    for (const socket of this.sockets) {
      if (socket.readyState === WebSocket.OPEN) socket.send(encoded);
      else this.sockets.delete(socket);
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
    for (const socket of this.sockets) socket.close(1000, "Room expired");
    this.sockets.clear();
    this.ctx.storage.sql.exec("DELETE FROM participants");
    this.ctx.storage.sql.exec("DELETE FROM room");
  }
}
