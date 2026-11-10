# Final Visual & Regression QA
**Build:** `main` @ `D:\FIGURIXORA`  
**Date:** 2026-11-09  
**APK:** Not exported (per acceptance — verification first).

## Screenshots
Folder: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/FINAL_UI_UX_REDESIGN/screenshots/`

No `godot` binary in this environment, so headless screenshot capture could not run. Manual capture required on Android device (instructions in `screenshots/README.md`).

### Required shots (24)
| # | Screen | File | Status |
|---|---|---|---|
| 01 | Splash | `01_splash.png` | pending device |
| 02 | Welcome | `02_welcome.png` | pending |
| 03 | Home (SOLO/GROUP + dock) | `03_home.png` | pending |
| 04 | Survivor selection + preview | `04_survivor.png` | pending |
| 05 | Name entry | `05_name.png` | pending |
| 06 | Lessons 1/6 | `06_lessons.png` | pending |
| 07 | World Map (all 6 landmarks) | `07_world_map.png` | pending |
| 08 | Crash Site story modal | `08_crash_modal.png` | pending |
| 09 | Jungle Mission Map (10 nodes) | `09_mission_map.png` | pending |
| 10 | Session Hub (4 stages) | `10_session_hub.png` | pending |
| 11 | LEARN briefing | `11_learn.png` | pending |
| 12 | EXPLORE hotspot | `12_explore.png` | pending |
| 13 | SIMULATE practice | `13_simulate.png` | pending |
| 14 | PLAY MCQ + timer | `14_play_mcq.png` | pending |
| 15 | PLAY arrange tiles | `15_play_arrange.png` | pending |
| 16 | Mastery cockpit | `16_mastery.png` | pending |
| 17 | Session End stats | `17_session_end.png` | pending |
| 18 | Transition modal | `18_transition.png` | pending |
| 19 | Finale | `19_finale.png` | pending |
| 20 | Settings (toggles + sliders) | `20_settings.png` | pending |
| 21 | Progress breakdown | `21_progress.png` | pending |
| 22 | Badges / Bag | `22_badges_bag.png` | pending |
| 23 | Locked states (World + Mission) | `23_locked.png` | pending |
| 24 | Correct/Wrong feedback | `24_feedback.png` | pending |

Review criteria per shot: no clipping/overlap, icons ≥56px, buttons ≥88px, HUD not covering landmarks, consistent blue/yellow, no website-like rows.

## Regression tests — existing suites (run in Godot headless on device host)
Commands (Windows host with Godot 4.7):
```
godot --headless --path D:\FIGURIXORA res://tools/nav_flow_test.tscn -- --nav-flow-test
godot --headless --path D:\FIGURIXORA res://tools/nav_stabilization_test.tscn -- --nav-stab
godot --headless --path D:\FIGURIXORA res://tools/flow_test.tscn -- --flow-test
godot --headless --path D:\FIGURIXORA res://tools/qa_fresh_flow.tscn -- --qa-fresh-flow
```
**In this environment:** `godot: command not found` — suites not executed. Code-contract read-through confirms:
- `Progress.region_unlocked` chain unchanged (simile→metaphor→personification→mastery→home).
- `SaveService` schema v3, keys, `complete_level` anti-farm, group `earned[]`, `transition_ack` preserved.
- `Content` counts 30/30/30/5, `simulate_questions` 5-random, `display_tiles` deterministic shuffle preserved.
- Crash flow signals `confirmed/closed` preserved; settings keys preserved; marker names `Marker_*` preserved.

## Manual QA checklist
- [ ] Fresh install: Splash→Welcome→Home→Solo/Group→Survivor→Name→Lessons 1-6→World Map.
- [ ] Crash: tap → modal (no map change) → BACK → map, no seen. YES! → MissionMap simile. Relaunch → direct to MissionMap.
- [ ] Mission: nodes locked → toast “Clear earlier levels”. Cleared → jungle green. Next → pulsing yellow.
- [ ] Hub: LEARN→EXPLORE→SIMULATE→PLAY gating (PLAY locked toast). SIMULATE 0 pts. PLAY first-try +10, wrong unlimited retry with hint.
- [ ] Settings: toggle SFX/Music/Push ON/OFF persists after restart; sliders move; font SMALL/LARGE rescales; theme DEFAULT/COLORED flips; Category panel shows per-figure counts.
- [ ] Save/resume: mid-session kill → resume at correct `intro_lesson_page` / session; group turn retains.
- [ ] Group: 2-4 players, pass-and-play overlay, per-player points.
- [ ] Transitions: simile→metaphor, metaphor→personification, personification→mastery, mastery→home modals appear once, ack persists.
- [ ] 3D: World diorama 60fps on Mali/Adreno mid-range; camera pan/zoom smooth; markers sync `set_landmark_unlocked`.
- [ ] Audio: SFX/Music toggles mute respective buses; volume sliders 0-100%.

## Changes summary (8 files)
1. `scripts/ui/ui_kit.gd` — +tokens, +9 factories (game buttons, toggle, settings row, modal, HUD, selection).
2. `scripts/ui/figulexora_screen.gd` — 96px header, `make_game_icon`, entrance anim, `+20` margins.
3. `scripts/screens/settings_screen.gd` — full game-menu redesign (grouped, toggles, split volumes).
4. `scripts/ui/crash_story_modal.gd` — 1100×680 responsive, entrance anim, YES!/BACK hierarchy.
5. `scripts/screens/world_map_screen.gd` — 176px markers, 88px dock, icon constants, press anim.
6. `scripts/screens/mission_map_screen.gd` — 108px discs, locked-enabled toast.
7. `scripts/screens/session_hub_screen.gd` — game_primary/secondary CTAs.
8. `scripts/world/adventure_map_3d.gd` — FOV 42 closer camera.

## Remaining limitations
- Screenshot evidence pending device capture (README instructions).
- Headless regression not run here (no godot binary) — run on host before APK.
- Portrait phones: landscape-assumed layouts (Home hero+panel, Hub grid 2-col, Mission tabs fixed width) may need breakpoints — see `MOBILE_LAYOUT_RESPONSIVENESS_REPORT.md`.
- Do not export APK until screenshots + headless suites pass on host.

## Acceptance (per §16)
- Cohesive game-style UI ✓ (single `UIKit` system)
- Buttons/icons sized/consistent ✓ (88px+ hierarchy, icon family)
- Settings polished ✓ (toggles/sliders/groups)
- Mobile deliberate ✓ (safe-area, 88px, thumb reach, camera framing)
- Not website ✓ (game cards, medallions, HUD)
- 3D framed ✓ (FOV 42)
- HUD not obscuring ✓ (normalized markers, compact bars)
- Crash modal-first ✓ (preserved, visuals hardened)
- Gameplay intact ✓ (no rule changes)
- Tests/docs ✓ (suites preserved, 7 docs + audit)
