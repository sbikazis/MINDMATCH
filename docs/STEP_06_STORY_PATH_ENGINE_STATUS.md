# STEP 06 — Mind Paths Story Engine

Branch: `release/mindmatch3-final`

## Implemented in source

### Branching narrative model
- Added `lib/features/stories/data/story_path_engine.dart`.
- Introduced reusable story copy, choice, node, definition and progress models.
- Authored the `last_train_v2` story with three sequential decisions.
- The first decision branches into two different narrative scenes; each scene has two choices; a final decision selects one of two distinct endings.
- The graph therefore supports eight distinct three-choice paths, with the final decision determining the ending.
- Each choice carries explicit consequence tags. Tags are accumulated from the choices actually selected; they are not inferred from a quiz score or assumed personality type.

### Local save and resume
- Story progress stores story ID, current node, ordered choice IDs, accumulated consequence tags, ending ID, completion state and update timestamp.
- Progress is written after every choice to an app-private local JSON file using a temporary-file replacement.
- Opening Story Paths restores the saved in-progress scene or completed ending.
- Starting another path explicitly clears the previous story state before creating a fresh run.
- If local persistence is unavailable, the story remains usable in the current session; cross-session recovery cannot be guaranteed in that case.

### Decision reflection and journey integration
- The ending screen summarizes consequence themes from the user's actual selected choices.
- The report explicitly frames the reflection as story-specific and non-diagnostic, not a permanent personality label.
- Completed endings are recorded in Mind Journey with an idempotent event ID, so reopening the same ending does not repeatedly award XP.
- Existing Discover navigation already links to `StoryPathsScreen`; the updated screen remains connected to that entry point.

### Coverage added
- Updated `test/story_paths_screen_test.dart` for the three-decision flow, ending reflection and Mind Journey event.
- Added `test/story_path_engine_test.dart` for graph progression, consequence accumulation and progress serialization.

## Known limitations
- The current story is one authored example, not yet a full library/editor for multiple story packs.
- It has eight possible choice sequences and two distinct ending texts. Further story content can add more nodes, consequence-aware branches and endings without changing the engine model.
- Consequence tags are descriptive signals for this story only; they are not validated psychological measures.
- The story progress file is local to the device and is not synchronized across devices or accounts.
- The save operation catches local-storage errors to preserve playability; in that case the current session can continue but persistence may not survive app closure.

## Validation boundary
- Source changes only.
- Tests were updated/added but not run.
- No Flutter analysis, build, emulator/device run, APK generation or deployment was performed.
- Runtime behavior and actual device persistence remain unverified.
