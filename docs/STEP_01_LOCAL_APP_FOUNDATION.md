# STEP 01 — Local App Foundation

Status: implementation pass completed; runtime/build validation intentionally not run.

## Navigation contract

The application shell exposes four persistent destinations in this order:

1. Home — primary entry points and current activity highlights.
2. Discover — quiz packs, quick modes, stories, and challenge discovery.
3. Activity — the existing local history and report archive (`HistoryScreen`).
4. Profile — editable guest profile, avatar, language, preferences, and Mind Journey.

The shell uses an `IndexedStack` so changing tabs does not discard each tab's in-memory view state.

## Local profile contract

Owner: `MindMatchProfile`

Storage: application documents directory, file `mindmatch-profile.json`.

Schema version: 1.

Fields:
- `displayName` — optional, max 28 characters.
- `bio` — optional, max 120 characters.
- `region` — optional, max 48 characters.
- `localeCode` — one of `ar`, `en`, or `fr`.
- `avatarPath` — path to a locally copied image.
- `hasCompletedOnboarding` — controls first-launch setup.

Older profile files without `hasCompletedOnboarding` are treated as existing installations, avoiding an unexpected onboarding reset after an upgrade. A first install with no profile file starts in the welcome setup. The profile is optional and does not require an account.

## Local activity and report contract

Owner: `MindMatchHistory`

Storage: application documents directory, file `mindmatch-quiz-history.json`.

The existing versioned history store retains up to 50 recent entries, including question IDs, selected answers, completion time, and optional friend answers. The Activity screen opens supported saved result reports and offers a confirmed clear-history action. Quiz and personality result screens already submit completed entries to this store; the history store is reused rather than replaced.

## Startup and localization

- Profile and saved language are loaded before `runApp`.
- The selected locale is shared through `mindLocale`.
- Supported locales are Arabic, English, and French.
- Non-critical startup services are isolated so a reminder/history convenience failure does not intentionally block entry to the app.
- History, Journey, retention, reminders, and ads initialization continue after the first frame.

## Privacy and boundaries

- Profile, avatar, and ordinary quiz history are stored locally.
- No account is required for the local profile.
- This step does not introduce cloud profile synchronization.
- Live-room networking remains a separate feature and is not represented as local-only.
- No automated tests, static analysis, emulator run, or APK build was performed for this step.

## Known validation boundary

The code changes were committed to the working branch, but no Flutter build was run, as requested by the project workflow. Therefore compile-time and device-level behavior remain unverified until the final build/device review.
