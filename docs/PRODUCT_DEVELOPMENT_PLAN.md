# MINDMATCH — Product & Release Development Plan

**Status:** Review plan only — no application code changed  
**Review basis:** Repository source, selected UI/data/backend files, tests, release documents and observed CI runs on 10 December 2026. This is a source review, not a fresh local build or physical-device test.

## 1. Executive decision

MINDMATCH has a coherent, understandable core: answer a short set of questions, invite a friend, compare answers and share the result. The project already contains enough foundations for a focused first release:

- 17 themed quiz packs, quick and longer rounds, and a deterministic daily challenge.
- MM1 challenge codes, QR/share flows, result cards and local history.
- A local profile and local group-challenge storage.
- Optional live rooms backed by a separate Cloudflare Worker.
- English, Arabic and French localization foundations.
- Automated Flutter and Worker tests.

**Recommendation: do not expand the product before stabilizing it.** The next release should be a reliable, polished friend-quiz game, not a social network. The project does not need accounts, chat, feeds, push notifications, AI features, cloud sync, leaderboards or a large points economy to prove its value.

The current codebase is promising, but the repository evidence does not justify a claim that it is ready for a mass public rollout. Fix the release blockers, validate the core flows on real devices, then use a small staged rollout before increasing distribution.

## 2. Product definition

### One-sentence promise

**MINDMATCH lets two or more people answer the same questions and discover how closely their choices match — quickly, privately and playfully.**

### The main loop

1. A user opens the app and starts a short quiz or the daily challenge.
2. The user receives a clear result.
3. The user shares a challenge code or invites a friend to a live room.
4. The friend answers the same questions.
5. Both compare the match result and can share it.
6. The user can try another themed pack or return for the next daily challenge.

Every screen and feature should support this loop. If a feature does not make starting, answering, inviting, comparing or returning easier, it is not a priority for this release.

### Product positioning and honesty

- Describe the score as an **answer-match percentage**, not a scientific measure of friendship, compatibility or a person's worth.
- Personality Lab results should be presented as playful self-reflection, not a diagnosis or a scientifically validated personality assessment unless that validation is independently established.
- Explain that the local group-challenge feature stores its group data on the device. Explain separately that live rooms send the relevant display names and answers to the MINDMATCH room server for live scoring.
- Keep the first-run experience understandable without requiring an account.

## 3. Findings that affect release readiness

### P0 — Privacy and public information must match the actual app

The current privacy notice says the app does not use a MINDMATCH-owned application backend. The live-room implementation does use a Cloudflare-hosted Worker and stores room state and answer data temporarily in its Durable Object. The app has a consent dialog before a user creates or joins a live room, which is good, but the public notice still needs to describe this accurately.

The notice should also cover locally stored profile information, avatar, quiz history and daily-completion history. It should clearly distinguish local storage from live-room processing, explain the room's scheduled deletion window, identify relevant service providers, and give users a real monitored privacy/support contact. Confirm the exact data disclosures against the release build and Google Play Data safety form; do not guess.

The README and some architecture/product documents also describe ads and remote/group features as not enabled or not configured, although the current source includes production ad-unit IDs and a deployed live-room endpoint. Update these documents so they describe the shipped behavior, not an earlier project state.

**Exit condition:** privacy notice, in-app disclosures, Google Play declarations and actual release behavior agree.

### P1 — Live-room answer receipt

The participant quiz callback currently sends answers through the WebSocket and returns without waiting for a server acknowledgement. The quiz screen can then close even though the server has not confirmed receipt.

Add a small acknowledgement protocol:
- Give each submission a stable request ID.
- The server acknowledges only after validating and storing the submission.
- The client waits for that acknowledgement before closing the quiz.
- On timeout or disconnect, show a clear retry/reconnect state.
- Make retries idempotent so a repeated submission cannot create duplicate results.

Do not redesign the live-room system. This is a focused reliability improvement to the existing protocol.

**Exit condition:** tests prove success, delayed acknowledgement, disconnect-before-acknowledgement, retry and duplicate submission behavior.

### P1 — Android release verification

The latest observed main-branch Flutter CI run passed analysis, Flutter tests and release bundle generation, but failed in the signed-AAB emulator-installation step. A green PR run did not exercise that main-only step.

Inspect the failing job logs and artifacts, correct the cause, and run the exact signed-AAB install/startup check again on main. Also test the release build on at least one physical Android device. Do not treat a successful debug APK or a successful build alone as proof that the signed production artifact works.

### P2 — Local persistence must report failure honestly

The local group store currently catches and suppresses persistence errors. Its callers can therefore behave as if a group was saved when the write failed. Its current delete-then-rename sequence also deserves safer replacement behavior.

Make persistence return a real success/failure result, preserve the last good file if a replacement fails, and show a recoverable message with a retry path. Apply the same principle to profile/history/daily storage where appropriate, without turning offline storage into a complicated database project.

### P2 — Reconnection state

The live-room reconnect timer captures a credentials object and later checks object identity. Snapshot updates replace that object, so a reconnect attempt can become stale and return early. Replace this fragile identity check with a stable room/session identity and the latest valid credentials. Add a deterministic test for snapshot update while a reconnect timer is pending.

### P2 — Challenge-code hardening

The MM1 decoder validates answer counts and answer ranges, and the normal home join flow checks that question IDs exist. However, the decoder does not impose a small input-length limit or reject duplicate question IDs itself.

Add:
- A strict maximum challenge-code length before decoding.
- Duplicate-ID rejection.
- Validation that the question IDs belong to a supported question set.
- Tests for malformed, oversized, duplicate, unknown, legacy and valid codes.

Keep existing valid MM1 codes compatible.

### P2 — Accessibility and language quality

The release checklist still marks accessibility, text scaling and several device checks as open. Quiz options already expose useful semantics, but that does not replace a complete screen-reader and large-text review.

Test English, Arabic RTL and French on devices. Review text clipping, directionality, readable contrast, tap targets, screen-reader labels and system text scaling. Ask fluent reviewers to proofread the actual quiz questions and results in Arabic and French; localization being present does not prove that every phrase feels natural.

### Platform scope note

The current ad initialization explicitly returns on non-Android platforms, and the inspected iOS Info.plist does not contain an AdMob application ID. If the first public release is Android-only, document that scope. If iOS ads are intended, implement and test the iOS consent/AdMob configuration separately; do not imply parity that has not been verified.

## 4. Product quality assessment

### What is already working in the product concept

- The core promise is easy to explain and can be understood without an account.
- Short quiz rounds reduce the effort required to try the app.
- The 17 themed packs offer several reasons to play beyond one generic quiz.
- Challenge codes and QR/share flows make the friend loop practical.
- The daily 14-question challenge and local streak create a simple reason to return.
- Local profile/history support continuity without forcing registration.
- Live rooms offer a more immediate multiplayer mode for users who want it.

### What is not yet proven

A source-code review cannot establish that users find the questions funny, thoughtful, varied or worth sharing. It cannot establish that the score feels meaningful, that onboarding is intuitive, or that the app retains users after several days.

Before adding features, test these questions with real users:
- Can a first-time user start a quiz without help?
- Do users understand what the match percentage means?
- Can they invite a friend and complete the match without confusion?
- Do they want to share the result?
- Do they voluntarily return for another pack or the next daily challenge?
- Which questions feel repetitive, confusing, culturally awkward or too personal?

The daily challenge is a reasonable retention foundation, not proof of retention. Measure it in a small beta rather than adding reminders, streak penalties or pressure mechanics.

## 5. Development sequence

Work in this order. Finish each stage and verify it before starting the next.

### Stage A — Release blockers

1. Correct the privacy notice and align the in-app disclosure and store declarations.
2. Correct stale README/product/architecture/release documentation.
3. Diagnose and pass the signed Android AAB emulator installation/startup step.
4. Run the release build on a physical Android device.

### Stage B — Core reliability

1. Add live-room submission acknowledgement and safe retry.
2. Fix reconnect identity/state handling.
3. Make local persistence failures visible and recoverable.
4. Harden MM1 input validation without breaking valid legacy codes.

### Stage C — Product polish, not feature expansion

1. Walk through the full solo quiz, daily challenge, code invite, QR/share, result and local-group flows.
2. Fix only defects and confusing interactions found in those flows.
3. Review Arabic RTL, French and English, plus accessibility and large text.
4. Improve question wording or remove weak/repetitive questions; do not add a large content system.

### Stage D — Controlled release

1. Complete the applicable release checklist.
2. Publish reachable privacy and support pages with a monitored contact.
3. Verify the production ad configuration and consent/privacy options; keep rewarded ads disabled unless a real, optional reward exists.
4. Run a small staged release and gather structured feedback.
5. Increase rollout only after crashes, core-flow failures, privacy issues and user confusion are acceptably low.

## 6. Verification checklist

A release candidate is not ready until these checks pass:

- [ ] Fresh install opens directly to a usable home screen.
- [ ] Solo quiz completes and result is correct.
- [ ] Daily challenge is consistent for users on the same date and changes as intended across dates.
- [ ] MM1 challenge can be copied, shared, pasted, decoded and completed.
- [ ] QR and result-card sharing work on a physical device.
- [ ] Local history, profile and daily streak survive app restart.
- [ ] Local group challenge survives restart; a failed write is not reported as success.
- [ ] Live-room create, join, start, submit, acknowledgement, retry, reconnect, leave and close all work.
- [ ] Live-room answer data is not exposed in public snapshots or progress events.
- [ ] Privacy notice and store disclosures match the actual release build.
- [ ] English, Arabic RTL and French work at normal and large text sizes.
- [ ] Ads never interrupt an active quiz; consent and privacy choices behave correctly.
- [ ] Flutter analyze, Flutter tests, Worker tests and signed Android release checks pass.
- [ ] Physical-device smoke test passes.

## 7. Explicit non-goals for this release

Do not add these now:

- User accounts, sign-in or cloud profile synchronization.
- Public social feed, followers, direct messages or chat.
- Push notifications or daily reminders.
- Global leaderboards, ranking systems or complex points/rewards.
- AI-generated quizzes or an AI personality engine.
- Subscription tiers or additional monetization systems.
- A broad architecture rewrite or migration to a new backend.

These may be reconsidered only after the core game is stable and user feedback demonstrates a real need.

## 8. Architecture rule for the work

Keep the existing Flutter feature-first structure and Cloudflare Worker. Make small, isolated changes. Separate UI, state and data responsibilities only where a current defect or testability problem justifies it. Add tests alongside each fix. Avoid a rewrite, new infrastructure, new paid services or new credentials unless a demonstrated release requirement makes them unavoidable.

## 9. Final release decision

**Current decision: not yet approved for a mass public rollout.**

**Target decision after Stages A–C:** approve a small, controlled public rollout if every applicable verification item passes and the privacy disclosures are accurate.

**Target decision after the controlled rollout:** expand distribution only if real users can complete the friend loop reliably, understand the results, and show voluntary repeat use.

The guiding principle is simple: **make the existing game dependable, enjoyable and easy to share before making it bigger.**
