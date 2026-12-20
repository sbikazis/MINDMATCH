# STEP 09 — Profile, Reports, Rewards and Privacy

Branch: `release/mindmatch3-final`

## Implemented in source

### Profile and report library
- Profile now links directly to the saved report library and Weekly Wrapped.
- Existing saved assessment snapshots remain reviewable from the history list, including versioned reports with dimensions and question/answer details.
- Profile hero displays current Mind Passport level and XP.
- Earned profile frame, badge and visual palette are reflected in the profile presentation.

### Mind Passport and Mind Journey
- Existing local-first XP, idempotent activity events, discovered-question tracking and eight-theme passport are retained.
- Added five achievement milestones with centralized unlock rules derived from actual persisted progress:
  - First discovery: one completed journey activity.
  - Ten milestones: ten distinct completed journey events.
  - Curious explorer: ten distinct explored questions.
  - Three horizons: three discovered passport themes.
  - Complete constellation: all eight themes discovered.
- Added a next-step recommendation that selects an undiscovered theme with the most existing exploration progress; the card opens that theme's detail view.
- Rewards are tied to level thresholds. The Explorer frame and Perspective Seeker badge are reflected in the profile; higher-level palette and Master passport theme are reflected in the passport presentation.
- Reset remains explicit and local.

### Weekly Wrapped
- Existing seven-day rolling summary remains based only on locally saved quiz sessions.
- It requires at least three completed sessions before showing a full recap.
- It reports actual session/answer totals and friend-match average only when such matches exist.
- It clearly discloses that unsaved story/live-room activity is not included and avoids population comparisons or personality labels.

### Notifications
- Existing optional local daily reminder remains reachable from Profile settings.
- User chooses the time; quiet hours are enforced (8:00 AM–9:00 PM allowed).
- Denied permission or disabled reminders do not block app features.

### Balanced ads and consent
- Existing interstitial policy remains occasional: one opportunity after every third completed quiz round.
- Rewarded ads remain explicitly optional and only report a reward when the SDK confirms it was earned.
- UMP consent is checked before ad requests; ads are optional and initialization failure does not block app usage.
- Added a privacy center entry for ad consent options when the consent provider requires them.

### Privacy center
- Added `PrivacySettingsScreen`, linked from Profile.
- Users can separately clear the local report library, reset Mind Passport progress, or delete profile fields and the stored avatar.
- Each destructive action requires an explicit confirmation and explains which other data categories remain.
- Ad consent choices are separate from local-data deletion.
- Updated `docs/PRIVACY_POLICY.md` to describe local Passport progress, Mind Mystery history, Weekly Wrapped, local reminders and the new separate deletion controls.

## Tests authored / updated
- Extended `test/mindmatch_journey_test.dart` with checks for achievement thresholds and their progress-based unlock rules.
- Existing report history, profile snapshot, and Weekly Wrapped tests remain in place.
- Tests have not been run.

## Boundaries and limitations
- This remains a local-first, no-account profile; there is no cloud profile sync, cross-device restore or public leaderboard.
- Weekly Wrapped includes only sessions recorded in local quiz history; it does not silently infer story or live-room activity.
- Ad consent controls are surfaced only when the Google UMP consent service indicates that privacy options are required; availability depends on platform and region.
- Rewards are visual progression rewards, not cash, purchases or transferable items.
- Runtime behavior has not been verified.

## Validation boundary
- Source and documentation changes are committed to `release/mindmatch3-final`.
- No Flutter tests, analyze, build, emulator/device execution, APK generation or deployment were performed.
