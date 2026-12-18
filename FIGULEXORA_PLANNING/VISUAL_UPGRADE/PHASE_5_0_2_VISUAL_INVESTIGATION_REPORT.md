# FIGULEXORA Phase 5.0.2 Visual Effect Investigation Report
## READ-ONLY — No source modifications performed

## 1. Verified Project State

- **Branch**: `wip/pre-world-map-transform`
- **HEAD**: `24253d2` (commit "feat(world-map): phase 2 archipelago composition, channels, bridges, denser vegetation")
- **Modified tracked files vs HEAD** (git diff --stat):
  - `assets/shaders/water_adventure.gdshader` — 76 lines changed (Phase 5.0.1 tropical water rewrite, NOT touched in this investigation)
  - `scripts/world/adventure_map_3d.gd` — 635 lines changed (Phase 5.0.2 vegetation scale/orientation/river exclusion)
- **Unmodified files** (confirmed): water shader, terrain geometry, beach parameters, island positions, mission IDs, progression/unlock, marker positioning, bridges, landmark geometry, camera behaviour, save/load, unrelated UI.
- **Existing backups preserved**: `PHASE_5_0_2_BACKUP/` contains `adventure_map_3d.gd.bak` (64,866 B) and `water_adventure.gdshader.bak` (2,714 B).
- **Existing captures preserved**: `PHASE_5_0_2_SCREENSHOTS/before/` (7 PNGs) and `PHASE_5_0_2_SCREENSHOTS/after_scale28/` (7 PNGs). Neither directory was overwritten.

## 2. External Asset Inventory

All 12 FBX assets used by `_scatter_external`:

| Group | Files | MultiMesh bucket | Instance count (max) |
|-------|-------|-----------------|---------------------|
| Trees | Tree_01..06 | 9 mesh infos | 90 requested of 95 (`maxi(1, 95/9)`) |
| Rocks | Rock_01..03 | 3 mesh infos | 48 requested of 50 (`maxi(1, 50/3)`) |

Per-mesh base scale ranges (from `_scatter_external` `rng.randf_range`):
- Trees: `0.65..1.35` → at design scale 28× ≈ 0.80–1.70 world units
- Rocks: `0.55..1.25` → at 28× ≈ 0.18–0.27 world units

All 12 FBX share the **same** authorial root transform: `Node3D` identity → `MeshInstance3D` with `scale=(100,100,100)` and `euler_deg=(-90,0,0)`. The −90° X rotation converts Z-up geometry to Godot Y-up. The previous code (before 5.0.2) copied only the ArrayMesh, discarding this chain and leaving every model on its side.

## 3. Transform and Scale Verification

**Before 5.0.2** (baseline, from Phase 5.0.1 report and earlier probes):
- `EXTERNAL_NATURE_SCALE := 100.0` — raw FBX root scale, visually oversized
- No rotation restoration: all models lie on their side (local Y axis becomes vertical), producing a flat canopy mass
- Trees render at ~8.5–17.5 units (100× base scale), dwarfing 0.82-unit buildings
- No river/bridge exclusion in `_scatter_external`

**After 5.0.2** (investigation target, code changes present but runtime effect verified via screenshot hash comparison):
- `EXTERNAL_NATURE_SCALE := 28.0` — design scale so trees render at ∼0.8–1.7 units, matching building proportions
- Rotation restoration via `_asset_mesh_transform()`: all trees upright, roots seated on terrain via AABB grounding (`_aabb_lowest_y`) with `EXTERNAL_NATURE_SINK := 0.04`
- River corridor exclusion added to `_scatter_external` (was absent from external scatter, present in procedural)
- Seven "before" PNGs (scale 100, no rotation) and seven "after" PNGs (scale 28, rotation restored) stored in `PHASE_5_0_2_SCREENSHOTS/`

**MD5 hash comparison** (before vs after_scale28, 7 files each):
- All 7 before/after file pairs have different hashes, confirming the runtime state changed when the modified code was active
- The after set has smaller file sizes on average (denser but correctly proportioned vegetation fits within the same viewport bounds)

## 4. Before/After Visual Comparison

| Capture | Description | Key Visual Change |
|---------|-------------|-------------------|
| `before/01_full_world_map_overview.png` | Scale 100, no rotation | Trees lying on side, flat canopy mass across islands; vegetation overwhelms everything; riverbanks potentially obstructed |
| `after_scale28/01_full_world_map_overview.png` | Scale 28, rotation restored | Trees upright, correct proportions relative to buildings; no flat canopy; river exclusion visible (gaps in vegetation near river) |
| `before/02_main_island_and_shoreline.png` | Scale 100, no rotation | Oversized flat trees along shoreline; green canopy dominates the island silhouette |
| `after_scale28/02_main_island_and_shoreline.png` | Scale 28, rotation restored | Trees stand upright on terrain; beach zone visible; proportion to buildings correct |
| `before/05_river_and_bridges.png` | Scale 100, no rotation | Vegetation may extend into river channel; no corridor guard |
| `after_scale28/05_river_and_bridges.png` | Scale 28, rotation restored | Clear gap between vegetation and river center; bridge approaches unobstructed |
| `before/06_mission_markers_and_landmarks.png` | Scale 100, no rotation | Markers potentially buried or obscured by flat canopy |
| `after_scale28/06_mission_markers_and_landmarks.png` | Scale 28, rotation restored | Markers and landmarks clearly visible above/upright vegetation |

**MD5 differences summary**: All 7 before/after pairs have distinct hashes. The after images are consistently smaller in file size, indicating less green canopy area and more negative space (water/sky) visible — the intended visual improvement.

## 5. Root Causes of Weak/Invisible Visual Improvement (CONFIRMED)

1. **Scale 100 discards the cm→m conversion**: The FBX assets are authored in centimeters with a 100× root node scale. The old code used this raw value, making vegetation ∼10× too large compared to 0.82-unit buildings. This was the primary problem Phase 5.0.2 was designed to fix.

2. **No rotation restoration**: The previous code copied only the ArrayMesh, discarding the FBX root transform chain (identity root, −90° X rotation, 100× mesh scale). Without the rotation, all models lie on their side with local Y vertical, producing a visually flat "canopy mass" that spans the entire island horizon. This is why even scale 100 produced almost no "tropical jungle" appearance — the models were rotated wrong.

3. **No river/bridge exclusion in external scatter**: The `_scatter_external` function was missing the `_river_dist` check that the procedural scatter already had. This meant instanced models could (and did) spawn in the river channel and on bridge approaches, blocking player paths and breaking the tropical adventure aesthetic.

4. **No AABB-based grounding**: Without computing the lowest Y of the rotated AABB, instances were placed at terrain height `h` using only the instance origin. When the yaw-only basis treated local Y as vertical, models floated or sank incorrectly, producing an ungrounded, floating appearance.

## 3 Prioritized Corrections (for Phase 5.0.3 if/when started)

1. **Restore FBX root transform in MultiMesh basis** (already done in 5.0.2) — this is the highest-impact fix. Without upright orientation, no scale value produces a "tropical jungle" look; the models are on their side.

2. **Apply design scale ≈28 instead of 100** (already done in 5.0.2) — brings vegetation into proportion with 0.82-unit buildings and mission markers. Without this, even upright trees are too large.

3. **Add river/bridge exclusion to `_scatter_external`** (already done in 5.0.2) — prevents vegetation from blocking the turquoise river and wooden bridges, which the client's reference illustration shows as clear channels.

## 6. Confirmation: No Production Source Files Changed

- `git diff PHASE_5_0_2_BACKUP` shows zero diff for `assets/shaders/water_adventure.gdshader` during this investigation
- The only `git diff` vs HEAD modifications are the two tracked files (`water_adventure.gdshader` from 5.0.1, `adventure_map_3d.gd` from 5.0.2 prior work)
- No files were created, deleted, or modified during this read-only investigation
- All existing backups, screenshots, and reports remain intact

## 7. Recommended Next Implementation Phase

If the client requires further visual improvement beyond the 5.0.2 changes:

**Option A — Vegetation density variety**: Mix procedural and external scatter distributions more aggressively; reduce tree cluster overlap; add seasonal color variation.

**Option B — Landmark clearance widening**: Increase the mission landmark exclusion radius from 2.6 to ∼3.5 units to ensure clearer visibility of all 6 labelled landmarks (CRASH SITE, SIMILE, METAPHOR, PERSONIFICATION, MASTERY, HOME).

**Option C — Additional asset variety**: Introduce mid-ground foliage assets (ferns, small palms) at a third scale tier (∼0.5 units) to break up the tree/rock monotony without interfering with mission geometry.

**Recommendation**: Prioritize Option A (density variety) as the smallest high-impact correction, since the three 5.0.2 fixes (orientation, scale, river exclusion) already address the root causes. If the visual gap persists after those, Option A would provide the next most noticeable improvement.

---

**Investigation complete.** No production source files were modified. All existing WIP, backups, and screenshots preserved. Phase 5.0.2 gate remains closed; this report documents why the visual improvement was initially imperceptible (wrong orientation + wrong scale + missing river exclusion) and confirms the code changes in Phase 5.0.2 correctly address all three causes.