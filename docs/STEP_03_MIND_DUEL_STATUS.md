# STEP 02 — Mind Duel implementation status

Branch: `release/mindmatch3-final`

## Implemented in source

### Offline and solo experience

- A full 50-question Mind Duel pool, sampled without duplicate question IDs from the shared catalogue.
- Solo 50-question flow, with completed answers stored in local Activity history and the Journey milestone recorded.
- MD2 invitation codes contain exactly 50 question IDs and the creator's answer set; legacy MD1 five-question codes remain decodable.
- Offline invite-response mode asks the same questions, reveals the pair after each prediction, and produces a final 50-question comparison report.
- Secure local draft persistence and restoration for interrupted solo rounds, invitation creation, and invite-response rounds.
- Draft restoration validates the saved stage and answer counts before rendering, avoiding invalid resume states.

### Live synchronized experience

- The Mind Duel screen now exposes a separate live-duel entry point when the Worker endpoint is configured; the same screen supports host creation and friend joining by room code.
- New answer-free room creation for strict 1v1 play. The host and opponent both answer each question on their own device.
- Durable Object storage for each answer keyed by question index and participant. The server reveals a pair only after both answers have been stored.
- Both clients receive the same reveal and authoritative snapshot after each completed question. The final question is finalized server-side before its reveal is broadcast.
- Server-side rejection of out-of-order answers and conflicting duplicates. Same-answer retries, including retries after a reveal, are idempotent.
- Legacy batch-answer rooms cannot mix the legacy and synchronized protocols.
- Reconnect snapshots restore all revealed pairs and the reconnecting player's own current locked answer privately; the opponent never receives that unrevealed answer.
- Flutter prevents duplicate submission taps and persists the selected answer locally before sending it to the server.
- The final shared report is saved to Activity and Journey on both devices. A secure completion marker prevents duplicate history entries and allows completion recovery after reopening the app.
- The final screen shows the shared match percentage and the full per-question comparison.
- Live-room endpoint configuration remains disabled by default.

## Product and privacy boundaries

### Offline invitation mode

The MD2 code uses Base64URL encoding, not encryption. It contains the creator's answers; anyone who receives the code can technically inspect its contents. The recipient's result is not synchronized back to the creator's device.

### Live-room mode

New rooms use synchronized per-question submissions. Neither player's answer is sent to the other device until both have answered that question. Reconnection returns a player's own locked answer only to that authenticated socket. The Worker is source-only at this point: its endpoint was not independently verified or deployed. Live two-device play must not be described as production-ready.

## Remaining gates before production acceptance

1. Run the Worker unit and Durable Object integration suite.
2. Run Flutter tests, static analysis, and a release build.
3. Deploy the dedicated Worker to an isolated staging namespace and verify the health route.
4. Run two-device checks for simultaneous answer ordering, reveal gating, duplicate retry, interruption/reconnect, and the shared final report.
5. Configure the mobile endpoint only after those checks and a Cloudflare cost/quota review.

## Validation boundary

No Flutter build, static analysis, automated test, emulator, device run, or Worker deployment was performed in this pass. Source changes and test coverage have been updated, but runtime correctness and deployment remain unverified.
# Phase 3 — Mind Duel

## Protocol update

- Protocol 3 adds `confirm_reveal` and `reveal_confirmation_ack`.
- Durable Object state now stores reveal confirmations per player and question.
- A revealed pair is not advanced until both host and participant confirm it.
- Reconnects preserve the pending reveal and locked current answer.
- `question_advanced` and `round_completed` occur only after two confirmations.
- Legacy batch rooms remain available for older app versions.

## Client update

- The live quiz confirms a reveal after the user dismisses the answer dialog.
- Reveal confirmation is sent through the WebSocket session.
- The live snapshot exposes `pendingRevealQuestionIndex`.

## Tests

- Worker validation and integration tests passed locally: 10 Vitest integration
  tests and 6 Node validation tests.
- Integration coverage verifies that no advance occurs before reveal
  confirmations.

## Verification limits

- A real Cloudflare deployment and two independent physical devices were not
  available in this environment.
- Live multiplayer completion must be verified on an actual deployed Worker
  before the final release.
