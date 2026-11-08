# Fresh Player Flow Validation Report

## 1. Starting and ending commit
- **Starting commit (verified):** `78cc14b` — `feat(visual): render PDF refs p2-6, 6-stage illustrated mini lessons, capture 24 client screens, 421 checks pass (raster QA pending)` (`main`).
- **Pre-validation checkpoint branch:** `checkpoint/fresh-flow-pre-78cc14b` (created from `78cc14b` before this milestone’s edits).
- **Ending commit:** recorded by this milestone’s git commit (fresh-flow guard, regression tests, QA harness, screenshots/contact sheet, and this report). See `git log -1` after commit.

## 2. Actual root cause of premature map navigation
The first-time flow required **Mini Lesson Introduction before Main Adventure Map**, but access control relied on individual route handlers rather than a centralized guard on the map itself. Any route that loaded `res://scenes/world_map/world_map.tscn` while `SaveService.intro_seen()` was `false` could expose the map prematurely. In addition, regression coverage needed explicit cases for cancelled SKIP, direct map-load guarding, and group name-completion routing to lessons (not map). The corrected design treats `intro_seen` as the only gate for “intro presentation completed or explicitly skipped,” and enforces it at the destination.

## 3. Exact navigation routes corrected / audited
**Centralized correction (defense in depth):**
- `scripts/screens/world_map_screen.gd` — `_ready()` now checks `SaveService.intro_seen()` after `super()`/`Flow.clear_crash_intro()`; if false, it `change_scene.call_deferred("res://scenes/lessons/lessons.tscn")` and returns. **Main Adventure Map is inaccessible before intro completion/confirmed skip at the scene level.**

**Routes audited (existing behavior preserved/corrected by gate logic):**
- `scripts/screens/name_screen.gd` — post-identity: incomplete intro (`!intro_seen`) routes to `lessons`; completed intro routes to `world_map` (solo/group paths call the same gate). Confirmed by nav stabilization/group QA checks.
- `scripts/screens/home_screen.gd` — SOLO/GROUP buttons route to survivor/name flow, not direct map; resume uses saved context (no direct bypass added). Not modified in this milestone.
- `scripts/screens/survivor_screen.gd` — routes to name flow. Not modified.
- `scripts/screens/lessons_screen.gd` — final START / confirmed SKIP set `intro_seen=true` (only then) and open `world_map`; cancelled SKIP stays in lessons and does not set `intro_seen`. Not modified in this milestone.
- `scripts/screens/story_screen.gd` (Crash Site Story) — separate from mini lessons; YES sets `crash_story_seen`, preserves `intro_seen`, opens SIMILE mission map. Not modified.
- `scripts/data/flow.gd` — crash-intro transient state helpers; `return_scene` defaults not used to bypass intro. Not modified.
- Back navigation / scene callbacks / direct scene loading: centralized `world_map_screen` guard prevents direct/premature map access when intro incomplete.

## 4. Save-state reset and backup details (safe procedure)
**Inspected storage:**
- Project: `config/name="FIGULEXORA"` (`project.godot`).
- Active save: `user://figulexora.cfg` (`SaveService.SAVE_PATH`), resolved to **`%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.cfg`** (`C:\Users\aivan\AppData\Roaming\Godot\app_userdata\FIGULEXORA\figulexora.cfg`).
- Backup file used by SaveService migration: `user://figulexora.v1.bak.cfg`.

**Protected (not deleted/overwritten permanently):** original user save and v1 backup were copied to timestamped QA backups outside the active save location before fresh QA:
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/qa_backups/figulexora.pre_fresh_qa.20261108_120951.cfg` (387 bytes, 2026-11-08 12:03:54 PM) — **original active save backup**.
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/qa_backups/figulexora.v1.bak.pre_fresh_qa.20261108_120951.cfg` (314 bytes, 2026-11-08 12:11:43 AM).
- Active save was moved aside to: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/qa_backups/figulexora.active_aside.20261108_120951.cfg` for the fresh QA run (so a genuinely new default state could be observed).

**Restoration:** original save was restored from the pre-fresh-QA backup after the fresh QA harness completed. **Post-validation check:** `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.cfg` = **387 bytes, LastWriteTime 2026-11-08 12:03:54 PM** (matches original backup). **Original user save data remains protected/restored.**

**Important limitation:** the automated headless regression suites (`flow_test`, `nav_flow_test`, `nav_stabilization_test`, `m3_test`, `m4_test`) use `SaveService` and the real `user://` save path; running them after restoration temporarily wrote test state to the active save. The original backup was **restored again** after suite execution and verified (387 bytes / 12:03:54 PM). This is a harness/storage coupling risk; no APK/device data was cleared and the original backup was preserved.

## 5. Fresh QA profile details
The fresh QA harness ran with the **active save moved aside** (no `user://figulexora.cfg` present), so `SaveService` initialized with default fresh values. Verified at harness start:
- `intro_seen = false`
- `intro_lesson_page = 0`
- `crash_story_seen = false`
- `points = 0`, `correct = 0`
- `figure_cleared_count("simile") = 0` (no mission progress)

Identity/selection during the QA run: SOLO mode, survivor selected in-process (`aivan` fallback path as implemented), name `QAPlayer` entered in-process. This represents a genuinely new player state for progression flags/counters; identity is created through the normal flow steps during the run.

## 6. Actual end-to-end test steps performed
**Harness:** `tools/qa_fresh_flow.gd` / `tools/qa_fresh_flow.tscn` (`-- --qa-fresh-flow`), launched with Godot 4.7.2 console, `--path D:\FIGURIXORA --rendering-method gl_compatibility`, active save moved aside.

**Fresh state assertions:** intro/crash/page/progress/points defaults all false/zero.

**Normal startup entry:** loaded `res://scenes/splash/splash.tscn` (SplashScreen), captured launch, advanced to Home via tap/handler.

**Identity/start adventure (in-process):** Home `SoloButton` → Survivor selection → Name/Identity screen → entered `QAPlayer` and triggered solo start. **Verified:** Name/START ADVENTURE routes to **LessonsScreen** (Mini Lesson Intro), **not** WorldMapScreen.

**Six-stage Mini Lesson Introduction (in-process button/signal interaction):**
1. Page 1 appears → captured. Pressed YES/NEXT-equivalent advance.
2. Page 2 appears (Great!/journey) → captured. Pressed START/NEXT.
3. SIMILE lesson appears → captured. Pressed NEXT.
4. METAPHOR appears → captured. Pressed NEXT.
5. PERSONIFICATION appears → captured. Pressed NEXT.
6. Final introduction appears → captured. Pressed START/CONTINUE.
7. **Verified:** Main Adventure Map (`WorldMapScreen`) appears; `intro_seen=true`; `crash_story_seen` remains false. Captured.

**SKIP behavior (separate fresh segment):** reset test state, opened lessons; pressed SKIP → confirmation captured; pressed **CONTINUE INTRO** → stayed in LessonsScreen, `intro_seen` still false; pressed SKIP → **SKIP INTRO** → WorldMapScreen, `intro_seen=true`, `crash_story_seen=false`, `points=0`. Captured after confirmed skip.

**Crash Site Story (separate):** reset, set identity/`intro_seen=true`, `crash_story_seen=false`; opened world map; pressed `Marker_crash` → StoryScreen captured; pressed **YES!** → MissionMapScreen (SIMILE, `Flow.figure=="simile"`), `crash_story_seen=true`, `intro_seen` preserved. Captured.

**Abandon/resume:** reset, identity set, intro/crash false; advanced partway through lessons (incomplete intro), recorded saved page `> 0`; reloaded lessons scene (simulated relaunch/resume) → resumed to saved page. Captured.

**Returning player:** reset, set identity, `intro_seen=true`, `crash_story_seen=true`; opened world map → WorldMapScreen directly. Captured.

**Map access guard:** reset, `intro_seen=false`; loaded `world_map/world_map.tscn` → redirected to `LessonsScreen`. Verified.

**Harness result:** **`QA FRESH FLOW SUMMARY: 37 checks, 0 failed`**, exit code 0.

## 7. Screenshots and paths
Saved to `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_flow_validation/` (15 PNGs):
1. `01_fresh_app_launch.png` — Fresh app launch (splash, normal entry).
2. `02_player_identity.png` — Player identity/name screen.
3. `03_mini_lesson_page1.png` — Mini Lesson page 1 (Welcome/YES).
4. `04_mini_lesson_page2.png` — Mini Lesson page 2 (Great!/START).
5. `05_simile_lesson.png` — SIMILE illustrated lesson.
6. `06_metaphor_lesson.png` — METAPHOR illustrated lesson.
7. `07_personification_lesson.png` — PERSONIFICATION illustrated lesson.
8. `08_final_introduction.png` — Final introduction (START/SKIP context).
9. `09_main_map_after_completion.png` — Main Adventure Map after completing intro.
10. `10_skip_confirmation.png` — SKIP confirmation (CONTINUE INTRO / SKIP INTRO).
11. `11_main_map_after_confirmed_skip.png` — Main Adventure Map after confirmed SKIP.
12. `12_crash_site_story.png` — Crash Site Story (separate).
13. `13_simile_mission_map.png` — SIMILE Mission Map after Crash Site YES.
14. `14_resumed_mini_lesson.png` — Resumed Mini Lesson after abandoning/reloading.
15. `15_returning_player_main_map.png` — Returning player Main Adventure Map.

Contact sheet: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/contact_sheets/fresh_player_flow_validation_contact_sheet.png`.

## 8. Automated test totals
All run with Godot 4.7.2 headless (`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path D:\FIGURIXORA --headless ...`). Re-run after `m3_test.gd` / guard / nav stabilization updates:

| Suite | Command args | Checks | Failed | Exit |
|---|---:|---:|---:|---:|
| `qa_fresh_flow` (in-process GUI/scene interaction harness) | `res://tools/qa_fresh_flow.tscn -- --qa-fresh-flow` | 37 | 0 | 0 |
| `flow_test` | `res://tools/flow_test.tscn -- --flow-test` | 34 | 0 | 0 |
| `nav_flow_test` | `res://tools/nav_flow_test.tscn -- --nav-flow-test` | 25 | 0 | 0 |
| `nav_stabilization_test` | `res://tools/nav_stabilization_test.tscn -- --nav-stabilization-test` | 65 | 0 | 0 |
| `m3_test` (fixed for post-intro guard) | `res://tools/m3_test.tscn -- --m3-test` | 146 | 0 | 0 |
| `m4_test` | `res://tools/m4_test.tscn -- --m4-test` | 155 | 0 | 0 |

**Total (all above): 462 checks, 0 failed.**

**Warnings observed (no assertion failures):** headless runs reported ObjectDB/resource leak warnings on exit (counts varied by suite, e.g. flow 2 instances/1 resource; nav_flow 4/2; nav_stabilization 2/1; m4 11/4). Prior sessions also observed SaveService tmp rename/save warnings during heavy headless churn; no assertion failures were caused by these warnings in this milestone, and real-device storage safety is **not proven**.

## 9. GUI/manual test versus automated test distinction
- **Automated/unit+scene assertions:** `flow_test`, `nav_flow_test`, `nav_stabilization_test`, `m3_test`, `m4_test` — headless, programmatic scene/state assertions.
- **Automated in-process real-scene/button-signal interaction (from normal startup entry):** `qa_fresh_flow` loaded `splash.tscn` (normal entry), navigated real scenes, found controls, and emitted button signals / invoked screen handlers; captured viewport screenshots. **This is not physical mouse/touch/USB tap-through and not an Android device run.** No APK was built.
- **Physical/manual tap-through:** **not performed**. I do **not** claim a manual tap-through was executed.
- **Genuine raster/pixel visual comparison vs client PDF/supplied references:** **not performed** by the agent. I do **not** claim visual compliance.

## 10. Remaining failures or limitations
- No known assertion failures in the required suites after the `m3_test` guard-compatible fix and added nav stabilization checks.
- **Physical Android/touch QA not performed** (no APK, no device/USB tap-through).
- **Raster/pixel visual compliance not inspected/claimed.** Human review required against `FIGULEXORA_PLANNING/VISUAL_UPGRADE/client_reference/pdf_page_2_200dpi.png`–`pdf_page_6_200dpi.png` and supplied conversation references.
- **SaveService/headless warnings:** ObjectDB/resource leak warnings and previously observed tmp rename/save warnings during headless churn were present; no assertion failures, but not proven harmless on real Android storage.
- **Test/save coupling:** regression suites write to the real `user://` save path; original backup was restored and verified after this run, but future automated runs should use an isolated profile/save path where feasible.
- `project.godot` and `scenes/splash/splash.tscn` remain unrelated local modifications and were **not** staged/committed by this milestone.
- Unrelated `.import` noise and `FIGURIXORA_PLANNING/` typo folder (if present) were not staged.

## Definition of done (evidence-based)
A genuinely new player (fresh progression flags/counters, active save moved aside) experienced the required sequence through **automated in-process real-scene interaction from normal splash startup**: **Player Identity → Six-Stage Mini Lesson Introduction with Explorer Guide → Main Adventure Map → Crash Site Story → SIMILE Mission Map**. The Main Adventure Map was blocked before intro completion/confirmed skip (guard + QA check). Returning/completed intro did not repeat. **Original user save was backed up and restored (verified).** Physical tap-through and raster visual compliance remain unproven/unclaimed. No APK built.
