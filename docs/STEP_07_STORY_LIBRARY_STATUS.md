# STEP 07 — Library of 15 Story Paths

Branch: `release/mindmatch3-final`

## Library inventory

The story library now contains 15 distinct story packs. Each pack has 21 sequential decision moments, two recurring named characters, two choices at each moment, two ending variants, a story-specific report focus and one visual production brief per moment.

Total authored moment count: **315**.

| # | Story | Setting / central theme |
|---:|---|---|
| 01 | The City That Forgot Tomorrow | A city, memory, time and collective choice |
| 02 | The Glass Harbor | Coastal mystery, trust and stewardship |
| 03 | The Library of Unsent Letters | Communication, privacy and forgiveness |
| 04 | The Mountain of Echoes | Family promises and different perspectives |
| 05 | The Museum of Small Futures | Possibility, responsibility and representation |
| 06 | The Garden Beneath the Station | Community care and shared spaces |
| 07 | The Mapmaker's Promise | Truth, privacy and whose stories are mapped |
| 08 | The Quiet Orchestra | Collaboration, listening and shared creativity |
| 09 | The House of Borrowed Names | Identity, belonging and consent |
| 10 | The River That Changed Its Course | Community safety and ecological balance |
| 11 | The Clockmaker's Apprentice | Craft, patience and inherited knowledge |
| 12 | The Island of Open Doors | Hospitality, boundaries and mutual respect |
| 13 | The Last Seed Archive | Stewardship, sharing and resilience |
| 14 | The Lighthouse Without a Light | Guidance, communication and cooperation |
| 15 | The Festival of Second Chances | Reconciliation and community participation |

## Story pack structure

Each pack includes:
- Localized story title and introduction (English, Arabic and French fields).
- Two named recurring characters.
- 21 ordered narrative moments, each with a scene description.
- Two player choices at every moment; the first 20 moments accumulate decision consequence tags, while the 21st moment selects one of two ending variants.
- Character dialogue displayed with each moment.
- A visual scene brief for each moment, intended for later illustration production.
- Two ending texts and a report-focus description.
- Separate local progress persistence per story ID, so progress in one story does not overwrite another.

The story library is available through Discover → Story Paths. The user can select a story, resume its saved progress, complete it, replay it or return to the library.

## Decision reflection

The report is based on accumulated tags from the player's actual choices. The two ending variants reflect a broad contrast between preserving what matters and making room for change. The report is explicitly framed as a reflection on one playthrough, not a psychological diagnosis or a permanent label.

Completed endings are recorded in Mind Journey with story-specific event IDs.

## Important production boundaries

- The 315 moments and their scene descriptions are present in the source library.
- Dialogue is currently a short localized exchange scaffold attached to each moment; it is not yet a fully bespoke, multi-page screenplay for every scene.
- Visual briefs are present for all 315 moments, but finished illustration files have not been generated or integrated. They are production prompts, not rendered artwork.
- Story titles and dialogue have Arabic/French text fields. The longer moment descriptions and introductions are currently English source text reused as fallback in the Arabic/French fields; full literary localization remains outstanding.
- The two ending variants and report focus are shared structural templates across the 15 packs; each story's plot moments, setting and characters are distinct, but deeply bespoke endings and nuanced per-story scoring are future content refinement.
- Choice consequences are narrative reflection signals, not scientifically validated personality measurements.

## Validation boundary

- Added and updated source files and tests only.
- Tests were not run.
- No Flutter analyze/build, emulator/device execution, APK generation or deployment was performed.
- Runtime rendering, navigation, persistence and localization remain unverified.
