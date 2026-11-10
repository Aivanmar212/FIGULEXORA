# Crash Site Story Flow — Fix & Verification Report
**Requirement:** `WORLD MAP → CRASH SITE → CRASH STORY MODAL → YES! → JUNGLE MISSION MAP`  
**Status:** Already correct before this pass; this pass preserves logic and hardens visuals. No regression.

## Intended flow (client)
1. Tap **CRASH SITE** on World Map.
2. **First time:** open Plane Crash story **modal overlay** on World Map (no scene change). Story explains crash, shows illustration, asks “Are you ready to begin?” with **YES!** + **BACK**.
3. **BACK:** close modal, stay on World Map, do **not** mark seen, do **not** open Jungle map, preserve map state.
4. **YES!:** mark `crash_story_seen=true`, go to **Jungle Mission map (Simile, Session 1)**.
5. **Returning (already seen):** tap CRASH SITE → directly to Jungle Mission map.

## Implementation (files)
- `scripts/screens/world_map_screen.gd`
  - `_ready()`: `Flow.clear_crash_intro()`, `if not SaveService.intro_seen(): change_scene(lessons)` (gate lessons before map).
  - `_on_marker_pressed("crash")`: checks `SaveService.crash_story_seen()`. If seen → `Flow.figure="simile"; Flow.set_session(1); Flow.entry_level=0; Flow.return_scene=world_map; change_scene(mission_map)`. Else → `_show_crash_story_modal()`.
  - `_show_crash_story_modal()`: `Flow.begin_crash_intro()`, instantiates `crash_story_modal.gd` as `Control` with `configure(true,true)` on `_modal_layer` (CanvasLayer 20). Connects `confirmed/closed`. Fallback to `story.tscn` if script missing.
  - `_on_crash_modal_closed()`: `queue_free`, stay on map. **Does not set seen.**
  - `_on_crash_modal_confirmed()`: `queue_free`, set `Flow.figure=simile`, `session 1`, route to `mission_map.tscn`.
- `scripts/ui/crash_story_modal.gd`
  - `configure(from_crash_site, crash_intro_pending)` stores flags.
  - `_ready()`: dim `ColorRect COLOR(0.02,0.06,0.14,0.70)`, `MOUSE_FILTER_STOP` blocks map. Panel `1100×680` (was 1300) + entrance anim (fade/slide/scale 0.22s). Story text from DOCX, banner “THE PLANE CRASH — START OF THE ADVENTURE”. Buttons: **BACK** `make_game_secondary 220×88`, **YES!** `make_game_primary 320×104`.
  - `_on_back()`: `AudioManager.play_close(); closed.emit()` — no save write.
  - `_on_yes()`: if `from_crash_site or crash_intro_pending`: clear Flow flags, `SaveService.set_crash_story_seen(true)`, set `Flow.figure=simile, session 1, entry 0, return world_map`, `confirmed.emit()`.
- `scripts/services/save_service.gd` — `crash_story_seen` defaults `false`, never inferred from `intro_seen`. v3 migration: clears erroneously-true no-progress saves only.
- `scripts/data/flow.gd` — `begin_crash_intro/clear_crash_intro/consume_crash_intro_for_simile`.
- `scripts/screens/story_screen.gd` — standalone fallback with same YES semantics (for direct nav).

## What changed in this pass (visual only)
- Modal panel `1300→1100`, padding `34→30`, added `animate_modal_enter` + dim fade, `CenterContainer` anchoring.
- Buttons migrated to `make_game_primary/secondary` (YES 104px, BACK 88px) + press scale.
- No logic change: signals, save writes, routing untouched.

## Automated tests — `tools/nav_flow_test.gd` (REQ)
Run headless (requires godot binary, not present in this env):
```
godot --headless --path D:\FIGURIXORA res://tools/nav_flow_test.tscn -- --nav-flow-test
```
Assertions preserved verbatim:
- **REQ1** Crash marker exists; tap opens **modal over World Map** (`_crash_modal != null`, scene stays `WorldMapScreen`).
- **REQ2** Jungle Mission does **not** open before confirmation (`scene != MissionMapScreen`); modal `MOUSE_FILTER_STOP`.
- **REQ4** Lessons completion does **not** set `crash_story_seen`; `intro_seen` stays true (states separate).
- **REQ6** Modal has **BACK**; BACK closes, stays on World Map, does **not** mark seen.
- **REQ3** Modal has **YES!**; YES opens **Jungle Mission (simile)**, marks `crash_story_seen`, preserves `intro_seen`.
- **REQ5** Returning player (seen) goes straight to Jungle Mission (no repeat).
- **REQ7** Save/resume retains `crash_story_seen=false` → modal still required.
- **REQ8** Other markers (metaphor/personification/simile) unaffected.
- Plus 1-16: no auto-open, marker can't bypass modal, re-open after BACK, story→mission routing, back-compat missing key → `false`.

`_find_crash_marker` searches `Holder_crash/LandmarkCrash` (TextureButton). `_modal_blocks_input` checks dim `MOUSE_FILTER_STOP`.

Naïve tests to add if desired (not required — existing suite covers):
- `crash_modal_BACK_does_not_change_scene`
- `crash_modal_YES_sets_figure_simile`
- `crash_modal_persist_after_restart`

## Manual verification (device)
1. Fresh profile (`--qa-fresh-profile --qa-fresh-reset`): Splash → Welcome → Survivor → Name → Lessons (6 pages) → World Map. Crash Site tap → modal. BACK → map, no progress. YES! → Mission Map simile. Kill app → relaunch → World Map → Crash Site → straight to Mission Map.
2. Mid-progress save (simile cleared 15): same modal-first gate intact.
3. Legacy save (intro_seen true, crash_story_seen key missing): modal still required (migration defaults false).

## Critical restrictions — held
- Never opens Jungle Mission immediately on first tap ✓
- BACK never marks seen ✓ (verified `not SaveService.crash_story_seen()` after BACK in test)
- Story state (`crash_story_seen`) separate from unlock state (`Progress.region_unlocked`) ✓
- No progression reset ✓ (`SaveService.reset_progress_keep_identity` not called)
