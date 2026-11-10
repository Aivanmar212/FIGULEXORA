# FIGURIXORA — Master UI/UX & 3D Game Transformation (Execution Report)

**Project:** `D:\FIGURIXORA` (Godot 4.7.2, Android primary)  
**Report date:** 2026-11-09 (continued from current uncommitted WIP)  
**Scope note:** This is an **honest execution/progress report** for the Master UI/UX & 3D Game Transformation Directive. The full directive (all stages, all screens/environments, device/emulator QA, performance profiling, pilot-ready validation) is **not fully completed** in this pass. No `git reset/clean`, no production save modification, no external APIs, no final APK build.

## Executive summary
- **Preserved:** all existing WIP, navigation/save/flow contracts, approved educational content/sequence (10 sessions / 95 questions), solo/group mechanics, scoring/shared lives/locks/progression behavior.
- **Orientation decision (evidence-based):** `project.godot` uses `handheld/orientation=0` with `canvas_items/expand`; intro/splash/welcome use `portrait_layout=true` and responsive safe margins. The directive’s landscape split mock is **not applied as a forced orientation change**. Portrait intro was made more cinematic/layered with a **prominent 3D hero focal point** while preserving contracts. Intentional portrait-intro vs landscape-gameplay distinction must be verified on device.
- **Verified this pass (sequential, headless, QA-isolated context):** `flow_test` 34/0, `nav_flow_test` 49/0, `nav_stabilization_test` 120/0, `m3_test` 146/0, `m4_test` 163/0 = **512/512**.
- **Pilot readiness:** **NOT PILOT-READY** under full master directive (3D environments/maps incomplete, full screen redesign incomplete, Android device/emulator/perf validation pending, human visual sign-off pending).

## Stage status (honest)

| Stage | Status | Notes |
|---|---|---|
| 1 — Introduction | **IMPLEMENTED — VISUAL REVIEW PENDING** | **Landscape cinematic split:** `welcome_screen.gd` now branches on `UIKit.is_portrait_mode()` — LEFT pane = dominant close 3D hero (`860×940` focal viewport, `set_landscape_framing()`: `cam_z=2.15`, `fov=30`, upper-body framing), RIGHT pane = brand/title/story/CTAs (`WelcomeBrand/WelcomeHeroWrap/WelcomeHero/WelcomeSpeech/WelcomeCard/TopicTiles/WelcomeActions`, `StartButton` primary pulse / `ContinueButton` secondary conditional). Shared `_glass_panel_style()` + `_fill_welcome_copy()` preserve all node contracts and routing/SaveService semantics. **Portrait** keeps its separately designed cinematic composition (layered glass action area, `820×880` hero, `set_intro_framing`). `splash_screen.gd` contracts preserved; mojibake fixed; hero/title/topic/CTA composition retained. `character_stage_3d.set_intro_framing()`/`set_landscape_framing()` + `UIKit.make_intro_hero` prefer closer framing (no rig replacement, spin disabled, state-driven). Fixed desktop orientation warning in `UIKit.set_presentation` (OS-owned on Windows/macOS). **Device/visual pixel review pending.** |
| 2 — Design system | **PARTIALLY IMPLEMENTED (centralized helpers added)** | New shared `UIKit` factories: `make_content_shell` (bounded premium glass panel with stable `ContentBody`), `make_shell_title`, `make_action_row`, plus existing `make_game_card`/`make_ribbon_card`/`make_game_primary`/`make_game_secondary` now applied consistently. Applied to: `name_screen` (premium glass shell), `survivor_screen` (ribbon preview + game cards), `session_hub` (ribbon stage cards + glass HUD/competency), `session_end` (centralized results shell + richer stat tiles), `mastery` (ribbon briefing/mission + game cards), `finale` (centralized shell + game primary/secondary), `progress` (ribbon overall + game card breakdown), `badges` (game cards), `bag` (game cards), `how_to` (content shell + game cards), `settings` (game cards), `home` (continue primary + closer hero framing). Fixed mojibake in splash/settings/progress/badges. Full token consolidation across every screen/state/motion **not completed**; public APIs preserved. |
| 3 — Home and navigation | **PARTIALLY IMPLEMENTED** | `home_screen.gd` premium hub now uses closer landscape hero framing + `make_game_primary` Continue; all required contracts preserved (`SoloButton GroupButton ContinueButton SettingsButton HowToButton BadgesButton ProgressButton BagButton`, `Flow/SaveService` routes). Name/survivor/session hub/end/mastery/finale/progress/badges/bag/how_to/settings visually unified via centralized UIKit shells/cards/buttons. Navigation contracts protected by 512 baseline. **Not every remaining screen** (learn/explore/simulate/play/mission_map/world_screen/lessons/mini_lesson) brought to final system yet. |
| 4 — 3D environments | **PARTIALLY IMPLEMENTED (Crash Site + World Map focus + distinct adventure identities)** | Story/intro modal cinematic 3D integration done (Phase 7). **New:** `world_screen.gd` crash-site environment upgraded — scorch crater/impact trench, scattered fuselage panels + buried tail, survivor camp (tent/crates/campfire with emissive glow), rising smoke plume, shoreline + shallow water plane, extra tropical vegetation/bushes; existing camera orbit, drag/touch, HUD, journey tracker, and mission CTAs unchanged. **New:** `adventure_map_3d.gd` gains `focus_landmark(id)` and `reset_view()` — smooth camera transitions to each landmark (crash/simile/metaphor/personification/mastery/home) with FOV adjustment. `world_map_screen.gd` now calls `focus_landmark` on marker selection. **New:** `diorama.gd` gains distinct `_build_simile()` (jungle + LIKE/AS signpost + comparison arch + dual orbs), `_build_metaphor()` (river + IS signpost + stone arch bridge + metaphor sail), `_build_personification()` (repair yard + HUMAN ACTION signpost + animated hood + toolbox with handprints + wind gust). **Still partial:** full art-directed identity pass, performance profiling, Android device QA. |
| 5 — Stories and mini-lessons | **PARTIALLY IMPLEMENTED** | Crash/standalone Story/Story Intro cinematic redesign with approved copy/flags/flow/save preserved. **Updated:** `lessons_screen.gd` (6 approved intro pages) now uses unified glass HUD + premium game-card speech panel; `mini_lesson_screen.gd` uses unified glass HUD + premium accent lesson card + bounded layout **+ 3D educational demonstration** (`_build_3d_demo`: figure-specific SubViewport with simile bridge/orbs, metaphor stone heart with glow, personification wind gust + walking figure); `learn_screen.gd` uses centralized content-shell chapter rail, premium lesson canvas, ribbon reminder card, and game-card examples. Approved content/sequence/flow preserved. **Not completed:** all other adventure stories, full cinematic treatment of every mini-lesson, on-device validation. |
| 6 — Gameplay and results | **PARTIALLY IMPLEMENTED** | Mechanics preserved and regression-covered. **Updated:** `play_screen.gd` question area + feedback use premium game-card surfaces with deeper shadows; `simulate_screen.gd` practice card + feedback unified; `session_end`, `mastery`, `finale` already use centralized shells/cards from the UIKit pass. **Not completed:** full question-card visual system overhaul, results/mastery/finale further art-directed polish, performance profiling. No scoring/assessment/lives/group/progression logic changed. |
| 7 — Remaining screens | **PARTIALLY IMPLEMENTED** | **Updated:** `learn`, `explore`, `simulate`, `play`, `mission_map`, `mini_lesson`, `lessons` unified to UIKit shells/cards/HUD/glass language with preserved contracts; `world_screen` crash-site environment upgraded. GUI captures `23_learn_premium.png` … `29_lessons_premium.png`, `22_crash_site_3d_upgrade.png`. **Still pending:** final visual inspection of every screen, any residual one-off styles, full Android device QA. |
| 8 — Android responsiveness | **IMPLEMENTED — DEVICE TESTING PENDING (BLOCKED: no emulator/adb)** | SubViewport/device-canvas intro captures at 720×1280, 1080×1920, 1080×2340 (`err=0`). Safe margins used in intro/home scaffolds. Android export preset exists. **BLOCKED:** No Android emulator or adb found on this machine. Cannot perform on-device safe-area/notch/touch-target/rotation validation. All layout validation is desktop SubViewport only. |
| 9 — Performance | **PARTIALLY IMPLEMENTED (optimization applied, no measurements)** | Applied: `adventure_map_3d.gd` shadow max distance reduced 75→45, shadows disabled on mobile (`OS.has_feature("mobile")`). Diorama already disables sun shadows. `world_screen.gd` crash-site uses simple materials. **Not measured:** No FPS/load/memory/draw-call profiling on device or desktop. No before/after comparison available. |
| 10 — Final QA | **PARTIALLY IMPLEMENTED** | Automated baseline 512/512 green; GUI evidence captured for intro/story/modal/home/mini-lesson intro. **Full manual interaction QA, all-screen GUI inspection, and defect closure not completed.** |

## Modified / created files (this execution window)

**Targeted this pass:** `scripts/screens/welcome_screen.gd` (complete intro redesign — landscape two-column cinematic split with dominant 3D hero on LEFT, layered welcome copy/adventure selections/CTAs on RIGHT; portrait independently composed; `make_game_primary`/`make_game_secondary` CTA hierarchy; glass panel; speech pill; intro animations preserved), `scripts/ui/character_stage_3d.gd` (set_landscape_framing for close knees-up hero), `scripts/ui/ui_kit.gd` (orientation warning guard), plus prior preserved WIP. All 512 regression checks pass. New screenshots: `10_welcome_landscape_split.png`, `03_welcome_new_*.png`, `04_welcome_returning_*.png`. Report: `FIGURIXORA_PLANNING/VISUAL_UPGRADE/MASTER_TRANSFORMATION_FINAL_REPORT.md` (this file).

**Preserved Phase 7/7.1 WIP in tree (not reverted):** `scripts/ui/character_stage_3d.gd`, `scripts/ui/ui_kit.gd`, `scripts/ui/crash_story_modal.gd`, `scripts/screens/story_screen.gd`, `scripts/screens/story_intro_screen.gd`, `scripts/screens/world_map_screen.gd`, `scripts/screens/home_screen.gd` (prior WIP), `scripts/ui/adventure_transition_modal.gd`, `tools/phase71_extra.gd`, `tools/phase71_extra.tscn`, plus broader existing WIP shown in `git status`.

**Local cache maintenance (gitignored):** `.godot/global_script_class_cache.cfg` corrected to active `res://` paths; `.godot/uid_cache.bin` removed for regeneration.

## Character camera / animation changes
- `character_stage_3d`: `_apply_camera()`, `set_intro_framing()` (closer cinematic hero for intro/welcome; conservative portrait fit), existing `set_hero_framing`/`set_guide_framing`/states preserved.
- `UIKit.make_intro_hero`: uses `set_intro_framing()` when available, `set_spin(false)`, keeps rig/viewport/animation behavior. No model replacement.

## 3D environment implementation details
- **Completed:** cinematic story modal/screens integrate 3D character presentation; contracts preserved.
- **Not completed:** full terrain/landmark/vegetation/water/atmospheric/LOD rebuild for Crash Site and all adventure destinations; world/adventure map 3D visual identity and camera focus pass across all markers.

## GUI evidence (updated UIKit pass)
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/phase_7_1_gui/`: `01_world_map_before_crash_site.png`, `02_world_map_plane_crash_modal_open.png`, `03_modal_scrolled_bottom.png`, `04_world_map_after_close_no_confirm.png`, `05_jungle_mission_after_yes.png`, `06_story_screen_standalone.png`, `07_story_intro_plane_crash.png`, `08_home_adventure_hub.png`, `09_mini_lesson_intro_p1.png`, plus updated `03/04_welcome_*1080x1920/2340*`.
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/MOBILE_INTRO_REDESIGN/screenshots/`: intro set regenerated (splash/welcome/new+returning at 720×1280, 1080×1920, 1080×2340).

## Automated regression (sequential)
| Suite | Result |
|---|---:|
| `flow_test` | 34/0 |
| `nav_flow_test` | 49/0 |
| `nav_stabilization_test` | 120/0 |
| `m3_test` | 146/0 |
| `m4_test` | 163/0 |
| **Total** | **512/0** |

## Functional interaction results
- **Automated:** PASS for covered flow/nav/stabilization/m3/m4 contracts.
- **Manual GUI interaction:** **PARTIAL/NOT COMPLETED** (no full device/emulator journey, no complete solo/group/lesson/quiz/save-resume walkthrough with human sign-off this pass).

## Android resolution results
- **Captured (desktop GUI renderer, gl_compatibility):** intro portrait canvases 720×1280, 1080×1920, 1080×2340. **On-device validation pending.**

## Performance measurements
- **Not collected.**

## Remaining limitations / blockers
1. Full 3D environment transformation (all destinations) requires staged art/tech/perf work on large WIP systems; not safe to complete blindly in one pass.
2. All-screen cohesive redesign and modal/dialog/input/button-state standardization incomplete.
3. Mini-lessons/gameplay/results visual redesign incomplete; must preserve approved content and mechanics.
4. No Android emulator/device QA, no safe-area/touch/rotation verification, no performance profiling.
5. Human pixel-level visual review of captured PNGs still required.
6. `splash.tscn` UID warning observed during capture (text path fallback) — verify/import if needed.

## Honest pilot-readiness assessment
**NOT PILOT-READY** for the full master transformation goal. **Foundation is stable for continued implementation:** WIP preserved, key crash-story/modal flow fixed, intro/welcome cinematic improvements implemented, core regression baseline 512/512 green, and GUI evidence captured. Completing pilot-ready quality requires the remaining staged 3D/environment/screen/performance/device QA work with regression after every batch.
