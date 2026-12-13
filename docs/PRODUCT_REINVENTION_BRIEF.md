# MINDMATCH — Product Reinvention Brief
**Status:** Draft for product-owner review  
**Branch:** `product/reinvention-brief`  
**Scope:** Product strategy and experience redesign only. No app behavior is changed by this document.

## 1. Why this reinvention exists

The product owner reports that MINDMATCH feels cold, boring, generic, and easy to imitate. The current experience does not create enough enjoyment, emotional connection, or a compelling reason to reopen the app after finishing an assessment. Reports are experienced as weak, repetitive, or empty.

The goal is not to add more quizzes by default. The goal is to give MINDMATCH a recognizable identity and a repeatable experience people actively want to share and return to.

## 2. Verified current baseline

Repository review on 2026-12-13 found:

- Flutter app with a four-destination shell: Home, Discover, Activity, Profile.
- A local/offline-first experience; profile and history are stored on-device.
- 124 uniquely identified questions and 19 quiz packs, verified by `test/quiz_catalog_test.dart`.
- Pack coverage includes personality (16 questions); thinking, emotional awareness, logic, and creativity (7 each); Deep Friendship (14); hobbies (14); reading (14); and additional social, lifestyle, ambition, imagination, teamwork, travel, digital-life, and related themes.
- Existing play modes include a 7-question Quick Mix, a 14-question daily round, a 28-question marathon, pack-specific assessments, and a 14-question Deep Friendship experience.
- Challenge-code sharing and friend comparison already exist. The Deep Friendship report includes individual reflection, answer-by-answer comparison when a friend participates, and a conversation prompt.
- Personality-style result screens include dimension/profile content and reflection cards. Hobbies and reading reports include suggested activities and book recommendations.
- Arabic, English, and French localization are present in the codebase.
- The visual system currently uses a dark background, purple/lilac and gold accents, rounded gradient cards, and a bottom navigation bar.

### Documentation inconsistency

Several older product documents describe earlier snapshots: a seven-question single-pack MVP, 56 questions/eight packs, or 84 questions/twelve packs. Current tests verify 124 questions and 19 packs. These documents should be reconciled after the product direction is approved; they should not be treated as the current source of truth.

## 3. Core diagnosis

The strongest current hypothesis is a product-experience problem, not a raw content-volume problem.

1. **Weak product promise:** “Take quizzes and compare answers” is understandable but generic. It does not explain why MINDMATCH is special.
2. **Disconnected experiences:** daily play, solo assessments, friend challenges, reports, history, and profile exist as separate destinations rather than one coherent journey.
3. **Low anticipation:** the home screen offers entry points, but the experience needs a stronger sense of an event, reveal, or discovery waiting for the player.
4. **Reports risk feeling like answer recaps:** showing selected options and broad generic suggestions is not enough. The result should synthesize patterns, identify meaningful tensions, and give the user something specific to reflect on or do.
5. **Weak social payoff:** a match percentage is easy to understand but can be shallow. The valuable part is the surprising similarity, meaningful difference, prediction, and conversation it creates.
6. **Visual sameness:** repeated card patterns and generic quiz presentation can make distinct activities feel like the same feature with different labels.

These are hypotheses to validate with real users and usability testing. Code inspection alone cannot prove how people feel when using the app.

## 4. Proposed product direction

### Working positioning

**MINDMATCH — A social game for discovering how minds think, choose, imagine, and connect.**

MINDMATCH should feel like a playful discovery world, not a directory of personality tests. It combines short interactive experiences, personal discoveries, and friend-to-friend moments.

### Product promise

Every session should deliver at least one of these outcomes:

- **Surprise:** “I did not expect that about myself.”
- **Connection:** “I learned something interesting about my friend.”
- **Play:** “That was genuinely fun, and I want another round.”
- **Progress:** “My personal Mind Profile is becoming richer over time.”

No personality result should be presented as a diagnosis, scientific assessment, IQ measure, fixed identity, or prediction of a person's potential.

## 5. Proposed experience pillars

### A. Daily Mind Moment

Replace the feeling of a routine daily questionnaire with a small, themed event. A daily experience should be short enough to finish in a few minutes and have a clear hook: a scenario, dilemma, creative choice, social prediction, or unexpected reveal.

Possible formats to test:
- One vivid scenario with a surprising follow-up.
- “Predict your friend's choice” followed by a reveal.
- A short sequence where each answer changes the next prompt.
- A rotating weekly theme with a collectible result card.

The daily experience must not simply recycle a random subset of the question bank. Content should be editorially selected and have a distinct purpose.

### B. Mind Reveals

Results should be the payoff, not a score screen.

A strong report should contain:
1. **Your headline:** a memorable, human-readable description of the pattern in the answers.
2. **Evidence:** two or three specific choices that support the interpretation.
3. **A useful tension:** a trade-off or contrast visible in the answers, without pretending it is a flaw.
4. **A personal reflection:** one thoughtful question that invites the user to consider the pattern.
5. **A next move:** a small optional experiment, activity, or challenge connected to the answers.
6. **A social hook:** an invitation to compare, predict, or discuss with a friend.

The interpretation must be grounded in the answers actually given. Avoid generic praise, unsupported claims, repeated answer lists, and claims that a short quiz reveals someone's true nature.

### C. Friend Mind Games

Make social play about more than matching percentages:
- Predict how a friend will answer before seeing their response.
- Reveal the biggest unexpected agreement or difference.
- Give both players a conversation prompt tied to a real answer.
- Create a shareable “how we think differently” card.
- Keep participation lightweight: invitation and joining should take very few steps.

Similarity scores can remain as a small supporting detail, not the emotional centre of every social experience.

### D. Personal Mind Profile

Build a private, evolving collection of discoveries from completed experiences:
- recurring preferences and interests;
- themes the player chooses to explore;
- saved result cards and past discoveries;
- optional goals or experiments the player wants to try.

The profile should show change and variety over time, not assign permanent labels. Keep it local/offline by default unless a future, explicit consent-based sync decision is made.

### E. Discover as an editorial world

Organize the existing 19 packs into understandable collections with clear outcomes. Avoid showing a large grid of interchangeable quiz cards as the primary discovery experience.

Each activity card should explain:
- what the player will experience;
- how long it takes;
- what they will discover or create;
- whether it is solo, friend-based, or group-based.

## 6. Visual and interaction identity

Retain the existing dark foundation and purple/cyan/gold brand direction as a starting point, but establish stronger visual storytelling.

Design principles:
- Give each experience type a distinct visual motif, not just a different icon.
- Use expressive result typography and visual summaries.
- Make the home screen feel like a live destination with one clear featured experience.
- Use motion only to reinforce progress, anticipation, and reveal moments.
- Improve hierarchy, spacing, contrast, and touch targets; avoid tiny labels and dense cards.
- Treat Arabic RTL as a first-class layout, not a mirrored afterthought.
- Use custom illustrations or graphic assets only where they strengthen the identity.

No broad visual rewrite should begin until the product flow and information hierarchy are agreed.

## 7. Proposed primary user loop

1. **Arrive:** the home screen presents one compelling featured experience and a clear reason to play now.
2. **Choose:** the player starts a daily moment, explores a discovery, or invites a friend.
3. **Play:** the activity is concise, varied, and visually responsive.
4. **Reveal:** the result gives a specific, evidence-based insight or a surprising social comparison.
5. **Carry forward:** the player saves a discovery, shares a challenge, or chooses a small next experiment.
6. **Return:** the next visit offers a genuinely new daily/social experience, not merely a streak reminder.

A streak may support the loop but must never be the main reason to return.

## 8. What not to do

- Do not add dozens of questions simply to increase the catalogue number.
- Do not add badges, points, levels, or streak pressure without a meaningful player benefit.
- Do not present exact-match percentages as friendship quality or scientific compatibility.
- Do not label users with fixed personality types based on short, informal quizzes.
- Do not add public leaderboards, mandatory accounts, or paid infrastructure as part of this reinvention by default.
- Do not rewrite the challenge-code format or change existing question IDs without a migration and compatibility plan.
- Do not start a large UI redesign before agreeing on the core experience.

## 9. Delivery plan

### Phase 0 — Product truth and evidence
- Reconcile old documentation against the current code and tests.
- Map every current screen and entry point to the experience it supports.
- Identify repeated, weak, or misleading content in question packs and reports.
- Gather feedback from a small set of first-time and returning users.

**Output:** verified product inventory and prioritized experience problems.

### Phase 1 — Product definition
- Approve the product promise and target audience.
- Define the first-time, daily-return, and friend-invitation journeys.
- Select one flagship daily experience and one flagship friend experience.
- Define the report structure and content quality rules.

**Output:** product requirements and screen-flow specification.

### Phase 2 — Experience prototype
- Prototype Home, Daily Mind Moment, Mind Reveal, Friend Mind Game, and Personal Mind Profile.
- Test the flows before implementing a broad redesign.
- Validate that users understand the promise and want to continue/share.

**Output:** approved interaction and visual direction.

### Phase 3 — Focused implementation
- Implement one end-to-end experience at a time.
- Preserve offline-first operation, localization, and challenge-code compatibility.
- Add tests for scoring, report evidence, navigation, localization, and persistence.
- Validate on real Android devices before release.

**Output:** a tested, coherent first reinvention release.

### Phase 4 — Measure and expand
Track:
- first-session completion;
- report engagement (read, save, share);
- friend-invitation creation and completion;
- next-day and seven-day return;
- daily experience completion;
- qualitative feedback on whether the experience felt fun, surprising, or meaningful.

Do not optimize for raw quiz starts or question count alone.

## 10. First implementation recommendation

Do not begin by redesigning all 19 packs or the whole application shell.

The first end-to-end prototype should test the proposed differentiator:

**A daily scenario → a meaningful personal reveal → a friend prediction/challenge → a shareable comparison.**

If users find that loop enjoyable and want to repeat it, it becomes the foundation for the wider product. If they do not, revise the concept before scaling it.

## 11. Decisions still requiring product-owner approval

- Final product positioning and audience.
- Whether social prediction is the signature mechanic or one of several equal modes.
- Whether the personal profile should remain entirely local in the first reinvention.
- The visual art direction and brand assets.
- Which current features are retained, redesigned, or retired.

This brief is a strategic proposal, not evidence that the proposed experience has already been implemented or validated.
