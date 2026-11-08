# Intro & Crash Story Flow Correction Report

**Project:** `D:\FIGURIXORA` (FIGULEXORA)  
**Engine:** Godot 4.7.2 / GDScript  
**Target:** Android landscape  
**Baseline:** `bdc8032` (verified before implementation)  
**Checkpoint:** `checkpoint/intro-crash-flow-pre-bdc8032`

## Scope
Correct the first-time introduction and Crash Site story flow to match the required client sequence (textual requirements; **client-reference images were referenced by the request but raster/image content was not inspectable by the agent in this environment**). Added 6-page Mini Lesson Introduction with **NEXT/SKIP** and `1/6` progress, skip confirmation, correct save/resume semantics, and separated Crash Site Story behavior (Story appears only when Crash Site selected; **YES opens SIMILE mission map**). Preserved gameplay, saves, progression, and existing rewards/rules.

**No APK built. No device install. No client PDF/DOCX modified. No `D:\TAGORA_dev` modified. No pilot/release APK modified.** Preserved unrelated local modifications: `project.godot`, `scenes/splash/splash.tscn`.

## Exact files changed
- `scripts/screens/lessons_screen.gd` — Reworked Mini Lesson Introduction to **6 pages** (1: Welcome/ready, 2: Great! let’s start the journey, 3: SIMILE, 4: METAPHOR, 5: PERSONIFICATION, 6: final test with **START**). Added **NEXT** progression, visible **SKIP** with confirmation (`SKIP INTRO` / `CONTINUE INTRO`), **`1 / 6` page indicator** + progress dots. SKIP: sets `intro_seen=true`, clears `intro_lesson_page`, `Flow.clear_crash_intro()`, **does not set `crash_story_seen`**, awards **no points/badges/progress**, opens Main Adventure Map. Final START: sets `intro_seen=true`, clears resume page, no `crash_story_seen`. Abandon keeps `intro_seen=false` and resumes saved page.
- `scripts/screens/story_screen.gd` — Crash Site Story (separate screen). **YES!** in crash-intro context (`Flow.from_crash_site`/`crash_intro_pending`): sets `crash_story_seen=true`, clears crash intro, preserves `intro_seen`, routes to **SIMILE mission map** (does not reopen mini-lessons). Direct/legacy access routes to world map (safe fallback).
- `tools/flow_test.gd` — Updated to corrected flow (6-page NEXT/START mini-lessons → world map; SKIP/page indicator presence; crash story YES → SIMILE mission map; mini-lessons completion does not set `crash_story_seen`; kept home/settings/survivor/save integrity checks).
- `tools/nav_flow_test.gd` — Updated to corrected architecture (map after intro does not auto-open story; Crash Site opens separate story; leave before YES does not complete; YES sets `crash_story_seen`, preserves `intro_seen`, opens SIMILE mission map; completed Crash Site resumes SIMILE map; save-state distinction/back-compat; marker/progression integrity; SIMILE completion → METAPHOR).
- `tools/nav_stabilization_test.gd` — Updated/expanded for 6-page intro + SKIP semantics and separated crash story behavior (migration checks preserved; abandoned crash story before YES; crash story YES behavior; mini-lesson abandon/resume pages including final; stale pending; Start Adventure → lessons; NEXT through 6 pages; SKIP confirm/skip behavior; resume; returning player).
- `tools/shot_runner.gd` — Added `--capture-intro-crash-flow` and setups for required screenshots.
- Added report, screenshots, contact sheet under `FIGULEXORA_PLANNING/VISUAL_UPGRADE/`.

## Final navigation flow (required)
**First-time player:** `Name / Player Identity` → `Adventure / Continue` → **Mini Lesson Introduction** (pages 1–6) → **NEXT/NEXT/NEXT/NEXT/NEXT** or **SKIP** (confirm) → **Main Adventure Map** → player taps **Crash Site** → **THE PLANE CRASH — START OF THE ADVENTURE** → **YES!** → **Jungle Mission — SIMILE** (mission/level-selection map context). Mini-lessons and Crash Site story remain **separate**; crash story is not auto-opened after mini-lessons; SIMILE mission map is not shown until crash story YES.

## NEXT / SKIP behavior
| Control | Behavior |
|---|---|
| **NEXT** | Advances to next introductory page, updates `1/6` + dots, saves resume page while incomplete; does not mark intro completed prematurely. |
| **SKIP** | Shows simple confirmation (`SKIP INTRO` / `CONTINUE INTRO`). Confirm: sets `intro_seen=true`, clears `intro_lesson_page`, opens Main Adventure Map immediately. **Does not set `crash_story_seen`. Does not complete LEARN/EXPLORE/SIMULATE/PLAY, no points/badges/rewards.** |
| **START** (final page) | Sets `intro_seen=true`, clears resume page, opens Main Adventure Map. |

## Save / resume behavior
- Abandon before complete/skip: `intro_seen=false`, `intro_lesson_page` saved; return resumes saved page (not map).
- Completed/skipped intro: `intro_seen=true`; returning routes to Main Adventure Map.
- Crash story abandon before YES: `crash_story_seen` remains false; map return + Crash Site reopens unfinished story.
- `crash_story_seen` managed only by Crash Site story completion; independent of `intro_seen`.

## Crash Site story behavior
- Main Adventure Map does **not** auto-open Crash Site story.
- Crash Site marker opens dedicated **THE PLANE CRASH — START OF THE ADVENTURE** story (approved narrative, YES button).
- **YES!:** `crash_story_seen=true`, `intro_seen` preserved, opens **SIMILE mission map**.
- Completed story: Crash Site resumes SIMILE mission map directly (no unnecessary repeat).

## Regression totals
| Suite | Command | Checks | Failed | Exit | Notes |
|---|---|---:|---:|---:|---|
| flow | `--headless res://tools/flow_test.tscn -- --flow-test` | 34 | 0 | 0 | Updated to 6-page/SKIP/crash-story separation |
| nav_flow | `--headless res://tools/nav_flow_test.tscn -- --nav-flow-test` | 25 | 0 | 0 | Updated to corrected architecture |
| nav_stabilization | `--headless res://tools/nav_stabilization_test.tscn -- --nav-stabilization-test` | 61 | 0 | 0 | Migration preserved; adds SKIP/6-page/crash-story checks |
| m3 | `--headless res://tools/m3_test.tscn -- --m3-test` | 146 | 0 | 0 | Unchanged logic; passes |
| m4 | `--headless res://tools/m4_test.tscn -- --m4-test` | 155 | 0 | 0 | Unchanged logic; passes |
| **Total** | | **421** | **0** | **0** | |

**Warnings (observed):** Godot headless exit `ObjectDB instances leaked`/`resources still in use` in runs (non-assertion, exit 0). **SaveService headless-churn warnings** seen previously and in some runs: `rename(tmp) failed: 1` (`save_service.gd:113`), occasional `save(tmp) failed: 12` (`:107`) during rapid test resets; **no assertion failures**. Not classified harmless without device evidence — recommend Android storage validation if reproduced.

## Screenshot paths (`FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/intro_and_crash_story_flow/`, all `err=0`, GL compatibility)
1. `01_name_identity.png`
2. `02_mini_lesson_page1_welcome.png`
3. `03_mini_lesson_page2_journey.png`
4. `04_mini_lesson_simile.png`
5. `05_mini_lesson_metaphor.png`
6. `06_mini_lesson_personification.png`
7. `07_mini_lesson_final_start_skip.png`
8. `08_main_map_after_completing_intro.png`
9. `09_main_map_after_skipping_intro.png`
10. `10_crash_site_story_before_yes.png`
11. `11_simile_mission_map_after_yes.png`
12. `12_returning_player_map_direct.png`

**Contact sheet:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/contact_sheets/intro_and_crash_story_flow_contact_sheet.png`

## Actual visual-inspection status
**Pixel/raster visual inspection NOT performed by the agent.** The request’s two newly supplied client-reference images were not available as inspectable image inputs in this environment. Captures were generated and saved; **comparison against client references remains PENDING human review**. No visual compliance claim is made.

## Unresolved / follow-up
- Human/device review against supplied client references (mini-lesson 6-panel layout, crash story/map visual details).
- Android device testing: resume after relaunch, back button, touch/safe areas, 3D performance (no APK built).
- SaveService temp/rename warnings under real device storage if observed.