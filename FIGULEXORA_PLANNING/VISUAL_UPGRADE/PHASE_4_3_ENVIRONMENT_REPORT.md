# FIGULEXORA — Phase 4.3 Tropical Vegetation & Mission Landmark Transformation

**Branch:** `wip/pre-world-map-transform`
**Phase:** 4.3 (vegetation/landmarks only; no Phase 4.4 started)

---

## 1. Files modified

- `scripts/world/adventure_map_3d.gd`
  - `_build_instanced_nature()`: increased tree placements 118 → 168, rocks 58 → 90, flowers 90 → 140.
  - `_build_materials()`: more tropical leaf/palm colours.
  - Added `_build_landmark_dressing()`: rocks, bushes, and flowers around all six mission destinations.
- Backup: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_4_3_BACKUP/adventure_map_3d.gd.bak`

No changes to progression, markers, UI, save/load, navigation, or other screens.

---

## 2. Vegetation improvements

- Higher tree/rock/flower counts via existing MultiMesh scatter.
- More tropical material colours (brighter greens).
- Landmark dressing adds rocks, bushes, and gold/rose flowers around destinations.
- Scatter still excludes river channel, bridge trail, and landmark radii.

## 3. Landmark improvements

- Dressing improves surroundings of all six destinations (crash, simile, metaphor, personification, mastery, home).
- Existing landmark silhouettes retained; materials made more tropical.
- No coordinate or interaction changes.

## 4. Material improvements

- `leaf`, `leaf2`, `leaf3`, `palm` colours shifted to brighter tropical greens.

---

## 5. Before / after screenshots

Before (Phase 4.2):
- `PHASE_4_2_SCREENSHOTS/01_world_map_overview_after.png`

After (Phase 4.3):
- `PHASE_4_3_SCREENSHOTS/01_world_map_overview_after.png`
- `PHASE_4_3_SCREENSHOTS/landmark_crash.png`
- `PHASE_4_3_SCREENSHOTS/landmark_simile.png`
- `PHASE_4_3_SCREENSHOTS/landmark_metaphor.png`
- `PHASE_4_3_SCREENSHOTS/landmark_personification.png`
- `PHASE_4_3_SCREENSHOTS/landmark_mastery.png`
- `PHASE_4_3_SCREENSHOTS/landmark_home.png`
- `PHASE_4_3_SCREENSHOTS/02_central_jungle_closeup.png`
- `PHASE_4_3_SCREENSHOTS/03_river_home_closeup.png`
- `PHASE_4_3_SCREENSHOTS/08_vegetation_coastline_overview.png`
- `PHASE_4_3_SCREENSHOTS/09_portrait_layout_after.png`

---

## 6. Performance considerations

- Vegetation counts increased moderately (trees +50, rocks +32, flowers +50).
- Still MultiMesh-based; no new materials or textures.
- Mobile viewport/settings unchanged.

---

## 7. Regression results

| Suite | Checks | Failed |
|---|---|---|
| flow_test | 34 | 0 |
| m3_test | 146 | 0 |
| m4_test | 163 | 0 |
| nav_flow_test | 49 | 0 |
| nav_stabilization_test | 120 | 0 |

All required suites pass.

---

## 8. Remaining differences from reference

- Landmarks still primitive/low-poly.
- Vegetation variety limited to few unique meshes.
- Overall style still procedural.

---

## 9. Known limitations

- No physical Android device test.
- Image inspection unavailable to this model; human/QA review recommended.