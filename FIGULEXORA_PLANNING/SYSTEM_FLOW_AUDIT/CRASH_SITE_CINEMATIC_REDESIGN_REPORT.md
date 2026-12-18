# FIGULEXORA â€” Crash Site redesign: cinematic story introduction + first mini-lesson
## 19 November 2026 (client-directed critical task)

**Brief (verbatim intent):** The Crash Site is NOT a playable game, NOT a quiz, NOT a scoring mechanic. It is the OFFICIAL STORY INTRODUCTION and the FIRST MINI-LESSON of the educational adventure. It must introduce the story and naturally teach the first language lesson (Simile), then return the player to the adventure.

## What was wrong
- The "Crash Site" was a single static text panel ("THE PLANE CRASH" + one YES button) at name-entry, and a small modal overlay on the map ("Crash Site Story" + BACK / YES!) â€” neither told a story, taught anything, or used the environment/wreckage, and the modal was effectively redundant (crash_story_seen was already set by the name-entry bridge).
- Onboarding (6-page Mini Lesson) covered Simile/Metaphor/Personification as a separate front-of-game sequence, disconnected from the map's Crash Site.

## What ships now
**The Crash Site IS the opening chapter.** Full-screen cinematic scene (`scenes/story/story_intro.tscn`, `scripts/screens/story_intro_screen.gd`):

1. **Story phase (11 pages incl. a chapter cover, unhurried).** Two bespoke illustrated backdrops — `assets/art/backgrounds/bg_story_storm.svg` (storm arrival: anvil cloud, lightning, the expedition plane with lit windows, rain) and `bg_crash_site.svg` (crash scene) — swap per page; the selected survivor stands in the scene throughout; a floating "THE LANGUAGE GUIDE — WORDS THAT OPEN EVERY DOOR" story illustration glows over the wreck on the discovery beat; page text fades in per page; narrator + survivor-attributed dialogue; per-page character gestures (point / think / react). Original twilight crash-site backdrop (`assets/art/backgrounds/bg_crash_site.svg`, project-authored, flat storybook style matching menu/map: wrecked expedition aircraft half-buried in the clearing, cracked canopy glass, scattered cargo + a torn map, mist, low sun over the ridge, river glint, fireflies, embers). Full-body **selected adventurer** standing in the clearing (shared illustrated host, idle breath + blink, gesture beats: point / think / react-good), with a gold "AIVAN â€” GEAR MASTER"-style caption chip. Cinematic letterbox panel: NARRATOR / character-attributed speaker chips (character lines speak as the selected survivor by name), page progress dots, â€¹ PREVIOUS / NEXT â€º (NEXT becomes CONTINUE STORY on the final page), plus a persistent "BACK TO MAP" ghost control (leaving does NOT complete the crash site).
2. **Integrated first mini-lesson â€” SIMILE (4 pages).** Same frame, journal panel styled as the expedition's Language Guide (cream panels, navy ink, gold highlights, legible type): definition ("A simile is a figure of speech that compares two different things using the words like or as."), purpose/why-it-matters, three characteristics, four worked examples (Her smile is like the sun / The river winds like a silver ribbon / He is as brave as a lion / The jungle whispered like soft rain) with explanations in 2Ã—2 cards, and an explorer's-field-notes recap. The lesson is framed as the Guide's first page â€” part of the adventure narrative, not a classroom.
3. **Completion.** "Your journey has only just begun, Explorer! Remember what you have learned as you continue exploring the unknown world." + a gold **CONTINUE ADVENTURE** button (routes to the existing designated next location: the Jungle Mission map for the map-entry path; the world map â†’ intro curriculum for the name-entry path) + a compact simile recap line.

**Character consistency:** the selected survivor is read once via `PlayerCharacter.id()` and appears as (a) the crash-site hero, (b) speaker attribution, (c) every downstream screen (map shore, home, welcome, lessons, HUD, finale) â€” one source of truth, no random substitution.

**Not added (by design):** no quiz, no timer, no points, no lives, no new game systems, no changes to Scoring/Answers/Lives/Progression, no changes to the actual quiz/lesson activities or their designated locations, no changes to the mini-lesson onboarding (it remains the game's front-of-game curriculum).

## Routing (existing navigation preserved)
- New player: name â†’ **Crash Site** (story+lesson) â†’ world map (auto-redirect into intro lessons, unchanged) â†’ map â†’ crash marker now seen â†’ Jungle Mission map (unchanged).
- Returning player, crash not yet seen: map crash marker â†’ **Crash Site** â†’ CONTINUE ADVENTURE â†’ Jungle Mission map (same destination as the old crash modal's YES).
- Crash seen: map crash marker â†’ Jungle Mission map directly (unchanged fast path).
- `SaveService.crash_story_seen` semantics unchanged (set only on completion; BACK TO MAP leaves it false; QA migration tests unchanged).
- Legacy data-driven bridges (`car_breakdown`, `map_damaged`, `metaphor_complete`, `final_congrats`) keep the previous single-panel presentation via a legacy path in the same script.
- The retired modal path (`scripts/ui/crash_story_modal.gd`, standalone `story/story.tscn`) is unreferenced by production; retained only for the un-routed legacy 3D rollback screens (`world_map_screen.gd`, `world_map_2d_screen.gd`).

## Tests (updated to the new UX)
- `flow_test.gd`: crash block now replays the crash site end-to-end (NEXTÃ—N â†’ CONTINUE ADVENTURE â†’ Jungle Mission; crash_story_seen set; intro_seen preserved) â€” 35/35.
- `nav_flow_test.gd`: modal expectations replaced with scene-route expectations (tap â†’ StoryIntroScreen, not MissionMap; BACK TO MAP returns; re-tap reopens; completion sets seen + opens SIMILE; state persists across homeâ†’map) â€” 47/47.
- `nav_stabilization_test.gd`: abandon/re-enter + completion + transition-modal guard updated likewise â€” 119/119 (120 before; one obsolete modal assertion removed).
- `qa_fresh_flow.gd`: new-player path presses through the crash site and expects crash_story_seen=true then lessons onboarding â€” **78/78**.
- `world_map_illustrated_test.gd` (map contracts) â€” 58/58.
- M1 runtime verify â€” 70/70 (play-screen retry flag now consumed on press).
- Perf probe â€” ~137 fps @1920Ã—1080.
- After-captures refreshed: **10_story_intro_after** (story page), **10b_crash_site_examples_after** (lesson examples), **10c_crash_site_ending_after** (completion), plus all previous character screens re-shot after the cast swap.

## Honest notes
- Visual quality: the crash-site backdrop is flat storybook vector art, consistent with the menu/map â€” not "hand-painted" AAA matte painting. The lesson uses no new character illustrations beyond the selected hero (fine for a journal panel).
- The letterbox covers the hero's lower legs by design (cinematic VN framing).
- Windowed/headless probes only; no physical Android device validation in this environment.

---

## Addendum â€” 19 November 2026 (CRITICAL bug: Crash Site bypassed the story)

**Symptom (client recording):** clicking CRASH SITE on the Adventure Map opened the Jungle Mission level-selection directly, skipping the story + lesson.

**Root cause:** the map fast-path decided on the LEGACY flag `SaveService.crash_story_seen()`. Every new player completed the old 10-second text-panel plane-crash bridge at name entry, so `crash_story_seen` was already true by the time the crash marker was tapped â€” the SIMILE gate was effectively always open, and no save ever got the story experience from the map. An old save flag from builds before the redesign bypassed the required first-time experience by construction.

**Fix (actual navigation logic):**
1. **New completion flag `SaveService.crash_site_seen()`** (schema 4, `DEFAULT_PROFILE`), a distinct flag for the CHAPTER 1 experience. Legacy `crash_story_seen` cannot unlock it.
2. **Map crash marker** fast path now requires `crash_site_seen`; otherwise it routes to `scenes/story/story_intro.tscn` (the crash site) with `Flow.story_next_scene = mission_map` (existing designated navigation).
3. **Jungle Mission gate:** `Marker_simile` (Jungle Mission) is LOCKED until `crash_site_seen` â€” `_lock_message("simile")` â†’ "Finish the story in Chapter 1 â€” the Crash Site â€” to unlock the Jungle Mission." Metaphor/Personification/Mastery/Home chain downstream of it unchanged.
4. **Name-entry plane-crash bridge removed.** New player path is now: splash â†’ welcome â†’ home â†’ SOLO â†’ survivor â†’ name â†’ **Home (adventure hub, unchanged)** â†’ CONTINUE ADVENTURE â†’ intro lessons (fresh) or map (returning) â†’ **map CRASH SITE â†’ story + mini-lesson â†’ CONTINUE ADVENTURE â†’ Jungle Mission**. (The fresh onboarding STILL routes through Home â†’ Continue â€” the committed design â€” not through a hidden crash-site shortcut at name entry.)
5. **Save migration v4** (`_migrate_to_latest`, SCHEMA_VERSION 3â†’4): grandfathers players WITH gameplay progress (`_has_any_gameplay_progress()` â†’ crash_site_seen=true, no re-gate) while first-time/bystander saves get the crash site once. `.bak` backup behavior unchanged.
6. Completion writes both flags (`crash_site_seen` + `crash_story_seen` for backward compat).

**Verification (windowed GUI run + headless suites, this build):**
- TEST A (fresh player): splash â†’ welcome â†’ home â†’ SOLO â†’ survivor â†’ name â†’ **Home** â†’ CONTINUE â†’ lessons 1â€“6 â†’ map (SIMILE locked, crash available) â†’ **tap CRASH SITE â†’ StoryIntroScreen** â†’ 10 story pages â†’ SIMILE lesson (3/4, 4/4) â†’ completion â†’ **CONTINUE ADVENTURE â†’ MissionMapScreen (SIMILE)** â€” asserted end-to-end in `qa_fresh_flow.gd`, **84/84 PASS** (6 new checks for the gate).
- TEST B (returning): saved map with crash completed â†’ crash marker â†’ Jungle Mission directly (no repeat); saved map fresh (crash unseen) â†’ story opens at the crash marker (`after/06b_world_map_crash_locked_after.png`).
- TEST C (direct navigation): tapping Jungle Mission with the Crash Site unseen stays on the map with the guidance toast.
- Captures: `after/13a_crash_fix_story_after.png`, `after/13b_crash_fix_lesson_examples_after.png`, `after/13c_crash_fix_ending_after.png`, `after/13d_crash_fix_jungle_mission_after.png` (Jungle Mission) â€” ordered map â†’ story â†’ lesson â†’ ending â†’ Jungle Mission.
- Suites: QA GUI 84/84 Â· flow 35/35 Â· nav 47/47 Â· nav-stabilization 119/119 Â· worldmap contracts **61/61** (3 new crash-site gate checks) Â· M1 70/70 Â· `--import` clean Â· production save untouched (QA profile only).

**Honest note:** a screen-capture of an actual interaction *video* is not producible from this headless/windowed environment; the ordered screenshot chain + the QA GUI log (`FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/qa_fresh_flow_crash_gated.log`) is the recorded evidence of the exact sequence.

---

## Addendum — 19 November 2026 (spec: "Chapter 1" storybook experience)

Client directive: the Crash Site must be the official opening chapter — a storybook/cinematic learning experience, never a playable game or level. Final state:

- **Zero gameplay mechanics at the Crash Site**: no movement, no exploration, no timers, no lives, no quiz, no mission or level selection — reading, PREVIOUS/NEXT page navigation only.
- **Chapter cover page** ("CHAPTER ONE — THE PLANE CRASH", teaser text) opens the experience.
- **Two bespoke illustrated backdrops** swap per beat (storm arrival → crash scene), flat storybook style matching the map/menu art: `bg_story_storm.svg` (new, `tools/story_storm_art_gen.py`) and `bg_crash_site.svg`.
- **The Language Guide floats on** the discovery beat as a glowing parchment story illustration.
- **Cinematic page transitions**: body text fade-in per page + panel scale/fade.
- **Chapter completion**: chip "CHAPTER 1 · COMPLETE", client-mandated copy ("Your journey has only just begun, Explorer! The world ahead is full of mysteries, and the knowledge you have gained will guide your way.") and a single CONTINUE ADVENTURE CTA leading to the actual next playable destination (Jungle Mission).
- **Navigation**: map → CRASH SITE → story → mini-lesson → completion → CONTINUE ADVENTURE → playable next mission; Jungle Mission stays locked at the map until completion (gate shipped in the previous addendum).
- Verification: QA GUI 84/84 · flow 35/35 · captures after/15a (cover), 15b (storm), 15c (guide overlay), 13a (story), 13b (lesson), 13c (completion), 13d (Jungle Mission). Production save untouched.
---

## Addendum — 19 November 2026 (CRITICAL #2: Crash Site still opened the Simile game on the client build)

**Client symptom (record):** clicking CRASH SITE on the Adventure Map opened the SIMILE game (Jungle Mission), not the story.

**Root cause (proven against the client save data):** the §12 fix added `crash_site_seen` but ALSO auto-granted it to saves with any gameplay progress ("grandfathering"). The client save (figulexora.cfg: points=1475, correct=95, simile 30/30 cleared) was stamped `crash_site_seen=true` by that migration, so the map fast path fired and skipped CHAPTER 1. Fresh saves were unaffected — which is why QA passed while the client saw SIMILE.

**Fix (actual logic, no renames):**
1. **v4 grandfathering removed.** The crash-site flag is NEVER auto-granted; CHAPTER 1 is mandatory for every player until they complete it (per client spec). New v5 migration (`schemas 3→4→5`) detects and **revokes** the erroneous grandfathering (`crash_site_migrated_v5`, action `revoked_grandfathered`) — verified against a read-only copy of the client save: crash_site_seen resolves back to false, while earned progress (30/30 SIMILE cleared, 1475 points) is preserved and stays playable.
2. **Marker routing** (`_on_marker_pressed` in world_map_illustrated.gd) is unchanged in structure: `crash_site_seen == true` → Jungle Mission; otherwise → `scenes/story/story_intro.tscn`. Only ONE crash-site handler exists in the production tree; no duplicate scene connections anywhere else.
3. **Jungle Mission playability exemption (earned access):** the SIMILE gate now allows play when `cleared("simile") > 0`, so returning players lose nothing they already earned. The CRASH SITE marker itself is NOT a game and always opens CHAPTER 1 until done.
4. **Migration coverage added** (nav_stabilization_test): v4 never auto-grants; v5 revokes auto-grandfathered saves (revoked_grandfathered); v5 preserves legitimate Chapter 1 completions. Suite: **124/124**.

**Client-save diagnostic (read-only copy, production file untouched):** schema 5, crash_site_v4_action=preserved_has_progress → v5 action=revoked_grandfathered → crash_site_seen=false; points 1475, correct 95, simile 30/30 — CHAPTER 1 will play on the next Crash Site tap; Jungle Mission remains unlocked (earned access).

**Verification:** QA GUI 84/84 · flow 35/35 · nav 47/47 · stab 124/124 · worldmap 61/61 · M1 70/70 · import clean · production save untouched (diagnostic ran on a deleted QA scratch copy).

---

## Addendum — 19 November 2026 (Crash Site marker reads as CHAPTER 1)

The map pin for the Crash Site used the same red alert-badge vocabulary as the playable mission pins (`pin_crash.png`: red plane glyph), which misread the marker as a playable level.

- **New marker emblem:** open storybook medallion — leather cover, cream pages, gold bookmark ribbon and corner studs — generated by `tools/world_map_ui_gen.py` (`draw_book`, `make_pin("crash", draw_book, ...)`) into `assets/art/world_map/ui/pin_crash.png` (200×200).
- **Label plate** now reads CHAPTER 1 / THE PLANE CRASH (was CRASH SITE / BEGIN HERE) — chapter language, consistent with the story.
- The red alert badge treatment is gone; mission pins keep their vocabulary; the wreck + book emblem mark the crash site as the opening chapter.
- Captures refreshed: `after/06_world_map_after.png`, `after/06b_world_map_crash_locked_after.png` (fresh map: SIMILE locked, crash open). World-map contracts still 61/61.
