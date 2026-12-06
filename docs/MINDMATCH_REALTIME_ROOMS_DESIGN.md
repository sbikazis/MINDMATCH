# MINDMATCH — realtime friend rooms

Status: architecture approved for implementation planning; **not deployed and not enabled in the app**.

This document defines the next social milestone after the current offline group-challenge commit passes its Flutter CI and Android APK gates.

## Product behavior

1. The host completes a supported 7, 14, or 28-question round and chooses **Create live room**.
2. The server creates a private room and returns a short, high-entropy room code plus a host reconnect credential.
3. Friends enter the room code and choose a display name. Each device receives its own participant reconnect credential.
4. The host sees the live participant list and starts the round when ready.
5. Participants answer the same immutable question-ID sequence. The server accepts one final answer set per participant and validates its shape and question IDs.
6. The server calculates match percentages. Clients receive progress and results, but never receive other participants' raw answers.
7. The host can close the room. Otherwise the room expires automatically.

Offline play and the existing manual MM1 sharing flow remain available when the network is absent or the live-room service is disabled.

## Proposed infrastructure

Use a dedicated Cloudflare Worker named mindmatch-rooms, with one SQLite-backed Durable Object instance per room.

- Worker: stateless HTTP bootstrap, validation, room-code routing, and WebSocket upgrade.
- Durable Object: authoritative room state, participant membership, WebSocket fan-out, answer validation, score calculation, and expiry alarm.
- SQLite-backed Durable Object storage: room metadata, ordered question IDs, host answer key, participant names, credential hashes, submitted answer sets, and room status.
- No global Durable Object. Route each room to its own instance using its room code.
- Do not reuse the x12o-match Worker or its namespaces; MINDMATCH receives an isolated service and independent migrations.

A separate SQL database, R2 bucket, Firebase project, or account system is not required for the first live-room milestone.

## Room protocol

### HTTP bootstrap

- POST /v1/rooms: create a room from 7/14/28 question IDs and host answer values. Returns roomCode, hostToken, expiry, and a room snapshot.
- POST /v1/rooms/:code/join: join with a display name. Returns a participant token and room snapshot.
- GET /v1/health: health/readiness only; never expose bindings, secrets, or room data.

### WebSocket

- GET /v1/rooms/:code/socket: upgrade after presenting a valid host or participant credential.
- Server events: room_snapshot, participant_joined, participant_left, room_started, answer_progress, results_updated, room_closed, room_expired, protocol_error.
- Client commands: start_room, submit_answers, leave_room, close_room, ping.
- Progress events contain counts/status only, never answer values.
- The server rejects duplicate final submissions, unknown question IDs, reordered question IDs, malformed answer values, submissions before start, and all writes after close/expiry.
- Reconnect uses the participant's credential and restores a snapshot; it must not create a second participant record.

## Security and privacy requirements

- A room code is an invitation locator, **not** an authorization credential.
- Generate cryptographically random room codes and independent 256-bit host/participant tokens. Store only SHA-256 token hashes; return raw tokens once.
- Compare token hashes safely and never log tokens, submitted answers, or host answer keys.
- Enforce room capacity, name length/normalization, payload-size limits, per-room action limits, and create/join throttles.
- Use server-authoritative scoring. Never accept a client-supplied match percentage, participant count, or room status.
- Keep answer keys and individual answer sets private from other participants. Broadcast only participant identity, completion state, and computed score when results are released.
- Rooms are ephemeral: default expiry 24 hours after creation, with an inactivity timeout and explicit close. A Durable Object alarm removes room records and disconnects sockets.
- Do not add analytics or a permanent answer history to the service.
- Before joining a live room, show clear consent that answers are transmitted to the live room service for scoring and retained only until the room expires. If the user declines or is offline, keep the local/offline path.
- Provide a privacy notice, leave-room action, host close action, and visible connection/reconnect state.
- Never require registration for the first release. Device-held reconnect tokens are credentials and must be stored securely on device, not in ordinary preferences or logs.

## Flutter integration boundaries

- Add a LiveRoomRepository interface with separate local/offline and remote implementations.
- Keep the existing GroupChallengeStore and MM1 codec intact. Do not silently change MM1 payload semantics.
- Enable the remote implementation only when a real Worker base URL is configured and the user explicitly chooses live play.
- Preserve guest-first startup; failure to reach the Worker must not block app launch or offline quiz play.
- Store reconnect tokens using platform secure storage. Do not add cloud profile sync or upload local history as part of this feature.
- Localize every new flow in English, Arabic (RTL), and French.

## Verification gates

### Worker tests
- Unit tests for code/token generation, validation, expiry, scoring, room transitions, and malformed payloads.
- Durable Object integration tests for two or more concurrent participants, reconnect, duplicate submissions, socket closure, alarms, and process restart/state recovery.
- Security tests for wrong-room credentials, participant impersonation, host-only commands, oversized messages, rate limits, and no answer leakage in broadcast events.
- Test deterministic scoring against the Flutter calculateMatchPercent behavior, including rounding and answer-order parity.

### Flutter tests
- Repository contract tests for offline and live implementations.
- Widget tests for create, join, lobby, waiting, answer, result, reconnect, leave, and error states.
- RTL, compact-screen, screen-reader, and offline fallback coverage.
- Existing quiz, history, QR/share, MM1 compatibility, and group-challenge tests remain green.

### Deployment/release gates
1. Current offline group feature CI passes on the exact commit before backend implementation starts.
2. Worker and Durable Object tests pass in CI before any production deployment.
3. A new isolated Worker and SQLite Durable Object namespace are provisioned; no existing X12O or Pubget resource is modified.
4. Verify Cloudflare plan quotas and expected usage before enabling the service. Do not promise unlimited or permanently free usage.
5. Deploy a staging Worker first and run two-device end-to-end tests.
6. Add a remote endpoint to the Android app only after the staging tests pass and the privacy notice is updated.
7. Production live rooms remain opt-in; offline play remains fully usable.

## Out of scope for this milestone

- Account registration, email/password, social login, public matchmaking, global leaderboards, cloud history sync, public profiles, chat, image uploads, and long-term answer storage.
- No Firebase/Supabase dependency.
- No automatic upload of existing local profile, quiz history, or answers.
