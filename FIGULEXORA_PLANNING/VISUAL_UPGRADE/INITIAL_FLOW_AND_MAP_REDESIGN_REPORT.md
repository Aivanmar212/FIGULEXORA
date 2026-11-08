# Initial Flow Correction & Main Adventure Map Redesign Report

**Project:** `D:\FIGURIXORA` (FIGULEXORA)  
**Engine:** Godot 4.7.2 / GDScript (Windows dev environment)  
**Target:** Android, landscape (1920×1080 reference; responsive safe-area layout)  
**Milestone:** Correct first-time Start Adventure flow (Home → Mini Lessons → Main Adventure Map), preserve/clarify save states, improve Main Adventure Map UI/3D readability, fix corrupted UI text, verify regressions. **No APK build. No device install.**

## 1. Git

| Item | Value |
|---|---|
| Starting commit (HEAD before this milestone work) | `7a2503f` — `test/stabilize(nav): migration+abandoned intro hardening, 393 checks 0 failed, comparison package+screenshots` |
| Checkpoint branch present | `checkpoint/initial-flow-map-pre-7a2503f` |
| Ending commit | Recorded in git history after this report commit (see `git log -1 --oneline`) |
| Preserved unrelated local modifications (not committed) | `project.godot`, `scenes/splash/splash.tscn` |

## 2. Exact files changed (milestone)

- `scripts/screens/home_screen.gd` — Continue/resume behavior: completed intro (`intro_seen`) continues to world map; in-progress/abandoned intro (profile present, intro incomplete or saved lesson page) shows **CONTINUE LESSONS** → `lessons`; preserves existing m3 ContinueButton contract.
- `scripts/screens/name_screen.gd` — Post-identity routing corrected: **new/incomplete intro → `scenes/lessons/lessons.tscn` (Introductory Mini Lessons)**; returning completed intro → world map. Applies to solo and group entry completion.
- `scripts/screens/lessons_screen.gd` — Resumes saved lesson page when intro incomplete (`SaveService.intro_lesson_page`); saves page progress on page show (no auto-complete); final **START** only sets `intro_seen=true`, clears `intro_lesson_page`; **does not set `crash_story_seen`** (distinct state). Routes to SIMILE mission map only when `Flow.crash_intro_pending` (Crash Site story context); otherwise routes to **Main Adventure Map**.
- `scripts/screens/world_map_screen.gd` — Main Adventure Map UI reorganized into compact responsive top/center/bottom layout (safe margins, reduced overlap/obscuring risk): top row has welcome, adventure title, player/mode/points/home; center remains interactive 3D map area; bottom integrates journey progress + Explorer Bag/My Badges/How to Play + challenges. Preserved marker/button contracts (`Marker_crash/simile/metaphor/personification/mastery/home`, `HomeButton`, `BagButton`, `BadgesButton`, `HowToButton`). Fixed corrupted/mojibake player-facing symbols/text (em-dash/middle-dot/star/close/chevron/circles → readable ASCII-safe equivalents such as `-`, `/`, `*`, `X`, `>`, `o`).
- `scripts/world/adventure_map_3d.gd` — Targeted 3D backdrop improvements (interactive procedural SubViewport, not static image): more varied instanced vegetation (multiple tree/bush forms, size/rotation variation, reduced density near landmarks/path/river corridors), clearer Crash Site landmark silhouette (wreckage fuselage/wing fragments/cockpit/signpost with scorched patch), landmark/marker readability preserved; Android-conscious low-poly/multimesh approach retained.
- `scripts/services/save_service.gd` — Added additive `intro_lesson_page` (default `0`) with `intro_lesson_page()`/`set_intro_lesson_page()` for abandoned-lesson resume; preserves migration/back-compat behavior and existing `intro_seen`/`crash_story_seen` independence.
- `scripts/data/flow.gd` — **Not modified in this milestone** (existing crash-intro helpers/state preserved; `world_map` still clears stale transient state as before).
- `tools/nav_stabilization_test.gd` — Added focused `start_adventure_flow` checks: new player routes to Mini Lessons (not world map), final lesson completion opens Main Adventure Map and sets `intro_seen` only after completion, abandon/resume saved lesson page and opening lessons does not mark `intro_seen`, returning `intro_seen` player routes to Main Adventure Map.
- `tools/shot_runner.gd` — Added `--capture-initial-flow` mode and setups for required initial-flow/map redesign screenshots; added missing `OUT_INITIAL_FLOW` const fix and `world_map` capture-arg handling support in `world_map_screen`.

## 3. Before/after flow

### Before (incorrect for new players)
`Home → Start Adventure → (identity/setup as applicable) → Main Adventure Map` (new players could reach map before required introductory mini-lessons).

### After (required)
| Scenario | Behavior |
|---|---|
| New player presses **START ADVENTURE** | Routes to introductory **Mini Lessons** first (via name/identity step: if `intro_seen` is false, goes to `lessons`). Does **not** open Main Adventure Map before lessons. |
| Completing final lesson (**START**) | Saves completed intro: `intro_seen=true`, `intro_lesson_page=0`; **crash_story_seen unchanged**. Routes to **Main Adventure Map** (unless in Crash Site story intro context where `crash_intro_pending` routes to SIMILE mission map, preserved). |
| Abandoning lessons mid-way | Lesson page progress saved (`intro_lesson_page`); `intro_seen` remains false. Home/entry can resume lessons; lessons screen resumes saved page. |
| Returning player with `intro_seen=true` | Routes directly to **Main Adventure Map**; does not repeat completed introductory lessons. |
| Crash Site / opening story context | Preserved separately: `crash_story_seen` managed by story flow; `intro_seen` remains independent. |

## 4. Save-state behavior and migration compatibility

- **`intro_seen`** = completed introductory mini-lessons (final START only). Never set on screen open.
- **`crash_story_seen`** = plane-crash/opening story completed; separate state, never substituted for `intro_seen`.
- **`intro_lesson_page`** = additive resume index (0-based in implementation; defaults 0). Used only to resume incomplete intro; cleared on final completion.
- **Backward compatibility preserved:** existing progress/scores/badges/group/session data not reset. Prior migration behavior preserved (legacy `intro_seen=true` without `crash_story_seen` key handled so existing completers are not forced to repeat unnecessarily; existing `crash_story_seen` values preserved when present). Regression tests covering migration/independence still pass.

## 5. Main Adventure Map improvements (implemented)

- Kept **interactive 3D environment** (SubViewport + procedural `adventure_map_3d.gd`); did **not** replace with static image. Existing marker interaction logic/contracts preserved.
- 3D: varied low-poly vegetation (multiple archetypes/sizes/rotations) with reduced density near landmarks/markers/path/river to avoid obscuring destinations; enhanced **Crash Site** recognizability (wreckage silhouette, scorched patch, signpost cue). Existing landmarks for Jungle Trail, Tagbina River, Repair Site, Mastery, and Home retained/improved within procedural approach.
- UI/layout: reorganized top/center/bottom structure; compact top row (welcome, title, player mode/profile/home), expanded center map space, consolidated bottom journey/nav/challenges panel. Safe margins applied; reduced competition/overlap risk; readable chips/buttons; responsive containers for landscape.
- Mission markers/paths remain clickable and route to correct destinations (verified by tests).

## 6. Text/font/corruption issues found and corrected

**Found (player-facing UI):** mojibake/corrupted symbols in `scripts/screens/world_map_screen.gd` (em-dash/middle-dot/star/close/chevron/filled-empty circles rendered as `ΓÇ`, `┬╖`, `Γÿà`, `Γ£ò`, `ΓÇ║`, `ΓùÅ/Γùï` in source context) affecting chips, medallion close, journey separators/dots, and badges glyph.

**Corrected:** replaced with readable ASCII-safe symbols (`-`, `/`, `*`, `X`, `>`, `o`) and normalized affected labels; kept approved wording (WELCOME, EXPLORER!, THE GREAT TAGONGON LANGUAGE ADVENTURE, SOLO/GROUP labels, destination names, YOUR JOURNEY, EXPLORER BAG, MY BADGES, HOW TO PLAY, CHALLENGES).

**Audit:** scanned project `*.gd/*.json/*.tscn/*.tres` (excluding `.godot`, addons, planning/art binaries) for common mojibake/replacement-character patterns; no remaining `U+FFFD`/targeted mojibake sequences found in audited text sources. **Font glyph coverage/fallback was not changed** (existing project font config preserved; ASCII-safe replacements avoid unsupported glyph dependence). Dynamic labels should be rechecked on real Android device/fonts.

## 7. Regression tests (after latest changes)

| Suite | Command | Checks | Failed | Exit code | Notes |
|---|---|---:|---:|---:|---|
| Flow | `Godot_v4.7.2-stable_win64_console.exe --path D:\FIGURIXORA --headless res://tools/flow_test.tscn -- --flow-test` | 25 | 0 | 0 | Includes story→lessons→Main Adventure Map |
| M3 | `--headless res://tools/m3_test.tscn -- --m3-test` | 146 | 0 | 0 | |
| M4 | `--headless res://tools/m4_test.tscn -- --m4-test` | 155 | 0 | 0 | |
| Nav flow | `--headless res://tools/nav_flow_test.tscn -- --nav-flow-test` | 25 | 0 | 0 | |
| Nav stabilization | `--headless res://tools/nav_stabilization_test.tscn -- --nav-stabilization-test` | 49 | 0 | 0 | Expanded (+7 checks): start-adventure→lessons, final completion→map, abandon/resume page, opening lessons does not mark `intro_seen`, returning→map |
| **Total (named suites)** | | **400** | **0** | **0** | |

**Warnings/errors observed (evidence):**
- Godot headless exit noise in all suites: `WARNING: N ObjectDB instances were leaked at exit...` and `ERROR: N resources still in use at exit...` (non-zero resource-leak diagnostics printed, but test processes exited `0` and all assertions passed). Not suppressed.
- **SaveService warnings (investigated):** observed during headless churn: `WARNING: SaveService: rename(tmp) failed: 1` at `res://scripts/services/save_service.gd:113` and `WARNING: SaveService: save(tmp) failed: 12` at `:107` (e.g., nav_stabilization_test and m4_test output). **Assertions still passed (exit 0).** Evidence suggests rapid temp-file flush/rename contention in headless test churn on Windows; not automatically classified harmless — recommend device/real-storage validation and targeted SaveService flush/locking review if reproduced outside test harness.

**Assertions not weakened or removed.**

## 8. Screenshot and visual verification

**Capture method:** `tools/shot_runner.gd -- --capture-initial-flow` via `Godot_v4.7.2-stable_win64_console.exe --rendering-method gl_compatibility` (OpenGL Compatibility, Intel UHD Graphics). All captures reported `err=0`.

**Output folder:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/initial_flow_map_redesign/`

| Required | File |
|---|---|
| 1. Home screen | `01_home_start_adventure.png` |
| 2. Start Adventure transition to Mini Lessons | Represented by new-player home/start state + `02_mini_lessons_page_1.png` and passing start-adventure flow tests (static screenshot cannot animate a transition) |
| 3. Every introductory lesson page | `02_mini_lessons_page_1.png`, `03_mini_lessons_page_2.png`, `04_mini_lessons_page_3.png`, `05_mini_lessons_page_4.png`, `06_mini_lessons_final_page.png` |
| 4. Final lesson completion screen | `06_mini_lessons_final_page.png` (final page with **START**; completion action routes to Main Adventure Map, verified by tests) |
| 5. Main Adventure Map after lesson completion | `07_main_adventure_map_after_completion.png` |
| 6. Main Adventure Map with all mission destinations visible | `08_main_adventure_map_all_destinations.png` |
| 7. Jungle Trail mission map | `09_jungle_trail_simile_mission_map.png` |
| 8. Tagbina River mission map | `10_tagbina_river_metaphor_mission_map.png` |
| 9. Repair Site mission map | `11_repair_site_personification_mission_map.png` |
| 10. Mastery destination | `12_mastery_destination_on_map.png` |

**Contact sheet:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/contact_sheets/initial_flow_map_redesign_contact_sheet.png`

**Actual visual inspection status:** **Pixel/raster-level visual inspection NOT performed by the agent** (no image-input/raster comparison pass). Screenshots were generated and saved successfully; **visual compliance against the client PDF (`Blue Yellow Y2K Project Presentation.pdf`) is PENDING human review**. Do not treat screenshot capture as proof of client visual compliance.

## 9. Definition of Done status

- [x] New player Start Adventure routes to **Introductory Mini Lessons** first (not Main Adventure Map) — code + `nav_stabilization_test`/flow evidence.
- [x] Completing lessons opens Main Adventure Map; `intro_seen` set only on final completion.
- [x] Abandoned intro resumes saved lesson page; returning players with `intro_seen` go to map.
- [x] Map UI/3D improved for readability/landmarks while keeping interactive 3D and marker contracts.
- [x] Existing gameplay/saves/progression intent preserved; no content/answers invented.
- [x] Required regression suites pass (400/0, exit 0) with warnings reported.
- [x] Required screenshots/contact sheet created.
- [x] No APK built. No device install.
- [ ] **Android device-tested:** no (save/resume relaunch, back button, touch/safe areas, performance/thermal/memory).
- [ ] **Raster visual verification vs client PDF:** pending human review.

## 10. Remaining issues and next recommended milestone

1. **Human/device visual QA:** compare `initial_flow_map_redesign` screenshots (and on-device builds when authorized) against PDF pages 4–6; verify 3D landmark clarity, marker overlap, safe areas on actual Android devices/viewports.
2. **Android validation (authorized future):** save/resume after relaunch, abandon-mid-lesson resume, back-button behavior, touch targets, landscape safe areas, performance/memory/thermal with 3D map.
3. **SaveService warnings:** reproduce outside headless churn; if seen on device, harden temp-write/rename/flush strategy for Android storage.
4. **Font/glyph audit:** confirm selected fonts cover all approved UI strings on target devices; keep ASCII-safe symbols or bundle glyph-complete fonts if client requires specific glyphs.
5. **3D polish (optional, evidence-led):** further landmark/iconography and path readability only if device perf and client PDF comparison justify; keep marker contracts and mobile performance.
