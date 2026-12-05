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

## Release blocker — signed Android startup

Current main commit: `1893c6f` (2026-12-05). Flutter analyze, unit tests, and AAB compilation completed successfully in workflow run 47527398357. The subsequent emulator step that installs the signed AAB splits and checks that the process remains alive failed. This is still an open release blocker. Do not call the release fixed until the failing logcat evidence is inspected and the signed artifact passes cold-start verification.

## Implementation progress — 2026-12-05

- MINDMATCH 2.0 foundation merged to main: four-tab navigation (Home, Discover, Activity, Profile), curated pack discovery, and guest-first preferences.
- Profile work in progress on main: optional display name, bio, and region persist locally; language preference persists locally; no account or cloud sync is implied.
- Custom challenge work in progress on main: users can combine 1, 2, or 4 curated packs into 7, 14, or 28 question invitations. The existing MM1 encoder/decoder remains the transport.
- Added unit coverage for profile serialization/validation and custom challenge pack combinations. Latest CI for commit `bdc9f0d` is queued; do not mark this slice complete until Flutter analyze, all tests, and Android/iOS build workflows finish successfully.
- The signed-AAB cold-start gate remains open. The main-only emulator test is not run on pull requests; the next successful main workflow must provide the signed-AAB startup evidence.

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
- Current app has local quiz history (up to 50 entries), daily streak, eight packs, 56 catalogued questions, challenge codes, QR/share, and AdMob/UMP.
- No Firebase/Supabase SDK, project configuration, authentication service, or remote database is currently present in the repository.
