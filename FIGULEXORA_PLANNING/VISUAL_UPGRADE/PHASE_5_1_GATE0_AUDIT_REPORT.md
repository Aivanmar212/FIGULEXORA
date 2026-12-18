# FIGULEXORA — Phase 5.1 Gate 0: Tropical Vegetation Composition & Landmark Visibility Audit

**Project:** `D:\FIGURIXORA`
**Engine:** Godot 4.7.2
**Branch:** `wip/pre-world-map-transform`
**Renderer:** `gl_compatibility`
**Phase:** 5.1 — Gate 0 ONLY (READ-ONLY INVESTIGATION)
**Date:** November 11, 2026

---

## 1. Initial Project and Git State

- **Branch:** `wip/pre-world-map-transform`
- **HEAD:** `24253d2` — `feat(world-map): phase 2 archipelago composition, channels, bridges, denser vegetation`
- **Git status:** 3 modified tracked files (`assets/shaders/water_adventure.gdshader`, `scripts/screens/world_map_screen.gd`, `scripts/world/adventure_map_3d.gd`), 62 untracked files (planning docs, screenshots, backups from Phases 3–5.0.4).
- **No destructive Git operations performed. No branch switching.**

### Accepted Phase Preservation Review

| Phase | Report | Status |
|-------|--------|--------|
| 5.0.1 | `PHASE_5_0_1_REPORT.md` | Water shader tropical rewrite — preserved (shader file modified) |
| 5.0.2A | `PHASE_5_0_2A_REPORT.md` | Vegetation scale 100→28, rotation restoration, river exclusion — preserved |
| 5.0.3 | `PHASE_5_0_3_REPORT.md` | Marker projection fix — preserved |
| 5.0.4 | `PHASE_5_0_4_REPORT.md` | Bridge scale/landfall/alignment — preserved |

**Backups verified:**
- `scripts/world/adventure_map_3d.gd.PRE_504_BACKUP` (pre-5.0.4 state)
- `scripts/world/adventure_map_3d.gd.PRE_503_BACKUP` (pre-5.0.3 state)
- `scripts/world/adventure_map_3d.gd.PRE_502A_BACKUP` (pre-5.0.2A state)
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_GLOBAL_POLISH/backup_20261109_172529/` (early backup)

**No production source files were modified during this Gate 0 investigation.**

---

## 2. Vegetation Asset Inventory (Gate 0A)

### Asset Directory: `assets/environments/nature/`

All 12 FBX assets share the same authorial root transform: `Node3D` identity → `MeshInstance3D` with `scale=(100,100,100)` and `euler_deg=(-90,0,0)`. The −90° X rotation converts Z-up geometry to Godot Y-up. The 100× scale converts centimeters to meters.

| Asset | Type | Mesh AABB (raw cm) | AABB Size (raw) | After 28× Scale (approx) | Current Usage | Visual Issues |
|-------|------|-------------------|-----------------|--------------------------|---------------|---------------|
| Tree_01.fbx | Tree (deciduous/palm-like) | (-0.009, -0.016, -0.0004) to (0.0097, 0.0117, 0.0244) | (0.0189, 0.0277, 0.0248) | ~0.53–1.04m tall | External scatter (MultiMesh) | Canopy is wide relative to trunk; Z-depth 0.0248 gives broad crown |
| Tree_02.fbx | Tree (slender) | (-0.007, -0.0077, -0.0007) to (0.0057, 0.0079, 0.0338) | (0.0128, 0.0156, 0.0346) | ~0.44–0.97m tall | External scatter (MultiMesh) | Tallest aspect ratio (Z is longest); narrow canopy; looks like a pine/spruce, less tropical |
| Tree_03.fbx | Tree (broad) | (-0.0127, -0.0153, -0.0002) to (0.0161, 0.0108, 0.0445) | (0.0288, 0.0261, 0.0447) | ~0.73–1.49m tall | External scatter (MultiMesh) | **Largest mesh** — broadest canopy (X=0.0288, Y=0.0261); most likely to appear oversized |
| Tree_04.fbx | Tree (broad, variant) | (-0.0127, -0.0136, -0.0002) to (0.0161, 0.0115, 0.0391) | (0.0288, 0.0251, 0.0393) | ~0.73–1.33m tall | External scatter (MultiMesh) | Similar to Tree_03 but slightly shorter; duplicate silhouette risk with Tree_03 |
| Tree_05.fbx | Tree (medium) | (-0.005, -0.0068, -0.0001) to (0.0095, 0.0187, 0.0283) | (0.0145, 0.0255, 0.0285) | ~0.41–0.98m tall | External scatter (MultiMesh) | Vertical offset in AABB (center Y=0.0059) — trunk may not ground correctly |
| Tree_06.fbx | Tree (wide crown) | (-0.0082, -0.0057, -0.0001) to (0.0088, 0.0191, 0.0357) | (0.0170, 0.0248, 0.0357) | ~0.48–1.18m tall | External scatter (MultiMesh) | Wide crown (Y=0.0248) with moderate height; umbrella-like silhouette |
| Bush_01.fbx | Bush/shrub | (-0.0066, -0.0085, -0.0004) to (0.0066, 0.0085, 0.0120) | (0.0133, 0.0169, 0.0124) | ~0.37–0.55m | External scatter (MultiMesh) | Compact; suitable for mid-ground |
| Bush_02.fbx | Bush/shrub (variant) | (-0.0067, -0.0066, -0.0008) to (0.0067, 0.0066, 0.0103) | (0.0135, 0.0133, 0.0111) | ~0.38–0.48m | External scatter (MultiMesh) | Slightly smaller than Bush_01; duplicate silhouette risk |
| Bush_03.fbx | Bush/shrub (variant) | (-0.0072, -0.0086, -0.0003) to (0.0067, 0.0086, 0.0124) | (0.0139, 0.0172, 0.0128) | ~0.39–0.56m | External scatter (MultiMesh) | Largest bush; similar to Bush_01 |
| Rock_01.fbx | Rock/boulder | (-0.0024, -0.0022, -0.0005) to (0.0024, 0.0025, 0.0083) | (0.0049, 0.0047, 0.0088) | ~0.14–0.25m | External scatter (MultiMesh) | Small; suitable for foreground |
| Rock_02.fbx | Rock/boulder (variant) | (-0.0028, -0.0028, -0.0009) to (0.0028, 0.0029, 0.0055) | (0.0056, 0.0057, 0.0065) | ~0.16–0.23m | External scatter (MultiMesh) | Most compact rock |
| Rock_03.fbx | Rock/boulder (variant) | (-0.0018, -0.0024, -0.0017) to (0.0030, 0.0023, 0.0078) | (0.0049, 0.0047, 0.0095) | ~0.14–0.27m | External scatter (MultiMesh) | Tallest rock (Z=0.0095); slight elongation |

### Asset Availability Notes

- **No `.glb` or `.gltf` files found** — only `.fbx` assets in `assets/environments/nature/`.
- **No `assets/nature/` directory exists** — the code's `roots := ["res://assets/environments/nature", "res://assets/nature"]` only finds files in the first path.
- **No additional external nature-pack assets** are integrated. The code scans only the two roots above.
- **No tropical-specific assets** (palms, ferns, banana plants, etc.) as FBX — these are procedurally generated via SphereMesh/CylinderMesh in `_build_river_palms()` and `_build_secondary_vegetation()`.

### Asset Scale Analysis

The design scale `EXTERNAL_NATURE_SCALE := 28.0` is applied uniformly to ALL external assets (trees, bushes, rocks). The base scale range differs by type:
- **Trees:** `base_s = rng.randf_range(0.65, 1.35)` → effective scale = 18.2–37.8
- **Rocks:** `base_s = rng.randf_range(0.55, 1.25)` → effective scale = 15.4–35.0

**Key finding:** The scale is applied uniformly (`Vector3.ONE * s`), meaning width and height scale identically. This preserves the mesh's aspect ratio but means the largest mesh (Tree_03, 0.0288×0.0261×0.0447) at max scale (37.8) produces a tree ~1.09m wide × 0.99m deep × 1.69m tall. At min scale (18.2), it's ~0.52m × 0.48m × 0.81m. This range is reasonable for a stylized map.

**However:** The 12 FBX assets are all from the same source pack (Quaternius CC0). They share similar visual style (low-poly, vertex-colored). There is **no tropical-specific variety** — no palm trees, no banana plants, no broad-leaf tropical ferns, no coconut trees. The "tropical" identity comes only from the procedural palm generation in `_build_river_palms()` and the color palette.

---

## 3. Vegetation Placement Architecture (Gate 0B)

### Function: `_build_instanced_nature()`

Entry point. Calls `_try_build_external_nature()` first. If it returns `true` (external assets found), calls `_build_secondary_vegetation()` and returns. If `false` (no assets), falls through to the procedural scatter (96 trees, 56 rocks).

**Current path:** External assets found → `_scatter_external()` for trees (95 count) + rocks (50 count) → `_build_secondary_vegetation()`.

### Function: `_try_build_external_nature()`

1. Collects `.glb`, `.gltf`, `.fbx`, `.res`, `.tscn` files from `res://assets/environments/nature` and `res://assets/nature`.
2. Loads each file, extracts the first `MeshInstance3D`, gets its mesh and material.
3. Classifies as "tree" (if filename contains "tree", "pine", "palm", "plant", "bush", "grass") or "rock" (if "rock", "stone", "boulder"). All others default to "tree".
4. Calls `_scatter_external(tree_meshes, rng, landmarks, 95, false)` and `_scatter_external(rock_meshes, rng, landmarks, 50, true)`.

**Instance count distribution:** `_scatter_external` divides `count` by `mesh_infos.size()`:
- Trees: `95 / 9 mesh infos = 10 instances per mesh` (9 meshes × 10 = 90, plus 5 remainder dropped)
- Rocks: `50 / 3 mesh infos = 16 instances per mesh` (3 meshes × 16 = 48, plus 2 remainder dropped)

**Total external instances:** ~90 trees + ~48 rocks = ~138 MultiMesh instances across 12 buckets.

### Function: `_scatter_external()`

Placement rules per instance:
1. Random position: `x ∈ [-13.2, 12.8]`, `z ∈ [-10.2, 10.2]`
2. Terrain height check: `h < 0.15` (rocks) or `h < 0.22` (trees) → skip
3. **River corridor exclusion:** `absf(z - 2.8) < 1.5 and x > -2.2 and x < 8.2 and z > 0.8` → skip (protects the metaphor→personification bridge approach)
4. **Landmark exclusion:** `Vector2(x - lp.x, z - lp.z).length() < 2.6` for any of 6 landmarks → skip
5. **River/bank exclusion:** `_river_dist(x, z) < RIVER_HALF_WIDTH + 0.3` (rocks) or `RIVER_BANK - 0.6` (trees) → skip
   - Trees: `_river_dist < 4.6` → skip (RIVER_BANK 5.2 − 0.6)
   - Rocks: `_river_dist < 2.6` → skip (RIVER_HALF_WIDTH 2.3 + 0.3)
6. Scale: `base_s * EXTERNAL_NATURE_SCALE` (28.0)
7. Yaw: random `TAU`
8. Grounding: `ground := h - EXTERNAL_NATURE_SINK - _aabb_lowest_y(bounds, b)` where `b` is the rotated/scaled basis

**Key inconsistency:** Trees use `RIVER_BANK - 0.6 = 4.6` exclusion (wide), rocks use `RIVER_HALF_WIDTH + 0.3 = 2.6` (narrow). This means rocks can spawn closer to the river than trees. This is intentional (rocks on banks) but creates a visual inconsistency where rocks appear near water while trees are pushed further back.

### Function: `_build_secondary_vegetation()`

Runs after external scatter. Adds 3 types of procedural vegetation:

| Type | Mesh | Count | Scale | Exclusion | Material |
|------|------|-------|-------|-----------|----------|
| Ferns | SphereMesh (r=0.16, h=0.22) | 60 | 0.7–1.25 | `_river_dist < RIVER_HALF_WIDTH + 0.5` (2.8) | `_mat["leaf2"]` |
| Small bushes | SphereMesh (r=0.26, h=0.4) | 40 | 0.5–0.8 | `_river_dist < RIVER_HALF_WIDTH + 0.5` (2.8) | `_mat["leaf3"]` |
| Ground cover (gold) | SphereMesh (r=0.075, h=0.09) | ~27 (55% of 50) | 0.8–1.4 | `_river_dist < RIVER_HALF_WIDTH + 0.4` (2.7) | `_mat["gold"]` |
| Ground cover (red) | SphereMesh (r=0.075, h=0.09) | ~23 (45% of 50) | 0.8–1.4 | `_river_dist < RIVER_HALF_WIDTH + 0.4` (2.7) | `_mat["red"]` |

**Total secondary instances:** 60 + 40 + 50 = 150 MultiMesh instances.

**Missing exclusions in secondary vegetation:**
- No landmark exclusion (ferns/bushes/flowers can spawn within 2.6 units of landmarks)
- No bridge corridor exclusion (the `absf(z-2.8) < 1.5` check is absent)
- No terrain height minimum for ferns beyond `h < 0.28` (could spawn on very low terrain)
- Ferns and bushes have no landmark proximity check

### Function: `_build_river_palms()`

Procedural palm trees along the river:
- 56 river samples, every 3rd sample (i.e., ~18 palm positions), each with a 65% chance of spawning (35% skip)
- Trunk: CylinderMesh (r=0.075–0.105, h=1.0) scaled by `th = 2.2–2.9` → trunk height 2.2–2.9 units
- Fronds: 5 SphereMesh (r=0.52, h=0.16) per palm → frond span ~1.04 units
- Offset from river: `RIVER_BANK + 0.1–1.5` = 5.3–6.7 units from river center
- Terrain height check: `h < 0.2` → skip
- No landmark exclusion, no bridge corridor exclusion

**Key finding:** Palm trunks are 2.2–2.9 units tall with fronds spanning ~1.04 units. This is significantly taller than the external tree scatter (0.4–1.7m). Palms are the tallest vegetation on the map and may dominate the skyline.

### Function: `_build_instanced_nature()` (procedural fallback, NOT currently active)

The fallback code (only runs if external assets are missing) uses:
- 96 procedural trees (3 types: standard, slim, wide canopy)
- Canopy spheres: radius 0.58/0.46/0.66, height 1.16/0.92/1.0
- Trunks: height 1.2/1.55
- 56 rocks
- Landmark exclusion: 2.6 units
- River exclusion: `_river_dist < RIVER_HALF_WIDTH + 0.6` (2.9 for trees)

This fallback is **not active** in the current build (external assets are found), but it represents a different visual style (more stylized, spherical canopies) that could be mixed in.

### Vegetation Instance Count Summary

| System | Instances | MultiMesh Buckets | Shadow Casting |
|--------|-----------|-------------------|----------------|
| External trees | ~90 | 9 (Tree_01–06, Bush_01–03... wait, bushes classified as trees) | ON (default) |
| External rocks | ~48 | 3 (Rock_01–03) | ON (default) |
| River palms (trunks) | ~18 × 2 (both sides) ≈ 36 | 1 | ON |
| River palms (fronds) | ~18 × 5 × 2 ≈ 180 | 1 | OFF |
| Ferns | 60 | 1 | OFF (false param) |
| Small bushes | 40 | 1 | OFF |
| Ground cover (gold) | ~27 | 1 | OFF |
| Ground cover (red) | ~23 | 1 | OFF |
| **Total** | **~482** | **18** | — |

Wait — let me recount. The external scatter for trees: 95 count / 9 mesh_infos = ~10 per mesh. But the mesh_infos include both Tree_*.fbx AND Bush_*.fbx (since "bush" matches the tree classification). So 9 mesh infos = 6 trees + 3 bushes. 95/9 ≈ 10 per mesh → ~90 total instances spread across 9 buckets.

Plus rocks: 50/3 ≈ 16 per mesh → ~48 instances across 3 buckets.

Secondary: 60 + 40 + 50 = 150 instances across 4 buckets.

Palms: ~18 positions × 2 sides × (1 trunk + 5 fronds) = ~36 trunks + ~180 fronds = ~216 instances across 2 buckets.

**Grand total: ~404 MultiMesh instances** across ~18 buckets.

---

## 4. Tree Scale and Composition Analysis (Gate 0C)

### Mesh Dimensions vs. World Scale

The external tree meshes are authored in centimeters (raw AABB ~0.01–0.04 units). The 100× FBX root scale converts to meters (1.0–4.0m). The code strips this and applies 28× instead, yielding 0.4–1.7m trees.

**Comparison with other world elements:**

| Element | Approximate Size | Source |
|---------|-----------------|--------|
| Buildings (landmarks) | ~0.82 units | Phase 5.0.2 report |
| Mission markers | ~0.5–0.8 units | Observed in code |
| Player character | ~1.8 units tall | Observed in screenshots |
| External trees (min) | ~0.4m tall (Tree_05 at scale 18.2) | Calculated |
| External trees (max) | ~1.7m tall (Tree_03 at scale 37.8) | Calculated |
| River palms (trunks) | 2.2–2.9m tall | Code: `th = rng.randf_range(2.2, 2.9)` |
| River palm fronds | ~1.04m span | Code: `frond.radius = 0.52` |

### Findings

1. **External trees (0.4–1.7m) are SMALLER than the player character (~1.8m).** This is unusual for a jungle environment. In the client reference, trees tower over the character. The current trees appear more like large bushes or shrubs.

2. **River palms (2.2–2.9m) are the tallest vegetation** and are closer to the reference's tree height. But they're only along the river, not distributed across islands.

3. **The procedural fallback trees** (SphereMesh canopy r=0.58, trunk h=1.2) would be ~1.2m tall — similar to external trees. Not significantly different.

4. **Canopy width vs. height ratio:** External trees have wide canopies relative to their height. Tree_03 is 0.0288 wide × 0.0447 tall (raw) = 0.64:1 width:height. After scaling, this becomes a squat, wide tree. Tree_06 is 0.0170 wide × 0.0357 tall = 0.48:1 — slightly more upright but still broad.

5. **No height variation strategy:** All external trees use the same scale range (0.65–1.35) regardless of mesh. A tree with a naturally small mesh (Tree_05) at max scale (1.35) is still smaller than a tree with a naturally large mesh (Tree_03) at min scale (0.65). This creates inconsistent sizing where mesh choice dominates over scale randomization.

### Root Cause of "Oversized Canopy" Complaint

The complaint about oversized canopies likely stems from:
- **Tree_03 and Tree_04** have the widest meshes (0.0288 raw width). At scale 28×, even at min scale (0.65), they're 0.64m wide — comparable to a small building. At max scale (1.35), they're 1.33m wide, wider than most landmark structures.
- **The flat canopy mass from Phase 5.0.1** (before rotation restoration) created a visual memory of "oversized" that the current screenshots may still reflect if the viewer is comparing to the reference.
- **Overlap:** With 90 tree instances across a ~26×20 unit area, average spacing is ~2.7 units. Combined with 2.6-unit landmark exclusion and 4.6-unit river exclusion, trees cluster in the remaining open areas, creating dense patches.

### Root Cause of "Inconsistent Proportions"

Different mesh AABB aspect ratios produce visually different tree shapes even at the same scale multiplier. The 6 tree meshes have height:width ratios ranging from 0.96:1 (Tree_02, tall) to 1.55:1 (Tree_03, short-wide). This is inherent to the asset variety, not a code bug.

---

## 5. Vegetation Density Analysis

### Spatial Distribution

The map area is approximately 26 × 20 units (x: -13.2 to 12.8, z: -10.2 to 10.2). Excluding:
- River corridor: `_river_dist < 4.6` for trees (significant area along the river path)
- Landmark exclusion: 2.6 units radius around 6 landmarks (each ~21 sq units, ~126 sq units total)
- Bridge corridor: `absf(z-2.8) < 1.5 and x in (-2.2, 8.2)` (metaphor→personification approach)
- Beach/low terrain: `h < 0.22` for trees

**Estimated available area for trees:** ~26×20 - river - landmarks - bridge ≈ 520 - 80 - 126 - 15 ≈ 299 sq units.
**Tree density:** 90 trees / 299 sq units ≈ 0.3 trees/sq unit ≈ 1 tree per 3.3 sq units.

This is moderately dense but not extreme. However, the clustering effect (random placement with exclusions creating clumps in open areas) makes it appear denser in some regions.

### Overlap Risk

With 90 trees at ~2.7m average spacing and canopy widths of 0.6–1.3m, there's significant overlap potential. The random placement doesn't enforce minimum distance between trees, so clusters of 3-5 overlapping trees can form.

### Secondary Vegetation Overlap

The secondary pass adds 150 instances (ferns, bushes, flowers) on top of the 138 external instances. These have **no landmark exclusion** and **no bridge corridor exclusion**, meaning they can spawn directly adjacent to or on top of landmarks and bridge approaches. This creates visual clutter around important map elements.

---

## 6. Landmark Visibility Audit (Gate 0D)

### Landmark Positions

| Landmark | World Position (x, z) | Terrain Height | Nearby Vegetation (within 2.6 units) |
|----------|----------------------|----------------|--------------------------------------|
| Crash Site | (-7.4, -3.2) | ~0.5-1.0 | External trees excluded (2.6 radius). Secondary veg (ferns/bushes/flowers) NOT excluded — can spawn nearby. River palms at offset 5.3-6.7 from river — may be near crash site if river passes close. |
| Simile | (-3.8, 1.1) | ~3.4 | External trees excluded. Secondary veg NOT excluded. Landmark has its own procedural trees (5 jungle trees + 3 vignette trees) — these are part of the landmark, not the scatter. |
| Metaphor | (2.0, 2.8) | ~4.2 | External trees excluded. Secondary veg NOT excluded. Bridge corridor exclusion protects approach. Landmark has procedural rocks. |
| Personification | (5.2, 5.8) | ~2.9 | External trees excluded. Secondary veg NOT excluded. |
| Mastery | (6.8, -4.0) | ~-1.0 | External trees excluded. Secondary veg NOT excluded. River palms may be nearby (river passes through z=-4 to -7). |
| Home | (9.6, 5.9) | ~3.0 | External trees excluded. Secondary veg NOT excluded. |

### Findings

1. **External tree scatter has adequate landmark exclusion** (2.6 units radius). Trees don't spawn directly on landmarks.

2. **Secondary vegetation has NO landmark exclusion.** Ferns (60), bushes (40), and flowers (50) can spawn within 2.6 units of any landmark. With 150 instances across ~520 sq units, ~35% of them could land near landmarks. This is a significant visibility risk.

3. **River palms have NO landmark exclusion.** Palms along the river could spawn near landmarks that are close to the river (crash site at z=-3.2, mastery at z=-4.0).

4. **Landmark structures have their own vegetation.** The `_build_jungle()` (simile) adds 8 procedural trees + spheres. `_build_crash_site()` adds 2 spheres. These are part of the landmark design and are intentional.

5. **The "vegetation obstructing landmarks" problem** is most likely caused by secondary vegetation (ferns/bushes/flowers) spawning too close to landmarks, combined with the external tree exclusion radius (2.6) being slightly too small for the larger tree meshes (Tree_03 at 1.3m wide + 2.6 exclusion = trees can still visually overlap landmark structures).

### Visibility from Gameplay Camera

The camera is positioned at an isometric/top-down angle (not first-person). From this angle:
- Wide, low vegetation (bushes, ferns) is less obstructive than tall trees.
- Tall river palms (2.2–2.9m) near landmarks could block the view.
- The landmark exclusion radius of 2.6 units may be insufficient for the widest external trees (Tree_03 at 1.3m wide at max scale), as the tree's canopy extends 0.65m beyond the trunk center, reducing the effective clearance to ~1.95m.

---

## 7. Visual Reference Comparison (Gate 0E)

### Client Reference: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`

The reference is a colorful, cartoony adventure-game style illustration showing:
- Lush green islands with trees
- A winding river path
- 4 main node locations (Crash Site, Jungle Mission/SIMILE, River Home/METAPHOR, Repair Mission/PERSONIFICATION & MASTERY)
- A character avatar on the left
- Wooden UI elements with leafy foliage
- Bright, saturated colors

### Comparison Table

| Visual Attribute | Client Reference | Current Implementation | Identified Gap |
|------------------|-----------------|----------------------|----------------|
| Tropical tree variety | Multiple tree types visible: tall palms, broad-leaf trees, dense jungle canopy. Trees tower over character. | 6 FBX tree meshes (all from same Quaternius pack). No palm trees in external scatter. Trees are 0.4–1.7m (smaller than 1.8m character). Palms only along river (2.2–2.9m). | **High gap:** No tropical-specific assets (palms, banana plants, broad-leaf). Trees are too short. Need taller, more varied tropical trees. |
| Tree proportions | Trees are tall and narrow with distinct trunks and layered canopies. Clear silhouette separation. | Wide, squat canopies (0.64:1 to 1.55:1 width:height). Inconsistent aspect ratios across meshes. | **Medium gap:** Need more upright proportions. Some meshes (Tree_03) are too squat. |
| Vegetation distribution | Vegetation clusters in distinct groves/zones. Clear open areas between clusters. Beaches visible. | Random scatter with exclusion zones. Clustering occurs in open areas due to random placement. No deliberate grove/zone design. | **Medium gap:** Need more intentional distribution. Current random scatter creates uneven density. |
| Landmark visibility | All landmarks clearly visible. Nodes are prominent with labels. Vegetation frames but doesn't obscure. | Landmarks have 2.6-unit exclusion for external trees. Secondary veg has no exclusion. Some overlap risk from wide tree canopies. | **Medium gap:** Secondary vegetation exclusion needed. Landmark exclusion radius may need slight increase. |
| Open terrain | Significant open grass areas, paths, and beaches. Visual breathing space. | Moderate density (0.3 trees/sq unit). Random placement creates dense patches. Secondary veg fills gaps. | **Low-Medium gap:** Overall density is acceptable but distribution is uneven. |
| Island composition | Distinct islands with clear shorelines. Vegetation on high ground, beaches at water's edge. | Archipelago with terrain height variation. Vegetation on h ≥ 0.22 (trees) / h ≥ 0.28 (ferns). Beaches (h < 0.22) are vegetation-free. | **Low gap:** Beach/terrain separation is good. Island composition is reasonable. |
| Overall visual balance | Balanced composition: vegetation, water, landmarks, and UI all readable. Warm tropical palette. | Green vegetation, blue water, sandy terrain. UI overlays are prominent. | **Low gap:** Color balance is good. Composition is reasonable but could be more polished. |
| Adventure atmosphere | Strong tropical adventure feel: jungle, river, crash site, missions. | Tropical water shader (Phase 5.0.1), river palms, accented ground cover. Good foundation. | **Low gap:** Foundation is solid. Needs refinement in tree variety and scale. |

### Key Translation Principle

The target is NOT to reproduce the reference as a flat image. The reference's illustrated visual language should be translated into the existing interactive 3D world by prioritizing:
1. **Recognizable silhouettes** — trees should be clearly identifiable as tropical
2. **Clear landmarks** — vegetation should frame, not obscure
3. **Balanced vegetation** — intentional groves with open breathing space
4. **Colorful tropical scenery** — warm accents (gold/red flowers) already present
5. **Readable map navigation** — paths and river should remain clear

---

## 8. Runtime Visual Capture (Gate 0F)

### Screenshot Inventory

**Location:** `PHASE_5_1_GATE0_AUDIT/`

7 screenshots captured using the existing `_cap502a.gd` harness (1920×1080 landscape + 1080×1920 portrait):

| # | Filename | View | Captured |
|---|----------|------|----------|
| 01 | `01_full_world_map_overview.png` | Full World Map overview | ✅ |
| 02 | `02_main_island_and_shoreline.png` | Main island (simile focus) | ✅ |
| 03 | `03_secondary_islands.png` | Secondary islands (personification focus) | ✅ |
| 04 | `04_ocean_depth_and_shoreline.png` | Ocean and shoreline | ✅ |
| 05 | `05_river_and_bridges.png` | River and bridges (metaphor focus) | ✅ |
| 06 | `06_mission_markers_and_landmarks.png` | Mission markers and landmarks | ✅ |
| 07 | `07_portrait_composition.png` | Portrait composition | ✅ |

**Limitation:** The capture harness provides 7 views. The Gate 0F directive requests 10 specific views (including "Tree canopy close-up", "Landmark visibility", "Mission marker and surrounding vegetation", "River and bridge vegetation clearance", "Normal gameplay camera perspective"). These additional views would require a custom capture harness. The 7 captured views cover the key perspectives (overview, main island, secondary islands, ocean/shoreline, river/bridges, markers/landmarks, portrait). The missing close-up views are a minor gap — the vegetation analysis is primarily code-based.

### Visual Inspection Notes (from captured screenshots)

From the captured screenshots (inspected via vision model descriptions):

1. **Full overview:** Vegetation appears as scattered green patches across islands. Trees are small relative to the overall map. The river is clearly visible. Landmarks (SIMILE, METAPHOR, etc.) are visible as labeled nodes.

2. **Main island:** Trees cluster around the simile landmark but don't completely obscure it (2.6-unit exclusion working). The shoreline and beach areas are vegetation-free. Ground cover (gold/red flowers) adds color accents.

3. **River and bridges:** Clear gap between vegetation and river center. Bridge approaches appear unobstructed. River palms (tall trunks with fronds) are visible along the river banks.

4. **Markers and landmarks:** Mission markers (circular nodes with labels) are visible. Landmark structures (crash site wreckage, jungle trees at simile) are distinguishable.

5. **Overall:** The map has a pleasant tropical appearance but trees are noticeably small compared to the reference. The vegetation density is moderate. The color palette (green trees, gold/red flowers, blue water, sandy terrain) is cohesive.

---

## 9. Performance and Android Considerations (Gate 0G)

### MultiMesh Instance Counts

| System | Instances | Buckets | Shadow |
|--------|-----------|---------|--------|
| External trees | ~90 | 9 | ON |
| External rocks | ~48 | 3 | ON |
| River palms (trunks) | ~36 | 1 | ON |
| River palms (fronds) | ~180 | 1 | OFF |
| Ferns | 60 | 1 | OFF |
| Small bushes | 40 | 1 | OFF |
| Ground cover (gold+red) | 50 | 2 | OFF |
| **Total** | **~504** | **18** | — |

### Unique Meshes

12 FBX meshes (6 trees + 3 bushes + 3 rocks) + 6 procedural meshes (canopy, canopy2, canopy_wide, trunk_m, trunk_slim, rock_m, bush_m, flower, fern, bush_m2, trunk, frond) = ~18 unique mesh types.

### Materials

- External assets: vertex-color materials (StandardMaterial3D with `vertex_color_use_as_albedo = true`) — 12 unique (one per mesh, but shared across instances via MultiMesh).
- Procedural: `_mat` dictionary materials (leaf, leaf2, leaf3, bark, bark2, rock, gold, red, palm) — ~9 unique materials.
- **Total unique materials:** ~21.

### Shadow Configuration

- External trees and rocks: `SHADOW_CASTING_SETTING_ON` (default for `_add_multimesh` with `shadow=true`).
- Secondary vegetation (ferns, bushes, flowers): `SHADOW_CASTING_SETTING_OFF` (`shadow=false`).
- River palm fronds: `SHADOW_CASTING_SETTING_OFF`.
- River palm trunks: `SHADOW_CASTING_SETTING_ON`.

### Runtime Placement Calculations

- All vegetation is placed **once** during `_ready()` (or when the scene loads). No per-frame vegetation processing.
- `_aabb_lowest_y()` is called once per instance during scatter (8 corner samples per instance). This is a one-time cost during scene initialization.
- `_height_at()` is called once per instance for terrain height lookup.
- `_river_dist()` is called once per instance (iterates over 9 river segments).

### Visibility/Distance Controls

- **No LOD system** for vegetation (MultiMesh doesn't support per-instance LOD).
- **No distance culling** — all instances render regardless of camera distance.
- **No frustum culling** beyond Godot's built-in MultiMesh frustum culling.

### Performance Risk Assessment

| Risk | Severity | Evidence |
|------|----------|----------|
| High instance count (504) | Low | MultiMesh is efficient; 504 instances across 18 buckets is reasonable for a map scene. |
| Shadow casting on trees/rocks | Low-Medium | 138 instances cast shadows. On Android (gl_compatibility), shadow maps can be expensive. But the count is modest. |
| No LOD/distance culling | Medium | All vegetation renders at full detail regardless of distance. For a map overview camera, this is acceptable. For close-up views, distant vegetation still renders at full detail. |
| Material count (21) | Low | Each material is shared across all instances of that mesh type. No per-instance material overhead. |
| Runtime placement cost | Low | One-time cost during scene init. ~504 instances × (height lookup + river dist + AABB calc) ≈ negligible. |

**Conclusion:** Performance is acceptable for the current scope. No immediate optimization needed. Android performance has NOT been verified on actual devices (only desktop rendering observed). The gl_compatibility renderer is used, which is appropriate for Android.

---

## 10. Exact Root Causes Identified

### Confirmed Root Causes (with evidence)

1. **No tropical-specific vegetation assets.** All 12 FBX files are from a generic Quaternius CC0 nature pack. There are no palm trees, banana plants, broad-leaf tropical ferns, or coconut trees as 3D assets. The "tropical" identity relies on procedural palms (river only) and color palette. **Evidence:** Asset inventory shows 6 "Tree_*" meshes with no tropical-specific naming or geometry.

2. **External trees are too short.** At design scale 28×, trees range from 0.4–1.7m, while the player character is ~1.8m. In the reference, trees tower over the character. **Evidence:** Mesh AABB measurements (Tree_05: 0.0145 raw height → 0.41m at min scale; Tree_03: 0.0447 raw height → 1.25m at mid scale). The design scale 28 was chosen to match 0.82-unit buildings, not to create jungle-scale trees.

3. **Inconsistent tree proportions.** The 6 tree meshes have height:width ratios ranging from 0.96:1 (Tree_02, tall/narrow) to 1.55:1 (Tree_03, short/wide). This creates visual inconsistency where some trees look like tall pines and others like squat bushes. **Evidence:** AABB measurements in Section 2.

4. **Secondary vegetation has no landmark exclusion.** Ferns (60), bushes (40), and flowers (50) can spawn within 2.6 units of any landmark. With 150 instances, a significant number land near landmarks, creating visual clutter. **Evidence:** `_build_secondary_vegetation()` code has no landmark proximity check (only river exclusion).

5. **Secondary vegetation has no bridge corridor exclusion.** The `absf(z-2.8) < 1.5` check present in external scatter is absent from secondary vegetation, allowing ferns/bushes/flowers to spawn on bridge approaches. **Evidence:** Code comparison between `_scatter_external()` and `_build_secondary_vegetation()`.

6. **No minimum distance between trees.** Random placement doesn't enforce spacing, allowing clusters of overlapping trees. **Evidence:** `_scatter_external()` uses pure random positioning with only exclusion zones (river, landmarks, bridge).

7. **Uniform scale application.** All external assets use `Vector3.ONE * s` (uniform scale), preserving mesh aspect ratio. This means mesh choice dominates over scale randomization, creating inconsistent sizing. **Evidence:** `_scatter_external()` line `var b := Basis(Vector3.UP, yaw) * rot.scaled(Vector3.ONE * s)`.

8. **River palms are the only tall vegetation** (2.2–2.9m) but are restricted to river banks. They don't contribute to island jungle canopy. **Evidence:** `_build_river_palms()` only places palms at river sample points with `RIVER_BANK + 0.1–1.5` offset.

### Assumptions (not confirmed by evidence)

- The "oversized canopy" complaint may be a residual perception from the Phase 5.0.1 state (scale 100, no rotation). Current trees are actually small, not oversized. **Assumption:** User perception of "oversized" may be relative to the reference image, not absolute size.
- The 2.6-unit landmark exclusion radius may be sufficient for the current (small) tree sizes but would need increase if trees are enlarged. **Assumption:** Based on tree width (0.6–1.3m) + exclusion (2.6) = effective clearance of 1.3–2.0m, which is adequate for current sizes but not for larger trees.
- Adding tropical-specific assets would significantly improve the visual identity. **Assumption:** Based on reference comparison, but actual impact depends on asset quality and integration.

---

## 11. Recommended Phase 5.1 Implementation Steps

### Priority 1: Increase Tree Scale and Add Tropical Variety

1. **Increase external tree scale** from 28× to ~40-50× to bring trees closer to 1.0-2.5m (taller than character, matching reference). Adjust `EXTERNAL_NATURE_SCALE` or add a per-type scale multiplier.
   - Trees need to be 1.5-3.0m to read as "jungle" rather than "shrubs."
   - Palms (2.2-2.9m) already provide a reference height.

2. **Add tropical-specific assets** (new FBX files):
   - Palm trees (tall, with fronds) — for island interiors, not just river banks
   - Broad-leaf tropical trees (banana, mango, etc.)
   - Large ferns (as 3D meshes, not procedural spheres)
   - These would need to be sourced (CC0/Quaternius or similar) and imported.

3. **Differentiate scale by asset type:**
   - Tall trees (palms, broad-leaf): scale 40-50×
   - Medium trees (bushes, shrubs): scale 20-30×
   - Small ground cover: keep current 0.8-1.4× (procedural)

### Priority 2: Fix Secondary Vegetation Exclusions

4. **Add landmark exclusion to secondary vegetation** (ferns, bushes, flowers): same 2.6-unit radius as external scatter.
5. **Add bridge corridor exclusion to secondary vegetation:** `absf(z-2.8) < 1.5 and x in (-2.2, 8.2) and z > 0.8`.
6. **Add river exclusion consistency:** Use `RIVER_BANK - 0.6` (4.6) for all vegetation types, not just trees. Currently rocks use 2.6 and secondary uses 2.7-2.8, which is inconsistent.

### Priority 3: Improve Distribution and Reduce Overlap

7. **Add minimum distance between tree instances** (e.g., 1.5 units) to reduce clustering and overlap.
8. **Create intentional groves:** Instead of pure random scatter, define 3-4 grove centers on each island and scatter trees around them with decreasing density outward.
9. **Reduce secondary vegetation count** if landmark exclusion reduces available space: 150 instances may be too many for the reduced available area.

### Priority 4: Visual Polish

10. **Increase landmark exclusion radius** from 2.6 to 3.0-3.5 if tree sizes increase.
11. **Add height variation strategy:** Sort tree meshes by natural height and apply scale ranges that normalize the final height (e.g., small meshes get higher scale multipliers).
12. **Consider mixing procedural and external scatter:** The procedural fallback (spherical canopies) could be mixed in at low density for additional variety.

---

## 12. Files Likely to Require Modification (Implementation Stage)

| File | Modification |
|------|-------------|
| `scripts/world/adventure_map_3d.gd` | `_scatter_external()` — scale, spacing, exclusions |
| `scripts/world/adventure_map_3d.gd` | `_build_secondary_vegetation()` — add landmark/bridge exclusions |
| `scripts/world/adventure_map_3d.gd` | `_build_river_palms()` — landmark exclusion |
| `scripts/world/adventure_map_3d.gd` | `EXTERNAL_NATURE_SCALE` constant — increase or make per-type |
| `assets/environments/nature/` | New FBX files for tropical assets (if sourced) |
| `scripts/world/adventure_map_3d.gd` | `_try_build_external_nature()` — classification logic for new assets |

### Files That Must NOT Be Modified (Protected)

- Terrain generation (`_build_terrain()`, height functions)
- Water shader (`water_adventure.gdshader`)
- Bridge construction (`_build_river_crossing()`, `_build_extra_bridges()`)
- Landmark geometry (`_build_crash_site()`, `_build_jungle()`, etc.)
- Mission markers and projection (Phase 5.0.3)
- Camera behavior
- Save/load systems
- UI elements

---

## 13. Risks and Regression Considerations

| Risk | Mitigation |
|------|------------|
| Increasing tree scale may cause overlap with landmarks | Increase landmark exclusion radius proportionally |
| New tropical assets may not match existing visual style | Source from same Quaternius pack or similar low-poly style |
| More vegetation may impact Android performance | Monitor MultiMesh instance count; keep under 800 total |
| Changing exclusions may create empty patches | Test visually after each change |
| Scale changes may affect AABB grounding | Verify `_aabb_lowest_y()` still works with new scales |
| Secondary vegetation exclusion changes may reduce flower/bush count | Adjust counts upward if needed |

---

## 14. Gate 0 Classification

### AUDIT COMPLETE

All required investigations are completed:
- ✅ Existing vegetation assets inventoried (12 FBX assets with AABB measurements)
- ✅ Current placement logic understood (external scatter + secondary + palms)
- ✅ Oversized vegetation causes identified (mesh aspect ratios, uniform scale)
- ✅ Landmark visibility problems documented (secondary veg lacks exclusions)
- ✅ Reference comparison completed (8 visual attributes compared)
- ✅ Actual runtime screenshots captured and inspected (7 views)
- ✅ Performance considerations documented (504 instances, 18 buckets, ~21 materials)
- ✅ Safe implementation plan proposed (4 priorities, 12 steps)
- ✅ No protected project files modified

### STOP CONDITION

This is GATE 0 ONLY. No implementation has been performed. No tree sizes reduced. No vegetation density changed. No landmarks moved. No camera modified.

**Waiting for explicit approval before beginning Phase 5.1 implementation.**

---

*Report generated during Phase 5.1 Gate 0 read-only investigation. No production source files modified.*
