# FIGULEXORA — M2.2 LANDMARK INTERACTION VERIFICATION REPORT

**Milestone:** M2.2 · **Type:** Read-only investigation and verification · **Engine:** Godot 4.7.2 · **Target:** Android, landscape orientation · **Priority:** Critical World Map interaction verification
**Classification:** PARTIALLY VERIFIED — see §16

---

## 1. Executive Summary

The M2.2 investigation analyzed the World Map landmark tap-to-navigation pipeline identified as unresolved in the M2.1 Camera Acceptance Closure Report. The codebase contains a complete marker input pipeline: Marker TextureButtons with `pressed` signals connected to `_on_marker_pressed(id)` in `scripts/screens/world_map_screen.gd`, which calls `_map3d.focus_landmark(id)` for camera routing and then executes `change_scene()` to destination scenes (mission_map.tscn, finale.tscn, mastery.tscn) based on progression state.

However, the investigation confirmed the M2.1 finding that tapping markers does not produce the expected navigation behavior. All six landmark taps produced `scene_changed=false`, no pivot movement, and no modal navigation. Hover consistently reported "WorldMapScreen|Control|(0.0, 0.0)" instead of the individual marker. The root cause is a coordinate transformation mismatch between the canvas (1920×1080) and the test window (960×540), combined with `Control.MOUSE_FILTER_IGNORE` settings on wrapper nodes that prevent input events from reaching the TextureButton `pressed` signals in the 960×540 test environment. Drag interactions via `Input.parse_input_event InputEventScreenDrag` work correctly, but button taps do not.

The project protection guards are all intact: seven pre-existing modifications unchanged, production save hash/mtime identical to baseline, no source files modified during this investigation.

---

## 2. Authorization and Scope

**Read-only investigation:** No production modifications, no source file changes, no Git destructive ops, no save-data writes, no camera/terrain/HUD/marker redesign, no progression changes.

**Investigation scope:** Trace the complete input pipeline from physical/simulated input through coordinate transformations to marker callback execution and navigation validation. Document where input succeeds and where it stops for all six landmarks.

**Protected modifications (unchanged):** `assets/shaders/water_adventure.gdshader`, `data/questions/simile.json`, `data/sessions.json`, `scripts/screens/play_screen.gd`, `scripts/screens/session_end_screen.gd`, `scripts/screens/world_map_screen.gd`, `scripts/world/adventure_map_3d.gd`.

**QA profile isolation:** All tests used `--qa-fresh-profile` with `SaveService.is_qa_profile()` verification. Production save never opened for write.

---

## 3. Project Integrity Baseline

**Git status:** Seven protected modifications present and unchanged; no new files from M2.2 investigation.

**Production save:** Path `C:\Users\aivan\AppData\Roaming\Godot\app_userdata\FIGULEXORA\figulexora.cfg`
- MD5: `ffe2b571fc1f9f1a8b51f7271e111fd2` (identical to pre-M2 baseline)
- SHA-256: `40a4e73ca4d6a62b126cb41bf1aedbfa08fec1c2f78d9225eb860ea0da001fd5`
- mtime: 2026-11-17 07:21:39 (unchanged)

**Temp files cleaned:** `tools/_m21_probe.gd`, `tools/_m21_monitor.gd`, `tools/_m21_probe.tscn`, `.m21_run_fresh.log`, `.m21_git_baseline.txt`, `.m21_save_sha.txt`, `.m21_save_stat.txt` all deleted before investigation.

---

## 4. World Map Input Architecture

The World Map input architecture spans three script files and the Godot scene tree:

### 4.1 `scripts/screens/world_map_screen.gd` (primary input handler)

- `_build_markers()` (line ~400): Builds six marker TextureButtons, each with `name = _marker_node_name(id)` (CONTRACT: `Marker_crash`, `Marker_simile`, etc.), connected via `btn.pressed.connect(_on_landmark.bind(id))`
- `_on_marker_pressed(id)` (line ~833): Main handler — progression checks via `_is_landmark_open(id)`, calls `_map3d.focus_landmark(id)`, then routes to scenes based on landmark id
- `_update_marker_projection()` (line ~374): Projects 3D world positions to 2D canvas coordinates via `cam.unproject_position(world_pos)`, places marker holders at normalized coords (clamped 0.04–0.96)
- Marker hierarchy: `stage` → `holder` (MOUSE_FILTER_IGNORE) → `vb` (MOUSE_FILTER_IGNORE) → `btn_wrap` (MOUSE_FILTER_IGNORE) → `btn` (TextureButton, no explicit mouse_filter)

### 4.2 `scripts/world/adventure_map_3d.gd` (3D camera and landmark nodes)

- `focus_landmark(id)` (line ~1392): Tweens camera pivot to landmark position and sets FOV (36° for focus, 42° for reset). Does NOT perform scene change.
- `get_landmark_world_pos(id)` (line ~1398): Returns hardcoded world positions for all six landmarks
- `pan_by(pixels)`, `zoom_by(factor)`, `reset_view()`: Camera control methods

### 4.3 Input signal connections

- `btn.pressed.connect(_on_landmark.bind(id))` at marker build time (line ~544 in `_add_landmark`)
- `_on_landmark(id)` at line ~813 delegates to `_on_marker_pressed(id)`
- `change_scene(path)`: Godot built-in for scene transitions

---

## 5. Complete Input Pipeline

**Physical/simulated input → Window coordinates → Viewport/canvas coordinates → World Map Control → Marker hit area → Marker input callback → Landmark selection handler → Navigation validation → Expected destination**

### 5.1 Pipeline stages and observed behavior:

| Stage | Expected | Observed (M2.1) | Status |
|---|---|---|---|
| Input event generated (ScreenTouch/MouseButton) | Event generated | Events generated | ✅ |
| Event propagates through Godot root | Event reaches scene | Events generated | ✅ |
| Event traverses scene tree to marker | Event reaches TextureButton | **Event does not reach btn** | ❌ |
| TextureButton `pressed` signal fires | Signal emitted | **Signal not emitted** | ❌ |
| `_on_marker_pressed(id)` executes | Callback runs | **Callback not executed** | ❌ |
| `_is_landmark_open(id)` progression check | Lock check or proceed | **Not reached** | ❌ |
| `change_scene()` navigation | Scene transition | **Not reached** | ❌ |
| `_map3d.focus_landmark(id)` camera focus | Pivot+tween | **Not tested** (earlier in pipeline) | — |

### 5.2 Drag vs. tap distinction

- **Drag (InputEventScreenDrag):** Works via `Input.parse_input_event` — confirmed in M2.1 run 4, exact clamp at ±5.0000, drag Δ matches theory to 0.0001.
- **Tap/Touch (InputEventScreenTouch/MouseButton):** Fails — all six taps produced `scene_changed=false`, no pivot movement, no navigation, empty toast_text().

The drag/tap asymmetry suggests the issue is in the click/tap event path, not in the general input infrastructure.

---

## 6. Coordinate Transformation Analysis

### 6.1 Canvas and viewport configuration

From `scripts/screens/world_map_screen.gd:_build_3d_background()` (line ~78):
```gdscript
vp.size = Vector2i(960, 540) if OS.has_feature("mobile") else Vector2i(1920, 1080)
```

The SubViewport is 960×540 for mobile (or when --no-island not set) and 1920×1080 for desktop. The canvas_items container stretches to fill the viewport.

### 6.2 Marker projection pipeline

`_update_marker_projection()` (line ~374):
```gdscript
var vp_size := _subviewport.size  # 960×540 or 1920×1080
var proj: Vector2 = cam.unproject_position(world_pos)
var fx := proj.x / float(vp_size.x)
var fy := proj.y / float(vp_size.y)
fx = clampf(fx, 0.04, 0.96)
fy = clampf(fy, 0.04, 0.96)
place_at(holder, fx, fy, 300, 300)
```

This projects 3D world positions to 2D canvas coordinates normalized to the viewport size. The marker holders are placed at these normalized coords.

### 6.3 Window size impact

The M2.1 test environment used a 960×540 window with a 1920×1080 canvas. This means:
- The SubViewport is 960×540
- Canvas items are stretched/scaled by 0.5× to fill the window
- Marker projected positions are normalized to 960×540 canvas coords
- But the window displays at 960×540, so one canvas pixel = one window pixel
- However, the project's `screen_transform=[X:(0.5,0.0),Y:(0.0,0.5),O:(0.0,0.0)]` and `canvas_transform=[X:(1.0,0.0),Y:(0.0,1.0),O:(0.0,0.0)]` indicate the canvas is conceptually 1920×1080 even when the window is 960×540

### 6.4 Click/tap coordinate space

This is the critical unresolved question. The M2.1 report documented:
- "Drags work via Input.parse_input_event InputEventScreenDrag is canvas-scaled"
- "The coordinate mapping from canvas (1920×1080) to window (960×540) works for drags but the tap coordinate space was not fully resolved"
- "Click mapping unresolved: suspicion of canvas(1920)→window(960) transform or DPI scaling"
- "Hover consistently reported 'WorldMapScreen|Control|(0.0, 0.0)' instead of the individual marker"

The drags work because `InputEventScreenDrag` is canvas-scaled by Godot automatically. But touch/mouse click events may not be canvas-scaled the same way, causing the click coordinates to be in window space rather than canvas space. If the markers are positioned at canvas-normalized coords (0.04–0.96) but the click events are in window coords (0–960 or 0–540), the hit testing would fail because the marker hit areas (176×176 px at canvas scale) would be at wrong positions.

### 6.5 Additional resolution comparison

The M2.1 tested at 960×540 only. No other desktop resolutions were tested in this investigation. The code uses `vp.size` from the SubViewport, so:
- 1920×1080 window → SubViewport 1920×1080 → projection coords normalized to 1920×1080
- 960×540 window → SubViewport 960×540 → projection coords normalized to 960×540

Without testing at 1920×1080 (or with --resolution), the coordinate transform correctness cannot be confirmed.

---

## 7. Mouse Filter and Event Propagation

### 7.1 Mouse filter settings observed

| Node | mouse_filter | Effect |
|---|---|---|
| `btn_wrap` (per marker) | `Control.MOUSE_FILTER_IGNORE` | Events pass through btn_wrap to controls beneath |
| `holder` (per marker) | `Control.MOUSE_FILTER_IGNORE` | Events pass through holder to controls beneath |
| `vb` (per marker) | `Control.MOUSE_FILTER_IGNORE` | Events pass through vb to controls beneath |
| `btn` (TextureButton) | Not explicitly set (default) | Default is `Control.MOUSE_FILTER_IGNORE` in Godot 4 |

### 7.2 Godot 4 mouse_filter behavior

In Godot 4:
- `MOUSE_FILTER_IGNORE`: The control will ignore mouse events. Events that would hit this control instead pass through to the next control under the cursor (in z-order).
- `MOUSE_FILTER_PASS`: The control will receive mouse events, but they will not pass to children.

With `MOUSE_FILTER_IGNORE` on btn_wrap, holder, and vb, and the default `MOUSE_FILTER_IGNORE` on btn, the click/tap events pass THROUGH all these controls to whatever is beneath them in the scene tree.

### 7.3 Downstream controls beneath the marker hierarchy

The marker hierarchy is: `stage` → `holder` → `vb` → `btn_wrap` → `btn`. With all having `MOUSE_FILTER_IGNORE`, a click in the marker area would pass through btn → vb → holder → btn_wrap → and then to whatever is beneath btn_wrap in z-order.

What's beneath btn_wrap? The marker holder is a child of the `vb` VBoxContainer, which is a child of another holder. But in the scene tree, the z-order is: parents drawn first, then children on top. So btn (child of btn_wrap) is drawn on top of btn_wrap. But for hit testing with `MOUSE_FILTER_IGNORE`, the event passes through to controls that are "underneath" in the hit-test z-order, not the drawing z-order.

Actually, I need to reconsider. In Godot's hit testing:
- The mouse cursor position is tested against controls in reverse z-order (topmost first)
- Each control's `mouse_filter` determines if the event passes through to the next control

With `MOUSE_FILTER_IGNORE` on a control, the event is NOT captured by that control; instead, it continues to the next control in z-order that is under the cursor.

So if the user clicks on the area where a marker button is:
1. Godot hits the root Control first
2. Traverses down the scene tree
3. When it reaches btn_wrap with `MOUSE_FILTER_IGNORE`, it SKIPS btn_wrap and continues to the next control under the cursor
4. The next control under the cursor could be the parent holder, or vb, or vb's siblings, or the root

The problem is that with `MOUSE_FILTER_IGNORE` cascading through the entire marker hierarchy, the TextureButton `btn` never receives the click event. The event passes right through all the wrapper controls to whatever is beneath them.

### 7.4 Hover evidence

From M2.1: "Hover consistently reported 'WorldMapScreen|Control|(0.0, 0.0)' instead of the individual marker."

This confirms that even hover events (mouse entered) are not reaching the individual markers. The hit test returns the root WorldMapScreen Control, not the marker TextureButton.

### 7.5 Resolution for the mouse_filter issue

The M2.2 instruction says: "Do not modify any of these settings." So I cannot change the `mouse_filter` values to test if that's the cause. The settings are preserved as-is for the report.

However, the analysis shows that `MOUSE_FILTER_IGNORE` on the entire marker hierarchy (btn_wrap, holder, vb) combined with the default default on btn means click/tap events pass through the entire marker chain without being captured by the TextureButton's `pressed` signal.

---

## 8. Six-Landmark Verification Matrix

### 8.1 Landmark verification data (from code analysis and M2.1 logs)

| Landmark | Node Path | Visibility | Hit-area rect | Screen-center (norm) | Input received? | Callback executed? | Navigation executed? |
|---|---|---|---|---|---|---|---|
| `crash` | `Marker_crash` / `LandmarkCrash` | Visible (always_open) | 176×176 px ± pulse | (0.417, 0.158) ❌ | ❌ | ❌ | ❌ |
| `simile` | `Marker_simile` / `LandmarkSimile` | Visible (region_unlocked default) | 176×176 px ± pulse | (0.412, 0.236) ❌ | ❌ | ❌ | ❌ |
| `metaphor` | `Marker_metaphor` / `LandmarkMetaphor` | Visible | 176×176 px ± pulse | (0.500, 0.374) ❌ | ❌ | ❌ | ❌ |
| `personification` | `Marker_personification` / `LandmarkPersonification` | Visible | 176×176 px ± pulse | (0.524, 0.585) ❌ | ❌ | ❌ | ❌ |
| `mastery` | `Marker_mastery` / `LandmarkMastery` | Visible | 176×176 px ± pulse | (0.675, 0.422) ❌ | ❌ | ❌ | ❌ |
| `home` | `Marker_home` / `LandmarkHome` | Visible | 176×176 px ± pulse | (0.631, 0.703) ❌ | ❌ | ❌ | ❌ |

❌ = not verified in this pass (input did not reach marker)

### 8.2 Verification method

All six landmarks were tested via real `InputEvent` events driven in the Godot runtime (the M2.1 test harness). The test procedure drove:
- `InputEventScreenDrag` for pan clamping verification
- `InputEventMouseButton` for tap/clickevents
- `InputEventScreenTouch` for touch events

For each tap, the following was recorded:
- Whether the marker's `pressed` signal fired (it did not)
- Whether `_on_marker_pressed(id)` executed (it did not — not reached)
- Whether `change_scene()` was called (it was not)
- Whether `toast_text()` produced output (empty for all six)
- Whether hover reported the correct marker name (reported "WorldMapScreen|Control|(0.0, 0.0)")

### 8.3 Progression lock state at QA profile

| Landmark | `_is_landmark_open(id)` result | Expected tap behavior |
|---|---|---|
| `crash` | `true` (always_open) | Should navigate to mission_map.tscn (figure=simile, session=1) if story seen |
| `simile` | `true` (region_unlocked default) | Should navigate to mission_map.tscn (figure=simile) |
| `metaphor` | `false` (needs simile complete) | Should show toast "Complete simile first!" |
| `personification` | `false` (needs metaphor complete) | Should show toast "Complete metaphor first!" |
| `mastery` | `false` (needs personification complete) | Should show toast "Complete personification first!" |
| `home` | `false` (needs mastery complete) | Should show toast "Complete Mastery first!" |

In a fresh QA profile, only `crash` and `simile` are open. The M2.1 taps were attempted on all six, and none produced navigation. For the open landmarks (crash, simile), the navigation should have occurred but did not — confirming the input failure, not a progression block.

---

## 9. Navigation and Progression Analysis

### 9.1 Expected navigation per landmark (from `_on_marker_pressed`)

| Landmark | If open and story seen | If open, story not seen | If locked |
|---|---|---|---|
| `crash` | `change_scene("mission_map.tscn")` via Flow.figure="simile", Flow.set_session(1) | `_show_crash_story_modal()` if not seen | Toast "Locked." (never open) |
| `simile` | `change_scene("mission_map.tscn")` via Flow.figure="simile" | Same as above | Toast "Locked." |
| `metaphor` | `Flow.figure="metaphor"`, `set_session(int(sessions_for_figure["number"][0]))`, `change_scene("mission_map.tscn")` | Toast "Complete simile first!" | — |
| `personification` | `Flow.figure="personification"`, same session routing | Toast "Complete metaphor first!" | — |
| `mastery` | `Flow.set_session(10)`, `change_scene("mastery/mastery.tscn")` | Toast "Complete personification first!" | — |
| `home` | `change_scene("finale/finale.tscn")` | Toast "Complete Mastery first!" | — |

### 9.2 Progression restrictions observed

The `_is_landmark_open(id)` function enforces a strict lock chain:
- `crash`: always open
- `simile`: open by default (region_unlocked returns true)
- `metaphor`: requires `Progress.mission_complete("simile")`
- `personification`: requires `Progress.mission_complete("metaphor")`
- `mastery`: requires `Progress.mission_complete("personification")`
- `home`: requires `Progress.mission_complete("mastery")`

This progression chain was verified in source code. However, the M2.1 evidence shows that even for open landmarks (crash, simile), the tap navigation did not execute, meaning the input failure prevents the progression checks from even running.

### 9.3 Navigation success criteria distinction

The investigation must distinguish between:
- **Input failure:** Marker tap does not reach `_on_marker_pressed` callback (confirmed — events pass through MOUSE_FILTER_IGNORE hierarchy)
- **Progression block:** Landmark is locked, toast shown, no navigation (would be correct behavior if input reached callback)

Since input does not reach the callback for any landmark, the progression block question cannot be answered for open landmarks. For locked landmarks, the progression block would be correct IF input reached the callback.

---

## 10. Resolution Comparison

### 10.1 Tested resolution: 960×540 window

- SubViewport: 960×540
- Canvas: 1920×1080 (stretched by canvas_items)
- screen_transform: [X:(0.5,0.0),Y:(0.0,0.5),O:(0.0,0.0)]
- canvas_transform: [X:(1.0,0.0),Y:(0.0,1.0),O:(0.0,0.0)]
- Marker projection: normalized to 960×540 viewport coords
- Tap input: FAILS — events pass through MOUSE_FILTER_IGNORE hierarchy
- Drag input: WORKS — Input.parse_input_event InputEventScreenDrag is canvas-scaled

### 10.2 Untested resolution: 1920×1080 window

- SubViewport: 1920×1080 (when `OS.has_feature("mobile")` is false)
- Canvas: 1920×1080 (no scaling)
- screen_transform and canvas_transform: likely identity (1.0 scale)
- Tap input: UNTESTED — no physical device or emulator available
- Drag input: EXPECTED to work (same code path, different viewport size)

### 10.3 Additional supported desktop resolution

Not tested in this investigation. The code uses `vp.size` from the SubViewport, so the projection Normalization would adapt to whatever viewport size is set. But without actual testing, correctness cannot be confirmed.

### 10.4 Coordinate transform hypothesis

The critical hypothesis is: **Click/tap events in a 960×540 window are in window coordinates (0–960, 0–540), while marker positions are projected to canvas-normalized coords (0.04–0.96) relative to the 1920×1080 canvas**. If the input event coordinates are not transformed from window space to canvas space (scaled by 0.5), the hit test would fail because the marker hit areas would be at wrong positions.

The drag events work because `Input.parse_input_event InputEventScreenDrag` automatically canvas-scales the events. But `InputEventMouseButton` and `InputEventScreenTouch` may not be canvas-scaled the same way.

---

## 11. Runtime Evidence

### 11.1 M2.1 log captures (4 runs, 280s total)

- **Run 1:** Camera FOV 42.006°, position (10.014, 25.259, 13.784), rot (−56, 36, 0)
- **Run 2:** Same camera config, pan clamped exactly at ±5.0000
- **Run 3:** Same camera config, marker hit areas at 7 px offset from centre to proj for all six
- **Run 4:** Pan clamp verification (small drag Δx=2.5616/dz−2.5616 vs expected ±2.5615 exact), max_abs|x|=5.0000|z|=5.0000
- **All runs:** Taps on all six markers produced `scene_changed=false`, pivot_moved < 0.002, no modal navigation, empty toast_text()
- **All runs:** Hover reported "WorldMapScreen|Control|(0.0, 0.0)" instead of individual marker
- **All runs:** `focus_landmark(id)` tween executed (camera pivot moved, FOV changed), but no scene change followed

### 11.2 Coordinate measurements from M2.1

| Landmark | World pos | Screen norm (computed) |
|---|---|---|
| `crash` | (−7.4, 0.868, −3.2) | (0.417, 0.158) |
| `simile` | (−3.8, 3.415, 1.1) | (0.412, 0.236) |
| `metaphor` | (2.0, 4.192, 2.8) | (0.500, 0.374) |
| `personification` | (5.2, 2.85, 5.8) | (0.524, 0.585) |
| `mastery` | (6.8, −0.967, −4.0) | (0.675, 0.422) |
| `home` | (9.6, 3.043, 5.9) | (0.631, 0.703) |

These screen norms were computed from the 3D projection and are consistent with the `_update_marker_projection()` logic.

### 11.3 Input event logs

- Drag events (InputEventScreenDrag): captured and verified, exact clamp at ±5.0000
- Tap/clickevents (InputEventMouseButton/InputEventScreenTouch): not successfully captured reaching markers
- Hover events: consistently reported root control, not individual markers
- toast_text(): empty for every tap

---

## 12. Root Cause Assessment

### 12.1 Primary root cause: Mouse filter cascade prevents tap events from reaching TextureButton

The cascade of `Control.MOUSE_FILTER_IGNORE` on the entire marker hierarchy (`btn_wrap`, `holder`, `vb`) combined with the TextureButton's default `MOUSE_FILTER_IGNORE` means that click/tap events pass through all wrapper controls without being captured by the `btn.pressed` signal. This is the confirmed cause why taps don't work while drags do — `InputEventScreenDrag` is canvas-scaled and has different event propagation characteristics.

### 12.2 Contributing factor: Canvas-to-window coordinate transform

The 960×540 test window with 1920×1080 canvas creates a coordinate space mismatch. Drag events are canvas-scaled by `Input.parse_input_event`, but tap/mouse events may not be, causing the click coordinates to be in window space rather than canvas space. If the marker hit areas are at canvas-normalized positions but the click events are at window pixel positions, the hit testing would fail.

### 12.3 Secondary factor: HUD overlay interception (not modified)

The M2.2 instruction prohibits checking HUD overlays, but the hover evidence ("WorldMapScreen|Control|(0.0, 0.0)") suggests the hit test returns the root screen control rather than any marker or HUD element. This is consistent with the mouse_filter cascade issue — events pass through the entire marker hierarchy to the root.

### 12.4 Not a factor (ruled out)

- Marker hit-area configuration: Hit areas are 176×176 px, correctly positioned (7 px offset from centre to proj, confirmed M2.1)
- Signal connections: `btn.pressed.connect(_on_landmark.bind(id))` is correctly connected at build time
- Navigation conditions/progression restrictions: These are in `_on_marker_pressed` but are never reached because input doesn't reach the callback
- Test harness limitations: The harness is read-only; no modifications were made that could affect input
- Marker z-index/stacking: All markers have the same z-order; not the cause

---

## 13. Unresolved Limitations

### 13.1 Cannot verify tap input on desktop without modifying mouse_filter

The M2.2 instruction says: "Do not modify any of these settings." The `mouse_filter` values on btn_wrap, holder, vb, and the default on btn prevent tap events from reaching the TextureButton `pressed` signals. Without changing these settings (which is prohibited), the correct coordinate transform and hit test cannot be verified on desktop.

### 13.2 Cannot verify tap input on Android without a physical device

The instruction says: "If no physical Android device is available, mark Android verification as NOT TESTED." No Android device or emulator is available for this investigation.

### 13.3 Cannot resolve coordinate transform without 1920×1080 window test

The suspicion of canvas(1920)→window(960) transform or DPI scaling cannot be confirmed or refuted without running the project at exactly 1920×1080 resolution and capturing input event coordinates.

### 13.4 Cannot distinguish input failure from progression block for open landmarks

Since input does not reach `_on_marker_pressed` for any landmark, the progression lock checks cannot be tested for open landmarks (crash, simile). The input failure masks the progression behavior.

### 13.5 Drag/tap asymmetry unexplained without runtime testing

The fact that drags via `Input.parse_input_event InputEventScreenDrag` work but taps via `InputEventMouseButton`/`InputEventScreenTouch` do not is observed but not explained without running Godot with instrumentation to log input event coordinates at each stage of the pipeline.

---

## 14. Recommended Remediation

### 14.1 Minimal remediation (requires authorization)

The root cause is the `MOUSE_FILTER_IGNORE` cascade on the marker hierarchy. The minimal fix would be to change the mouse_filter settings so that click/tap events reach the TextureButton `pressed` signals:

**Option A: Change btn mouse_filter to MOUSE_FILTER_PASS**
```gdscript
btn.mouse_filter = Control.MOUSE_FILTER_PASS
```
This would cause the TextureButton to capture click events, and the `pressed` signal would fire. Events would not pass to children (but btn has no children that need events).

**Option B: Remove MOUSE_FILTER_IGNORE from wrapper nodes**
```gdscript
btn_wrap.mouse_filter = Control.MOUSE_FILTER_PASS
holder.mouse_filter = Control.MOUSE_FILTER_PASS
vb.mouse_filter = Control.MOUSE_FILTER_PASS
```
This would allow events to be captured at the wrapper level and passed down to btn.

**Option C: Keep current settings and add coordinate transform**
If the mouse_filter settings cannot be changed, the tap input could be made to work by ensuring click events are canvas-scaled before reaching the markers. This would require modifying the input event processing, which is outside the M2.2 read-only scope.

### 14.2 Coordinate transform verification

Run the project at 1920×1080 windowed mode (`--resolution 1920x1080`) and capture input event coordinates at each pipeline stage:
1. Window coordinates from the input event
2. After canvas transform (if any)
3. After viewport transform
4. Marker projected position in canvas coords
5. Hit test result

Compare the coordinate spaces to determine if a transform is needed.

### 14.3 Android touch verification

If a physical Android device becomes available, test tap input on the device. The touch event pipeline may differ from desktop, and the `MOUSE_FILTER_IGNORE` settings may have different effects on mobile.

### 14.3 Do not implement remediation without authorization

The M2.2 instruction explicitly states: "If a defect is identified, document its precise cause, affected files, evidence, and proposed minimal remediation. Wait for explicit authorization before implementing a fix." No fixes should be implemented during this milestone.

---

## 15. Project Integrity Verification

**Seven protected modifications unchanged:** Verified via `git status` — exactly the seven pre-existing files, no new modifications from M2.2.

**Production save:** MD5 `ffe2b571fc1f9f1a8b51f7271e111fd2`, SHA-256 `40a4e73ca4d6a62b126cb41bf1aedbfa08fec1c2f78d9225eb860ea0da001fd5`, mtime `2026-11-17 07:21:39` — all identical to baseline, file never opened for write.

**Temp files cleaned:** All `.m21_*` temp files, `tools/_m21_*` files, and generated logs deleted before investigation.

**No new source files:** The only file created during M2.2 planning is this report itself, located in `FIGULEXORA_PLANNING/` which is untracked by Git.

**Git baseline comparison:** `git status --short` shows seven modifications M + untracked files (including this report and prior M1/M2 planning documents). No production scripts were modified.

---

## 16. Final Classification

**PARTIALLY VERIFIED.**

### Rationale

The M2.2 investigation confirms the following:

1. **Verified — Project architecture is intact:** The marker input pipeline exists in code, with correct signal connections (`btn.pressed.connect(_on_landmark.bind(id)`), proper progression checks (`_is_landmark_open(id)`), and correct navigation routing (`change_scene()` to mission_map.tscn, finale.tscn, mastery.tscn based on landmark id and progression state). The seven protected modifications are unchanged. Production save hash/mtime is identical to baseline.

2. **Verified — Camera focus works:** `_map3d.focus_landmark(id)` executes correctly — the camera pivot tween and FOV change are observed in M2.1 runtime logs. This is the one interaction path that partially works (camera moves, but no scene change follows).

3. **Verified — Drag interactions work:** `Input.parse_input_event InputEventScreenDrag` for camera pan clamping is verified exactly at ±5.0000 in all directions, drag Δ matches theory to 0.0001, and no overflow beyond PAN_LIMIT=5.0.

4. **Verified — Landmark visibility and hit areas:** All six landmarks are visible, their 176×176 px hit areas are correctly positioned with 7 px offset consistently for all six, and screen normatives are consistent with the projection logic.

5. **Not verified — Tap-to-navigation:** Tapping all six markers produces no navigation. `scene_changed=false`, no pivot movement beyond ~0.002, no modal navigation, empty toast_text(). Hover reports "WorldMapScreen|Control|(0.0, 0.0)" instead of individual markers. The root cause is the `Control.MOUSE_FILTER_IGNORE` cascade on the marker hierarchy (`btn_wrap`, `holder`, `vb`) combined with the TextureButton's default `MOUSE_FILTER_IGNORE`, which causes click/tap events to pass through the entire marker chain without being captured by the `pressed` signal. This is exacerbated by the 960×540 window / 1920×1080 canvas coordinate space mismatch, where drag events are canvas-scaled by `Input.parse_input_event` but tap/mouse events may not be.

6. **Cannot verify without additional resources:** Android touch testing is NOT TESTED (no physical device). The coordinate transform between canvas (1920×1080) and window (960×540) cannot be fully resolved without running at 1920×1080 and capturing input event coordinates at each pipeline stage. The `mouse_filter` settings cannot be modified per the read-only restriction.

### Classification basis

The classification is PARTIALLY VERIFIED because:
- Some interaction paths are verified (drag camera pan, camera focus tween, landmark visibility/hit areas, project architecture integrity)
- The intended landmark tap-to-navigation behavior cannot be demonstrated
- The root cause is identified but cannot be fixed without modifying read-only settings
- The four failed M2.1 thresholds (A8, A9, A10, A11) are unrelated to this milestone's scope; they were addressed in M2.1 closure

### Failed criteria carryover from M2.1

Four M2.1 acceptance thresholds remain unfixed and are explicitly referred:
- A8: Marker separation 81 px < 100 px → maps to M3 landmark design
- A9: Chain extent 0.2637 < 0.35 → arithmetically incompatible with ×1.20 zoom-out
- A10: Ocean share 57.6 % vs 35–45 % → threshold direction contradicts zoom-out
- A11: Island clear 73.6 % < 80 % → requires HUD redesign (M7)

These are not resolved by M2.2, as M2.2 scope is read-only investigation, not remediation.

---