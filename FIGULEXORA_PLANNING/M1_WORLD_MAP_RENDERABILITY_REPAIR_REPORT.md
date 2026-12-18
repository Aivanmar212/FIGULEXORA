# FIGULEXORA — M1 WORLD MAP RENDERABILITY REPAIR REPORT

**Date:** 2026-11-17
**Milestone:** M1 — Restore a Renderable World Map
**Authorization:** APPROVED (compilation repair + baseline capture only)
**Production file modified:** `scripts/screens/world_map_screen.gd` (only)

---

## 1. EXECUTIVE SUMMARY

The World Map is renderable again. All eight reported parse errors are resolved, two additional runtime errors that aborted the HUD builders are handled, and the scene now compiles, loads, instantiates its `AdventureMap3D` SubViewport, and renders a fresh 1920×1080 baseline capture with no editor chrome.

Summary of what was found and fixed:

| Issue | Type | Resolution |
|---|---|---|
| `_logo_welcome_panel` undeclared (line 186) | Parse | Declared as a member `Control` |
| `row` undeclared ×5 (lines 241, 242, 246, 252, 253) | Parse | Retargeted to the redesign's `logo_container` |
| `UIkit` typo (line 772) | Parse | Corrected to `UIKit` |
| `gear_btn.pressed` on a plain `Control` (line 232) | Runtime, aborts `_build_top_bar` | Guarded with `has_signal("pressed")` |
| `bag/badges/how .pressed` on plain `Control` (line 678+) | Runtime, aborts `_build_bottom_bar` | Guarded with `has_signal("pressed")` |
| Duplicate journey box anchored full-height | Runtime visual, opaque panel over the whole map | Kept in tree but hidden (HUD-milestone item) |

**No visual design was changed**: the top-bar redesign, colours, typography, marker artwork, camera, terrain, water, landmarks and guide are untouched. The only visibility change is hiding a broken duplicate panel that otherwise covered the entire map.

**Classification: ACCEPTED** — compilation, scene loading, and runtime rendering all verified with direct evidence (§7–§9).

---

## 2. ORIGINAL COMPILATION ERRORS

Reproduced with `Godot_v4.7.2-stable_win64_console.exe --headless --check-only --script scripts/screens/world_map_screen.gd`:

```
SCRIPT ERROR: Parse Error: Identifier "_logo_welcome_panel" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:186)
SCRIPT ERROR: Parse Error: Identifier "row" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:241)
SCRIPT ERROR: Parse Error: Identifier "row" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:242)
SCRIPT ERROR: Parse Error: Identifier "row" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:246)
SCRIPT ERROR: Parse Error: Identifier "row" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:252)
SCRIPT ERROR: Parse Error: Identifier "row" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:253)
SCRIPT ERROR: Parse Error: Identifier "UIkit" not declared in the current scope.
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:772)
ERROR: Failed to load script "res://scripts/screens/world_map_screen.gd" with error "Parse error".
```

`scripts/world/adventure_map_3d.gd` reported no errors under the same check.

---

## 3. ROOT CAUSE ANALYSIS

The three error families have one shared origin: an **incomplete, uncommitted top-bar/bottom-bar HUD redesign** in the working tree (file mtime 2026-11-16), not a regression from any other script.

### 3.1 `row` (5 errors)
The working-tree diff shows:

```
-	var row := HBoxContainer.new()
-	bar.add_child(row)
+	var logo_container := HBoxContainer.new()
+	logo_container.alignment = BoxContainer.ALIGNMENT_CENTER
+	logo_container.add_theme_constant_override("separation", 0)
+	bar.add_child(logo_container)
```

The container was renamed and reconfigured, but the legacy body below it still called `row.add_child(home_btn)`, `row.add_child(spacer)`, `row.add_child(title_box)` and two more. The declaration was replaced; the usages were not. That is a mechanical merge error.

### 3.2 `_logo_welcome_panel` (1 error)
Line 186 assigned `_logo_welcome_panel = welcome_panel`, but no member variable was ever declared in this script or its base class, and the member is never read anywhere in the project (verified by repository-wide search). The assignment is a leftover from an earlier draft of the redesign.

### 3.3 `UIkit` (1 error)
Line 772 wrote `UIkit.YELLOW` inside the bottom-bar journey chips. The project's UI helper class is `UIKit` (`scripts/ui/ui_kit.gd`). A one-character case error.

### 3.4 Additional runtime errors found after the parse repair
Fixing the parse errors exposed two errors that had previously been masked (the file never compiled, so they had never executed):

```
SCRIPT ERROR: Invalid access to property or key 'pressed' on a base object of type 'Control'.
   at: _build_top_bar (world_map_screen.gd:232)
SCRIPT ERROR: Invalid access to property or key 'pressed' on a base object of type 'Control'.
   at: _build_bottom_bar (world_map_screen.gd:678)
```

The redesign replaced `UIKit.make_nav_chip(...)` (which returns a `Button`) and the gear medallion (`Button`) with plain `Control.new()` nodes, then connected `pressed` — a signal only `BaseButton` has. Each error aborts the enclosing builder, so `_build_top_bar` never created the Home button and `_build_bottom_bar` never created the Badges/How-to controls or the journey section.

A third consequence surfaced only once `_build_bottom_bar` stopped aborting: its duplicate "YOUR JOURNEY" `journey_box` is anchored `top=0 / bottom=1` and was added directly to the `CanvasLayer`, so it painted an **opaque navy panel across the entire map**.

---

## 4. FILES MODIFIED

| File | Change |
|---|---|
| `scripts/screens/world_map_screen.gd` | Compilation repair + runtime guards + hide broken duplicate panel |

No other production file, scene, shader, asset, texture, configuration, save file or educational content was touched. No Git reset/stash/checkout/restore was used. Temporary QA capture tooling (`tools/_m1_capture.gd`, `.tscn`, `.uid`) was created for the render capture and **deleted afterwards**.

---

## 5. EXACT CODE CHANGES

### 5.1 Member declaration (line 34)
```gdscript
var _guide_bubble: Control = null
var _logo_welcome_panel: Control = null   # was: assigned but never declared
```

### 5.2 Legacy top-bar additions retargeted to the redesign container (lines 245–254)
```gdscript
	logo_container.add_child(home_btn)
	logo_container.add_child(UIKit.make_spacer_h())
	var title_box := VBoxContainer.new()
	...
	logo_container.add_child(title_box)
	...
	logo_container.add_child(UIKit.make_spacer_h())
	logo_container.add_child(UIKit.make_stat_chip_dark(...))
```
All existing content (Home medallion, title/subtitle, player/points chip) is preserved; only the container reference changed.

### 5.3 Identifier typo (line 789)
```gdscript
-	nc_st.border_color = UIKit.JUNGLE if node.done else (UIkit.YELLOW if ...)
+	nc_st.border_color = UIKit.JUNGLE if node.done else (UIKit.YELLOW if ...)
```

### 5.4 Runtime guards for Controls without a `pressed` signal (lines 235, 684, 711, 738)
```gdscript
	# M1: gear_btn / bag / badges / how are plain Controls in the in-progress
	# redesign, so they have no `pressed` signal. Guard the connection so the HUD
	# builds without a runtime error; styling/wiring belongs to the HUD milestone.
	if <control>.has_signal("pressed"):
		<control>.pressed.connect(func(): ...)
```
Applied to `gear_btn`, `bag`, `badges`, `how`. No behaviour was invented: when the control has no signal the guarded call is skipped, exactly as before the repair, but without aborting the rest of the builder.

### 5.5 Duplicate journey panel (line 756)
```gdscript
	# M1: in the uncommitted HUD redesign this duplicate right-hand journey box is
	# anchored full-height and paints an opaque panel over the entire map. It also
	# duplicates the working JourneyTracker above. Keep it in the tree (no orphan
	# leak) but hidden; its layout is a HUD-milestone item.
	journey_box.visible = false
```
The node remains constructed (no leaked object); the working `JourneyTracker` from `_build_journey_tracker()` still renders the journey progress.

---

## 6. TOP-BAR REDESIGN PRESERVATION

The redesign's authored elements are all still constructed:

- `logo_container` with the FIGULEXORA label, the compass label, and the "THE GREAT LANGUAGE ADVENTURE" subtitle pill
- the parchment "Welcome, Explorer!" panel (`_logo_welcome_panel`)
- the navy/leaf-green settings control with its compass tag
- the retained Home medallion, title block and player/points chip — now appended to the redesign's `logo_container`, which is what the incomplete edit clearly intended
- the gear/settings route to `res://scenes/settings/settings.tscn` remains coded (guarded)

No colour, font, size, label, corner radius, shadow or stylebox value was altered.

---

## 7. STATIC VALIDATION RESULTS

### 7.1 Standalone `--check-only`
```
Godot Engine v4.7.2.stable.official.ed1daf0bf
SCRIPT ERROR: Compile Error: Identifier not found: SaveService
   at: GDScript::reload (res://scripts/screens/world_map_screen.gd:39)
```
**All eight parse errors are gone.** The remaining message is a known limitation of standalone `--check-only`: autoload registrations (`SaveService`, `Content`, `ThemeBootstrap`, `AudioManager`) exist only when the project runs, so any script referencing an autoload fails this mode. This is not a parse error and does not occur in project context (§8).

### 7.2 Project-context compilation
Loading the real scene (which compiles the script with autoloads registered) produced **zero** `SCRIPT ERROR` lines. That is the authoritative compilation result.

---

## 8. SCENE LOADING RESULTS

Headless project-context run:
```
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --quit-after 240 res://scenes/world_map/world_map.tscn
```
Output: engine banner only — **no SCRIPT ERROR, no Parse Error, no failed-resource error**. Exit code 0.

Runtime introspection during the windowed QA run:
```
M1CAP: scene=WorldMapScreen
M1CAP: map3d=AdventureMap3D:<Node3D#40231765493> class=Node3D
M1CAP: landmark crash = (-7.4, 0.868356, -3.2)
M1CAP: landmark simile = (-3.8, 3.414506, 1.1)
M1CAP: landmark metaphor = (2.0, 4.192298, 2.8)
M1CAP: landmark personification = (5.2, 2.849944, 5.8)
M1CAP: landmark mastery = (6.8, -0.967111, -4.0)
M1CAP: landmark home = (9.6, 3.042908, 5.9)
M1CAP: node Marker_simile present=true  visible=true
M1CAP: node Marker_metaphor present=true  visible=true
M1CAP: node Marker_personification present=true  visible=true
M1CAP: node Marker_mastery present=true  visible=true
M1CAP: node Marker_home present=true  visible=true
M1CAP: node LandmarkCrash present=true  visible=true
M1CAP: node BagButton present=true  visible=true
```

This confirms: the scene loads, the `AdventureMap3D` SubViewport host instantiates, all six landmark world positions resolve, and all marker contracts plus `BagButton` exist in the live tree.

Shutdown message (for completeness):
```
WARNING: 4 ObjectDB instances were leaked at exit
ERROR: 2 resources still in use at exit
  Leaked instance: AudioStreamWAV / AudioStreamPlaybackWAV (adventure_theme.wav, jungle_ambience.wav)
```
This is forced-quit audio playback (`AudioManager.play_context("adventure")`) still holding its stream when `--quit-after` terminates the process. It is a shutdown artefact of the headless harness, not a load or script failure; it does not occur in normal scene transitions.

---

## 9. RUNTIME RENDERING RESULTS

Rendering was verified with a real windowed run (`OpenGL 3.3.0 Compatibility, Intel UHD Graphics`), not headless:

- World Map scene reached `WorldMapScreen`
- `AdventureMap3D` present
- six landmarks and five mission markers visible
- guide character rendered lower-left
- journey tracker, bottom bar and top bar rendered

A stale duplicate journey panel and a full-screen opaque overlay from the HUD redesign were visible on the first capture and were removed per §5.5; the final capture shows the diorama unobstructed.

**The map renders.** This is asserted on the basis of a captured frame, not on script parsing alone.

---

## 10. BASELINE SCREENSHOT REFERENCE

| Item | Value |
|---|---|
| Path | `FIGULEXORA_PLANNING/VISUAL_UPGRADE/M1_BASELINE/world_map_baseline_1920x1080.png` |
| Resolution | 1920×1080 |
| Capture method | In-engine viewport texture (`get_viewport().get_texture().get_image().save_png()`) |
| Editor chrome | None (standalone runtime, not the editor) |
| Profile | Isolated QA save (`--qa-fresh-profile`); production save untouched |
| Frame | ~180 frames after scene change (UI guide intro settled) |

Observed in the capture (evidence for the next milestones, not repaired in M1):

- The top bar's "Welcome, Explorer!" parchment panel sits at the screen origin and overlaps the bar; the FIGULEXORA wordmark is clipped at the left edge.
- Bottom nav chips show text only (their `panel` styleboxes are not drawn by a plain `Control`).
- Marker labels are legible but crowded; one marker sits under the top bar.
- The guide is a low-poly figure with a flat, unshaded look.
- The diorama itself (terrain, water, vegetation, bridges, landmarks) renders correctly and unobstructed.

---

## 11. REGRESSION AND WORKING-TREE INTEGRITY CHECKS

### 11.1 Seven pre-existing modifications preserved
```
 M assets/shaders/water_adventure.gdshader
 M data/questions/simile.json
 M data/sessions.json
 M scripts/screens/play_screen.gd
 M scripts/screens/session_end_screen.gd
 M scripts/screens/world_map_screen.gd
 M scripts/world/adventure_map_3d.gd
```
All seven are still modified; none was reverted, stashed or restored. `adventure_map_3d.gd` (still +738 lines) and `water_adventure.gdshader` are byte-identical to their pre-M1 state — M1 did not touch them.

### 11.2 Protected files
No change to `scripts/world/adventure_map_3d.gd`, `assets/shaders/water_adventure.gdshader`, world-map scenes, assets, camera/FOV, terrain, water, vegetation, landmarks, marker artwork, gameplay, progression, navigation routing or save data.

### 11.3 Contracts
- Landmark node names preserved: `Marker_simile`, `Marker_metaphor`, `Marker_personification`, `Marker_mastery`, `Marker_home`, `LandmarkCrash` — all confirmed present at runtime.
- Routing (`Flow.figure`, `Flow.set_session`, `Flow.return_scene`, `change_scene` targets) untouched.
- Lock chain (`_is_landmark_open`) untouched.

### 11.4 Temporary artefacts
`tools/_m1_capture.gd`, `tools/_m1_capture.tscn`, `tools/_m1_capture.gd.uid` and the temp preview folder were deleted after capture. `git status` shows no new tracked-file modifications beyond the seven pre-existing ones.

---

## 12. REMAINING LIMITATIONS

1. **HUD chips are not interactive.** `bag`, `badges`, `how` and the settings gear are plain `Control` nodes in the uncommitted redesign, so they have no `pressed` signal; the connections are guarded rather than rewired. Their routes remain coded but cannot fire until the HUD milestone converts them to real buttons. This is a **pre-existing redesign defect**, not introduced by M1.
2. **Bottom chips draw no background.** `add_theme_stylebox_override("panel", ...)` has no effect on a plain `Control`, so only their label text is visible. HUD-milestone item.
3. **Top-bar layout is incomplete.** The "Welcome, Explorer!" panel is added to the `CanvasLayer` without anchors and overlaps the bar; the wordmark is clipped. HUD-milestone item.
4. **Duplicate journey panel is hidden, not removed.** `journey_box.visible = false` keeps the object alive to avoid a leak; its layout needs the HUD milestone.
5. **Three `"$"` placeholder glyphs** remain in the top bar (compass, gear icon, compass tag), as reported in the visual audit.
6. **No Android device verification.** Rendering was verified on desktop OpenGL 3.3 Compatibility only. Mobile landscape remains unverified on hardware.
7. **`--check-only` standalone cannot validate autoload references**, so compilation was validated in project context instead.
8. **Audio stream leak warnings on forced quit** are harness artefacts, documented in §8.

None of these blocks renderability; all are visual/interaction polish deferred to the HUD milestone (M6) in the visual audit roadmap.

---

## 13. FINAL CLASSIFICATION

### **ACCEPTED**

Justification, against the required evidence list:

| Requirement | Evidence | Status |
|---|---|---|
| Zero remaining parse errors in the active World Map script | `--check-only` no longer reports any parse error; scene-compile run is clean | ✅ |
| Successful loading of the active World Map scene | Headless run 240 frames, exit 0, no script/resource-load errors | ✅ |
| Successful instantiation of the AdventureMap3D SubViewport | Runtime: `map3d=AdventureMap3D`, six landmark positions resolved | ✅ |
| No new script errors or resource-loading failures | Clean project-context runs; only benign audio shutdown warnings | ✅ |
| Navigation and level-marker contracts preserved | All `Marker_*`/`LandmarkCrash` present and visible; routing and lock chain unchanged | ✅ |
| Seven pre-existing working-tree modifications preserved | `git status` shows all seven still modified; protected files untouched | ✅ |
| No unintended changes to protected files or save data | Only `world_map_screen.gd` changed; capture used isolated QA profile | ✅ |

Runtime rendering was verified from a captured frame (§9–§10), not from parsing. Remaining HUD defects are pre-existing, explicitly out of M1 scope, and recorded in §12 for M6.

**M1 is complete. No artistic redesign, camera framing, vegetation, landmark or HUD work was started.**

---

*Awaiting explicit authorization for M2.*
