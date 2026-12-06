# MINDMATCH 2.0 — execution contract

This document is the implementation contract for the 2.0 product rebuild. It is not a claim that these features are already implemented.

## Non-negotiable product principles

- Preserve the existing MM1 challenge decoder and deterministic scoring for all existing invitations.
- Keep guest/offline play available without registration or network access.
- Never block app startup on authentication, database, ads, or optional local persistence.
- Do not upload answers, profile data, or match history without clear user consent.
- Never describe a match percentage as scientific personality or relationship compatibility.
- Keep Arabic RTL, French, and English complete across every new screen.
- Keep the Android release gate based on installing and launching the actual signed release artifact, not only compiling an AAB.

## Release verification — 2026-12-05

- The signed Android App Bundle built from `main` passed Flutter analyze, the full Flutter test suite, Android release bundle compilation, and the emulator cold-start gate. The universal APK extracted from the signed AAB installed and the app process remained alive for 25 seconds. See [Flutter CI run 47552451961](https://github.com/sbikazis/MINDMATCH/actions/runs/47552451961).
- The separate diagnostic APK build and its Flutter tests also passed in [Build Android Test APK run 47552451985](https://github.com/sbikazis/MINDMATCH/actions/runs/47552451985). Its duplicate emulator job failed before installation because the software-rendered API 34 emulator's package service broke the ADB pipe; this is runner infrastructure failure, not an observed app crash.
- Removed that redundant emulator job. The signed-AAB emulator gate remains the authoritative CI startup check.
- The owner's reported Infinix HOT 30 / Google Play startup crash is **not yet confirmed fixed on physical hardware**. Emulator success does not replace verification on that device; retain device verification as an open release follow-up.

## Implementation progress — 2026-12-05

- MINDMATCH 2.0 foundation merged to main: four-tab navigation (Home, Discover, Activity, Profile), curated pack discovery, and guest-first preferences.
- Local profile and language preferences are implemented. Display name, bio, region, and EN/AR/FR language preference persist locally; no account or cloud sync is implied.
- Custom challenges are implemented: users can combine 1, 2, or 4 curated packs into 7, 14, or 28 question invitations. The existing MM1 encoder/decoder remains unchanged.
- Content expansion is implemented: 84 original questions across 12 packs, including four new themes (teamwork, creativity, travel, digital life), with English, Arabic, and French prompts and answer choices.
- Offline solo modes now include the daily 14-question quest, a seven-question quick mix, and a seeded/reproducible 28-question Mind Marathon; all use the local catalogue and local result history.
- Offline group challenges now build on MM1 without changing its wire format: a completed solo round can be saved as a local group, its invite can be copied/shared with multiple friends, and each friend can return their own MM1 answer code. The group dashboard validates the exact question IDs and order, rejects legacy responses without IDs for aggregation, and shows each participant's match percentage against the host. Group data is stored locally only; no accounts or backend are enabled.
- Activity now links to the group dashboard. Group storage/model serialization, invite encoding, participant scoring, malformed data handling, and exact response-question matching have dedicated tests.
- Default solo entry points now launch a 28-question session rather than all 84 questions, keeping generated invitations within the existing MM1-supported 7/14/28 sizes. The MM1 wire format and old question IDs remain unchanged.
- Catalog tests verify 84 unique IDs, seven questions per pack, complete Arabic/French question and option translations, and full pack coverage. Flutter analyze, all tests, Android release build, signed-AAB emulator cold start, and iOS build passed on commit `bc8df44dc2cbe126c8037ff9dc65ed8bbde2e0a2`.
- The MM1 challenge format and all pre-existing question IDs must remain stable as future content is added.

## 2.0 workstreams

### A. App foundation and reliability
- Diagnose the signed AAB cold-start failure using the workflow logcat artifact.
- Add startup-stage diagnostics with graceful degradation for optional plugins.
- Add integration coverage for first launch, returning launch, offline launch, process recreation, and Android 13+.
- Verify release signing, manifest merge, WorkManager initialization, AdMob/UMP initialization, and ABI/device split behavior.
- Keep debug APK, release APK, and signed AAB artifacts distinct and labeled.

### B. Product redesign
- Replace the single long landing page with a consistent app shell and clear navigation.
- Build a premium home dashboard, Discover, Play, Activity, Profile, and Settings destinations.
- Establish reusable design tokens, typography, cards, buttons, sheets, transitions, skeletons, empty states, and error states.
- Support compact Android screens, large text, screen readers, contrast, touch targets, and RTL.
- Preserve the current dark visual identity while making the hierarchy clearer and more expressive.

### C. Content and play modes
- Expand the catalogue with original, editorially reviewed, non-sensitive questions.
- Introduce curated packs, rotating daily/weekly themes, difficulty and mood filters, and content versioning.
- Add solo practice, friend match, group challenge, daily streak, replay, and custom challenge creation.
- Add answer explanations / post-match conversation prompts without pretending the score is psychological science.
- Keep old question IDs and challenge payloads valid.

### D. Accounts and cloud data
- Next social milestone: secure live friend rooms using an isolated Cloudflare Worker and one SQLite-backed Durable Object per room. The protocol, privacy rules, room lifecycle, test matrix, and deployment gates are specified in [MINDMATCH_REALTIME_ROOMS_DESIGN.md](MINDMATCH_REALTIME_ROOMS_DESIGN.md). This is design-only until the current offline-group CI gate is green; no Worker, namespace, or mobile remote endpoint has been deployed.
- Add guest-first onboarding and optional email/password sign-up, sign-in, password reset, and account deletion.
- Add profile editing (display name, avatar, bio, language, privacy controls).
- Add cloud sync for profile and explicitly opted-in history, with conflict handling and local cache.
- Add challenge rooms, membership, expiry, moderation/reporting, and server-authoritative result validation.
- Use least-privilege database rules, App Check, rate limits, and data minimization.
- No public leaderboard may trust client-written scores.
- Backend integration must remain disabled until a real Firebase project configuration and security rules are available. Never ship fake authentication or placeholder credentials.

### E. Retention and social features
- Achievements, badges, levels, and profile progression.
- Friend links / invite codes and group rooms.
- Daily and weekly events, themed collections, and limited-time missions.
- Private activity timeline, saved results, replay, and export/delete controls.
- Notifications only with opt-in and useful frequency limits.

### F. Monetization and privacy
- Keep ads outside active quizzes and result hand-off.
- Validate consent and privacy options before ad requests.
- Treat rewarded ads as optional and transparent.
- Update privacy policy, Play Data Safety, and retention/deletion behavior whenever data collection changes.

## Delivery gates

1. Signed AAB cold-start is green and reproduced in an Android emulator; then verify on the owner's Infinix HOT 30 (Android 13).
2. New navigation and design system pass analyzer, widget tests, golden/layout checks, RTL and accessibility checks.
3. All current quiz, daily, history, share, QR, and MM1 compatibility tests remain green.
4. Backend rules and emulator tests pass before enabling cloud auth/data in production.
5. Full release checklist, Play policy declarations, privacy policy, and signed artifact verification pass before rollout.

## Current known baseline

- Flutter app; package `com.sbikazis.mindmatch`; current version `1.0.1+2`.
- Current app has local quiz history (up to 50 entries), daily streak, twelve packs, 84 catalogued questions, challenge codes, QR/share, and AdMob/UMP.
- No Firebase/Supabase SDK, project configuration, authentication service, or remote database is currently present in the repository.
