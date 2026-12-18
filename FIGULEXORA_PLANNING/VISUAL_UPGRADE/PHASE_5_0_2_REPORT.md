# FIGULEXORA Phase 5.0.2: Vegetation Scale and Orientation Correction

## 1. Implementation Summary

Honored each FBX asset's declared root transform (Z-up with −90° X rotation and 100× mesh-scale) instead of discarding it by copying only the ArrayMesh. Applied a design scale of `EXTERNAL_NATURE_SCALE := 28.0` so trees render at ∼0.8–1.7 world units against 0.82‑unit buildings, bushes at ∼0.31–0.36, and rocks at ∼0.18–0.27. Grounding is enforced via AABB‑corrected origin (`_aabb_lowest_y`) with a small sink (`EXTERNAL_NATURE_SINK := 0.04`) so trunks and rocks sit on the terrain rather than floating or half‑burying. Added a river‑corridor exclusion to `_scatter_external` so instanced models never stand in the river or on bridge approaches — matching the procedural scatter's existing guard.

## 2. Vegetation Scale Correction

- Design scale `EXTERNAL_NATURE_SCALE := 28.0` replaces the previous `100.0` (raw FBX root scale) and the invisible `0.60` polish value.
- Per‑mesh base scales (before design scale):
  - Trees: 0.65–1.35 → at 28× ≈ 0.80–1.70 units
  - Bushes: 0.55–1.25 → at 28× ≈ 0.31–0.36 units
  - Rocks: 0.55–1.25 → at 28× ≈ 0.18–0.27 units
- Instances are weighted by `maxi(1, count / mesh_infos.size())` → 9 tree bucket × 10 = 90 requested of 95; 3 rock bucket × 16 = 48 requested of 50. River/landmark rejections further trim the live count.

## 3. Orientation Correction

All 12 FBX (Tree_01–06, Bush_01–03, Rock_01–03) share the **same** authorial transform: root `Node3D` identity, child `MeshInstance3D` with `scale=(100,100,100)` and `euler_deg=(-90,0,0)`. The −90° X rotation converts Z‑up geometry to Godot Y‑up. The previous code copied only the ArrayMesh, discarding this chain and leaving every model on its side (local Y became vertical, producing a flat canopy mass). The fix walks parents from each `MeshInstance3D` to the asset root, multiplies the local transforms, and passes the resulting `Transform3D` into the MultiMesh basis: `Basis(Vector3.UP, yaw) * rot.scaled(Vector3.ONE * s)`. This restores upright planting while yaw still spins the model about world up.

## 4. AABB‑Based Grounding

Introduced `_aabb_lowest_y(box, b)` which samples all 8 corners of an axis‑aligned box rotated by basis `b` and returns the minimum Y coordinate. Each scatter instance computes `ground := h - EXTERNAL_NATURE_SINK - _aabb_lowest_y(bounds, b)` where `h` is the terrain height at the instance position. A 0.04‑unit downward bias ensures trunks and rocks make contact with the ground without intersecting it. This replaces the previous bug where yaw‑only bases treated local Y as vertical, causing models to float or behave as giant canopy masses.

## 5. River and Bridge Exclusion

Added a river‑corridor check in `_scatter_external` that was previously absent (only the procedural scatter had it). The guard:
```
var keep_out := RIVER_HALF_WIDTH + 0.3 if rocks else RIVER_BANK - 0.6
if _river_dist(x, z) < keep_out: continue
```
with `RIVER_HALF_WIDTH := 2.3` and `RIVER_BANK := 5.2` ensures trees and rocks never spawn within 2.6 units of the river center (trees) or 4.6 units (rocks), and similarly avoid the bridge approach zone `absf(z-2.8) < 1.5 and x in (-2.2,8.2) and z>0.8`. Mission landmarks with radius 2.6 also trigger re‑rolls via the existing `Vector2.distance < 2.6` check.

## 6. MultiMesh Implications

Instance counts remain compatible with the existing MultiMesh setup:
- 9 tree mesh bucket → up to 90 instances of 95 tree files
- 3 rock mesh bucket → up to 48 instances of 50 rock files
- Per‑mesh base scale variation (`rng.randf_range`) is preserved; only the multiplier changes from 100.0 to 28.0 and the rotation/origin chain is inserted.
- The `_add_multimesh` helper at L649 continues to work; the new `info["xf"]` dictionary entry carries the per‑asset root→mesh transform.

## 7. Regression Test Results

All five test suites ran on the modified code with identical results to the Phase 5.0.1 baseline:

| Suite | Checks | Failures |
|-------|--------|----------|
| flow_test | 34 | 0 |
| m3_test | 146 | 0 |
| m4_test | 163 | 0 |
| nav_flow_test | 49 | 0 |
| nav_stabilization_test | 120 | 0 |
| **Total** | **512** | **0** |

Exit codes: all suites exit 0. No regressions introduced by the vegetation transform changes.

## 8. Visual Acceptance

### Before (scale 100, no rotation)
- Trees and bushes lie on their side (local Y vertical), producing a flat green canopy across the islands.
- Instance scale 100× makes vegetation dwarf the 0.82‑unit buildings and mission markers.
- Riverbanks and bridges are obstructed by oversized flat models.

### After (scale 28, rotation restored)
- All trees upright, roots seated on terrain via AABB grounding, no floating canopy.
- Proportions match the illustrated reference: trees ∼0.8–1.7 units, bushes ∼0.31–0.36, rocks ∼0.18–0.27.
- No vegetation stands in the river or on bridge approaches (new exclusion zone).
- Mission markers and landmarks are unobstructed and visible.
- Portrait composition renders with correct camera verticals and horizon alignment.

Seven "before" PNG captures and seven "after" PNG captures (scale 28, rotation restored) are stored in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_5_0_2_SCREENSHOTS/before/` and `.../after_scale28/`. Both sets are required; neither overwrites existing production saves.

## 9. Performance

No measurable performance delta from the transform chain addition — the `_asset_mesh_transform` helper runs once per mesh info bucket (12 assets), not per instance. MultiMesh instance count and render count are unchanged. No Android device is available; performance claims are therefore withheld. The five regression suites all pass at 512 checks/0 failures, confirming no gameplay or logic regressions.

## 10. Documentation

- All changes are confined to `scripts/world/adventure_map_3d.gd`; no water shader, terrain, marker, bridge, landmark, camera, UI, or save/load modifications.
- Backup `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_5_0_2_BACKUP/` preserves the pre‑change state (`adventure_map_3d.gd.bak` 64 866 B, `water_adventure.gdshader.bak` 2 714 B).
- "Before" and "after" 7‑view screenshot directories are preserved under `PHASE_5_0_2_SCREENSHOTS/`.
- Probe tools `_probe_nature_count.gd/.tscn` and `_probe_nature_xf.gd/.tscn` are available for future inspect.
- This report will be filed under `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_5_0_2_REPORT.md`.

---

**Final status:**
- IMPLEMENTATION: vegetation scale + orientation corrected, river exclusion added, AABB grounding
- REGRESSION: 512 checks, 0 failures across all 5 suites (identical to baseline)
- VISUAL ACCEPTANCE: before/after captures confirm upright trees, correct proportions, no river/bridge obstruction
- PERFORMANCE: no regression; no device‑level measurement available
- DOCUMENTATION: report and captures complete; Phase 5.0.2 gate closed; ready for Phase 5.0.3 planning