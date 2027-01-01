# MINDMATCH Rooms Worker

Isolated Cloudflare Worker for ephemeral, invite-only friend rooms. It does not reuse the X12O Worker or namespaces.

## Local checks

```sh
npm install
npm test
npm run check
```

Tests include pure validation/scoring checks and Cloudflare's Workers Vitest integration for real Durable Object storage, HTTP routing, synchronized per-question reveals, legacy batch compatibility, authorization, eviction/reconnect, and expiry alarms.

## HTTP protocol

- `GET /v1/health`
- `POST /v1/rooms` with `{ "questionIds": ["..."] }` for synchronized rounds. The legacy `hostAnswers` field remains accepted for older app versions.
- `POST /v1/rooms/:code/join` with `{ "name": "Alex" }`
- `GET /v1/rooms/:code/socket` with `Upgrade: websocket` and `Authorization: Bearer <hostToken|participantToken>`

Room creation accepts 7, 14, 28, or 50 question rounds and is strictly 1v1. New rooms are created without either player's answers. The host starts only after one opponent joins. Both players submit one answer for the current question using `submit_question`; the Durable Object stores each answer under a unique (question index, participant) key and broadcasts `question_revealed` only after both answers exist. Duplicate same-answer retries are idempotent; conflicting, duplicate, and out-of-order submissions are rejected. The room advances only after the pair is stored. After the final question, both clients receive the same final score and the ordered reveal history in the room snapshot. The older `submit_answers` batch path remains available for rooms created with the legacy host answer key. The room code is only a locator. Each device receives a separate 256-bit credential; only SHA-256 credential hashes are persisted.

## WebSocket commands

- Host: `start_room`, `close_room`
- Host and participant: `submit_question` with `questionIndex`, `answer`, and `requestId`; either player may answer first for the current question.
- Participant: legacy `submit_answers` for pre-existing batch-mode rooms, or `leave_room` while the room is waiting.
- Any connected client: `ping`

Server events include `room_snapshot`, `room_started`, `question_waiting`, `question_revealed`, `question_advanced`, `round_completed`, legacy `answer_progress`/`results_updated`, `participant_left`, `room_closed`, `room_expired`, and `protocol_error`. Reveal and advance events carry the authoritative snapshot, so the client can update progress without waiting for a reconnect. A reconnecting socket receives its own current locked answer as a private `myCurrentAnswer` field; that field is never broadcast to the opponent. Snapshot state includes the current question index, all already revealed pairs, and the final shared report.

WebSockets use the Durable Object hibernation API. Participant identity is stored in each socket attachment, and room state is recovered from SQLite after eviction. Rooms expire after 24 hours. A host-closed room is purged after 60 seconds. Room state is held only in the room's SQLite-backed Durable Object.

## Deployment status

The Worker source and deployment configuration are present in this repository. The live endpoint was not independently verified during the Mind Duel implementation pass, so the mobile app now keeps live rooms disabled by default. Set `MINDMATCH_ROOMS_BASE_URL` only after the dedicated Worker has been deployed and its health endpoint has been checked. Do not assume that the endpoint is available or that Cloudflare usage will remain within a free quota.

- Health route: `GET /v1/health`
- Durable Object namespaces: `MindMatchRoom` and `MindMatchRateLimiter` (SQLite-backed)

When a user explicitly creates or joins a live room, that round's answers are sent to the Worker for scoring and synchronization. Room data is scheduled for deletion when the host closes the room (after a 60-second cleanup delay) or when the room reaches its 24-hour expiry.

Create/join requests use a dedicated SQLite-backed Durable Object limiter (8 creates and 30 joins per IP per fixed 60-second window). The IP is SHA-256 hashed before it is used as the limiter object's name; raw IPs are not persisted.
