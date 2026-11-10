# FIGURIXORA — Master Transformation Stage 1 Inventory (working WIP)
**Date:** 2026-11-09 (session pass)  
**Branch/state:** dirty working tree with substantial uncommitted WIP (do not reset/clean).  
**Godot:** 4.7.2 stable. Project `D:\FIGURIXORA`. Android primary: 1920×1080 `canvas_items/expand`, `handheld/orientation=0`, mobile renderer.

## 1) Audit summary
- Active `res://scripts|scenes|project.godot` have **no references** to `PHASE_6_2_HERO_HOST/corrected_20261109` or `backup_20261109` (planning copies do not shadow runtime).
- `.godot/global_script_class_cache.cfg` corrected earlier; `.godot/uid_cache.bin` removed for regeneration. `.godot/` is gitignored. Stale backtraces from cached state are a residual risk — clear `.godot` cache if import/class issues recur.
- Baseline regressions previously verified 512/512; **re-verified this pass** (sequential, headless): `flow_test` 34/0, `nav_flow_test` 49/0, `nav_stabilization_test` 120/0, `m3_test` 146/0, `m4_test` 163/0 = **512/0**.

## 2) Screen inventory (25 scripts / scene dirs)
| Screen script | Scene dir | Status (honest) | Notes / contracts to preserve |
|---|---|---|---|
| `splash_screen.gd` | `scenes/splash` | **Implemented, visual review pending** | Portrait intro; tap/OK/Enter + 3s auto-advance; `_go_next` idempotent; dest Welcome. Fixed mojibake text this pass. |
| `welcome_screen.gd` | `scenes/welcome` | **Implemented, visual review pending** | Phase 7.1 redesign: `WelcomeHero/StartButton/ContinueButton/WelcomeCard/TopicTiles/WelcomeActions`, routing semantics. |
| `name_screen.gd` | `scenes/name` | Partial/outdated review needed | Identity flow; preserve validation/save. |
| `survivor_screen.gd` | `scenes/survivor` | Partial/outdated review needed | Character selection contracts. |
| `home_screen.gd` | `scenes/home` | **Partial (WIP premium hub)** | Must preserve `SoloButton GroupButton ContinueButton SettingsButton HowToButton BadgesButton ProgressButton BagButton` + `Flow/SaveService`. |
| `world_map_screen.gd` | `scenes/world_map` | **Partial/critical (WIP)** | Crash modal/flow fixed; 3D presentation/camera/markers need full visual QA. |
| `story_screen.gd` | `scenes/story` | **Implemented, visual review pending** | Phase 7 cinematic; routing/save/copy preserved. |
| `story_intro_screen.gd` | `scenes/story` | **Implemented, visual review pending** | Data-driven; `Flow` route/flags preserved. |
| `lessons_screen.gd` | `scenes/lessons` | Partial/outdated review needed | Mini-lesson flow; approved content/sequence unchanged. |
| `mini_lesson_screen.gd` | `scenes/learn`? | Partial/outdated review needed | Educational presentation; preserve content. |
| `mission_map_screen.gd` | `scenes/mission_map` | Partial/outdated review needed | Level selection/locks (10 sessions) preserved. |
| `session_hub_screen.gd` | `scenes/session_hub` | Partial/outdated review needed | Learn/Explore/Simulate/Play routing. |
| `learn_screen.gd` | `scenes/learn` | Partial/outdated review needed | |
| `explore_screen.gd` | `scenes/explore` | Partial/outdated review needed | |
| `simulate_screen.gd` | `scenes/simulate` | Partial/outdated review needed | |
| `play_screen.gd` | `scenes/play` | Partial (mechanics-sensitive) | **Preserve scoring/lives/timers/feedback/question logic exactly.** |
| `session_end_screen.gd` | `scenes/session_end` | Partial/outdated review needed | |
| `mastery_screen.gd` | `scenes/mastery` | Partial/outdated review needed | |
| `finale_screen.gd` | `scenes/finale` | Partial/outdated review needed | |
| `progress_screen.gd` | `scenes/progress` | Partial/outdated review needed | |
| `badges_screen.gd` | `scenes/badges` | Partial/outdated review needed | |
| `bag_screen.gd` | `scenes/bag` | Partial/outdated review needed | |
| `how_to_screen.gd` | `scenes/how_to` | Partial/functional | Uses `UIKit` cards; visual polish pending. |
| `settings_screen.gd` | `scenes/settings` | **Partial (functional)** | Fixed mojibake headers this pass; preserves `SaveService` keys/audio/UI apply/category panel. |
| `world_screen.gd` | `scenes/world` | Review needed | Relationship to world_map/adventure map. |

## 3) Key systems / hybrid 2D+3D
- `scripts/world/adventure_map_3d.gd` (large WIP), `scripts/world/diorama.gd`, `scripts/world/world_director.gd`/map camera/marker systems as present — require careful, measured 3D upgrades (terrain/landmarks/lighting/LOD/perf) without breaking 10-session lock chain.
- `scripts/ui/character_stage_3d.gd` + `ui_kit.gd` factories — hero/guide framing improved; full UIKit consolidation pending (incremental, preserve public APIs).
- `scripts/ui/question_card.gd`, `play_screen.gd` — mechanics-sensitive; UI-only visual changes must not alter assessment/scoring.

## 4) Camera/layout/perf risks
- Portrait intro vs landscape gameplay transitions (project orientation/safe areas) — **implemented/partially captured, device testing pending**.
- 3D SubViewports/terrain/vegetation/lighting/shadows on Android — **not profiled on device**; needs Godot profiler/emulator.
- Large `ui_kit.gd`/`adventure_map_3d.gd` WIP — risk of regressions; change incrementally and test after each batch.

## 5) Highest-priority next increments (safe)
1. Visual QA of Phase 7/7.1 PNGs; fix only confirmed defects (clipping, readability, focal point).
2. Stage 2: consolidate button/card/panel/dialog tokens in `UIKit` factories; apply to settings/how_to/progress/badges/bag/session_end/mastery/finale/name/survivor without contract breaks.
3. Stage 5–6: targeted Crash Site + adventure map 3D polish (measured), preserve locks/routing.
4. Stage 7–9: story/mini-lesson/gameplay presentation, **content and mechanics preserved**.
5. Stage 12–13: Android emulator/device + perf profiling; Stage 14 full GUI/interaction regression.

## 6) Safety
No `git reset/clean`, no production save modification (use `--qa-fresh-profile`), no external APIs, no placeholder UI, no final APK build.
