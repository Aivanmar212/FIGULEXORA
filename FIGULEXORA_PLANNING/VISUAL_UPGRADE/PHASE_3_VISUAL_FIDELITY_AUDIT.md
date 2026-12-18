# FIGULEXORA — Phase 3 World Map Visual Fidelity Audit

**Audit type:** Read-only visual/technical audit (no Phase 4 implementation performed).
**Branch:** `wip/pre-world-map-transform`
**HEAD commit:** `24253d26cd32039a1d2c9d6904f17632951925ae`
**Working tree at audit start:** only `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/` was untracked; no modified tracked files.
**Working tree at audit end:** untracked `world_map_refs/` and new `PHASE_3_SCREENSHOTS/` directory only; tracked files restored to committed state.

---

## 1. Scope and method

- Protected existing project state: no branch switch, merge, reset, clean, or destructive checkout was performed.
- Inspected reference images in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/`.
- Inspected implementation in `scripts/world/adventure_map_3d.gd` and `scripts/screens/world_map_screen.gd`, plus water shader and nature assets.
- Launched Godot 4.7.2 with the real project and captured World Map screenshots using a temporary, removed capture harness (rendered via the Windows/OpenGL driver).
- Ran relevant existing test suites headlessly/windowed as appropriate.
- **Image-inspection limitation:** this model's file reader reported that it does not support image input, so direct pixel-level visual inspection of PNGs was not possible. Screenshots and reference images were still captured/located and their metadata/segmentation statistics were recorded. Visual conclusions below are therefore a combination of (a) code/structure analysis, (b) image metadata and coarse colour statistics, and (c) the captured screenshot set for human/QA review.

---

## 2. Reference images found

| File | Status | Size |
|---|---|---|
| `world_map_refs/current_map.png` | Present, decodable | 1911 × 988 (RGBA) |
| `world_map_refs/target_reference.png` | Present, decodable | 661 × 529 (RGBA) |
| `world_map_refs/target_reference_v2.png` | **Missing** | — |

Coarse colour statistics (nearest-neighbour downscale to 256×256):

| Image | Water % | Land % | Sand % | Other % | Mean RGB |
|---|---|---|---|---|---|
| `current_map.png` | 17.7 | 47.9 | 2.7 | 31.7 | (74.9, 127.1, 111.8) |
| `target_reference.png` | 15.5 | 24.7 | 8.7 | 51.2 | (138.6, 165.6, 109.6) |

The target reference shows proportionally more sand/coastline and less dense land cover than the current app screenshot, and a brighter overall mean colour. (Coarse segmentation only; exact visual fidelity requires human review of the captured screenshots.)

---

## 3. Actual World Map implementation (code-derived)

### 3.1 Assembly and rendering

- `WorldMapScreen` builds a `SubViewportContainer` + `SubViewport` (`own_world_3d = true`, `UPDATE_ALWAYS`) and attaches `AdventureMap3D` (`scripts/world/adventure_map_3d.gd`) as the backdrop.
- SubViewport size: 960×540 when `OS.has_feature("mobile")`, otherwise 1920×1080.
- MSAA, TAA, and screen-space AA are disabled; fog/tonemap/adjustment are enabled; glow is disabled on mobile.
- A 2D UI layer (markers, top/bottom bars, journey tracker, guide character) is drawn over the 3D backdrop.

### 3.2 Terrain

- Single `SurfaceTool` mesh, 72×72 divisions over a 34×28 world area, with `FastNoiseLite` height and vertex-colour bands.
- 11 island falloffs (main island radius 15 plus 10 smaller islands), landmark hills, cliff bands, river carving, straits, and a beach shelf.
- Terrain vertex colours: green base, sand ring below 0.45, rock above 1.85, river-bank sand, orange flower patches.

### 3.3 Water

- Ocean `PlaneMesh` 90×80 with `water_adventure.gdshader` (blend_mix, cull_disabled, 3 sine waves, shallow/deep/foam mix, alpha 0.74–0.86).
- River channel mesh built from a 56-sample Catmull-Rom centreline, width ≈ 1.85, at y = −0.06, same shader.
- River bank stones via MultiMesh.

### 3.4 Bridges and paths

- One river crossing: wooden deck with planks and rails at (−3.5, −5.9).
- Three additional wooden bridges connecting island pairs.
- Dirt path boxes between fixed waypoints, plus a summit branch.

### 3.5 Vegetation

- `_try_build_external_nature()` scans `res://assets/environments/nature` and `res://assets/nature`; the project contains 6 tree FBXs and 3 rock/bush FBXs, so external nature assets are used.
- Trees: 95 placements across up to 6 unique meshes; rocks: 50 placements across up to 3 meshes, via MultiMesh.
- River palms and flowering ground cover along the river banks (trunks + 5 fronds each, 90 flower instances).
- Instanced scatter excludes river channel, bridge trail, and landmark radii.
- A procedural fallback exists if external assets are absent.

### 3.6 Landmarks

Six landmark groups built from primitives: crash site (fuselage, wings, sign), simile jungle (trees + gate), metaphor river (channel + boat + sail), personification repair (road + SUV + cones), mastery summit (pad + helicopter with animated rotor + glow), home (cottage + roof + flag). All positioned on the height field.

### 3.7 Camera

- Fixed elevated orbit camera (position (11.8, 16.2, 12.2), rotation (−48, 46, 0), FOV 40–42), slow yaw/pitch sway, FOV breathing.
- `focus_landmark()` / `focus_figure()` pan pivot and adjust FOV; `zoom_by()`/`pan_by()` support pinch/drag/right-click reset.

---

## 4. Captured screenshots

All saved under `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_3_SCREENSHOTS/`:

- `01_world_map_overview.png`
- `02_central_island_focus_simile.png`
- `03_surrounding_islands_and_bridges.png`
- `04_river_and_coastline_focus.png`
- `05_landmark_crash.png`
- `05_landmark_personification.png`
- `05_landmark_mastery.png`
- `05_landmark_home.png`
- `06_world_map_overview_reset.png`
- `07_portrait_layout.png`

(Additional reference material: `world_map_refs/current_map.png`, `world_map_refs/target_reference.png`.)

---

## 5. Current vs. target visual comparison (evidence-based)

Because direct image viewing was unavailable to this model, the comparison below is derived from code structure, image metadata, coarse colour statistics, and the captured screenshot set. Human/QA visual confirmation is recommended.

| Evaluation axis | Current implementation | Likely gap vs. target |
|---|---|---|
| 1. Island silhouette / composition | 11-falloff archipelago on one continuous 34×28 terrain mesh; main island plus surrounding islands connected by bridges/straits. | Target appears to emphasize a clearer central landmass with distinct surrounding islands and more open water between them; current mesh keeps all islands on one sheet, which can read as one blobby continent rather than a true archipelago. |
| 2. Central vs. surrounding proportions | Main island radius 15; surrounding radii 3.2–5.2. | Reasonable, but surrounding islands are small relative to main; target may need more balanced secondary islands. |
| 3. River shape / visibility | One Catmull-Rom river across the main island, width ≈ 1.85, carved terrain, shader ribbon at −0.06. | River is narrow and low-contrast against terrain; target likely expects a more prominent, readable waterway with clearer banks/foam. |
| 4. Bridges / pathways | 4 wooden bridges (box primitives) + dirt path boxes. | Bridges are primitive box constructions with no planks variation/ropes; visual identity is weak versus a stylized target. |
| 5. Tropical vegetation density / variation | External FBX trees/rocks (95 + 50 placements) plus palms/flowers; scatter avoids corridors/landmarks. | Quantity is moderate; target likely shows denser, more varied canopy and ground cover. Current multimesh uses few unique meshes, risking repetition at close zoom. |
| 6. Terrain elevation / coastline | Noise height, island falloff, cliff bands, beach shelf, sand ring. | Coastline transition is a simple vertex-colour blend; target likely expects more convincing beaches, cliffs, and elevation variety. |
| 7. Mission landmark identity | 6 landmark groups from primitives (fuselage, jungle, boat, SUV, helicopter, cottage). | Recognisable but low-poly/primitive; target likely expects more polished, distinct landmark silhouettes. |
| 8. Water material / lighting | Simple 3-wave spatial shader; shadows split 4, fog, tonemap, glow (desktop only). | Water lacks depth/normal detail/reflection; lighting is adequate but mobile disables shadows, reducing depth. |
| 9. Camera perspective / framing | Fixed elevated orbit with slow sway; portrait captured via 1080×1920 window. | Default framing is good but may not match target's exact perspective; portrait layout relies on responsive margins and a 960×540 (mobile) 3D viewport. |
| 10. Overall style / polish | Procedural low-poly diorama with external vegetation. | Target reference is more stylized/painterly; current look is more procedural/engineered. |

---

## 6. Identified visual deficiencies (prioritized)

1. **Terrain reads as a single continuous sheet** rather than a clearly separated archipelago; water between islands is shallow strait carving, not distinct channels.
2. **River is too narrow and low-contrast** to be a dominant visual feature; banks/foam are minimal.
3. **Coastline/beach transitions are vertex-colour only** and lack sculpted beach shelves/cliffs.
4. **Bridges are primitive box assemblies** with weak material detail.
5. **Vegetation variety is limited** to few unique meshes; density is moderate; canopy colour is uniform.
6. **Landmarks are primitive/low-poly**, reducing identity and polish.
7. **Water shader lacks depth cues** (normals, fresnel, foam, transparency variation).
8. **Mobile rendering disables shadows and glow**, reducing depth and polish on the target platform.
9. **Portrait layout** uses a small 960×540 3D viewport on mobile, which can soften the diorama; UI is responsive but 3D detail is reduced.

---

## 7. Recommended improvements (ranked)

| Priority | Area | Recommendation |
|---|---|---|
| P1 | Terrain / coastline | Sculpt more distinct islands and beaches; stronger elevation bands; better beach shelf and cliff transitions. |
| P1 | River | Widen/clarify river; stronger bank contrast; add foam and flow cues. |
| P2 | Bridges | Replace box bridges with better plank/rope/rail construction and integrate with terrain. |
| P2 | Vegetation | Increase variety (meshes/materials/scales), denser but controlled clustering, better colour variation; consider LOD. |
| P2 | Landmarks | Improve silhouettes/materials; replace primitives with higher-fidelity (still mobile-conscious) models. |
| P3 | Water material | Enhance shader with normals/fresnel/foam while keeping mobile cost low. |
| P3 | Lighting | Evaluate mobile shadow strategy (smaller cascades/baked AO) without hurting performance. |
| P4 | Camera | Refine default framing to match target; validate portrait layout and safe areas. |
| P4 | Performance | Profile external mesh poly counts and draw calls on Android; add LOD/instance caps. |

---

## 8. Relevant files and systems

- `scripts/world/adventure_map_3d.gd` — terrain, water, river, bridges, paths, vegetation, landmarks, camera.
- `scripts/screens/world_map_screen.gd` — SubViewport host, UI markers, journey tracker, guide character, lock states.
- `assets/shaders/water_adventure.gdshader` — water material.
- `assets/environments/nature/*.fbx` — external nature meshes.
- `project.godot` — renderer (gl_compatibility), mobile ETC2/ASTC, viewport settings.
- Tests: `tools/flow_test.tscn`, `tools/m3_test.tscn`, `tools/m4_test.tscn`, `tools/nav_flow_test.tscn`, `tools/nav_stabilization_test.tscn`, `tools/qa_fresh_flow.tscn`.

---

## 9. Regression test results

| Suite | Checks | Failed |
|---|---|---|
| `flow_test` | 34 | 0 |
| `m3_test` | 146 | 0 |
| `m4_test` | 163 | 0 |
| `nav_flow_test` | 49 | 0 |
| `nav_stabilization_test` | 120 | 0 |
| `adventure_map_test` | Not available (no such suite) | — |
| `qa_fresh_flow` (additional, windowed) | 75 | 43 |

Notes:
- All five required suites pass.
- `qa_fresh_flow` failures are concentrated in the splash→home transition (it waits ~1.15 s while the redesigned splash auto-advances after 3.0 s and has no `TapToBegin` node). This is a test/timing mismatch with the redesigned splash, not a World Map regression. It does not affect the required suites.
- Marker interaction, progression, navigation, and save/load contracts remain intact (verified by m3/m4/nav suites).

---

## 10. Performance risks (Android)

- **Terrain mesh:** 72×72 (≈ 10 k triangles) with vertex colours; acceptable but no LOD.
- **Vegetation:** 95 tree + 50 rock placements via MultiMesh, but multiple unique meshes (up to 6 trees + 3 rocks) mean multiple draw calls; external FBX poly counts not profiled.
- **Water:** two shader meshes (ocean + river) with a cheap 3-sine shader; acceptable.
- **Shadows:** 4-split directional shadows on desktop; disabled on mobile, reducing depth but saving cost.
- **Glow:** disabled on mobile.
- **Viewport:** 960×540 on mobile (quarter of 1080p), helping fill-rate; desktop captures are 1920×1080.
- **Animation:** camera sway, FOV breathing, rotor rotation; lightweight.
- **No physical Android device test was performed** in this audit; performance claims are based on code/settings only.

---

## 11. Known limitations of this audit

- The model cannot directly view PNG images, so visual comparison is structural/metadata-based; human/QA should review the captured screenshots against `target_reference.png`.
- `target_reference_v2.png` is missing.
- No Android device validation was performed.
- No Phase 4 implementation was performed.

---

## 12. Recommended Phase 4 implementation plan

1. Rebuild terrain as a more distinctly separated archipelago with sculpted beaches/cliffs and stronger elevation variety.
2. Widen and clarify the river with stronger banks and foam.
3. Upgrade bridges to higher-fidelity constructions.
4. Increase vegetation variety and density with mobile-conscious LOD/instance caps.
5. Replace primitive landmarks with more polished, distinct models/materials.
6. Improve water shader (normals/fresnel/foam) at acceptable mobile cost.
7. Refine camera framing for landscape and portrait, and validate safe areas.
8. Profile on Android and enforce draw-call/instance budgets.
9. Re-capture screenshots and run all regression suites after changes.
