# MINDMATCH — Final Vision & Product Blueprint

Status: New product direction accepted for implementation planning.
Target: Android-first Flutter app; Arabic, English, French; offline-first; $0 operating budget.
Source branch: release/mindmatch3-final.

## Product promise
MINDMATCH is an entertaining self-discovery and social-play app. It helps people explore how they think, choose, communicate, imagine, and work with others through playful experiences and thoughtful reports. It is not a diagnostic, clinical, or deterministic personality product.

## Information architecture
- Home: only major systems and clear next actions: Mind Duel, Daily Mind Moment, featured major experience, quick play, progress.
- Discover: the complete catalog, grouped into clear categories; each experience has its own identity, cover art, iconography, color accent, introduction, estimated duration, and report preview.
- Activity: completed experiences, saved reports, story progress, recent matches, and weekly recap.
- Profile: optional display name, avatar, short bio, region (optional), language, privacy and notification settings, Mind Passport/Journey, achievements, report library and data controls.
- First launch: a short optional profile setup before entering the app. Guest use remains possible; no mandatory account or cloud sync.

## Major systems

### A. Mind Duel — 50 questions
Modes:
1. Solo practice.
2. Invite a friend with a shareable room/code.
3. Live synchronized duel where both participants answer the same question before the next question unlocks.
Flow: lobby -> invite/join -> synchronized question -> both answers locked -> reveal current question's answers -> next question -> final report.
Requirements:
- 50 original, varied, non-invasive questions.
- Show each question's answer comparison before proceeding, without exposing the other player's future answers.
- Handle disconnect/rejoin, timeout, late join, and abandoned room states honestly.
- Final report: overall alignment, strongest shared themes, meaningful differences, communication prompts, and per-question evidence. Never call this a scientific compatibility score.
- Existing live-room backend is a prototype; public production multiplayer requires server-authoritative validation, rules, expiry, rate limits, and moderation. Keep $0 constraints and do not activate paid billing.

### B. Mind Stories — 15 narrative experiences
- Initial catalog target: approximately 15 stories.
- Each story: at least 21 meaningful decision scenes, with branching choices, consequences, recurring characters, and multiple endings.
- Story paths should feel like complete, coherent short novels, not a sequence of unrelated quiz cards.
- Each story has an original title, synopsis, cover illustration, scene art, cast, chapter map, save/resume, choices history, endings, and a thoughtful reflection report.
- Reports explain observed decision patterns with examples from the actual choices, plus strengths, trade-offs, and reflection prompts. Do not claim to know hidden motives or diagnose traits.
- Build the reusable narrative engine and content schema first. Do not generate 315 shallow scenes; write and review story packs as complete editorial content. The current “Last Train” prototype is a small proof of concept, not a completed story collection.

### C. Original Personality Profile — 80 questions
- 8 sections x 10 varied scenario-based questions.
- Develop 15–25 original, named, visually distinct profile archetypes.
- Each profile includes name, icon/emblem, color palette, illustration direction, short identity, detailed strengths, common blind spots, preferred environments, collaboration style, growth suggestions, and related experiences.
- Results must be dimensional and nuanced; avoid a four-letter-only result, fixed labels, or claims that one archetype defines a person.
- Explain uncertainty and show secondary tendencies where scores are close. Profiles are original editorial archetypes, not validated clinical instruments.

### D. Emotional intelligence reflection — 30 questions
Scenario-based questions about recognizing emotions, listening, boundaries, empathy, conflict repair, and regulation. Report should show balanced strengths and development opportunities with concrete practice suggestions. It must not grade the user as emotionally healthy/unhealthy.

### E. Career interests — 30 questions
Explore preferred activities, work environments, collaboration, problem-solving, learning and values. Report suggests broad career families and examples with reasons, transferable strengths, possible trade-offs, and next exploration steps. Do not promise job outcomes or imply the quiz replaces qualified career guidance.

### F. Philosophy orientation — 30 questions
Explore ethical dilemmas, knowledge, meaning, freedom, society, and practical reasoning. Report maps answers to multiple philosophical traditions where appropriate, with plain-language definitions, representative thinkers, core principles, tensions, and reading prompts. Avoid claiming a single definitive philosophical identity.

### G. Additional discovery experiences
- Daily Surprise: a rotating, curated experience with an honest repeat policy.
- Standalone Mind Mystery: define its rules and content before implementation; do not invent a vague feature.
- Would You Rather and 10-Second Sprint remain short-play modes.
- Mind Passport, Mind Journey, achievements, rewards, and Weekly Wrapped live in Activity/Profile rather than crowding Home.
- Additional Live Rooms rounds only after the core synchronized duel is reliable.

## Reports and data
- Every assessment result is saved locally and can be reopened, compared over time, or deleted.
- Reports are evidence-based: show which answers contributed to each insight.
- Use ranges and plain language; avoid false precision and unsupported population comparisons.
- Provide “what this may mean”, “what it does not mean”, “strengths”, “possible trade-offs”, and practical next steps.
- No report should be paywalled or blocked by an advertisement.
- Profile information is optional and stored locally by default. Never infer or expose sensitive personal attributes.
- Provide export/delete controls and clear local-storage disclosure.

## Advertising and $0 operating model
- Preserve offline-first play and no mandatory account.
- Ads must never appear during a question, story scene, synchronized answer, or report.
- Prefer a small, clearly separated ad placement in low-friction discovery surfaces, plus optional rewarded ads only for clearly described cosmetic/bonus content.
- Interstitials, if retained, may appear only between completed experiences, with conservative frequency caps and no back-to-back interruptions.
- Respect age-appropriate ad serving, consent, privacy and platform policies. Do not collect sensitive assessment answers for ad targeting.
- Do not add paid backend services, billing activation, or infrastructure commitments.

## Visual direction
- Retain the existing dark navy / violet / lilac base, with a distinct accent system for each major experience.
- Build editorial-quality cover art and scene illustrations, consistent iconography, typography, transitions, progress, and report visualizations.
- Use imagery to support narrative context, not as decoration on every screen.
- Support Arabic RTL, English and French; accessible contrast, large text, reduced motion, and 48dp targets.
- Do not use poetic/cryptic navigation labels. Prefer clear names and short descriptions.

## Delivery sequence
1. Product foundation: freeze information architecture, first-launch profile gate, report library/data model, localization keys, visual component system.
2. Mind Duel: 50-question content set, synchronized state machine, invite flow, reveal sequence, complete report.
3. Assessments: shared assessment engine and scoring/report framework; personality 80, emotional intelligence 30, career 30, philosophy 30.
4. Stories: reusable branching narrative engine, save/resume, report generator, then author story packs one by one toward 15 x 21+ scenes.
5. Discovery: Daily Surprise, Mind Mystery after specification, reorganized catalog, original covers and illustration system.
6. Retention and monetization: achievements, rewards, Wrapped, carefully placed ads, reminder/deep-link completion.
7. Localization, accessibility, device QA, privacy review, release APK.

## Acceptance principles
- Never claim a feature is complete because a screen exists; its full flow, persistence, localization and report must exist.
- No invented metrics, fake multiplayer synchronization, placeholder stories represented as finished content, or pseudo-scientific claims.
- Keep the branch separate until the owner reviews the APK. Do not merge into main without accounting for CI behavior.
- If the owner asks to skip tests, do not run tests or simulations; clearly label the resulting build as unverified by automated/device tests.
