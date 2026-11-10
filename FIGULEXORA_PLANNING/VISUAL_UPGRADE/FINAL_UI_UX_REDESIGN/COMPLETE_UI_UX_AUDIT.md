# FIGULEXORA — Complete UI/UX Audit
**Project:** `D:\FIGURIXORA`  
**Engine:** Godot 4.7 (Mobile renderer)  
**Design space:** 1920×1080, `canvas_items / expand`  
**Date:** 2026-11-09  
**Auditor:** Codebuff (automated inspection)

## 1. Scope & method
Inspected all 24 screens in `scripts/screens/` + shared `scripts/ui/`:
`splash, welcome, home, survivor, name, lessons, world_map, mission_map, session_hub, learn, explore, simulate, play, mastery, session_end, finale, settings, progress, badges, bag, how_to, story, story_intro, world`.

Methods: static code read of `ui_kit.gd`, `figulexora_screen.gd`, each screen's `_ready`/`_build_*`, `SaveService`/`Progress`/`Flow` contracts, `tools/nav_flow_test.gd` assertions. No `godot` binary in this environment — device screenshots require manual capture (see `screenshots/README.md`).

## 2. What was already good
- Central `UIKit` tokens (blue/yellow Y2K identity) and `FigulexoraScreen` scaffold — good foundation.
- Crash Site **modal-first** flow already correct: `WorldMapScreen._show_crash_story_modal()` → `CrashStoryModal` (BACK closes, YES! sets `crash_story_seen` → `MissionMap(simile)`). Verified against `nav_flow_test.gd` REQ1-REQ8.
- Save schema v3 with `intro_seen` vs `crash_story_seen` separation + migration guard.
- Touch targets mostly ≥88px, `TOUCH_MIN`/`TOUCH_COMFORT` tokens present.
- 3D diorama (`AdventureMap3D`) with instanced nature, river, camera pan/zoom.

## 3. Findings (prioritized)

### P0 — Website/desktop feel
| Issue | Location | Impact |
|---|---|---|
| Settings used ON/OFF web buttons, single combined volume slider, no grouping, no toggle affordance | `settings_screen.gd` `_toggle_control`, `_volume_slider_row` | Feels like a settings webpage, not a game menu |
| Oversized panels: Crash modal `1300×740`, Category panel `940` wide | `crash_story_modal.gd`, `settings_screen.gd` | Overflow on narrow phones, excessive empty space |
| Generic `make_button` everywhere; no primary/secondary hierarchy; locked PLAY looked enabled | `session_hub_screen.gd` `_stage_card` | No visual importance cue |
| Mission nodes `92px`, icon medallions `78px` with tiny glyphs | `mission_map_screen.gd`, `figulexora_screen.gd` | Hard to tap on 6″ phone, tiny icons |
| World bottom dock `78px` height, HUD chips verbose | `world_map_screen.gd` | Thumb miss, HUD crowds map |
| 3D camera `FOV 38, distance ~23` | `adventure_map_3d.gd` | Landmarks tiny, player can't read map |

### P1 — Inconsistency
- Button heights scattered: 78/84/90/96/100/104 px with no tokens.
- No press animation; hover-only feedback (desktop).
- Modals had no entrance animation (abrupt).
- Section headers vs eyebrows inconsistent.
- Settings rows used full-width cards without icon medallions.

### P2 — Mobile composition
- `build_page` left/right margins `+32` each side — fine on tablet, tight on 5″ phone.
- No `BTN_W` minima; primary CTA could collapse.
- Toast anchored center-bottom at `-190` — overlaps dock on small heights.

### Crash-flow regression check — PASS (no regression)
`world_map_screen.gd:451-460` still branches on `SaveService.crash_story_seen()`. `crash_story_modal.gd:127` still sets seen only on YES. `nav_flow_test.gd` covers: modal opens over map (4b), blocks input (4d), BACK returns (5b), BACK doesn't mark seen (5c), YES opens `MissionMapScreen/simile` (8-10), returning player skips modal (12). No changes to this logic in this pass — only visual sizing/animations.

## 4. Redesign plan (what this pass changes)
1. **Shared system** (`ui_kit.gd`): add premium tokens `BTN_H_PRIMARY 104 / SECONDARY 88 / COMPACT 76`, `ICON_*`, motion `ANIM_FAST 0.14`, icon family constants, factories `make_game_primary/secondary/compact/icon`, `make_toggle`, `make_settings_row`, `make_game_slider`, `make_modal_panel`, `make_section_header`, `add_press_animation`, `animate_modal_enter`.
2. **Scaffold** (`figulexora_screen.gd`): compact 96px header, `make_game_icon` back/close (68px visual, 88px hit), tighter margins `+20`, entrance fade.
3. **Settings**: grouped AUDIO/DISPLAY/GAMEPLAY/NOTIFICATIONS, toggle switches, split SFX/Music volumes (preserves both keys), theme + font + push toggles, rank footer.
4. **World/Mission/Hub/Modal**: bump dock to 88px, markers to 176px, mission discs to 108px (enabled for toast), Crash modal to 1100px + entrance anim + YES! primary 104px/BACK 88px, 3D camera to FOV 42 closer.
5. **Docs + QA**: this folder.

## 5. Files changed
- `scripts/ui/ui_kit.gd` (tokens + 9 factories)
- `scripts/ui/figulexora_screen.gd` (header/scaffold/motion)
- `scripts/screens/settings_screen.gd` (full rewrite, 280 lines)
- `scripts/ui/crash_story_modal.gd` (responsive panel + anim + button hierarchy)
- `scripts/screens/world_map_screen.gd` (176px markers, 88px dock, icon constants)
- `scripts/screens/mission_map_screen.gd` (108px discs, locked-enabled for toast)
- `scripts/screens/session_hub_screen.gd` (game_primary/secondary stage CTAs)
- `scripts/world/adventure_map_3d.gd` (FOV 42, closer camera)

Preserved: all 10 sessions, questions/answers, SIMULATE 5-random rule, PLAY retry/hint, mastery, solo/group, character, naming, save/resume, unlocks, story progression, transition acks, package ID, Godot-only, no external APIs.

## 6. Limitations
- No `godot` binary here → headless `nav_flow_test` not re-executed; verified by contract read.
- Screenshots not captured in this env; manual checklist in `screenshots/README.md`.
- Portrait phones: landscape maps use `expand` — text may wrap; verify on device.
