# MINDMATCH — Final Experience Delivery Contract

## Product outcome
MINDMATCH is a premium, playful social discovery game. A feature is not delivered until its code, tests, localization, and release evidence exist.

## Global product rules
- Android first; preserve the existing Flutter architecture.
- Preserve MM1 invitation-code compatibility, offline solo play, local quiz history, Live Rooms, consent-aware AdMob, and Arabic/English/French.
- Keep profile and answer history local unless an existing live-room feature requires its server.
- Never fabricate population statistics, diagnoses, IQ claims, scientific validation, or certainty about a person's future.
- Every report explains the answers supporting its observations, acknowledges mixed results, and gives practical reflection prompts.
- Ads never interrupt an active question or story decision. Use natural breaks and respect consent and ad availability.
- Use clear, simple section names and an accessible visual system with RTL, text scaling, and reduced-motion support.

## First-run identity
Before the main shell appears, first-time users create a local profile with a display name and optional photo. Existing users with a saved name bypass onboarding. The profile remains editable from Profile. No account is required.

## Main navigation
Keep Home, Discover, Activity, Profile.
Home is reserved for the signature 50-question Mind Match and the daily featured experience.
Discover contains Story Paths, Would You Rather, Personality Profile, Emotional Intelligence, Career Finder, Philosophy Style, and existing quiz packs.
Activity contains history, completed stories, saved reports, and progress.
Profile contains identity, preferences, and privacy controls.

## Mind Match — 50-question signature game
- Exactly 50 authored, unique stable-ID questions, each with four meaningful options.
- Solo mode works offline.
- Friend mode uses a real shared room/session service, not a local simulation. Both players see the same question index and submit independently; the next question is released only after both submissions or an explicit timeout/leave policy.
- Reveal both answers after each question, then progress together.
- Reconnect without losing accepted answers; prevent duplicate submissions and out-of-order advancement.
- Final report includes overall match percentage, per-theme overlap, shared patterns, differences, answer-by-answer evidence, conversation prompts, and a clear calculation explanation.
- The score is not a measure of relationship quality or clinical compatibility.

## Story Paths
- At least 15 complete stories, each with 20 meaningful decision scenes.
- Each story has a title, premise, cover and scene artwork, branching choices, consequences, and multiple endings.
- Choices change later scenes or ending evidence; avoid cosmetic branches.
- Save progress locally, support resume, and record endings idempotently.
- Reports summarize decision approaches, uncertainty/risk preferences, values, turning points, and evidence from actual choices.
- Reports are reflective, not diagnoses; show replay and undiscovered endings.

## Would You Rather
Multiple chapters with varied dilemmas, recorded choices, evidence-based reflections, replay, and completion history.

## Personality Profile
- Exactly 80 varied questions with four options.
- Use a transparent, non-clinical archetype model with 15–25 distinct archetypes (target 20).
- Every archetype has a name, visual identity, strengths, blind spots, communication style, motivation, stress response, collaboration style, growth ideas, and practical recommendations.
- Show primary and secondary tendencies and uncertainty; do not force a label when answers are mixed.
- Do not present unvalidated typologies as clinical or scientifically established diagnoses.

## Emotional Intelligence
- Exactly 30 scenario-based questions with four options.
- Report emotion recognition, perspective taking, self-regulation, communication, empathy, and repair separately.
- Include strengths, practice opportunities, exercises, and examples; avoid a simplistic single score.

## Career Finder
- Exactly 30 questions about interests, tasks, work environment, strengths, learning style, and constraints.
- Return several career families, explaining fit signals, trade-offs, typical work, skill gaps, low-cost experiments, and next learning steps.
- Never guarantee employment or income.

## Philosophy Style
- Exactly 30 questions about ethics, knowledge, freedom, meaning, society, and change.
- Return primary and secondary philosophical tendencies with explanations, key ideas, thinkers, origins, principles, and accessible reading suggestions.
- Do not claim a result makes the user a member of a school or reduce a philosopher to a simplistic label.

## Reports and profile
Save completed reports locally and allow reopening and privacy-safe sharing. Profile is the home for identity and saved discoveries. Activity shows real history and recommendations without fabricated metrics.

## Release acceptance
- Flutter analyze and all tests pass.
- Android release APK and AAB build successfully.
- Emulator cold-start smoke test passes.
- Existing MM1 regression tests pass.
- Arabic RTL, English, and French are reviewed.
- No ad interrupts active play.
- Deliver a standalone APK with a verified path; distinguish emulator from physical-device validation.

## Delivery sequence
1. First-run identity and app entry gate.
2. Story engine and authored story library.
3. Signature 50-question Mind Match and synchronized friend mode.
4. Personality Profile (80 questions / 20 archetypes / deep reports).
5. Emotional Intelligence (30 questions / dimensional report).
6. Career Finder (30 questions / career families / recommendations).
7. Philosophy Style (30 questions / schools / thinkers / principles).
8. Reports archive, recommendations, ad review, and visual polish.
9. Full regression, Android release validation, and APK delivery.

Do not announce completion until every acceptance gate has evidence.
