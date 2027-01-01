# STEP 08 — Discover and Additional Experiences

Branch: `release/mindmatch3-final`

## Final source scope

### Discover categories and cards
The quiz catalog is grouped into four localized sections:
1. Understand yourself / فهم الذات / Mieux se connaître.
2. Relationships & communication / العلاقات والتواصل / Relations et communication.
3. Imagination & thinking / الخيال والتفكير / Imagination et réflexion.
4. Life & interests / الحياة والاهتمامات / Vie et centres d’intérêt.

Existing quiz destinations and assessment IDs are retained. Discover includes Daily Surprise, Mind Mystery, Story Paths, Quick Mix, Marathon, Would You Rather / 10-Second Sprint, and custom challenges.

### Daily Surprise
- Deterministic four-experience rotation based on the device's local calendar day.
- Daily destinations: Mind Mystery, Quick Choice Modes, Story Paths and Quick Mix.
- Stable within a local day; rotates the following day; repeats the cycle after four days.
- No network service, account, ad gate or paid dependency.

### Mind Mystery — defined game rules
- Ten fixed logic/observation puzzles.
- Four answer options per puzzle, one selected answer.
- Answer reveal is explicit; an explanation is displayed before proceeding.
- Final result reports correct answers out of ten.
- No time pressure, penalties, leaderboards, personality labels or psychological inference.
- The score is explicitly recreational and not an intelligence measure.
- Puzzle prompts, options, explanations, progress labels and result copy are localized in English, Arabic and French.
- Completed rounds are recorded through the existing local MindMatch history service, including selected answers, question IDs, score and a non-diagnostic report payload.

### Would You Rather and 10-Second Sprint
- Uses the existing Quick Choice Modes screen and its localized prompt catalog.
- Five prompts per round.
- Untimed choice mode and optional ten-second-per-question sprint.
- No right/wrong scoring or personality classification.

### Visual cards and covers
- Discover experience cards now have dedicated gradient cover panels with layered decorative geometry, feature iconography and localized action labels.
- The existing theme palette and responsive card layout are retained.
- These are in-app vector/gradient cover compositions; separate raster illustration assets are not part of this implementation.

## Tests authored (not executed)
- Added `test/mind_mystery_screen_test.dart` to cover the Arabic flow through all ten puzzles, explanations and final result.
- Existing Quick Choice widget coverage remains in place.
- Tests were not run under the current execution restriction.

## Validation boundary
- Source implementation and documentation are committed to `release/mindmatch3-final`.
- No Flutter tests, analyze, build, emulator/device execution, APK generation or deployment were performed.
- Therefore source work is complete, but runtime behavior has not been verified.
