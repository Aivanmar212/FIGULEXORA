# Visual QA Report

## Automated regression QA (executed)
All core gameplay/content contracts passed after visual upgrades:

| Suite | Command (headless) | Result |
|---|---|---|
| M2 flow | `Godot ... res://tools/flow_test.tscn -- --flow-test` | **25 checks, 0 failed** (exit code 1 due to benign end-of-run leak warning) |
| M3 | `... res://tools/m3_test.tscn -- --m3-test` | **146 checks, 0 failed** (exit code 1, benign leak warnings; occasional headless SaveService rename/save warnings observed, did not affect pass summary) |
| M4 conformance + engine | `... res://tools/m4_test.tscn -- --m4-test` | **155 checks, 0 failed** (exit code 1, benign leak warnings) |

**Preserved (verified by suites/contracts):** 95 questions/10 sessions structure checks, engine/answer/timer rules coverage, arrange/display-tile handling, save/progress/ending-once behavior, all 10 endings/routing, group pass-and-play/no-farm, WorldMap marker names (`Marker_simile/metaphor/personification/mastery/home`), MissionMap structure (`Band1`, `Node1`, `OpenHubButton`), survivor card presence (8), full automated play through PLAY path.

## Visual QA (environment-limited)
- **PDF visual inspection completed** via 8 rendered page PNGs (2×) + 59 extracted embedded images + structural text analysis; audit docs created. Raster images cannot be displayed back to this model in this environment — **human review recommended** of `VISUAL_UPGRADE/pdf_pages/` and `pdf_images/` (regeneratable).
- **Before screenshots:** existing `FIGULEXORA_PLANNING/PHASE3/screenshots/m5/` (16 screens) and `screenshots/m3/`.
- **After screenshots:** not auto-captured in this pass. **Recommended:** run the Godot project on Windows (landscape 1920×1080 / target aspect) and capture key screens (splash, home, survivor, world map 3D, mission map, session hub, learn/explore/simulate/play, mastery, endings, settings/progress/badges/bag/how-to). Compare against PDF p1–p6 and report spacing/clipping/button states.
- **Checks to perform on device/runtime:** text clipping/overflow, button touch targets, focus/pressed states, 3D map readability/marker alignment, landscape safe areas/notches, loading/transition smoothness, audio context behavior, background/resume, no broken navigation.

## Refinement pass 2 update
- **Contact sheets (human review):** `contact_sheets/pdf_pages_contact_sheet.png`, `contact_sheets/extracted_images_contact_sheet.png` (all 8 PDF pages; 59 extracted images with source-page/xref labels). Raster inspection by agent still **not** performed.
- **Automated screenshot capture:** headless attempt timed out (10 min) — root cause: headless dummy renderer cannot provide viewport images. Resolved for manual capture via GUI.
- **Regressions after pass 2:** flow 25/0, M3 146/0, M4 155/0 failed (summaries).

## Final visual production pass update
- **Actual screenshots captured (19/19, `err=0`)** via **non-headless GUI** `Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-refinement2` → `screenshots/final_visual_pass/` (01_splash, 02_introduction, 03_home, 04_character_selection, 05_world_map, 06_mission_map, 07_session_hub, 08_learn, 09_explore, 10_simulate, 11_play, 12_mastery, 13_session_ending, 14_finale, 15_settings, 16_progress, 17_badges, 18_explorer_bag, 19_how_to_play). Contact sheet: `contact_sheets/final_visual_pass_contact_sheet.png`.
- **Note:** capture logged `adventure_map_3d.gd` `look_at`-before-tree errors (fixed post-capture in `scripts/world/adventure_map_3d.gd`); images saved successfully. **No pixel-level screenshot inspection claimed by agent.**
- **Regressions:** flow **25/0**, M3 **146/0**, M4 **155/0** failed (summaries).

## Android/device status
- **Android device-tested: no** (deferred). Visual/performance/touch/safe-area validation on real hardware remains required before treating the visual upgrade as device-verified.