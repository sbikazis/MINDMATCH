# MINDMATCH 3.0 — Product Blueprint & Visual Experience Specification

**Document status:** Proposed product and implementation baseline  
**Repository:** `sbikazis/MINDMATCH`  
**Target:** Flutter / Android first, iOS-compatible  
**Languages:** Arabic (RTL), English, French  
**Principle:** Build a distinctive, social discovery game—not a larger quiz catalogue.

> This document separates verified existing capabilities from proposed 3.0 work. A feature marked **EXISTING** must still pass device validation before release. A feature marked **PROPOSED** is not implemented merely because it appears here.

---

## 1. Product vision

MINDMATCH helps people discover how they think, make choices in playful situations, and find out how well they understand one another.

The product loop is:

**Enter a moment → Make a choice → Predict someone → Reveal the difference → Save progress → Return for a new experience.**

The app must deliver value in a solo session. A friend should amplify the fun, not be a requirement for enjoying the product.

### Product promises

1. Every session has a clear payoff: surprise, a story consequence, a personal insight, or a social reveal.
2. Results are grounded in actual answers, not invented personality science.
3. Progress accumulates across sessions and remains understandable.
4. Sharing gives the recipient a reason to participate.
5. Visual design and motion communicate the experience; they do not obscure it.

### Non-goals for this iteration

- No mandatory account or login.
- No chat, public social feed, or follower network.
- No expensive AI personality analysis.
- No global leaderboard until there is a validated fair scoring model and abuse controls.
- No fabricated population statistics.
- No manipulative notification cadence, punitive streak loss, or paid streak protection.
- No broad rewrite of working quiz and challenge systems without tests.

---

## 2. Current product baseline

The following is the baseline described by the existing project documentation and recent implementation work. It is not a substitute for device testing.

### Existing capabilities

- Flutter app shell with Home, Discover, Activity, and Profile.
- Arabic, English, and French localization; Arabic RTL support.
- Quiz engine and question catalog.
- Deep Friendship 14-question experience.
- Quick Mix, Mind Marathon, custom challenge flows.
- MM1 friend challenge encoding and answer comparison.
- Local Group Challenges.
- Cloudflare-backed Live Rooms.
- Local profile and activity history.
- Daily Mind Moment: date-stable story, three decisions, four choices per decision, Mind Reveal, local completion tracking.
- Sharing, QR-related challenge flows, ad/consent integration.

### Existing constraints to preserve

- Most solo activity, profile, history, and daily progress are local-first.
- MM1 challenge payload is Base64URL transport encoding, **not encryption**. It must never carry private data.
- Live Rooms process session participant names and answers through the room service.
- Local Group Challenges are not the same thing as synchronized Live Rooms.
- Existing challenge and result behavior must not silently change when new game modes are introduced.

### Verification gate

Before modifying a baseline feature, locate its implementation and tests in the repository. Record its actual behavior. If this document and the code disagree, document the discrepancy and decide explicitly; do not silently assume the feature exists as described.

---

## 3. Product architecture: five experience pillars

### Pillar A — Play now

A low-friction solo experience that starts quickly:
- Daily Surprise / Daily Mind Moment.
- Would You Rather.
- Quick Mix.
- Story Paths.

### Pillar B — Challenge a friend

The signature social differentiator:
- Mind Duels: predict a friend's answers, then reveal.
- Classic Friend Match: answer the same questions and compare.
- Guess Before Reveal: predict where the two actual answer sets will differ before seeing the comparison.

### Pillar C — Discover yourself over time

- Mind Passport: a cumulative, evidence-based map of explored question themes.
- Mind Journey: progression for completed experiences, not a score of human worth or intelligence.
- Weekly Mind Wrapped: a recap generated only from real local history.

### Pillar D — Play together live

- Existing Live Rooms remain a distinct real-time mode.
- Later party mode: “Who in the group is most likely to…?” only after moderation, consent, and room behavior are designed and tested.

### Pillar E — Return because there is something worthwhile

- Rotating daily experience.
- Optional local reminders.
- Weekly recap when enough real activity exists.
- New story paths and friend challenges.
- No notification or streak mechanic should shame a user for not returning.

---

## 4. Information architecture

### Primary navigation

Keep four primary destinations:

1. **Home** — the next best action and today's featured experience.
2. **Discover** — all available modes and content packs.
3. **Activity** — history, progress, weekly recap, and Mind Journey.
4. **Profile** — identity, preferences, Mind Passport, privacy and settings.

### Home screen hierarchy

Home must not be a wall of equally weighted cards. Use this order:

1. Brand/header and compact profile entry.
2. One featured hero: **TODAY'S DISCOVERY** with date/story artwork and one primary CTA.
3. One social hero: **CHALLENGE A FRIEND / MIND DUEL**, with a clear invitation.
4. Compact **PLAY NOW** action for a short solo mode.
5. A small progress strip: Journey level + Passport discoveries.
6. Secondary content shelves, not competing hero buttons.
7. Bottom navigation.

The home hero rotates its featured content based on the daily schedule, but its layout remains stable. Never show an unavailable or empty feature as a primary CTA.

### Discover

Organize content by activity type rather than presenting a flat list of topic names:

- Stories: Daily Moment, Story Paths.
- Quick play: Would You Rather, Quick Mix, 10-Second Sprint.
- Know a friend: Mind Duel, Classic Match, Mind Mystery.
- Explore themes: personality, thinking, emotional, logic, creative, friendship, deep, chaos, social, lifestyle, ambition, imagination, connection, teamwork, travel, digital life, hobbies, reading.
- Play together: Live Rooms.

A catalog category is not automatically a complete playable pack. Show only content with a valid question set and localized copy.

### Activity

Sections:
- Recent sessions.
- Mind Journey progress.
- Mind Passport.
- Weekly recap (only when eligible).
- Friend challenge history where locally available.
- Clear history action with confirmation.

### Profile

Sections:
- Avatar and display name.
- Short bio and region, if user chooses to provide them.
- Language and appearance settings.
- Notification preference.
- Privacy and data controls.
- Mind Passport summary.
- No implication that a local profile is a cloud account or a public social identity.

---

## 5. Signature mode: MIND DUEL

**Priority: P0 — first major social feature to validate.**

### Player promise

“Can you predict how your friend thinks?”

Two people, five rounds, one reveal.

### Roles and flow

**Creator (Player A):**
1. Selects a supported question pack or five-question duel set.
2. Answers the five questions about their own choices.
3. Creates a duel invitation.
4. Shares the invitation code/link.
5. Waits for Player B's answers.

**Predictor (Player B):**
1. Opens the invitation.
2. Sees the same five prompts.
3. For each prompt, predicts which answer Player A selected.
4. Submits predictions.
5. Sees a prediction score after Player A's answers are available in the challenge payload/session.

**Reveal:**
- Correct predictions out of five.
- A per-question reveal.
- One surprising difference or closest prediction.
- Shareable duel result card.
- Rematch action with a different set.

### Critical product decision

Do not pretend the existing classic MM1 challenge is already a Mind Duel. Classic MM1 means “answer the same questions and compare.” Mind Duel means “predict the creator's answers.” Keep old MM1 decoding stable.

Recommended compatibility:
- Keep MM1 decoder and classic match flow unchanged.
- Introduce an explicitly versioned Mind Duel payload/intent (for example, a new mode field and schema version, or a new prefix such as MD1).
- Validate payload length, question IDs, supported options, version, and size limits.
- Do not encode names, emails, or private profile data.
- Document whether the invite contains creator answers or uses a server session. The offline-first first version may carry only the creator's selected option indexes in the invite; clearly warn that this is transport encoding, not encryption.
- Never reveal the creator's answer to the predictor before prediction submission.

### Scoring

`correctPredictions / totalValidPredictions × 100`

For five rounds, show both a clear count (e.g. 3/5) and percentage (60%). The count is primary because it is easier to understand in a short duel.

### Edge cases

- Invalid, expired, truncated, unsupported, or malformed invitation.
- Creator changes or regenerates an invitation.
- Predictor exits before submitting.
- Duplicate submission.
- Different app versions.
- Unsupported locale/question pack.
- User opens their own invitation.
- No network in offline mode.

### Acceptance criteria

- Classic MM1 regression tests pass unchanged.
- A duel can be created, shared, opened on a second install, completed, and revealed.
- Predictor cannot see creator answers before submitting.
- Score matches the question-by-question reveal.
- No private profile data is encoded.
- Arabic, English, French, and RTL layouts are complete.

---

## 6. Guess Before Reveal

This is a secondary layer for classic Friend Match, not a replacement for Mind Duel.

Before opening the comparison, the user predicts:
- Which two questions will match least?
- Which answer do they think their friend changed?
- How many answers will match?

Then reveal the actual comparison and show which predictions were correct.

Rules:
- Predictions are stored separately from actual answers.
- Predictions never alter the actual match score.
- The result distinguishes “match score” from “prediction accuracy”.
- Keep the first version to one or two predictions to avoid slowing down the session.

---

## 7. Mind Passport — cumulative discovery

**Priority: P1.**

Mind Passport is a visual map of themes the player has explored, not a psychological profile or diagnostic instrument.

### Theme model

Define a controlled taxonomy of eight observable content themes, for example:
- Curiosity
- Planning
- Empathy
- Creativity
- Logic
- Social perspective
- Risk and uncertainty
- Communication

Each question may carry one primary theme and optional secondary theme. Theme tags must be authored and reviewed; do not infer them from the option index alone.

### Progress behavior

- A theme becomes “discovered” after the player completes a minimum number of distinct questions tagged to it.
- Replaying the same question does not repeatedly inflate discovery.
- Display “You explored 4 of 8 themes” rather than claiming “we know 4/8 parts of you”.
- Show which activities contributed to each theme.
- Allow the player to reset local Passport data.
- Avoid ranking the player against other people.

### Visualization

Use a circular constellation / compass map, not a dense spider chart on a small phone:
- Eight nodes arranged around a central MINDMATCH emblem.
- Discovered nodes glow softly.
- Locked/unexplored nodes remain visible but subdued.
- Tapping a node opens the real questions and sessions contributing to it.
- Include a text/list alternative for accessibility.

---

## 8. Mind Journey — progression

**Priority: P1.**

Progress rewards participation and exploration, not claims about intelligence or personality.

### Proposed XP table

| Activity | XP |
|---|---:|
| Complete Daily Mind Moment | 20 |
| Complete a new story | 30 |
| Complete a Mind Duel | 40 |
| Discover a genuinely new Passport theme | 20 |
| Replay a story and reach a different ending | 10 |

These are initial balancing values, not validated retention data.

### Level names

1. Curious Mind
2. Mind Explorer
3. Perspective Seeker
4. Deep Thinker
5. Mind Master

Level thresholds must be configurable constants and covered by tests. XP must be idempotent per completion event; replay farming must not award unlimited progression.

### Rewards

- Profile card frames.
- Accent palettes.
- Share-card themes.
- Titles and badges.
- Story variations.

No pay-to-win advantage. Do not lock the core question experience behind ads or artificial scarcity.

---

## 9. Daily Surprise and Daily Mind Moment

**Priority: P1.**

Daily Mind Moment is the existing base. Evolve it into a daily featured experience rather than replacing its current behavior abruptly.

### Weekly activity rotation (proposal)

| Day | Featured format |
|---|---|
| Monday | Story Moment |
| Tuesday | Mind Prediction |
| Wednesday | Would You Rather |
| Thursday | Quick Mix |
| Friday | Mind Mystery |
| Saturday | Friend Duel |
| Sunday | Weekly Discovery / recap |

The schedule is a proposal. If a mode has no valid content or is unavailable offline, fall back to a complete solo experience.

### Story design requirements

A story must contain:
- A distinct setup with a concrete situation.
- Meaningful choices that change the next scene or reveal.
- At least two authored paths where the format promises branching.
- A satisfying ending.
- A replay path that makes a different choice meaningful.

Do not label a linear three-question quiz as a branching story. Consequences must be authored in the story data.

### Daily fairness

- Use local calendar date consistently.
- One completion credit per local day.
- Replay remains allowed.
- Changing the device clock must not grant unlimited XP or streak rewards.
- No guilt copy or punitive streak-loss screen.

---

## 10. Notifications and streaks

**Priority: P2 after the daily loop is validated.**

### Notifications

- Local notifications only in the first iteration; no push backend.
- Explicit opt-in with a clear explanation.
- User chooses reminder time.
- Quiet hours respected.
- One daily reminder maximum, plus optional weekly recap notification.
- Notification deep-links to the exact available experience.
- If permission is denied, the app remains fully usable.
- Notification copy is inviting, never shaming.

### Streak model

- Track completed local calendar days.
- Explain how a streak is counted.
- Handle timezone changes and daylight-saving transitions deterministically.
- Do not sell streak protection or use rewarded ads to pressure return.
- Consider a “days explored this month” metric as a gentler alternative to a fragile consecutive streak.

---

## 11. Weekly Mind Wrapped

**Priority: P2.**

Generated from real local activity only.

Possible contents:
- Sessions completed this week.
- New stories explored.
- Themes discovered.
- Most-played mode.
- One memorable answer (only if the player chooses to include it).
- A progress change in Mind Passport.

Do not show “most similar friend” unless there is enough actual friend comparison history and the user understands the calculation. Do not invent population comparisons.

Eligibility:
- Require a minimum amount of activity (for example, three completed sessions).
- If insufficient, show a gentle “Your week is just getting started” state rather than a fabricated recap.
- Provide a share preview and privacy-safe default that excludes raw answers.

---

## 12. Crowd statistics: “How many chose like you?”

**Priority: P3; requires privacy and backend review.**

Do not implement until consent, data minimization, abuse protection, and a real sample exist.

Requirements:
- Explicit opt-in.
- Send only question ID and selected option index, without user ID or profile details.
- Define retention and deletion behavior.
- Apply rate limiting and duplicate protection.
- Show a result only above a minimum sample threshold (proposed: 30 valid responses).
- Show sample size and date window.
- Never fabricate or extrapolate a percentage from a tiny sample.
- Provide a no-statistics fallback.

---

## 13. Would You Rather and 10-Second Sprint

### Would You Rather

- One compelling dilemma with two meaningful choices.
- Optional explanation prompt.
- Reveal what a friend selected if they participate.
- Never imply that one answer is objectively correct.

### 10-Second Sprint

- Optional short-timer mode.
- Timer must be visible and accessible.
- Offer an untimed alternative.
- No penalty for accessibility settings or reduced motion.
- Results describe the choices in that session only, not a permanent “impulsive/personality” label.

---

# 14. Visual identity — mandatory design system

**Visual quality is a product requirement.** Every new screen must follow this system and be reviewed at real phone sizes before implementation is considered complete.

## 14.1 Creative direction

**Name:** MINDMATCH — The Mindverse  
**Mood:** Premium, playful, mysterious, expressive, social, energetic.  
**Avoid:** Generic quiz templates, flat lifeless cards, excessive gradients, cluttered dashboards, childish cartoon styling, unreadable neon text.

The interface should feel like entering a beautifully lit interactive world: deep space-like backgrounds, luminous paths, layered glass surfaces, bold typography, tactile controls, and meaningful micro-animations.

## 14.2 Color tokens

Use semantic tokens rather than hard-coded colors.

| Token | Hex | Usage |
|---|---|---|
| Background / Void | `#090817` | Main app background |
| Surface / Deep | `#14112A` | Main panels |
| Surface / Raised | `#201A3B` | Cards and sheets |
| Primary / Electric Violet | `#7957FF` | Main actions and focus |
| Primary / Soft Lilac | `#B8A5FF` | Secondary highlights |
| Accent / Neon Magenta | `#F45BCB` | Social energy and story emphasis |
| Accent / Cyan | `#53DDF2` | Interactive / discovery accent |
| Accent / Gold | `#F5C76A` | Milestones and premium detail |
| Text / Primary | `#F7F4FF` | Main copy |
| Text / Secondary | `#B9B3CC` | Supporting copy |
| Border / Subtle | `#39314F` | Card edges |
| Success | `#62D6A4` | Completed state |
| Warning | `#FFC66D` | Caution |
| Error | `#FF718B` | Errors |

Rules:
- Use violet as the primary action color; magenta and cyan are accents, not competing primaries.
- Gold is rare and reserved for meaningful milestones.
- Maintain WCAG AA contrast for essential text and controls.
- Never communicate selection or status by color alone.
- Gradients must be tokenized and used consistently.

## 14.3 Lighting and depth

- Background: subtle radial violet glow behind the active hero, fading to near-black.
- Hero panels: layered gradient + faint texture + one focal illustration.
- Cards: dark translucent surface, thin low-contrast border, restrained shadow.
- Selected answer: clear border, soft outer glow, check/selection icon, slight elevation.
- Result reveal: staged light bloom behind the headline, then evidence cards.
- Avoid constant pulsing or animated backgrounds that compete with reading.

## 14.4 Typography

Use a modern, legible sans-serif with Arabic glyph support. Candidate pairing:
- Latin: Inter or Manrope.
- Arabic: IBM Plex Sans Arabic or Noto Sans Arabic.

Use a consistent scale:
- Display: 32–40sp, bold.
- Screen title: 26–30sp, bold.
- Section title: 19–22sp, semibold.
- Body: 15–17sp.
- Supporting: 12–14sp.
- Button: 15–17sp, semibold.

Do not shrink Arabic text to force it into English-sized containers. Support system text scaling.

## 14.5 Shape and layout

- 8pt spacing grid.
- Main page horizontal padding: 20–24dp.
- Card radius: 20–24dp.
- Button radius: 16–18dp.
- Chips: fully rounded.
- Primary touch targets: at least 48dp.
- Keep one dominant action per screen.
- Use responsive constraints for narrow phones and larger text settings.
- Respect safe areas and keyboard insets.

## 14.6 Iconography

Use one consistent family (Lucide-style outline or custom matching SVG set).
- 1.8–2dp stroke.
- Rounded line caps.
- Consistent 24dp base grid.
- Use filled/duotone emphasis only for active navigation or hero symbols.
- Never mix emoji, unrelated icon packs, and inconsistent illustration styles as primary UI iconography.

Core icon concepts:
- Home: house / orbit.
- Discover: compass / sparkles.
- Activity: timeline / chart.
- Profile: user circle.
- Mind Duel: two linked orbiting profiles / crossed lightning paths.
- Passport: constellation / compass.
- Journey: route / milestones.
- Daily story: glowing doorway / narrative spark.
- Share: connected nodes.
- Reveal: eye / light burst.

## 14.7 Illustration and image system

Use original, coherent assets—not random stock images.

Asset families:
1. **Abstract mind symbols:** orbit, portal, prism, constellation, split paths.
2. **Story scene art:** one atmospheric illustration per featured story.
3. **Mode covers:** Mind Duel, Daily Moment, Would You Rather, Mind Mystery.
4. **Result art:** modular shapes that can adapt to different result headlines.
5. **Journey rewards:** frames, emblems, badges.

Style:
- High-quality 2.5D / dimensional vector illustration.
- Dark navy/purple base with controlled cyan, magenta, lilac and gold lighting.
- Strong silhouette, one clear focal subject, generous negative space.
- No baked-in text inside generated images.
- No phone mockups for in-app artwork.
- Keep essential text and UI as real Flutter widgets for localization and accessibility.

Asset production workflow:
- Define an asset brief and target dimensions.
- Generate or create original artwork using an image/design tool.
- Review for visual consistency, artifacts, readability, and safe cropping.
- Export optimized WebP/PNG/SVG as appropriate.
- Store source files and final exports in a documented assets directory.
- Include fallback assets and semantic alt/descriptive labels where applicable.
- Do not block core gameplay if an optional image fails to load.

---

# 15. Motion design and animation language

Animation is part of the experience, but must be purposeful, short, and performant.

## Global motion principles

- Motion communicates state, hierarchy, cause and effect.
- Typical transitions: 180–280ms.
- Large reveal transitions: 350–650ms.
- Use ease-out for entrances and ease-in for exits.
- Respect reduced-motion accessibility settings.
- No animation may block input or delay a result unnecessarily.
- Avoid continuous shimmer, excessive bounce, or flashing effects.

## Required motion moments

| Moment | Motion |
|---|---|
| App entrance | Logo mark softly resolves from blur/glow; quick fade into Home |
| Home hero | Artwork has subtle parallax or slow ambient drift |
| Navigation | Crossfade/short slide; preserve state |
| Answer selection | Card lifts 2–3dp, border/glow appears, selection icon scales in |
| Progress | Progress track fills smoothly |
| Daily story transition | Scene background crossfades; prompt rises gently |
| Mind Duel prediction | Five round markers illuminate as predictions are made |
| Reveal | Brief pause, background light bloom, headline appears, then answer evidence |
| Passport discovery | New node lights up and connects to the constellation |
| XP reward | Small count-up and badge movement; no full-screen interruption |
| Share card | Card preview scales into a stable frame before system share sheet |

## Flutter implementation guidance

- Prefer Flutter implicit animations for simple state changes.
- Use explicit AnimationController only for choreographed sequences that need it.
- Use Lottie/Rive only when the asset materially improves a hero or reward moment; do not add packages for decorative micro-interactions.
- Dispose controllers correctly and test reduced motion.
- Keep frame performance smooth on mid-range Android devices.
- Do not animate large blurred layers continuously if they cause GPU jank.

---

# 16. Sound and haptics

Optional, muted by default or governed by device settings:
- Soft tap feedback on selection.
- Subtle confirmation sound on duel completion.
- Short reveal cue.
- No loud game-show effects or repeated sounds.
- Haptics must be subtle and optional.
- Gameplay remains fully understandable with sound disabled.

---

# 17. Design deliverables before coding each major feature

For each P0/P1 feature, prepare:
1. User flow.
2. Screen inventory.
3. High-fidelity screen mockups (Home, main flow, result, empty/error states).
4. Component states: default, pressed, selected, disabled, loading, error, completed.
5. Arabic RTL and English layout review.
6. Motion storyboard with timing.
7. Asset list and export sizes.
8. Accessibility checklist.
9. Acceptance criteria and tests.

The first visual design pack must include:
- Home screen.
- Mind Duel intro / create invitation.
- Mind Duel prediction screen.
- Mind Duel reveal.
- Daily Surprise hero.
- Mind Passport.
- Mind Journey.
- Weekly Wrapped.

---

# 18. Technical architecture and data contracts

Keep feature boundaries explicit. Suggested structure (adapt to the actual repository conventions after inspection):

```
lib/
  core/
    design_system/
      colors.dart
      gradients.dart
      typography.dart
      motion.dart
      components/
    localization/
    storage/
  features/
    mind_duel/
      domain/
      data/
      presentation/
    mind_passport/
      domain/
      data/
      presentation/
    mind_journey/
      domain/
      data/
      presentation/
    daily/
      domain/
      data/
      presentation/
    wrapped/
      domain/
      data/
      presentation/
```

Do not duplicate existing shared services. Reuse the current quiz engine, question catalog, challenge/share utilities, and local storage only after confirming their interfaces.

### Data rules

- Stable question IDs; never rely only on list position.
- Version every serialized challenge payload.
- Store event IDs for idempotent XP.
- Store daily completion date in a consistent local-date representation.
- Mind Passport stores distinct question/theme discoveries, not only aggregate numbers.
- Weekly recap derives from retained history; if the history limit is insufficient, show only metrics that can be truthfully calculated.
- Store local preferences with explicit schema version and migration tests.

### Privacy

- Collect the minimum data needed.
- Keep local data local unless a feature explicitly requires a room service.
- Ask before sharing answers or personal details.
- No hidden analytics upload.
- Any future aggregate statistics require opt-in, data minimization, thresholding, retention policy, and deletion support.

---

# 19. Prioritized delivery roadmap

## P0 — Make the core session memorable

1. Validate current app baseline on Android device.
2. Establish the visual design system and reusable components.
3. Design and implement one complete Mind Duel vertical slice.
4. Add Guess Before Reveal to classic matching as a separate optional layer.
5. Upgrade result cards with a memorable, evidence-based “twist” summary.
6. Test with five real users before expanding.

**Exit criteria:** A new user can start a duel, invite a friend, complete predictions, understand the result, and want to share/rematch. No regression in classic MM1.

## P1 — Create cumulative value

1. Mind Passport theme taxonomy and discovery tracking.
2. Mind Journey XP and levels with idempotent awards.
3. Would You Rather mode.
4. Daily Surprise schedule and authored story content.
5. Story Paths with real branching consequences.

**Exit criteria:** Progress changes only from valid new activity; user can understand what was discovered and why.

## P2 — Build a gentle return loop

1. Opt-in local reminders.
2. Weekly Wrapped based on sufficient real activity.
3. Days-explored calendar and non-punitive streak display.
4. Replay and alternate endings.

**Exit criteria:** Notifications are optional, quiet hours work, and recap never fabricates missing data.

## P3 — Validate scale-dependent systems

1. Crowd statistics with opt-in and minimum sample.
2. Live Rooms party modes.
3. More social challenge types.

**Exit criteria:** Privacy, moderation, rate limits, reliability, and real usage justify the complexity.

---

# 20. First implementation sprint — Mind Duel

### Step 1 — Repository audit

- Locate quiz catalog, stable question IDs, MM1 codec, challenge screens, scoring, sharing, and localization.
- Record actual payload shape and test coverage.
- Identify the smallest additive extension.

### Step 2 — Product/design prototype

Create high-fidelity designs for:
- Home Mind Duel hero.
- Create duel / answer five prompts.
- Invite preview and share.
- Predictor flow.
- Reveal and share card.
- Loading, invalid code, incomplete, and offline states.

### Step 3 — Domain implementation

- Add MindDuel domain model.
- Add versioned payload codec without changing MM1 decoding.
- Add prediction scoring.
- Add validation and error types.
- Add unit tests before UI integration.

### Step 4 — UI integration

- Build screens from the design system.
- Add selection and reveal motion.
- Localize all content.
- Ensure RTL, text scaling, and reduced motion.

### Step 5 — Verification

- `flutter analyze`
- `flutter test`
- Android debug/release build.
- Test two separate installs/devices.
- Test malformed and old challenge codes.
- Test airplane mode where supported.
- Capture screenshots in Arabic, English, and French.
- Test with five users without explaining the interface.

### Definition of done

A feature is not done merely because it compiles. It must:
- Match approved visual designs.
- Work in all supported languages.
- Have meaningful empty/error/loading/completed states.
- Pass automated tests.
- Be exercised on a real Android device.
- Preserve existing flows.
- Have no false claims, fake stats, or privacy surprises.

---

# 21. Product measurement

Start with privacy-respecting local or opt-in metrics.

| Metric | What it tells us |
|---|---|
| First-session completion | Can users complete the first experience? |
| Duel invite share rate | Is the experience worth inviting someone to? |
| Friend completion rate | Do recipients actually play? |
| Prediction accuracy | Is the reveal understandable and satisfying? |
| Rematch rate | Does the experience invite another round? |
| D1 / D7 retention | Do users return? |
| Daily experience completion | Is the daily format useful? |
| Passport discovery rate | Does cumulative progress make sense? |

Do not claim success based on a single small test. Record sample size and test conditions.

---

# 22. Open decisions to resolve during design—not by guessing

1. Should Mind Duel use five fixed questions or five selected from a validated pack?
2. Should the first version be fully offline using a versioned invite payload, or use a short-lived room/session?
3. Should creator answers be revealed only after predictor submission, and can the creator revoke an invite?
4. Which eight Passport themes are actually supported by existing question metadata?
5. What is the exact local-date and timezone policy for Daily Surprise?
6. Which existing history fields are sufficient for Weekly Wrapped?
7. Which illustration style is selected after reviewing the first visual concept board?

Decisions must be recorded in this document or linked decision records before implementation depends on them.

---

## 23. Final product rule

MINDMATCH must not become a crowded app full of disconnected mechanics.

Every feature must strengthen at least one of these experiences:

- **Surprise:** I discovered something I did not expect.
- **Connection:** I learned something real about a friend.
- **Agency:** My choices change what happens next.
- **Progress:** My journey accumulates in a visible, honest way.
- **Return:** There is a fresh experience worth opening tomorrow.

If a feature does not strengthen one of these, it does not belong in the next release.
