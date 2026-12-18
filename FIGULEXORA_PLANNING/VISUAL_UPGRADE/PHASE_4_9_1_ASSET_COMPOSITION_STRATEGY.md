# FIGULEXORA — Phase 4.9.1: 3D Asset and Visual Composition Strategy

**Branch:** `wip/pre-world-map-transform`
**Mode:** Planning and asset audit only — no implementation.

---

## 1. Executive summary

This document defines a 3D asset and visual composition strategy for reconstructing the FIGULEXORA World Map. It inventories existing reusable assets, identifies missing asset categories, proposes art direction and composition, and outlines Android performance budgets. No implementation or asset import is performed in this phase.

## 2. Client reference visual requirements

**Reference paths:**
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/client_reference/`

**Visual inspection status:** This model cannot open or view image files. Direct visual extraction was not performed. Requirements are derived from prior documentation and filenames. Human visual review is required.

**Target characteristics (documented):**
- Colorful tropical archipelago with distinct island silhouettes.
- Bright turquoise/blue waterways.
- Dense but composed tropical vegetation.
- Recognizable mission landmarks.
- Winding mission journey.
- Cohesive illustrated adventure-game atmosphere.

## 3. Current asset inventory

### 3.1 Nature models (`assets/environments/nature/`)

| Asset | Location | Type | Current use | Visual suitability | Performance |
|---|---|---|---|---|---|
| Bush_01.fbx | assets/environments/nature/ | Model | Nature scatter (bushes) | Reuse/improve | Low (22.9 KB) |
| Bush_02.fbx | assets/environments/nature/ | Model | Nature scatter (bushes) | Reuse/improve | Low (21.0 KB) |
| Bush_03.fbx | assets/environments/nature/ | Model | Nature scatter (bushes) | Reuse/improve | Low (33.6 KB) |
| Rock_01.fbx | assets/environments/nature/ | Model | Nature scatter (rocks) | Reuse/improve | Low (15.9 KB) |
| Rock_02.fbx | assets/environments/nature/ | Model | Nature scatter (rocks) | Reuse/improve | Low (16.0 KB) |
| Rock_03.fbx | assets/environments/nature/ | Model | Nature scatter (rocks) | Reuse/improve | Low (17.1 KB) |
| Tree_01.fbx | assets/environments/nature/ | Model | Nature scatter (trees) | Reuse/improve | Medium (73.7 KB) |
| Tree_02.fbx | assets/environments/nature/ | Model | Nature scatter (trees) | Reuse/improve | Medium (48.4 KB) |
| Tree_03.fbx | assets/environments/nature/ | Model | Nature scatter (trees) | Reuse/improve | Medium (54.4 KB) |
| Tree_04.fbx | assets/environments/nature/ | Model | Nature scatter (trees) | Reuse/improve | Medium (49.3 KB) |
| Tree_05.fbx | assets/environments/nature/ | Model | Nature scatter (trees) | Reuse/improve | Medium (56.0 KB) |
| Tree_06.fbx | assets/environments/nature/ | Model | Nature scatter (trees) | Reuse/improve | Medium (52.3 KB) |

### 3.2 Shaders

| Asset | Location | Type | Current use | Visual suitability | Performance |
|---|---|---|---|---|---|
| water_adventure.gdshader | assets/shaders/ | Shader | Ocean + river water | Improve (depth cues) | Low (texture-free) |

### 3.3 Other assets

- Character models: `assets/characters/3d/*.fbx` and `.tscn` (not used for world map).
- No GLB/GLTF/OBJ models found besides FBX.
- No dedicated landmark models found; landmarks are procedural.

## 4. Asset reuse assessment

- **Reuse:** Existing tree/rock/bush FBXs are suitable for continued MultiMesh use.
- **Improve:** Materials need tropical colour variation; LODs absent.
- **Replace:** Landmarks are primitive and need recognizable structures (models or improved primitives).
- **Unknown:** Poly counts not profiled; suitability for Android unverified.

## 5. Missing asset inventory

| Category | Missing | Priority |
|---|---|---|
| Landmark models | Hut, workshop, tower, crash wreckage, home cottage | High |
| Terrain textures | Grass, sand, rock, cliff (currently vertex colours) | Medium |
| Water normals/foam | Normal maps, foam textures | Low (mobile) |
| Bridge models | Detailed wooden bridge components | Medium |
| Vegetation variety | Additional unique tree/fern/flower meshes | Medium |

## 6. Overall art direction

- **Style:** Colorful, storybook tropical adventure (not realistic military/survival).
- **Composition:** Central island with surrounding mission islands, winding river, readable journey.
- **Materials:** Bright tropical greens, turquoise water, sandy beaches, warm wood, grey rock.
- **Landmarks:** Distinct silhouettes (hut, workshop, tower, crash wreckage, home garden).
- **Vegetation:** Layered palms, broadleaf, ferns, flowers in natural clusters.
- **Camera:** Balanced portrait framing.

## 7. Island composition blueprint

- Main island: central, largest, highest elevation.
- Secondary islands: surrounding, smaller, mission-focused.
- Beach shelves: wide sand transitions.
- Cliffs: rocky high ground.
- Water channels: clear separation between islands.

## 8. Terrain and coastline asset strategy

- Reuse vertex-colour terrain; consider adding texture maps for grass/sand/rock if performance allows.
- Improve beach shelf width and cliff transitions.
- Maintain mesh resolution ≤ 72×72.

## 9. River and bridge asset strategy

- Reuse existing water shader; improve depth cues.
- Bridges: improve proportions and materials using existing wood boxes or custom models.
- Ensure bridge entrances connect to terrain and trail.

## 10. Vegetation asset strategy

- Reuse existing tree/rock/bush FBXs via MultiMesh.
- Add palm clusters and broadleaf clusters (already implemented).
- Consider additional fern/flower meshes if available.
- Avoid excessive counts; profile Android.

## 11. Individual mission landmark blueprints

| Destination | Main structure | Supporting assets | Terrain | Vegetation | Colour palette |
|---|---|---|---|---|---|
| Crash Site | Wreckage (metal boxes) | Signpost, scorched ground | Dirt/sand | Sparse palms | Grey metal, orange |
| Jungle/Simile | Hut (wood) | Gate, clearing | Grass | Dense canopy | Green, brown, red roof |
| River Home/Metaphor | Riverside hut + dock | Boat, reeds | Sand/rock | Palms, flowers | Wood, blue, green |
| Repair/Personification | Workshop shed | Road, vehicle, cones | Road/sand | Bushes | Grey, blue, orange |
| Mastery | Tower + beacon | Helipad, rocks | Rock/cliff | Sparse | Grey, gold |
| Home | Cottage + garden | Fence, flowers | Grass | Garden plants | Wood, red, green |

## 12. External asset sourcing recommendations

- Prefer existing project assets first.
- If new assets needed, use open-source (CC0/CC-BY) from Sketchfab, Kenney, Quaternius, or OpenGameArt.
- Document source URL, license, attribution, format, size, Godot suitability, Android suitability.
- Do not download/import in this phase.

## 13. Android performance budget

| Metric | Guideline |
|---|---|
| Terrain mesh | ≤ 72×72 (~10k tris) |
| Vegetation instances | ≤ 200 trees, ≤ 100 rocks via MultiMesh |
| Materials | ≤ 15 unique |
| Draw calls | ≤ 30 (excluding UI) |
| Shadows | Disabled on mobile |
| Glow | Disabled on mobile |
| Viewport | 960×540 on mobile |
| Shader | Texture-free, simple math |
| Memory | Profile on device |

## 14. Technical implementation recommendations

- Modify `adventure_map_3d.gd` and `water_adventure.gdshader` only.
- Use SurfaceTool/MultiMesh for new geometry.
- Reuse existing materials.
- No external APIs or dependencies.
- Profile mesh counts and draw calls.

## 15. Screenshot acceptance strategy

Future implementation must capture:
1. Full World Map overview.
2. Main island composition.
3. Secondary island composition.
4. River and coastline.
5. Bridge composition.
6. Crash Site.
7. Jungle Mission.
8. River Home.
9. Repair Mission.
10. Mastery.
11. Full journey composition.
12. Android portrait layout.

A human or image-capable process must inspect screenshots against the client reference. Automated tests alone do not establish visual acceptance.

## 16. Risks and mitigation

| Risk | Mitigation |
|---|---|
| Visual inspection blocked | Human review required |
| Performance regression | Profile mesh counts |
| Gameplay breakage | Preserve contracts, run tests |
| Excessive scope | Implement in stages |

## 17. Recommended implementation sequence

1. Terrain and island reconstruction.
2. River and water improvements.
3. Vegetation redesign.
4. Landmark identity improvements.
5. Camera and portrait optimization.
6. Capture and inspect screenshots.
7. Run regression tests.
8. Report results.

## 18. Exact expected files and systems affected

- `scripts/world/adventure_map_3d.gd`
- `assets/shaders/water_adventure.gdshader`
- `scripts/screens/world_map_screen.gd` (camera/marker tweaks only if needed)

## 19. Explicitly excluded systems

- Mission progression and unlock rules.
- Save/load and player data.
- Educational content and questions.
- Other UI screens.
- Game flow and navigation contracts.

---

## Files inspected

- `scripts/world/adventure_map_3d.gd`
- `scripts/screens/world_map_screen.gd`
- `assets/shaders/water_adventure.gdshader`
- `assets/environments/nature/` (12 FBX files)
- `project.godot`
- Previous phase reports and screenshots (paths only; images not viewable)

## Git status

- Branch: `wip/pre-world-map-transform`
- HEAD: `24253d26cd32039a1d2c9d6904f17632951925ae`
- Modified: `adventure_map_3d.gd`, `water_adventure.gdshader`
- Untracked: planning/screenshot directories and reports

## Visual inspection status

**VISUAL INSPECTION BLOCKED** — This model cannot open or view image files. No visual comparison or acceptance claim is made.

## Final status

**STRATEGY COMPLETE** — Asset and composition strategy documented. No implementation performed. Awaiting explicit approval before Phase 4.10.