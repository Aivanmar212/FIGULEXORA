# Android Performance Report — Phase 3

**Date:** 2026-11-09
**Renderer:** Godot 4.7.2 Mobile (`renderer/rendering_method="mobile"`), landscape 1920×1080, Vulkan (host Intel UHD at capture; target Android GPU is weaker — budget assumed).

## 1. What was added (cost)

| Item | Cost | Mitigation |
| :--- | :--- | :--- |
| 3D character SubViewports | ≤1 live at a time in practice (Splash 512², Welcome 512², Lessons 512×640, Survivor preview 512² — none co-mounted; Play/Explore/Simulate use `Diorama` only, no character viewport) | `UPDATE_ALWAYS` but single 62-bone skeleton + 4 meshes; camera static except frustum (no zoom); transparent bg; freed on scene change |
| Procedural state math | ~10 bones × sin/euler × quaternion compose per frame (~<0.02 ms); `_state_offsets()` dictionary literal per frame (small) | No allocation in hot loop beyond a 9-entry dict; integer enum compare |
| 2D SVG tweens | ≤3 looping (idle) + one-shots; `scale/rotation/modulate` only | `SINE` loops on tiny `TextureRect`s; killed with scene |
| Press/hover/pulse | per-button 0.08–0.24 s tweens, `scale` only | `has_meta` latches prevent stacking; pivots cached |
| Diorama sway | 6 trunks × `rotation.z` sin | Trivial; no shader/material churn; lean preserved via meta |
| Water/map | **Unchanged** — existing `water_adventure.gdshader` `TIME` waves + camera sway + rotor (already shipping) | No new particles, no new transparent overlays |
| Particles | **None added** (zero) | — |
| Transparent overlays | 2 gradient `TextureRect`s (hero backdrop) + existing scrims | Static `GradientTexture2D` (8×256 / 256²), no per-frame update |

## 2. Viewport budgeting

- Splash: 1×512² character + 1 overlay backdrop. Welcome: same. Lessons: 1×512×640. Survivor: 1×512² (pre-existing). Worst-case Android phone shows **max 2 small SubViewports** (viewport + diorama `UPDATE_ALWAYS` 1280×720 in Play/SessionHub, pre-existing). New total draw: skeleton (1 draw call set, 4 meshes) + podium — negligible vs. the diorama scene (hundreds of primitives).
- No `UPDATE_WHEN_VISIBLE` change needed — `UPDATE_ALWAYS` is required for turntable/idle drives; scenes that don't host a stage don't pay.

## 3. Leaks / lifecycle

- Tweens bound to `Control`/`Node3D` lifetimes; `add_press_animation` guards `is_instance_valid`. `_sway` holds valid `MeshInstance3D`s only (scene's own children).
- `play_state`/`set_spin` are plain var sets — no timers or threads.
- Shot-runner leak spam (`RID`/`ObjectDB`) is pre-existing harness noise (present before Phase 3, verified identical counts).

## 4. Orientation / offline

Landscape untouched. All assets local (FBX/SVG/procedural). No APIs, no network, no telemetry. `set_process(orbit)` still gates diorama ticking; stages tick only while mounted.

## 5. Field checks (not in this harness)

- Run on a 5" Android phone: Splash 3D + pulse + pop should hold 60 fps (single small viewport + static checker).
- Confirm no one-finger touch interference: SubViewports are `MOUSE_FILTER_IGNORE` wrap + stage input ignored (taps fall to `_gui_input`).
