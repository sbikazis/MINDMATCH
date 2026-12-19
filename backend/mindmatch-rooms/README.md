# MINDMATCH Rooms Worker

Isolated Cloudflare Worker for ephemeral, invite-only friend rooms. It does not reuse the X12O Worker or namespaces.

## Local checks

```sh
npm install
npm test
npm run check
```

Tests include pure validation/scoring checks and Cloudflare's Workers Vitest integration for real Durable Object storage, HTTP routing, WebSocket scoring, authorization, eviction/reconnect, and expiry alarms.

## HTTP protocol

- `GET /v1/health`
- `POST /v1/rooms` with `{ "questionIds": ["..."], "hostAnswers": [0,1,2,3,0,1,2] }`
- `POST /v1/rooms/:code/join` with `{ "name": "Alex" }`
- `GET /v1/rooms/:code/socket` with `Upgrade: websocket` and `Authorization: Bearer <hostToken|participantToken>`

Room creation accepts 7, 14, 28, or 50 question rounds. The 50-question Mind Duel is submitted as one answer set per player; this version does not reveal each answer immediately after each question. The room code is only a locator. Each device receives a separate 256-bit credential; only SHA-256 credential hashes are persisted. The server validates immutable question IDs and calculates scores. Raw answer sets and answer keys are never included in WebSocket snapshots or progress events.

## WebSocket commands

- Host: `start_room`, `close_room`
- Participant: `submit_answers` with exact `questionIds` and `answers`, or `leave_room`
- Any connected client: `ping`

Server events include `room_snapshot`, `room_started`, `answer_progress`, `results_updated`, `participant_left`, `room_closed`, `room_expired`, and `protocol_error`.

WebSockets use the Durable Object hibernation API. Participant identity is stored in each socket attachment, and room state is recovered from SQLite after eviction. Rooms expire after 24 hours. A host-closed room is purged after 60 seconds. Room state is held only in the room's SQLite-backed Durable Object.

## Deployment status

The Worker source and deployment configuration are present in this repository. The live endpoint was not independently verified during the Mind Duel implementation pass, so the mobile app now keeps live rooms disabled by default. Set `MINDMATCH_ROOMS_BASE_URL` only after the dedicated Worker has been deployed and its health endpoint has been checked. Do not assume that the endpoint is available or that Cloudflare usage will remain within a free quota.

- Health route: `GET /v1/health`
- Durable Object namespaces: `MindMatchRoom` and `MindMatchRateLimiter` (SQLite-backed)

When a user explicitly creates or joins a live room, that round's answers are sent to the Worker for scoring and synchronization. Room data is scheduled for deletion when the host closes the room (after a 60-second cleanup delay) or when the room reaches its 24-hour expiry.

Create/join requests use a dedicated SQLite-backed Durable Object limiter (8 creates and 30 joins per IP per fixed 60-second window). The IP is SHA-256 hashed before it is used as the limiter object's name; raw IPs are not persisted.
