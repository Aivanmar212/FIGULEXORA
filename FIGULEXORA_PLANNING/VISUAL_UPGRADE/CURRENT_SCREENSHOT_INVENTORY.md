# CURRENT_SCREENSHOT_INVENTORY

**Date:** 2026-11-08  
**Capture tool:** `tools/shot_runner.tscn` via `Godot_v4.7.2-stable_win64.exe` (GUI, non-headless; Vulkan Mobile)  
**Command:** `Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-current-app`  
**Output folder:** `D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\current_app_screens\`  
**Safety:** All captures use QA-safe setups (`SaveService.reset_for_testing()` in shot runner). **No production saves modified.**  
**State:** Post P0–P4 implementation (SIMULATE 5 random/level-type, PLAY unlimited retries with hint, How to Play 7 steps+tagline, Settings Push local-only). Regression baseline 433/433 at time of capture context.  
**Verification:** 31/31 files saved with `err=0`. **Pixel-level visual inspection of PNG contents was NOT performed by the agent** (images captured by running app; human review recommended).

## Coverage (all 24 requested screens + relevant states)

| # | Requested screen | File(s) | Scene | Setup/state | Notes / interaction state |
|---:|---|---|---|---|---|
| 1 | Splash / Logo | `01_splash_logo.png` | `res://scenes/splash/splash.tscn` | default | Initial splash state (OK/tap affordance per code) |
| 2 | Home | `02_home.png` | `res://scenes/home/home.tscn` | `mid` (QA profile, intro seen context) | Returning-profile home state with navigation CTAs |
| 3 | Settings | `03_settings.png` | `res://scenes/settings/settings.tscn` | `mid` | Includes Push row (local-only) added P2 |
| 4 | Solo / Group selection | `04_solo_group_selection_home.png` | `res://scenes/home/home.tscn` | `new_home` (fresh profile) | Home SOLO/GROUP entry state |
| 5 | Character selection | `05a_character_selection_solo.png`, `05b_character_selection_group.png` | `res://scenes/survivor/survivor.tscn` | `solo_select`, `group_select` | Solo and group contexts (8 survivors) |
| 6 | Player naming | `06_player_naming.png` | `res://scenes/name/name.tscn` | `new_identity` | Name entry state |
| 7 | How to Play | `07_how_to_play.png` | `res://scenes/how_to/how_to.tscn` | `mid` | 7 steps + tagline (P1) |
| 8 | My Badges | `08_my_badges.png` | `res://scenes/badges/badges.tscn` | `mid` | Badge display state |
| 9 | My Progress | `09_my_progress.png` | `res://scenes/progress/progress.tscn` | `mid` | Progress state from QA mid profile |
| 10 | Explorer Bag | `10_explorer_bag.png` | `res://scenes/bag/bag.tscn` | `mid` | Bag state from QA mid profile |
| 11 | Introductory story screens | `11a_intro_story_lesson_p1.png`–`11f_intro_story_lesson_final.png` | `res://scenes/lessons/lessons.tscn` | `new_lessons`, lesson pages 0–5 | Multi-page intro/lesson flow states |
| 12 | Crash story | `12_crash_story.png` | `res://scenes/story/story.tscn` | `nav_crash_story` | Crash story state before YES flow continues |
| 13 | World Map | `13_world_map.png` | `res://scenes/world_map/world_map.tscn` | `nav_map` | Main adventure map |
| 14 | Simile adventure map | `14_simile_adventure_map.png` | `res://scenes/mission_map/mission_map.tscn` | `nav_simile_map` | Simile/Jungle mission map |
| 15 | Metaphor adventure map | `15_metaphor_adventure_map.png` | `res://scenes/mission_map/mission_map.tscn` | `nav_metaphor_map` | Metaphor/River mission map |
| 16 | Personification adventure map | `16_personification_adventure_map.png` | `res://scenes/mission_map/mission_map.tscn` | `nav_personification_map` | Personification/Repair mission map |
| 17 | Session Hub | `17_session_hub.png` | `res://scenes/session_hub/session_hub.tscn` | `mid`, session 1 | Session hub state |
| 18 | LEARN | `18_learn.png` | `res://scenes/learn/learn.tscn` | `mid`, session 1 | Learn screen |
| 19 | EXPLORE | `19_explore.png` | `res://scenes/explore/explore.tscn` | `play_ready`, session 1 | Explore initial state |
| 20 | SIMULATE | `20_simulate.png` | `res://scenes/simulate/simulate.tscn` | `play_ready`, session 1 | Simulate initial state (now 5-question DOCX behavior in logic) |
| 21 | PLAY | `21_play.png` | `res://scenes/play/play.tscn` | `play_ready`, session 1 | Play initial state (unlimited retries with hint; hearts HUD non-blocking visual) |
| 22 | Results and completion screens | `22a_results_completion_simile.png`, `22b_results_completion_metaphor.png` | `res://scenes/session_end/session_end.tscn` | `nav_simile_complete`, `nav_metaphor_complete` | Session completion/result states |
| 23 | Mastery | `23_mastery.png` | `res://scenes/mastery/mastery.tscn` | `mastery_ready` | Mastery state |
| 24 | Finale | `24_finale.png` | `res://scenes/finale/finale.tscn` | `finale_ready` | Finale state |

## Not fully captured / requires human review
- **Interactive runtime states not exhaustively captured:** hover/pressed/disabled button states, SIMULATE/PLAY feedback overlays (correct/wrong/hint/timeout) during live interaction, EXPLORE hotspot interaction/completion panel, group pass-and-play overlays, keyboard overlap on Android during naming, dialogs/modals in all contexts.
- **Visual fidelity:** Agent cannot confirm pixel-level appearance; human should review captures against `pdf_pages/page_01-08.png`.
- **Physical Android portrait:** No device capture performed; desktop GUI capture at project viewport settings only.

## File list
All files in `current_app_screens/`: `01_splash_logo.png`, `02_home.png`, `03_settings.png`, `04_solo_group_selection_home.png`, `05a_character_selection_solo.png`, `05b_character_selection_group.png`, `06_player_naming.png`, `07_how_to_play.png`, `08_my_badges.png`, `09_my_progress.png`, `10_explorer_bag.png`, `11a`–`11f` intro lesson pages, `12_crash_story.png`, `13_world_map.png`, `14_simile_adventure_map.png`, `15_metaphor_adventure_map.png`, `16_personification_adventure_map.png`, `17_session_hub.png`, `18_learn.png`, `19_explore.png`, `20_simulate.png`, `21_play.png`, `22a_results_completion_simile.png`, `22b_results_completion_metaphor.png`, `23_mastery.png`, `24_finale.png`.
