# MINDMATCH — realtime friend rooms

Status: the source now implements protocol v2 for synchronized 1v1 question rounds. The Cloudflare Worker is **not deployed or runtime-verified**. Flutter live rooms remain disabled unless `MINDMATCH_ROOMS_BASE_URL` is explicitly configured after a separate deployment and two-device verification.

## Product behavior

1. The host creates a room from an immutable ordered set of 7, 14, 28, or 50 question IDs. No answer is submitted at room creation.
2. One friend joins using the room code. A room is strictly 1v1; the host cannot start until the opponent has joined.
3. The host starts the round. Both devices open the same local question sequence.
4. Either player may answer the current question first. The server stores one answer per player and question index. The answer pair is revealed to both devices only after both submissions exist.
5. The server rejects out-of-order answers and conflicting duplicate submissions. A retry of the same answer is idempotent, supporting reconnects. If a player reconnects before the pair is revealed, the socket snapshot returns only that player's own locked answer in a private field; it is never sent to the opponent.
6. Each reveal carries an authoritative snapshot. After the final reveal, the server computes one shared match percentage and includes the full ordered reveal history in the room snapshot.
7. The host can close the room. Otherwise the room expires automatically.

The previous batch-answer protocol remains supported for older clients and rooms created with a legacy host answer set. New Flutter room creation uses the answer-free synchronized protocol.

## Infrastructure

A dedicated Cloudflare Worker named `mindmatch-rooms`, with one SQLite-backed Durable Object per room. The source is in `backend/mindmatch-rooms`. It is isolated from X12O and Pubget resources.

- Worker: HTTP bootstrap, room-code routing, request bounds, and WebSocket upgrade.
- Durable Object: authoritative room state, membership, per-question answer locking, reveal fan-out, scoring, and expiry alarm.
- SQLite storage: ordered question IDs, participant names, credential hashes, per-question answer rows, legacy batch answers where applicable, and room status.
- Hibernatable WebSockets retain per-connection participant identity in socket attachments; reconnect state is recovered from SQLite.
- No global Durable Object or external SQL database is required.

## Security and privacy

- A room code is an invitation locator, not an authorization credential.
- Generate independent 256-bit host/participant tokens. Store only SHA-256 token hashes; return raw tokens once.
- Never log tokens or submitted answers.
- Enforce a strict 1v1 capacity, name bounds, payload-size limits, room-state checks, and request throttling.
- Scoring is server-authoritative. Clients cannot submit scores or room status.
- A question's two choices are not sent to either client until both players have answered that question. Reconnect snapshots include only already revealed pairs.
- Rooms expire after 24 hours; host-closed rooms are purged after 60 seconds.
- Before creating or joining a live room, Flutter obtains explicit consent to transmit answers for synchronization and scoring.
- No registration, analytics, permanent answer history, or cloud profile sync.

Create/join throttling uses a dedicated SQLite-backed Durable Object limiter. The caller IP is SHA-256 hashed before it is used as the Durable Object name; raw IP addresses are not persisted. Each IP receives 8 room creations and 30 joins per fixed 60-second window.

## Flutter integration

The mobile client is launched directly from the Mind Duel screen when a live endpoint is configured. It uses platform HTTP/WebSocket APIs and `flutter_secure_storage` for credentials and local in-progress answer drafts. Both host and participant answer through the same quiz screen. The quiz prevents duplicate taps, persists the selected answer before sending it, and waits for the server's pair reveal before moving to the next question. On reconnect, the authoritative snapshot restores completed pairs and the personalized socket snapshot restores that player's current locked answer. The final shared report is written to Activity and Journey on both devices, including if the app is reopened after the server has already completed the room.

Offline Mind Duel sessions also persist their in-progress state securely, including solo rounds, invitation creation, and invite-response rounds. The MD2 invitation code remains Base64URL, not encryption, and contains the creator's answer set; it is a manual offline sharing path and does not synchronize a result back to the creator's device.

## Verification and deployment gates

1. Worker unit and Durable Object integration tests must pass, including per-question reveal gating, duplicate/out-of-order answer handling, socket eviction/reconnect, and expiry alarms.
2. Provision a separate namespace and deploy a staging Worker only; do not alter X12O or Pubget resources.
3. Review Cloudflare quotas and expected usage; do not promise unlimited or permanently free usage.
4. Run two-device staging tests before configuring any Flutter remote endpoint.
5. Live rooms remain opt-in and disabled by default until those gates are completed.

The build-time configuration template is:

```sh
flutter build appbundle --dart-define=MINDMATCH_ROOMS_BASE_URL=https://mindmatch-rooms.<account-subdomain>.workers.dev
```

This is a deployment template, not a live URL.

## Out of scope

Accounts, public matchmaking, global leaderboards, cloud history sync, public profiles, chat, image uploads, and long-term answer storage.
