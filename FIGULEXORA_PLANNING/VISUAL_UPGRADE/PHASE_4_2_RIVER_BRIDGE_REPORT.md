# FIGULEXORA — Phase 4.2 River, Waterways & Bridge Transformation

**Branch:** `wip/pre-world-map-transform`
**Phase:** 4.2 (river/water/bridges only; no Phase 4.3 started)

---

## 1. Files modified

- `scripts/world/adventure_map_3d.gd`
  - Constants: `RIVER_HALF_WIDTH` 2.0 → 2.3, `RIVER_BANK` 4.6 → 5.2.
  - `_build_river_channel()`: unchanged logic, wider river via constants; bank stones retained.
  - `_build_river_crossing()`: rebuilt as a detailed tropical wooden bridge (planks, cross beams, side rails, rope, posts, stone abutments) spanning the widened river.
  - `_build_extra_bridges()`: rebuilt each bridge with planks, rails, posts, and stone abutments, aligned to island pairs.
- `assets/shaders/water_adventure.gdshader`
  - Tropical turquoise/deep-blue colours, 4-wave surface movement, foam crests, fresnel highlight, adjusted alpha.

Backups:
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_4_2_BACKUP/adventure_map_3d.gd.bak`
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_4_2_BACKUP/water_adventure.gdshader.bak`

No changes to progression, markers, UI, save/load, navigation, or other screens.

---

## 2. River improvements

- Wider, more prominent river channel (half-width 2.3).
- Wider sandy banks (5.2).
- Shallow-water tint and beach shelf preserved from Phase 4.1.
- River route and destination relationships preserved.

## 3. Water shader improvements

- Shallow colour: turquoise (0.18, 0.72, 0.78).
- Deep colour: rich blue (0.04, 0.28, 0.62).
- Four sine waves for subtle surface movement.
- Foam on crests (0.40 mix).
- Fresnel highlight (0.18 mix).
- Alpha range 0.72–0.88.
- Mobile-compatible (no textures, simple math).

## 4. Bridge improvements

- River crossing: 9 planks, 3 cross beams, side rails + rope, 6 posts, 2 stone abutments, deck width = river width + 1.2.
- Extra bridges: 6 planks each, side rails, end posts, stone abutments, aligned to direction.
- Materials: wood/wood_d/rock; no physics or interaction changes.

## 5. Environmental integration

- Bridge abutments use rock material to blend with terrain.
- Planks and rails provide readable wooden structure.
- Vegetation scatter unchanged (still avoids corridors/landmarks).

---

## 6. Before / after screenshots

Before (Phase 4.1):
- `PHASE_4_1_SCREENSHOTS/01_world_map_overview_after.png`
- `PHASE_4_1_SCREENSHOTS/03_portrait_layout_after.png`

After (Phase 4.2):
- `PHASE_4_2_SCREENSHOTS/01_world_map_overview_after.png`
- `PHASE_4_2_SCREENSHOTS/02_central_island_river_after.png`
- `PHASE_4_2_SCREENSHOTS/03_surrounding_islands_after.png`
- `PHASE_4_2_SCREENSHOTS/04_riverbank_bridge_after.png`
- `PHASE_4_2_SCREENSHOTS/05_portrait_layout_after.png`

---

## 7. Performance considerations

- Shader remains texture-free and cheap (sine/fresnel only).
- Bridge geometry uses simple boxes; no new materials beyond existing keys.
- MultiMesh vegetation unchanged.
- Mobile viewport/settings unchanged.

---

## 8. Regression results

| Suite | Checks | Failed |
|---|---|---|
| flow_test | 34 | 0 |
| m3_test | 146 | 0 |
| m4_test | 163 | 0 |
| nav_flow_test | 49 | 0 |
| nav_stabilization_test | 120 | 0 |

All required suites pass.

---

## 9. Remaining visual differences from reference

- Landmarks remain primitive/low-poly.
- Vegetation variety still limited to few unique meshes.
- Water lacks normal maps/refraction.
- Overall style still procedural rather than painterly.

---

## 10. Known limitations

- Bridge planks are axis-aligned boxes; diagonal bridges use rotated decks but planks may not perfectly follow curvature.
- No physical Android device test performed.
- Image inspection unavailable to this model; human/QA review recommended.