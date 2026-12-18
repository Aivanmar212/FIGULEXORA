# FIGULEXORA — Phase 5.2.1.1: 2D World Map Integration Audit

**Project:** FIGULEXORA  
**Engine:** Godot 4.7.2  
**Branch:** `wip/pre-world-map-transform`  
**Project Path:** `D:\FIGURIXORA`  
**Phase Type:** READ-ONLY AUDIT — NO IMPLEMENTATION  
**Date:** November 12, 2026  

---

## 1. Executive Summary

**Root cause of the still-displayed 3D World Map:** Phase 5.2.1 was an *additive-only* phase. It created two new files (`scenes/world_map/world_map_2d.tscn` and `scripts/screens/world_map_2d_screen.gd`) and explicitly modified **zero** existing files (see Phase 5.2.1 report §3 "Files Modified: None"). Consequently, every runtime entry point, navigation default, and return-scene constant in the live project still resolves to `res://scenes/world_map/world_map.tscn` (the 3D implementation). The new 2D scene is never loaded by the running game.

**Verified facts:**
- `project.godot` `run/main_scene = "res://scenes/splash/splash.tscn"` (line in `[application]`); the World Map is reached only after the intro/lesson flow, and that flow targets `world_map.tscn`.
- `scripts/data/flow.gd` lines 9, 15, 27, 34, 44 all default `return_scene` / `story_next_scene` to `res://scenes/world_map/world_map.tscn`.
- Every production screen that returns to the map (`welcome`, `story`, `name`, `lessons`, `session_hub`, `session_end`, `mission_map`, `mini_lesson`, `mastery`, `home`, `crash_story_modal`, `world_map_screen` itself for settings/bag/etc.) hard-codes `res://scenes/world_map/world_map.tscn`.
- The 2D scene and script exist and are internally consistent; they extend `FigulexoraScreen`, preserve mission IDs/routing, and instantiate cleanly in a headless probe (all expected markers and UI nodes created, no parse/runtime errors).
- All five regression suites pass at baseline: **512 checks, 0 failures** (flow 34, m3 146, m4 163, nav_flow 49, nav_stabilization 120).

**Classification: CONDITIONALLY READY** — the 2D map is functionally complete and compatible, but integration requires a coordinated migration of many entry points and test expectations, plus visual/device validation. No critical gameplay gap was found, but the migration is not a one-line switch.

---

## 2. Current Active World Map Architecture

### 2.1 Active scene
- **File:** `scenes/world_map/world_map.tscn` (2 lines of scene content: root `WorldMapScreen` Control + script `res://scripts/screens/world_map_screen.gd`).
- **Script:** `scripts/screens/world_map_screen.gd` (extends `FigulexoraScreen`).
- **Behavior:** Premium 3D diorama background via a `SubViewport` (960×540 on mobile, 1920×1080 desktop) hosting `scripts/world/adventure_map_3d.gd` (`AdventureMap3D` Node3D), plus 2D UI overlay layer (`MapUILayer` CanvasLayer layer 10) with mission markers projected from 3D landmark positions every frame (`_process` → `_update_marker_projection`), top/bottom bars, journey tracker, guide character, crash-story modal.

### 2.2 3D-specific coupling inside the active map
- `_build_3d_background()` (world_map_screen.gd): creates `SubViewportContainer`/`SubViewport`, loads `adventure_map_3d.gd`, sets `own_world_3d = true`.
- `_sync_3d_lock_states()`: calls `_map3d.set_landmark_unlocked(...)` for crash/simile/metaphor/personification/mastery/home.
- `_unhandled_input()`: pan/zoom via `_map3d.pan_by/zoom_by/reset_view/focus_landmark`.
- Guide character (`_build_guide_character`) uses `UIKit.make_intro_hero` (a 3D hero stage) — this is shared with the 2D map too.

### 2.3 Other screens depending on the 3D map
- None depend on `adventure_map_3d.gd` directly except `world_map_screen.gd`. The 3D island diorama is isolated to the World Map. However, the 3D *hero* (intro rig) is still used by both maps and by intro/home flows, so 3D rendering infrastructure cannot be removed even after integration.

---

## 3. Actual Navigation and Scene Loading Trace

### 3.1 Startup flow (verified)
1. `project.godot` `[application] run/main_scene = "res://scenes/splash/splash.tscn"`.
2. Splash → Welcome (`welcome_screen.gd`) → Survivor → Name → Lessons (if `intro_seen()` false) → World Map (guarded: `world_map_screen._ready()` redirects to `lessons.tscn` when `!SaveService.intro_seen()`).
3. World Map entry is `change_scene("res://scenes/world_map/world_map.tscn")` in `welcome_screen.gd:286`, `story_screen.gd:115/133`, `name_screen.gd:203`, `lessons_screen.gd:391/405`, etc.

### 3.2 Active World Map entry points (production, non-backup)
Verified via code search; all resolve to the 3D scene:
- `scripts/data/flow.gd:9` `return_scene := "res://scenes/world_map/world_map.tscn"` (default)
- `scripts/data/flow.gd:15` `story_next_scene := "res://scenes/world_map/world_map.tscn"` (default)
- `scripts/data/flow.gd:27` `clear_crash_intro()` resets `return_scene` to 3D path
- `scripts/data/flow.gd:34` `clear_story_route(next_scene=...)` default 3D path
- `scripts/data/flow.gd:44` `consume_crash_intro_for_simile()` resets to 3D path
- `scripts/screens/welcome_screen.gd:286`
- `scripts/screens/survivor_screen.gd:233` (`Flow.story_next_scene`)
- `scripts/screens/story_screen.gd:115,129,133`
- `scripts/screens/name_screen.gd:203`
- `scripts/screens/lessons_screen.gd:391,405`
- `scripts/screens/home_screen.gd:339,343`
- `scripts/screens/session_hub_screen.gd:78`
- `scripts/screens/session_end_screen.gd:283,295,297,299,301,320`
- `scripts/screens/mission_map_screen.gd:90,305`
- `scripts/screens/mini_lesson_screen.gd:55,272,282`
- `scripts/screens/mastery_screen.gd:51`
- `scripts/ui/crash_story_modal.gd:223` (`Flow.return_scene`)
- `scripts/screens/world_map_screen.gd:147,554,561,568,575,602,619,633,662` (settings/bag/badges/how-to/progress/home return targets)

### 3.3 Trigger functions/signals
- Scene swap: `FigulexoraScreen.change_scene(path)` (fade overlay → `get_tree().change_scene_to_file`) and direct `get_tree().change_scene_to_file`.
- Landmark tap: `TextureButton.pressed` → `_on_landmark(id)` → `_on_marker_pressed(id)` → routes to mission_map/mastery/finale/crash modal.
- Back/navigation: button `pressed` lambdas calling `change_scene("res://scenes/world_map/world_map.tscn")`.

### 3.4 Scene registry / routing config
- There is **no central scene registry or router**. Navigation is string-path based and scattered. `Flow` (RefCounted, static vars) only carries transient state (figure, session, return_scene, story_next_scene), not a registry. This is why integration is a many-file migration rather than a single config flip.

### 3.5 Why the running game still shows the 3D map
Verified fact: Phase 5.2.1 report §3 states "Files Modified: None" and §13 item 5 states "Entry points not switched: The app still routes to `world_map.tscn` (3D). Switching … deferred to Phase 5.2.3." Therefore the 3D scene remains the only map reachable at runtime.

---

## 4. New 2D Scene Verification

### 4.1 Files
- `scenes/world_map/world_map_2d.tscn`: `load_steps=2`, root `WorldMap2DScreen` (Control), script `res://scripts/screens/world_map_2d_screen.gd`. No other ext_resources.
- `scripts/screens/world_map_2d_screen.gd`: 613 lines, `extends FigulexoraScreen`.

### 4.2 Verified properties
| Check | Result |
|---|---|
| Scene root & inheritance | `WorldMap2DScreen` Control extends `FigulexoraScreen` (verified by script line 1 and scene root type). |
| Script attachment | `ExtResource("1")` → `world_map_2d_screen.gd` (verified). |
| Required child nodes | Built in `_ready`: background (via `add_backdrop`), gradient overlay, `MapUILayer` CanvasLayer (layer 10), `ModalLayer` (layer 20), top bar, guide character, markers, journey tracker, bottom bar (verified by probe: all found true). |
| Background artwork | `add_backdrop("res://assets/art/backgrounds/bg_world_map.svg")` (2D script `_build_background`, line ~43). Same SVG as 3D fallback. |
| Marker creation/positioning | `_build_markers` → `_add_landmark` for crash/simile/metaphor/personification/mastery/home using static `UI_POS` percentage anchors via `place_at`. Node names preserved (`LandmarkCrash`, `Marker_<id>`). Verified by probe (all true). |
| Mission destination interactions | `_on_landmark` replicates 3D routing (crash modal → simile; figures → mission_map; mastery → mastery.tscn; home → finale; locked → toast+shake). `Flow.return_scene` set to `world_map_2d.tscn` throughout. |
| Navigation/back behavior | Top Home button → `home.tscn`; Settings → `settings.tscn` with `Flow.return_scene = world_map_2d.tscn`; bottom nav chips (Bag/Badges/How To/Progress) → respective scenes with return_scene = 2D path. |
| Dependencies on 3D map | None on `adventure_map_3d.gd`. Still uses `UIKit.make_intro_hero` (3D hero stage) for the guide character, so 3D rendering infra remains required. No SubViewport/pan-zoom. |
| Independent instantiation | **Verified PASS** via headless probe: scene loads, instantiates, `_ready` runs, all 16 checked nodes present, no script/parse errors. |

### 4.3 Differences vs 3D map (verified by source comparison)
- No `SubViewport`/3D diorama; no per-frame `_process`/projection; no pan/zoom input handling.
- Static marker positions (UI_POS) instead of 3D-projected positions.
- `UI_LABELS` multi-line variants ("JUNGLE MISSION\nSIMILE", etc.) joined with " · " → "JUNGLE MISSION · SIMILE" (3D uses single-line "SIMILE"). Cosmetic label difference.
- No `_sync_3d_lock_states` (not needed).
- `_build_background` adds a subtle gradient overlay (not in 3D).
- Settings/bottom-nav `Flow.return_scene` correctly point to the 2D path (3D points to 3D path).

---

## 5. Mission and Progression Compatibility Matrix

| System | 3D map | 2D map | Status |
|---|---|---|---|
| Mission IDs (simile/metaphor/personification/mastery/crash/home) | Same set | Same set (`FIGURES` const identical) | ✅ Compatible |
| Unlock requirements | `_is_landmark_open` strict chain | Identical `_is_landmark_open` | ✅ Compatible |
| Locked mission behavior | toast + shake + padlock overlay | Identical | ✅ Compatible |
| Progress tracking | `Progress.region_unlocked/mission_complete/cleared/total/next_region/prereq_text` | Same calls | ✅ Compatible |
| Save/load | `SaveService` unchanged | Same calls | ✅ Compatible |
| Mission completion updates | Journey tracker chips from Progress | Identical journey tracker | ✅ Compatible |
| Mastery navigation | → `mastery.tscn`, `Flow.set_session(10)` | Identical | ✅ Compatible |
| Finale/home navigation | → `finale.tscn` when home open | Identical | ✅ Compatible |
| Crash story modal | modal overlay, Flow flags | Identical (modal script loaded) | ✅ Compatible |
| Bag/Badges/How To/Progress | nav chips → scenes, return_scene 3D | Same, return_scene 2D | ✅ Compatible |
| Settings | gear → settings, return_scene 3D | Same, return_scene 2D | ✅ Compatible |
| Home button | → `home.tscn` | Same | ✅ Compatible |
| Audio | `AudioManager.play_open/context` | Same | ✅ Compatible |
| Guide character | 3D hero + speech bubble + intro sequence | Same | ✅ Compatible |
| Per-frame marker projection | Yes (3D camera) | No (static) | ⚠️ Behavior change (intended for 2D) |
| Pan/zoom of map | Yes (drag/pinch/wheel) | No | ⚠️ Lost interaction (may be acceptable for 2D) |
| 3D landmark unlock sync | Yes | Not applicable | ✅ N/A |

**Missing/incomplete in 2D (verified by source diff):**
1. No pan/zoom interaction (3D supports drag/pinch/wheel/right-click reset). Whether the client expects pan/zoom on a 2D map is not specified in available docs; flagged for confirmation.
2. No `_process`/dynamic marker projection — by design (static layout).
3. Mission labels differ cosmetically ("JUNGLE MISSION · SIMILE" vs "SIMILE"). Tests do not appear to assert label text, but should be confirmed.
4. Visual background is the procedural SVG, not the reference's hand-drawn art (see §6).

---

## 6. Client Visual Identity Assessment

### 6.1 Reference artwork
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` exists (743 KB, 5:4-ish aspect per vision description). It depicts a hand-drawn island/river/jungle map with wooden sign mission nodes, an explorer avatar, a bottom wooden nav bar, and a "YOUR JOURNEY" progress panel with milestone icons.
- `assets/art/backgrounds/bg_world_map.svg` exists (1920×1080, 16:9) — a procedural vector map (sea gradient, paper island, jungle canopy, river, mountains, repair road, home village, crash site, compass). This is what the 2D map loads.

### 6.2 Assessment (verified)
- The 2D implementation **does not** use the reference image. It uses the existing landscape SVG background (`bg_world_map.svg`), as documented in Phase 5.2.1 §6.1, because the reference is 5:4 and cannot be stretched to 16:9 without distortion.
- Visual identity is approximated via color palette (navy UI, gold accents, green jungle, blue river), typography, and UIKit components — not pixel-matched to the reference's hand-drawn style.
- Phase 5.2.1 explicitly deferred new artwork creation ("out of scope"). This remains a visual gap, not a functional blocker.

**Assumption (not verified):** Whether the client requires pixel-level fidelity to `target_reference.png` or accepts the SVG-based approximation. The planning docs do not state a hard requirement; the reference is described as a target, not a spec.

---

## 7. Integration Blockers

### B1 — Entry-point migration breadth (HIGH)
Every production screen and Flow default routes to `world_map.tscn`. Switching requires updating ~15 production files and ~50 string literals (see §3.2). Missing one creates a mixed 3D/2D experience or a dead-end return.  
**Mitigation:** Do as a single coordinated phase with a search/replace pass and a build verification; keep 3D files intact as rollback.

### B2 — Test coupling to scene name (HIGH)
Regression tests assert `_scene_name() == "WorldMapScreen"` and look up `world_map.tscn`. The 2D root is named `WorldMap2DScreen`. If integration switches the map, these assertions must be updated to `WorldMap2DScreen` (or the 2D root renamed). This is a legitimate expectation update, not assertion weakening, but it touches `tools/nav_flow_test.gd`, `tools/nav_stabilization_test.gd`, and `tools/flow_test.gd`/`m3`/`m4` where world-map entry is assumed.  
**Mitigation:** Update test expectations in the same phase; do not weaken checks.

### B3 — No automated coverage of the 2D scene (MEDIUM)
Existing tests never load `world_map_2d.tscn`. The 2D map has not been exercised by the 512-check suite. A probe verified instantiation and node presence, but not interaction flows.  
**Mitigation:** Add/extend a smoke check (or temporarily run existing suites against the 2D scene) before declaring integration complete.

### B4 — Visual identity gap (MEDIUM)
2D uses procedural SVG, not the reference's hand-drawn art. Client approval of the approximation is unverified.  
**Mitigation:** Obtain client sign-off or schedule artwork refinement phase; not a code blocker.

### B5 — Interaction regression (LOW-MEDIUM)
Pan/zoom of the 3D diorama is lost. If the client expects map manipulation, this is a regression.  
**Mitigation:** Confirm requirement; if needed, add 2D pan/zoom (new work, future phase).

### B6 — 3D hero dependency remains (LOW)
Both maps use `UIKit.make_intro_hero` (3D rig). Cannot remove 3D infrastructure; only the island diorama (`adventure_map_3d.gd`) becomes unused. This is fine for rollback but means no memory savings from dropping 3D entirely.

### Non-blockers (verified)
- Scene instantiates cleanly (probe PASS).
- Mission routing, progression, save/load logic are byte-for-byte equivalent between the two scripts.
- 3D map files remain untouched and can serve as rollback.
- No project.godot/renderer/orientation changes required.

---

## 8. Regression and Android Testing Requirements

### After integration, run (verified baseline commands):
- `Godot_v4.7.2-stable_win64_console.exe --headless --path D:\FIGURIXORA res://tools/flow_test.tscn -- --qa-fresh-profile --qa-fresh-reset --flow-test` (expect 34/0)
- `... m3_test.tscn ... --m3-test` (146/0)
- `... m4_test.tscn ... --m4-test` (163/0)
- `... nav_flow_test.tscn ... --nav-flow-test` (49/0)
- `... nav_stabilization_test.tscn ... --nav-stabilization-test` (120/0)
- Total target: **512 checks, 0 failures** (with test expectations updated to the 2D scene name).

### Android landscape-specific (manual, not verifiable on desktop):
- Layout at 16:9 phone/tablet landscape; safe-area insets (notch/cutout) via `safe_margins()`.
- Touch targets ≥ 48dp (markers 176px, nav chips 190×84, medallions 84).
- Performance: 2D map has no SubViewport, so lower fill-rate/CPU than 3D; but the 3D hero stage still renders — measure FPS/memory on device.
- Back button/gesture behavior (Android system back) — not handled explicitly in either map; verify.
- Orientation lock landscape (project config features Mobile) — verify no portrait fallback.
- Visual: SVG backdrop scaling on varied aspect ratios (stretch KEEP_ASPECT_COVERED).

### Checks that require manual visual inspection (not automated):
- Marker placement vs. reference artwork.
- Guide character framing not overlapping markers/dock.
- Journey tracker readability.
- Crash modal overlay and dim blocking.
- Label text ("JUNGLE MISSION · SIMILE") wrapping.

---

## 9. Recommended Integration Strategy

1. **Do not switch yet in this phase** (audit only). Await approval.
2. In the next implementation phase (5.2.2 or a dedicated integration phase):
   a. Update `Flow` defaults (`return_scene`, `story_next_scene`, and reset helpers) to `res://scenes/world_map/world_map_2d.tscn`.
   b. Update all production screens listed in §3.2 to the 2D path (single coordinated pass).
   c. Update regression test expectations from `WorldMapScreen`/`world_map.tscn` to `WorldMap2DScreen`/`world_map_2d.tscn` where they assert map identity; keep assertion counts unchanged.
   d. Add a smoke entry that loads `world_map_2d.tscn` and verifies marker/node presence and one landmark routing.
   e. Keep `world_map.tscn`, `world_map_screen.gd`, and `adventure_map_3d.gd` untouched as rollback (optionally behind a debug flag or just retained).
   f. Run all five suites; require 512/0.
   g. Capture GUI screenshots of the 2D map in the running app and compare to reference.
3. Defer artwork refinement (reference fidelity) and pan/zoom decision to a later phase based on client feedback.

**Assumption:** Integration should make the 2D map the *default* active map while retaining 3D as rollback, rather than a runtime toggle. A toggle would double the navigation surface and is not justified by current requirements.

---

## 10. Exact Files That Would Need Modification in the Next Phase

Production (navigation):
- `scripts/data/flow.gd` (lines 9, 15, 27, 34, 44)
- `scripts/screens/welcome_screen.gd` (286)
- `scripts/screens/survivor_screen.gd` (233)
- `scripts/screens/story_screen.gd` (115, 129, 133)
- `scripts/screens/name_screen.gd` (203)
- `scripts/screens/lessons_screen.gd` (391, 405)
- `scripts/screens/home_screen.gd` (339, 343)
- `scripts/screens/session_hub_screen.gd` (78)
- `scripts/screens/session_end_screen.gd` (283, 295, 297, 299, 301, 320)
- `scripts/screens/mission_map_screen.gd` (90, 305)
- `scripts/screens/mini_lesson_screen.gd` (55, 272, 282)
- `scripts/screens/mastery_screen.gd` (51)
- `scripts/ui/crash_story_modal.gd` (223)
- `scripts/screens/world_map_screen.gd` (147, 554, 561, 568, 575, 602, 619, 633, 662) — only if 3D map remains reachable; otherwise leave as rollback

Tests (expectations, not weakening):
- `tools/flow_test.gd`
- `tools/nav_flow_test.gd`
- `tools/nav_stabilization_test.gd`
- `tools/m3_test.gd`, `tools/m4_test.gd` (where world-map identity is asserted)

Rollback (untouched):
- `scenes/world_map/world_map.tscn`
- `scripts/screens/world_map_screen.gd`
- `scripts/world/adventure_map_3d.gd`

---

## 11. Final Classification

**CONDITIONALLY READY** — Integration is possible, but specific issues must be resolved: coordinated entry-point migration (B1), test expectation updates (B2), automated smoke coverage of the 2D scene (B3), client visual approval (B4), and confirmation of pan/zoom requirement (B5). No critical functionality or compatibility gap was found in the 2D implementation itself; mission IDs, unlock chain, progression, save/load, mastery/finale/home routing, and Bag/Badges/How To/Progress controls are preserved.

---

## Verification Record

- Scene loading result: `world_map_2d.tscn` loads and instantiates headlessly; `_ready` completes; all expected markers/UI nodes present; no parse or script errors (probe run, 2026-11-12).
- Script/resource validation: both scene files valid (load_steps=2, single ext_resource script); script extends `FigulexoraScreen`.
- Navigation trace: documented in §3 with exact files and line numbers.
- Regression test results: all five suites pass at baseline — flow 34/0, m3 146/0, m4 163/0, nav_flow 49/0, nav_stab 120/0 (512/0 total), exit code 0 each, run with `--qa-fresh-profile --qa-fresh-reset` on 2026-11-12.
- Warnings: standard end-of-run RID/ObjectDB leak warnings (pre-existing, benign, not failures).
- Checks requiring manual visual inspection: listed in §8 (Android device, marker placement, guide framing, label wrapping). Android compatibility was NOT claimed from desktop testing.

**Facts vs. assumptions:** All structural claims in §§2–5 and §7 (B1–B3, B6) are verified by direct file inspection and test runs. B4 (visual approval), B5 (pan/zoom requirement), and the default-vs-toggle assumption in §9 are assumptions/recommendations pending client confirmation.
