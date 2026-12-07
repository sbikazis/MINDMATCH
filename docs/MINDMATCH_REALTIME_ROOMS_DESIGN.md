# MINDMATCH — realtime friend rooms

Status: the isolated Cloudflare Worker source and Durable Object integration tests are committed. The optional Flutter live-room client and UI are integrated, including consent, create/join, lobby updates, answer submission, results, and reconnect handling. The Worker is **not deployed**; Flutter keeps live rooms disabled unless `MINDMATCH_ROOMS_BASE_URL` is supplied at build time.

## Product behavior

1. The host completes a supported 7, 14, or 28-question round and chooses **Create live room**.
2. The server creates a private room and returns a short, high-entropy room code plus a host reconnect credential.
3. Friends enter the room code and choose a display name. Each device receives its own participant reconnect credential.
4. The host sees participant joins in the live lobby and starts the round when ready.
5. Participants answer the same immutable question-ID sequence. The server accepts one final answer set per participant and validates its shape and question IDs.
6. The server calculates match percentages. Clients receive progress and results, but never receive other participants' raw answers.
7. The host can close the room. Otherwise the room expires automatically.

Offline play and the existing manual MM1 sharing flow remain available when the network is absent or the live-room service is disabled.

## Infrastructure

A dedicated Cloudflare Worker named `mindmatch-rooms`, with one SQLite-backed Durable Object per room. The source is in `backend/mindmatch-rooms`. It is isolated from X12O and Pubget resources.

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

**Production security gate:** the Worker currently has an in-memory per-isolate IP throttle. This is only a best-effort guard, not a globally consistent or Cloudflare-enforced rate limit. Do not deploy for public production traffic until an edge-enforced rate limit is configured and verified. Review Cloudflare quotas and expected usage before enabling the endpoint.

## Flutter integration

The optional mobile client lives in `lib/features/realtime` and uses platform HTTP/WebSocket APIs; it adds no third-party networking dependency. Android internet permission is included. The feature is configuration-gated:

```sh
flutter build appbundle --dart-define=MINDMATCH_ROOMS_BASE_URL=https://mindmatch-rooms.<account-subdomain>.workers.dev
```

The URL above is a deployment template, not a live endpoint. Keep the define unset until a separate staging Worker has been provisioned, its health endpoint verified, and the rate-limit gate completed.

The room snapshot exposes the immutable ordered question IDs (not answers) so joining clients can select matching local question content. If a client does not contain that exact question set, it refuses to start the round.

## Remaining release gates

1. Complete the Cloudflare-enforced rate-limit configuration and document its thresholds and failure behavior.
2. Provision a separate `mindmatch-rooms` staging namespace and deploy only the MINDMATCH Worker. Do not alter X12O or Pubget resources.
3. Verify staging health and confirm the Flutter configuration points only to that staging origin.
4. After code work is complete, run the final automated CI/build gates once as a batch.
5. The user will then install the Release build and perform the final end-to-end acceptance pass on real devices, including solo/offline play, MM1 sharing, room create/join, simultaneous participants, answer submission/results, reconnect, host close, expiry, and operation when live rooms are disabled.

## Out of scope for this release

Accounts, public matchmaking, global leaderboards, cloud history sync, public profiles, chat, image uploads, and long-term answer storage. These must not be implied by the current feature set.
