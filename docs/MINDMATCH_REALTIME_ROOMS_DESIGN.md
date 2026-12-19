# MINDMATCH — realtime friend rooms

Status: isolated Worker source, Durable Object integration tests, and an optional Flutter live-room client/UI are committed. The Worker is **not deployed**, and the Flutter feature stays disabled unless `MINDMATCH_ROOMS_BASE_URL` is set to its HTTPS origin at build time.

## Product behavior

1. The host completes a supported 7, 14, 28, or 50-question round and chooses **Create live room**.
2. The server creates a private room and returns a short, high-entropy room code plus a host reconnect credential.
3. Friends enter the room code and choose a display name. Each device receives its own participant reconnect credential.
4. The host sees the live participant list and starts the round when ready.
5. Participants answer the same immutable question-ID sequence. The server accepts one final answer set per participant (including 50-question Mind Duel rounds) and validates its shape and question IDs.
6. The server calculates match percentages. Clients receive progress and results, but never receive other participants' raw answers.
7. The host can close the room. Otherwise the room expires automatically.

Offline play and the existing manual MM1 sharing flow remain available when the network is absent or the live-room service is disabled.

## Infrastructure

A dedicated Cloudflare Worker named `mindmatch-rooms`, with one SQLite-backed Durable Object per room. The source is in `backend/mindmatch-rooms`. It is isolated from `x12o-match` and Pubget resources.

- Worker: HTTP bootstrap, room-code routing, request bounds, and WebSocket upgrade.
- Durable Object: authoritative room state, membership, WebSocket fan-out, answer validation, score calculation, and expiry alarm.
- SQLite storage: ordered question IDs, host answer key, participant names, credential hashes, submitted answer sets, and room status.
- Hibernatable WebSockets retain their per-connection participant identity in socket attachments; reconnect remains supported if a client disconnects.
- No global Durable Object or external SQL database is required for this milestone.

## Security and privacy

- A room code is an invitation locator, not an authorization credential.
- Generate independent 256-bit host/participant tokens. Store only SHA-256 token hashes; return raw tokens once.
- Never log tokens, submitted answers, or host answer keys.
- Enforce room capacity, name bounds, payload-size limits, room state checks, and request throttling.
- Scoring is server-authoritative. Clients cannot submit a score or room status.
- WebSocket snapshots expose names, completion state, and calculated scores only; never answer keys or raw answers.
- Rooms expire after 24 hours; host-closed rooms are purged after 60 seconds.
- Before creating or joining a live room, Flutter obtains explicit consent to transmit answers for scoring. Declining or being offline leaves the local/offline path available.
- No registration, analytics, permanent answer history, or cloud profile sync.

Create/join throttling uses a dedicated SQLite-backed Durable Object limiter. The caller IP is SHA-256 hashed before it is used as the Durable Object name; raw IP addresses are not persisted. Each IP receives 8 room creations and 30 joins per fixed 60-second window.

## Flutter integration boundary

The current app's GroupChallengeStore and MM1 codec remain untouched. The optional remote service is wired into the app behind an explicit HTTPS build-time configuration gate. Consent copy is available in EN/AR/FR. Reconnect credentials are stored with flutter_secure_storage, never in ordinary preferences or logs. The UI supports create/join/lobby/answer/results and manual reconnect; the client restores a non-expired room session after app restart.

## Verification and deployment gates

1. Worker unit and Durable Object integration tests, including socket eviction/reconnect and expiry alarms, must pass.
2. Provision a separate namespace and deploy a staging Worker only; do not alter X12O or Pubget resources.
3. Review Cloudflare quotas and expected usage; do not promise unlimited or permanently free usage.
4. Run two-device staging tests before configuring any Flutter remote endpoint.
5. Live rooms remain opt-in; offline play remains fully usable.

## Out of scope

Accounts, public matchmaking, global leaderboards, cloud history sync, public profiles, chat, image uploads, and long-term answer storage.


## Flutter integration status

The optional mobile client lives in `lib/features/realtime` and uses the platform HTTP/WebSocket APIs; it adds no third-party networking dependency. Configure the service with:

```sh
flutter build appbundle --dart-define=MINDMATCH_ROOMS_BASE_URL=https://mindmatch-rooms.<account-subdomain>.workers.dev
```

The URL above is a deployment template, not a live endpoint. Until the dedicated Worker is deployed and its health endpoint verified, leave the define unset. The UI then remains hidden and the existing offline/MM1 flows are unchanged.

The current protocol still submits a complete answer set at the end of the round; it does not yet synchronize one question at a time or reveal a question immediately after both players answer. That remains a separate protocol milestone. The room snapshot exposes the immutable ordered question IDs (not answers) so joining clients can select the matching local question content. If a client does not contain that exact question set, it refuses to start the round. Reconnect snapshots include participant submission state so a player who already submitted is not sent back through the quiz.
