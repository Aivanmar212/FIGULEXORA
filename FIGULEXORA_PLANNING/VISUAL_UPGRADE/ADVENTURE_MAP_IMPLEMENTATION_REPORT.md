# FIGULEXORA — Adventure Map Implementation Report

**Phase:** C (adventure map) of the post-pilot visual upgrade.
**Date:** 2026-11-09 · **Engine:** Godot 4.7.2 · landscape.

---

## 1. Result

The diorama is now a coherent tropical island: a carved river runs from the mastery ridge to the southern sea, banks are sandy and stone-lined, a plank bridge crosses the water on a trail from the simile clearing, and the terrain reads in altitude bands instead of one flat green. The camera can be pinched and dragged on touch, and the authored landmark framing is preserved.

Evidence: `screenshots/ui_modernization/12_world_map.png`, `13_mission_map_simile.png`, `14_mission_map_metaphor.png`.

## 2. Files changed

| File | Change |
|---|---|
| `scripts/world/adventure_map_3d.gd` | River centreline + channel carving, terrain colour bands, river water mesh + bank stones, bridge and trail, riverbank palms + flowers, camera `zoom_by` / `pan_by` / `reset_view`, FOV ownership fix, locked-material fix, metaphor landmark rescaled. |
| `scripts/screens/world_map_screen.gd` | `_unhandled_input` forwards drag, pinch, wheel and middle-drag to the map. Marker buttons still consume their own taps. |

No change to unlocks, progress, session routing, question data or save keys.

## 3. River system

- `RIVER_PATH` — 8 control points from (8.2, −7.4) on the mastery ridge to (−12.6, −9.4) in the sea.
- `_river_samples(56)` — Catmull-Rom interpolation for a smooth curve.
- `_river_dist()` — distance to the polyline; used by both the terrain mesh and the scatter exclusions.
- `_height_at()` — blends terrain height toward −0.95 inside a 2 m core with a smooth bank falloff to 4.6 m, so the channel is genuinely carved, not painted.
- `_build_river_channel()` — builds a triangle strip ribbon at y = −0.06 using `assets/shaders/water_adventure.gdshader` (alpha/roughness fallback if the shader is absent), plus one `MultiMesh` of shore stones at the bank edge.

## 4. Terrain readability

Mesh resolution raised to 64×64 divisions (4,225 vertices, single mesh). Vertex colours now combine:

1. noise-varied grass (`#2A8B45` → `#135C2C`),
2. bleached beach below y ≈ 0.42 (`#C9B078`),
3. rocky high ground above y ≈ 2.05 (`#7C8288`, up to 75 % blend),
4. sandy river banks (`#CBB482`) with a dark wet bed (`#8C7A52`) inside the channel.

Colours are converted `srgb_to_linear()` before being written to vertex colour, keeping the authored saturation after filmic tonemapping.

## 5. Bridge and trail

- Trail from the simile clearing (−3.8, 1.1) south to the beach, skipping the river span.
- Wooden bridge at the crossing: deck, seven planks, two rails, six posts, all instanced boxes on existing `wood` / `wood_d` materials.
- River and trail corridors are excluded from tree/rock scatters, so nothing grows through the deck or blocks the walk.

## 6. Vegetation

- Existing canopy/trunk/rock/bush instancing kept (Android-friendly `MultiMesh`).
- **Palms**: 2 MultiMeshes (trunk + five-frond fan) placed along both banks, height 2.2–2.9 m, jittered and skipped where the terrain is too low.
- **Flowers**: 90 tiny instanced blossoms split between gold and red so the ground has FIGULEXORA accent colour without extra draw calls.
- Scatter now rejects positions inside the river bank, the bridge trail, and within 2.15 m of a landmark.

## 7. Landmarks and lock treatment

- The metaphor vignette was 3.2 × 8.8 units and dominated the frame; it is scaled to 0.45 so it reads as a river stop with a boat rather than a pool.
- Locked landmarks are grey without transparency — they now read as inaccessible statues rather than glass.
- Landmark positions, unlock ids and marker UI mapping are untouched.

## 8. Camera and touch

```gdscript
zoom_by(factor)   # FOV clamped 24–52
pan_by(pixels)    # pivot clamped ±7.5 units
reset_view()      # back to the authored framing
```

- `_base_fov` now owns the FOV; `_process` adds the ±0.35° breathing on top of it, which fixes the old bug where `focus_figure()`'s zoom was immediately overwritten.
- `focus_figure()` still tweens the pivot and sets `_base_fov` per landmark (now 39–40° so more of the island is visible around the focused marker).
- Camera height raised to 17 units for a slightly more top-down adventure-map read.
- Input: one-finger drag pans, pinch magnifies, mouse wheel zooms, right-click resets. Marker taps are consumed by their buttons, so panning never triggers a landmark.

## 9. Known limitations

1. The river is generated, not authored; from very low angles the ribbon edge can reveal its thin geometry. It is not visible from the play camera.
2. No authored foam/flow-map texture — the water uses the existing project shader.
3. No physical Android device was available, so pinch/drag were only exercised through code paths and desktop equivalents, not on a phone.
4. Locked landmarks are flat-grey by design; there is no "unlock reveal" animation.

## 10. Verification

- 512/512 checks green after the change (flow 34, m3 146, m4 163, nav_flow 49, nav_stab 120).
- Screenshots regenerated and inspected; previous "glass plate" defect and the oversized metaphor slab are gone.
- No APK export performed, per instruction.
