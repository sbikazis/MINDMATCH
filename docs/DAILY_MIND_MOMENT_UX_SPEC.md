# Daily Mind Moment — UX & Interaction Specification
**Status:** Implementation specification for the first reinvention prototype  
**Target:** Flutter / Android first, with Arabic RTL, English, and French support  
**Constraints:** Offline-first; no account; no new backend; no paid services; preserve existing challenge-code formats.

## Product intent
Turn the current generic 14-question daily rotation into a short, story-led daily experience with a satisfying personal reveal. This is a prototype to test whether a narrative decision moment feels more distinctive and enjoyable than a rotating quiz.

## Experience at a glance
- One featured story scenario selected deterministically by local calendar date.
- Three decisions, each with four choices.
- Approximately 2–3 minutes.
- A result that describes the pattern of choices made in this story, not a permanent personality type.
- A reflection prompt and one small optional experiment.
- Local daily completion tracking; no cloud upload.

## Screen 1 — Daily Moment intro
**Purpose:** Create anticipation and communicate the value before the first question.

Elements:
1. App bar with close/back navigation.
2. Eyebrow: “TODAY’S MOMENT”.
3. Distinctive story artwork treatment using layered gradients, a story symbol, and decorative shapes (no external image dependency).
4. Scenario title and short setup paragraph.
5. Three metadata chips: “3 decisions”, “2–3 min”, “private on this device”.
6. Primary CTA: “Enter the moment”.

Interactions:
- Tap CTA → Question 1.
- Back/close → return to Home without recording completion.
- Scenario is fixed for the current local date, so a friend viewing the same daily experience on the same date sees the same prompt set.

States:
- Default intro.
- If already completed today, show a calm “You’ve completed today’s moment” indicator; replay remains available. No streak pressure.

## Screen 2 — Decision sequence
**Purpose:** Make each answer feel like a choice inside a small story, not a survey.

Elements:
1. Progress label (1 of 3, 2 of 3, 3 of 3) and animated progress bar.
2. Current story prompt.
3. Four large choice tiles with a clear selected state.
4. Continue CTA disabled until one answer is selected.
5. Back action returns to the previous decision while preserving its answer.

Interaction rules:
- Exactly one answer per decision.
- Changing an earlier answer is supported.
- No countdown timer, forced speed, or penalty.
- Haptic feedback is subtle and follows the existing app convention.
- Completion transitions directly to the reveal; no ad interstitial in this short prototype.

## Screen 3 — Mind Reveal
**Purpose:** Deliver the emotional and reflective payoff.

Elements:
1. “YOUR MOMENT, DECODED” heading.
2. A memorable result headline based on the strongest pattern across the three choices; if no pattern leads, present a mixed/flexible route.
3. A short interpretation tied to this story.
4. “What shaped this read?” showing the actual three choices as evidence.
5. One reflective question.
6. One small optional experiment for another day.
7. Share result as text and finish action.

Interpretation rules:
- Four possible choice tendencies: Explorer (curiosity), Observer (attention), Connector (people), Architect (structure).
- A tendency is named only when at least two of the three choices point to it.
- Otherwise, the result describes a mixed route and avoids forcing a label.
- No percentage score, ranking, diagnosis, IQ claim, compatibility claim, or fixed personality type.
- Always state that the result reflects choices in this one story only.

## Screen 4 — Return to Home
**Purpose:** Make the loop feel complete without manipulating the user.

- Record local daily completion after all three answers are submitted.
- Update the existing daily completion indicator/streak.
- The daily story remains replayable; replay does not create extra streak credit.
- The next local calendar day selects the next story.
- Do not use push notifications, account creation, or remote tracking in this prototype.

## Navigation / state diagram
```mermaid
flowchart TD
  H[Home: Daily Mind Moment] --> I[Story intro]
  I -->|Enter the moment| Q1[Decision 1 of 3]
  Q1 -->|Choose + continue| Q2[Decision 2 of 3]
  Q2 -->|Choose + continue| Q3[Decision 3 of 3]
  Q2 -->|Back| Q1
  Q3 -->|Choose + reveal| R[Mind Reveal]
  Q3 -->|Back| Q2
  R -->|Share| S[System share sheet]
  R -->|Finish| H
  I -->|Close| H
```

## Visual direction
- Keep the current dark base, purple/lilac, and gold accents.
- Add a more story-like composition: atmospheric hero panel, distinct scene icon, progress as a narrative track, and a visually memorable reveal.
- Choice cards should be large, tactile, and readable; selection should be obvious without relying only on color.
- Support narrow Android screens, text scaling, and Arabic RTL.
- Avoid generic four-card grids in the reveal; use a strong headline, evidence list, and two focused reflection panels.

## Acceptance criteria
1. Daily scenario selection is stable for a given local date and rotates across the scenario set.
2. All visible content is available in Arabic, English, and French.
3. RTL layout works for Arabic.
4. The player cannot continue without selecting an answer.
5. Back navigation preserves previous choices.
6. Three answers produce a result with evidence, reflection, and an optional next experiment.
7. A mixed answer pattern does not force a personality label.
8. Daily completion is recorded only after reveal and remains local.
9. Existing quiz, friend challenge, result, and challenge-code flows remain unchanged.
10. Unit tests cover scenario rotation and result classification.

## Prototype boundary
This is the first vertical slice, not the complete final MINDMATCH product. It deliberately tests one distinctive daily loop before broad changes to Discover, the whole report system, or the app shell.
