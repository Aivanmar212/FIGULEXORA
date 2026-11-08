# Fresh Player GUI QA Report

## 1. Starting and ending commits
- **Starting commit (verified):** `3d819ab` — `fix(flow): guard world map pre-intro, add fresh QA validation` (`main`).
- **Ending commit:** recorded by the git commit for this milestone (isolated QA save profile, GUI QA harness/screenshots, camera-stage error fix, and this report). See `git log -1` after commit.

## 2. Files changed (this milestone)
- `scripts/services/save_service.gd` — isolated QA save profile support.
- `scripts/ui/character_stage_3d.gd` — safe camera look-at (`look_at_from_position`) to avoid “node not inside tree” error during survivor-stage setup; no navigation/gameplay logic change.
- `tools/qa_fresh_flow.gd` — GUI QA harness updated to use isolated QA profile, visible-desktop-window run path, milestone screenshot set, stronger lesson-page checks, and simulated relaunch resume verification.
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_gui_qa/*.png` (16) — visible GUI QA captures.
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/contact_sheets/fresh_player_gui_qa_contact_sheet.png`.
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/FRESH_PLAYER_GUI_QA_REPORT.md` (this report).

**Preserved (not modified/overwritten):** `project.godot`, `scenes/splash/splash.tscn` local modifications; original production save; client PDF/DOCX; `D:\TAGORA_dev`; existing releases/pilot APKs; working navigation not rewritten (only `character_stage_3d.gd` got a minimal safe rendering fix).

## 3. QA profile implementation (isolated, production save untouched)
Implemented in `SaveService` as an explicit QA-only launch argument mechanism:

- **QA profile arg:** `--qa-fresh-profile` (detected from `OS.get_cmdline_user_args()` / `OS.get_cmdline_args()`).
- **Optional fresh reset (QA only):** `--qa-fresh-reset` — when used with `--qa-fresh-profile`, starts from defaults without loading an existing QA save file, then flushes defaults to the QA save. **Never resets production.**
- **QA save file:** `user://figulexora_qa_fresh.cfg` (resolved: `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora_qa_fresh.cfg`).
- **QA backup file:** `user://figulexora_qa_fresh.v1.bak.cfg`.
- **Production save remains:** `user://figulexora.cfg` (`%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.cfg`) for normal launches.
- **Fresh QA profile initialization (defaults / reset):** `intro_seen=false`, `intro_lesson_page=0`, `crash_story_seen=false`, `story_complete=false`, zero points/progress counters, no levels/sessions/badges/group progress (`reset_for_testing`/defaults semantics).
- **No production-facing reset button added.**

### Launch modes (documented)
**Normal mode (production save):**
```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path D:\FIGURIXORA --rendering-method gl_compatibility
```
(or launch the project normally without QA args)

**Fresh GUI QA mode (isolated QA save, fresh start, visible desktop window):**
```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path D:\FIGURIXORA --rendering-method gl_compatibility res://tools/qa_fresh_flow.tscn -- --qa-fresh-profile --qa-fresh-reset --qa-fresh-flow
```
Omit `--headless` for a visible Godot desktop window. Do **not** pass QA args for normal play.

**QA mode preserving existing QA save (for resume/relaunch checks):**
```powershell
... -- --qa-fresh-profile --qa-fresh-flow
```
(no `--qa-fresh-reset`)

## 4. Actual visible GUI test steps (executed)
Executed in a **visible Godot desktop window** (non-headless, `gl_compatibility`) using the isolated QA profile (`--qa-fresh-profile --qa-fresh-reset --qa-fresh-flow`). Interaction was automated in-process real-scene/button-signal driving with viewport screenshots captured during the same run.

1. **Splash screen** loaded (`SplashScreen`) — captured `01_splash.png`.
2. Advanced to **Home screen** — captured `02_home.png`.
3. Selected **SOLO**.
4. **Character/survivor selection** appeared (`SurvivorScreen`) — captured `03_character_selection.png`; selected survivor in-process.
5. **Player name entry** appeared (`NameScreen`) — captured `04_player_name_entry.png`; entered `QAPlayer`.
6. Pressed **Start Adventure**.
7. **Critical acceptance:** **Mini Lesson Introduction appeared immediately** (`LessonsScreen`), **not** Main Adventure Map — captured `05_mini_lesson_1_welcome.png`.

### Six illustrated introduction stages (programmatic + captured)
All stages verified on `LessonsScreen` with SKIP visible, expected NEXT/START/YES control visible, expected progress indicator (`PageIndicator` 1/6–6/6), explorer guide node visible in scene (pixel appearance not inspected by agent), and readable approved-content text checks where applicable:
1. **Welcome Explorer / Are you ready?** — `1 / 6`, `YES`, welcome/ready/survivors text present. `05_mini_lesson_1_welcome.png`.
2. **Great! Let's start the journey.** — `2 / 6`, `START`, journey/home text present. `06_mini_lesson_2_great.png`.
3. **SIMILE lesson** — `3 / 6`, `NEXT`, SIMILE content present. `07_mini_lesson_3_simile.png`.
4. **METAPHOR lesson** — `4 / 6`, `NEXT`, METAPHOR content present. `08_mini_lesson_4_metaphor.png`.
5. **PERSONIFICATION lesson** — `5 / 6`, `NEXT`, PERSONIFICATION content present. `09_mini_lesson_5_personification.png`.
6. **Final introduction / Start Adventure** — `6 / 6`, `START`, summary/test/knowledge text present. `10_mini_lesson_6_final.png`.

**SKIP (isolated QA segment):** SKIP opened confirmation (`SKIP INTRO` / `CONTINUE INTRO`) — `14_skip_confirmation.png`; **CONTINUE INTRO** returned to lesson with `intro_seen` unchanged; **SKIP INTRO** completed only introductory presentation, opened Main Adventure Map, set `intro_seen=true`, reset `intro_lesson_page=0`, granted **no points/counters/rewards** (`points=0`, `correct=0`), did not change `crash_story_seen`.

### Transition after final START
Final START from stage 6: `intro_seen=true`, `intro_lesson_page=0`, `crash_story_seen=false`/unchanged, **Main Adventure Map** appeared, **no automatic Crash Site Story** — `11_main_adventure_map_after_intro.png`.

### Manual Crash Site
Selected Crash Site marker on map: dedicated **Crash Site Story** appeared — `12_crash_site_story.png`; pressed **YES!** → **SIMILE Mission Map** (`MissionMapScreen`, `Flow.figure==simile`), `crash_story_seen=true` — `13_simile_mission_map.png`. Returning to map did not reopen mini lessons.

### Abandon and resume (isolated QA profile)
Advanced halfway through intro, left incomplete (`intro_seen=false`), `intro_lesson_page` saved (`2`) — `15_abandon_mid_intro.png`. Reloaded QA save state (simulated relaunch read of persisted QA file) and reopened lessons: **correct saved lesson page resumed** (`2`), incomplete intro did not expose map; direct world-map load redirected to lessons while incomplete — `16_resumed_saved_page.png`. After completing intro, map accessible and intro not repeated unnecessarily. (True multi-process relaunch with same QA profile and no reset is supported by persisted `figulexora_qa_fresh.cfg`; harness also performed an in-process persisted-state reload to verify.)

## 5. Screenshots and paths
Directory: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_gui_qa/`
1. `01_splash.png`
2. `02_home.png`
3. `03_character_selection.png`
4. `04_player_name_entry.png`
5. `05_mini_lesson_1_welcome.png`
6. `06_mini_lesson_2_great.png`
7. `07_mini_lesson_3_simile.png`
8. `08_mini_lesson_4_metaphor.png`
9. `09_mini_lesson_5_personification.png`
10. `10_mini_lesson_6_final.png`
11. `11_main_adventure_map_after_intro.png`
12. `12_crash_site_story.png`
13. `13_simile_mission_map.png`
14. `14_skip_confirmation.png`
15. `15_abandon_mid_intro.png`
16. `16_resumed_saved_page.png`

Contact sheet: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/contact_sheets/fresh_player_gui_qa_contact_sheet.png`

## 6. Test counts, failures, and exit codes
Godot 4.7.2 console (`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path D:\FIGURIXORA ...`). Regression suites run with `--qa-fresh-profile --qa-fresh-reset` for isolation (production save untouched):

| Suite | Mode | Checks | Failed | Exit |
|---|---|---:|---:|---:|
| `flow_test` `-- --flow-test` | headless, QA profile | 34 | 0 | 0 |
| `nav_flow_test` `-- --nav-flow-test` | headless, QA profile | 25 | 0 | 0 |
| `nav_stabilization_test` `-- --nav-stabilization-test` | headless, QA profile | 65 | 0 | 0 |
| `m3_test` `-- --m3-test` | headless, QA profile | 146 | 0 | 0 |
| `m4_test` `-- --m4-test` | headless, QA profile | 155 | 0 | 0 |
| `qa_fresh_flow` `-- --qa-fresh-profile --qa-fresh-reset --qa-fresh-flow` | **visible desktop window**, gl_compatibility | 75 | 0 | 0 |
| `qa_fresh_flow` (suite rerun) | headless, QA profile | 75 | 0 | 0 |
| **Total (unique suite runs counted once for qa_fresh_flow: 6 suites)** | | **500** | **0** | — |

**Warnings:** `SaveService: save(tmp) failed: 12` / `rename(tmp) failed: 1` appeared during rapid headless QA-profile suite churn (no assertion failures). This is a save I/O stability warning to monitor; it did not break current suite assertions but is **not proven harmless** on real Android/storage under contention. The earlier `character_stage_3d` “node not inside tree/look_at” error was addressed by a minimal `look_at_from_position` fix.

## 7. Original production save integrity verification
Baseline (before GUI QA run): `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.cfg` SHA-256 `E329228B6D6DB0C0147DED379311AC0EB539364FF1301DF104ECDD6164EA014E`, size 387 bytes, time `2026-11-08T12:03:54.6536383+08:00`.

Post-QA (after visible GUI QA + all regression suites with `--qa-fresh-profile --qa-fresh-reset`): **same hash/size/timestamp — UNCHANGED.** Production save was not overwritten by QA.

## 8. Visual differences and unresolved issues (honest)
**Not inspected as pixels by agent (cannot claim visual compliance):**
- Explorer guide placement, art fidelity, and consistency vs client references (PDF p4–6 / supplied Mini Lesson/Main Game reference images in conversation).
- Illustrated background/lesson card composition quality, typography rendering details, button appearance polish, landscape safe-area/cutout behavior on physical devices, and transition smoothness/animation feel.
- Actual screenshot image contents were captured, but the agent did not perform genuine raster/pixel comparison. **Visual compliance is not claimed.**

**Programmatically verified in GUI run:** lessons reached before map after identity; 6 stages advanced with expected button/progress labels and content keywords; explorer guide node present/visible in scene tree; SKIP confirmation/behavior; crash story separation; map/mission transitions.

**Unresolved/limitations:**
- Save tmp/rename warnings (ERR 12/1) under rapid headless QA-profile churn — no assertion failures, but needs device/storage validation.
- Abandon/resume “relaunch” included persisted QA-file reload + in-process verification; multi-process app relaunch path supported by persisted QA save but not physically demonstrated on Android.
- No APK built/installed; no physical touch/USB GUI QA.

## 9. Remaining defects
No reproducible gameplay/flow/navigation assertion failures found by the executed suites or GUI QA harness. Known risks are limited to save I/O warnings under churn and unverified pixel-level visual compliance.
