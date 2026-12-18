# FIGULEXORA — Phase 4.1 Advanced Archipelago and Terrain Transformation

**Branch:** `wip/pre-world-map-transform`
**HEAD commit:** `24253d26cd32039a1d2c9d6904f17632951925ae`
**Phase:** 4.1 (terrain only; no Phase 4.2 started)

---

## 1. Files changed

- `scripts/world/adventure_map_3d.gd`
  - Rewrote `_height_at()` for distinct, anisotropic, rotated archipelago islands with open-water gaps.
  - Updated terrain vertex-colour logic in `_build_terrain_mesh()` for richer beach/rock/flower/shallow-water bands.
- Backup created: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_4_1_BACKUP/adventure_map_3d.gd.bak`

No changes to progression, markers, UI, save/load, navigation, or other screens.

---

## 2. Before / after screenshots

Before (Phase 3 capture):
- `PHASE_3_SCREENSHOTS/01_world_map_overview.png`
- `PHASE_3_SCREENSHOTS/07_portrait_layout.png`

After (Phase 4.1 capture):
- `PHASE_4_1_SCREENSHOTS/01_world_map_overview_after.png`
- `PHASE_4_1_SCREENSHOTS/02_central_island_after.png`
- `PHASE_4_1_SCREENSHOTS/03_portrait_layout_after.png`

---

## 3. Terrain changes

- Replaced 11 circular island falloffs with 11 anisotropic, rotated islands of varied radii/heights.
- Main central island enlarged and raised (height 1.75 with 0.6 ridge) for prominence.
- Surrounding mission islands (crash, simile, mastery, personification, home) given distinct shapes and elevations, with water gaps between them.
- Open-water floor lowered to −0.72 where no island influence, improving separation.
- Coastline wobble via noise for less repetitive circular silhouettes.
- Landmark hills retained/re-tuned so destinations stay on land and prominent.
- Cliff bands steepened (smoothstep 1.5→2.0, +0.45).
- Extra straits added between islands.
- Beach shelf widened and blended (−0.32…0.32 → 0.07).
- River carving preserved.
- Vertex colours: richer green variation, shallow-water tint, stronger beach blend, rock/cliff bands, river banks, flower patches.

---

## 4. Performance impact

- Terrain mesh resolution unchanged (72×72); no polygon-count increase.
- No new draw calls or external dependencies.
- Island loop still 11 iterations per height sample (same order as before).
- Mobile renderer configuration unchanged.

---

## 5. Regression results

| Suite | Checks | Failed |
|---|---|---|
| flow_test | 34 | 0 |
| m3_test | 146 | 0 |
| m4_test | 163 | 0 |
| nav_flow_test | 49 | 0 |
| nav_stabilization_test | 120 | 0 |

All required suites pass after the terrain change.

---

## 6. Known limitations

- Visual fidelity still depends on primitive landmarks, simple water shader, and box bridges (unchanged in this phase).
- No Android device profiling performed.
- Island separation is improved but exact visual result requires human/QA review of captured screenshots.
- Water between islands is terrain below the water plane; very shallow gaps may still read as continuous water surface.