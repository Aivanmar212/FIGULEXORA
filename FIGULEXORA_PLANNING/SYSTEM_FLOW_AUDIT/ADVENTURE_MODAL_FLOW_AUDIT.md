# ADVENTURE_MODAL_FLOW_AUDIT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2)  
**Sources inspected (authoritative per task):** `TAGORA_10_SESSIONS-REVISED.docx` (present, 3,237,888 bytes — educational/story/gameplay requirements; binary not programmatically diffed in this environment, so story text mapped from existing data-driven port in `data/sessions.json` + `scripts/data/content.gd` which is the app’s DOCX-derived runtime source), `Blue Yellow Y2K Project Presentation.pdf` / `pdf_pages/` (visual composition authority; agent cannot pixel-inspect rasters — visual mapping documented, human visual verification required), `CRASH_SITE_MODAL_SAVE_FIX_REPORT.md`, current scripts/scenes/data, regression baseline **478/478**.

## 1. Current adventure/progression flow (actual app)

### Progression lock chain (`scripts/data/progress.gd`)
- Simile (Jungle Trail) unlocked by default.
- Metaphor unlocks when **Simile mission complete** (`30/30` simile levels cleared).
- Personification unlocks when **Metaphor mission complete**.
- Mastery unlocks when **Personification mission complete**.
- Home/finale context unlocks when **Mastery mission complete** (`5/5`).
- Sessions within a figure unlock sequentially by previous session completion in the same figure (`Progress.session_unlocked`).

### Current transition behavior
| Trigger | Current behavior | Files |
|---|---|---|
| World Map → CRASH SITE (first time) | **Modal overlay on World Map** (fixed): `CrashStoryModal` → `YES!` → Simile mission map. `BACK` closes, no completion. Persisted `crash_story_seen`. | `world_map_screen.gd`, `crash_story_modal.gd`, `save_service.gd` |
| Session end, figure **not** fully complete | `SessionEndScreen` shows stats + session ending text (`sessions.json ending`) → **NEXT** → `WorldMapScreen` (clears story route). | `session_end_screen.gd` |
| Simile figure complete (S3/levels 21–30 all done → `mission_complete(simile)`) | `SessionEndScreen` → NEXT sets `Flow.story_intro_id=car_breakdown`, `story_next_scene=world_map` → **full-screen `StoryIntroScreen`** → NEXT applies flags (none for car_breakdown) → World Map. | `session_end_screen.gd`, `story_intro_screen.gd`, `content.story_intro('car_breakdown')` |
| Metaphor figure complete | → full-screen `StoryIntroScreen` `metaphor_complete` → World Map. | same |
| Personification figure complete | → full-screen `StoryIntroScreen` `map_damaged` → World Map. | same |
| Mastery figure complete (S10 all 5 cleared) | → full-screen `StoryIntroScreen` `final_congrats` → `HomeScreen` (per current flow). `m4_test` expects S10 routes to `StoryIntroScreen`. | same, `m4_test` |
| `finale.tscn` (`FinaleScreen`) | Separate two-stage finale screen (client p6 copy) with NEXT/FINISH/HOME; marks story complete, awards `badge_homehero`. Currently reachable by explicit navigation paths; mastery-complete session end currently routes via `final_congrats` story intro to Home in this codebase. | `finale_screen.gd` |

### Existing story/ending content (DOCX-derived, must be preserved/reused)
- `data/sessions.json` endings (S3 simile complete, S6 metaphor complete, S9 personification complete, S10 mastery complete) contain approved congratulatory/next-mission text and next labels (`START METAPHOR ADVENTURE`, `START PERSONIFICATION`, `START MASTERY`, `FINISH`).
- `scripts/data/content.gd::story_intro()` contains approved bridge payloads: `car_breakdown` (Simile→Metaphor), `metaphor_complete` (Metaphor→Personification), `map_damaged` (Personification→Mastery), `final_congrats` (journey complete). Some phrasing differs slightly from session endings; implementation must **not invent replacement content** and should use the client-approved text already present in these data sources, mapping the requested modal titles/buttons to the closest matching approved content.
- Crash story: `CrashStoryModal` + `story_screen` + `content.story_intro('plane_crash')` (preserve).

## 2. Transitions requiring modal experiences (client flow reference)

| ID | Transition | Trigger (genuine only) | Modal content source (existing approved) | Primary action | Secondary | Persisted ack/state |
|---|---|---|---|---|---|---|
| T0 | World Map → CRASH SITE | First tap, `!crash_story_seen()` | `CrashStoryModal` / `story_screen` / `plane_crash` story text | `YES!` → Simile mission map | `BACK` closes, stays on map, not complete | `profile.crash_story_seen` (preserve v3 migration) |
| T1 | Simile complete → Metaphor intro | `Progress.mission_complete("simile")` after genuine session completion (S3 context) | S3 ending: “Congratulations, Explorer!” + achievement + river/next mission METAPHOR; `next_label=START METAPHOR ADVENTURE` / `car_breakdown` bridge body alignment | **START METAPHOR ADVENTURE** → Metaphor mission (per progression; route through world/mission map consistent with flow) | Close/Back returns safely without opening next mission and without false completion (ack not set until confirmed where required) | explicit transition ack e.g. `transition_ack.simile_to_metaphor` (or equivalent) |
| T2 | Metaphor complete → Personification intro | `Progress.mission_complete("metaphor")` | S6 ending: “Amazing work, Explorer!” + river crossed + broken car/personification; `START PERSONIFICATION` / `metaphor_complete` bridge | **START PERSONIFICATION** → Personification mission | same | `transition_ack.metaphor_to_personification` |
| T3 | Personification complete → Mastery intro | `Progress.mission_complete("personification")` | S9 ending: “Fantastic, Explorer!” + car repaired + torn map/final challenge MASTERY; `START MASTERY` / `map_damaged` bridge | **START MASTERY** → Mastery (actual next required stage) | same | `transition_ack.personification_to_mastery` |
| T4 | Mastery complete → final completion experience | `Progress.mission_complete("mastery")` | S10 ending “Congratulations, Explorer!… Tagongon Language Explorer!” / `final_congrats`; `FinaleScreen` has approved two-stage p6 copy | **FINISH/CONTINUE** → existing finale/home completion flow as supported (no false game-complete) | Home/review options per existing design where safe | `transition_ack.mastery_complete` / preserve `story_complete` + `badge_homehero` semantics (only on genuine completion actions) |
| T5 | Entire adventure complete | Genuine full completion (mastery/finale completion rules already in app) | `FinaleScreen` stage 2 / S10 closing; survivors-safe/home-ready message | Home / review achievements (existing options) | n/a | existing `story_complete`, badges — do not falsely mark |

## 3. Design constraints / rules to preserve
- **DOCX authoritative** for text/gameplay/progression; **PDF visual reference**. Do not invent replacement story content; reuse `sessions.json` endings and/or `Content.story_intro()` payloads.
- Only genuine completion triggers modals. Never on map open, Back, or opening an intro.
- Do not open next adventure until primary confirmation. Do not mark next mission complete by opening intro.
- Preserve unlock conditions, names, group identity, scores, badges, progress, solo/group behavior.
- No duplicate modal instances; no duplicate completion rewards.
- Handle app interruption while modal pending via explicit persisted state; do not repeatedly show after acknowledged unless required.
- Android safe areas/smaller screens; modal blocks background; dim overlay; scrollable body if needed.
- Reuse existing approved artwork/characters; do not use arbitrary stock art.

## 4. Test baseline impact assessment
- `m4_test._all_endings`: currently expects S10 next route = `StoryIntroScreen` (final_congrats). If S10 becomes modal-driven, assertion must be updated to the new correct behavior **while preserving check count/intent** (ending loads, label present, confirmation advances correctly, no mid-replay jump to ending). All other 1–9 expectations remain WorldMap (figure not complete) and must still pass.
- `nav_flow_test`: uses flexible acceptance including `StoryIntroScreen`; modal routing may require small compatibility updates if assertions name `StoryIntroScreen` as the only bridge.
- Must preserve **478 baseline** and add assertions for all required modal cases.

## 5. Implementation plan (minimal-risk)
1. Build/extend a **reusable `AdventureTransitionModal`** (configurable title/subtitle/body/art/primary/secondary/scroll/achievement/next-info; dim overlay blocks input; safe layout). Keep `CrashStoryModal` behavior intact (reuse or wrap).
2. Add **explicit persisted transition acknowledgement/state** in SaveService (schema bump only if necessary, versioned/backward-compatible, no data loss) to prevent repeats and handle interruption/restart safely. Do not mark on open/back.
3. Integrate figure-completion modals at the genuine completion handoff (`SessionEndScreen` / post-completion flow), using existing approved content. Route primary actions to correct next stage per progression.
4. Update only affected regression assertions to reflect modal UX; add required new assertions (solo/group, no duplicates, restart/pending, unlocks intact, other navigation intact).
5. Capture GUI screenshots for every implemented modal + post-primary-action screens. Produce required reports.

## 6. Missing artwork / visual verification
- Agent cannot pixel-inspect PDF rasters. Modal composition follows crash-modal pattern + Blue/Yellow Y2K tokens; **human visual verification against PDF p2+ required** for exact illustration/layout parity.
- Any missing specific client illustration will fall back to existing approved character/background assets already in project; report will list gaps. No arbitrary stock art will be added.