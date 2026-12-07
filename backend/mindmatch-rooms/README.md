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

The room code is only a locator. Each device receives a separate 256-bit credential; only SHA-256 credential hashes are persisted. The server validates immutable question IDs and calculates scores. Raw answer sets and answer keys are never included in WebSocket snapshots or progress events.

## WebSocket commands

- Host: `start_room`, `close_room`
- Participant: `submit_answers` with exact `questionIds` and `answers`, or `leave_room`
- Any connected client: `ping`

Server events include `room_snapshot`, `room_started`, `participant_joined`, `answer_progress`, `results_updated`, `participant_left`, `room_closed`, `room_expired`, and `protocol_error`.

WebSockets use the Durable Object hibernation API. Participant identity is stored in each socket attachment, and room state is recovered from SQLite after eviction. Rooms expire after 24 hours. A host-closed room is purged after 60 seconds. Room state is held only in the room's SQLite-backed Durable Object.

## Deployment and security boundary

This is isolated Worker source and CI only. It does not create a Cloudflare Worker, publish an endpoint, or upload app data. Provision a separate `mindmatch-rooms` Durable Object namespace and deploy to staging only after tests, quotas, and security controls are reviewed.

The current in-memory IP throttle is a best-effort edge guard, not a globally consistent rate limiter. **Do not enable public production traffic until a Cloudflare-enforced rate limit is configured and verified.** Review Cloudflare quotas and expected usage; do not promise unlimited or permanently free usage.

Flutter integration is present in `lib/features/realtime` and remains disabled unless `MINDMATCH_ROOMS_BASE_URL` is supplied at build time. The URL must be an HTTPS staging/production origin controlled for this service. Offline play and the existing MM1 manual sharing path remain available without it.

## Final acceptance pass

After implementation is frozen and the final CI/build batch is green, perform real-device acceptance for solo/offline play, MM1 sharing, room creation/joining, lobby updates, answer submission and results, reconnect, host close, expiry, and the disabled-live-room fallback. The end-to-end device pass is intentionally reserved for the Release build.
