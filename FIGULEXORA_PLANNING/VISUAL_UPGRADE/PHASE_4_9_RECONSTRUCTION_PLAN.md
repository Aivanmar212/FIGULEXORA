# FIGULEXORA — Phase 4.9 World Map Art-Direction Reconstruction Plan

**Mode:** Planning and visual audit only — no implementation.
**Branch:** `wip/pre-world-map-transform`
**HEAD:** `24253d26cd32039a1d2c9d6904f17632951925ae`

---

## 1. Executive summary

The current 3D World Map is functional and all required automated tests pass (512/0), but its visual identity remains procedural/low-poly. Previous phases improved terrain, water, bridges, vegetation, landmarks, and camera, yet the result still does not match the client's illustrated tropical adventure reference. This plan proposes a controlled art-direction reconstruction focused on composition, terrain, water, vegetation, landmarks, and camera, while preserving all gameplay and navigation contracts.

## 2. Client-reference visual analysis

**Reference paths:**
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/client_reference/` (multiple PDF pages and embedded images)

**Visual inspection status:** This model cannot open or view PNG/JPEG images. Therefore, a direct pixel-level comparison was not performed. The analysis below is based on filenames, documentation, code structure, and prior reports. Human visual review is required before implementation.

**Intended visual properties (from documentation):**
- Colorful tropical archipelago with distinct island silhouettes.
- Bright turquoise/blue waterways.
- Dense but composed tropical vegetation.
- Recognizable mission landmarks.
- Winding mission journey.
- Cohesive illustrated adventure-game atmosphere.

## 3. Current implementation visual assessment

**Primary file:** `scripts/world/adventure_map_3d.gd`
**Host:** `scripts/screens/world_map_screen.gd`
**Shader:** `assets/shaders/water_adventure.gdshader`

Current systems:
- Terrain: single 72×72 mesh with 11 anisotropic island falloffs, vertex-colour bands, beach shelf, cliffs.
- Water: ocean plane + river mesh with 4-wave sine shader, foam, fresnel.
- Bridges: 4 wooden bridges (box assemblies).
- Vegetation: external FBX trees/rocks via MultiMesh (counts reduced in Phase 4.6/4.7), plus palms, broadleaf, dressing, ground cover, rocky coast.
- Landmarks: primitive groups plus added structures (huts, tower, waterfall, garden).
- Trail: Catmull-Rom mesh connecting mission destinations.
- Camera: elevated orbit, portrait via 1080×1920 window with 960×540 mobile viewport.

**Code-supported gaps:**
- Landmarks remain primitive (no imported models/textures).
- Vegetation variety limited to few unique meshes.
- Water lacks normal maps/depth cues.
- Terrain is a single procedural mesh.
- No LOD or occlusion.

## 4. Side-by-side reference comparison

Not performed at pixel level due to image-inspection limitation. Structural comparison indicates:
- Current terrain is a single continuous mesh; reference likely shows distinct islands with clearer separation.
- Current vegetation is scattered and repetitive; reference likely shows composed clusters.
- Current landmarks are primitive; reference likely shows recognizable structures.
- Current water is simple shader; reference likely shows richer depth/colour.

## 5. Detailed visual gap analysis

| Area | Current | Gap |
|---|---|---|
| Island composition | 11 falloffs on one mesh | Need clearer separation and silhouettes |
| Terrain | Vertex-colour bands | Need sculpted beaches/cliffs |
| Water | Simple sine shader | Need depth cues and richer colour |
| Vegetation | Few unique meshes, scattered | Need variety and composition |
| Landmarks | Primitive groups | Need recognizable structures |
| Camera | Fixed orbit | Need portrait-optimized framing |
| Overall style | Procedural low-poly | Need cohesive illustrated look |

## 6. Proposed art direction

- **Style:** Colorful, storybook tropical adventure (not realistic military/survival).
- **Composition:** Central island with surrounding mission islands, winding river, readable journey.
- **Materials:** Bright tropical greens, turquoise water, sandy beaches, warm wood, grey rock.
- **Landmarks:** Distinct silhouettes (hut, workshop, tower, crash wreckage, home garden).
- **Vegetation:** Layered palms, broadleaf, ferns, flowers in natural clusters.
- **Camera:** Balanced portrait framing showing journey and destinations.

## 7. Island and terrain reconstruction blueprint

- Rework island falloffs to more distinct, irregular shapes.
- Widen beach shelves and improve cliff transitions.
- Add terrain colour variation (grass, sand, rock, cliff).
- Preserve mission destination coordinates.
- Keep mesh resolution ≤ 72×72 for mobile.

## 8. River and water reconstruction blueprint

- Widen river slightly for prominence.
- Improve bank transitions (sand/rock).
- Balance water colours (turquoise shallow, deep blue).
- Add foam at shorelines via shader or terrain.
- Keep shader texture-free and mobile-compatible.

## 9. Mission landmark design blueprint

| Destination | Visual Identity |
|---|---|
| Crash Site | Wreckage, scorched ground, signpost |
| Jungle/Simile | Jungle hut, dense canopy, clearing |
| River Home/Metaphor | Riverside hut, dock, boat |
| Repair/Personification | Workshop shed, road, vehicle |
| Mastery | Summit tower, beacon, helipad |
| Home | Cottage, garden, fence |

## 10. Vegetation and environment blueprint

- Reduce oversized trees.
- Add palm clusters, broadleaf trees, ferns, flowers.
- Use natural clusters rather than uniform scatter.
- Keep exclusions around markers/landmarks.
- Use MultiMesh and shared materials.

## 11. Camera and Android portrait blueprint

- Frame entire adventure journey in portrait.
- Avoid excessive zoom.
- Keep markers readable.
- Preserve zoom/pan/focus interactions.
- Test on actual portrait viewport.

## 12. Technical implementation strategy

- Modify `adventure_map_3d.gd` and `water_adventure.gdshader` only.
- Use SurfaceTool/MultiMesh for new geometry.
- Reuse existing materials.
- No external APIs or dependencies.
- Profile mesh counts and draw calls.

## 13. Android performance considerations

- Terrain mesh ≤ 72×72.
- Vegetation via MultiMesh.
- Shadows disabled on mobile.
- Glow disabled on mobile.
- Viewport 960×540 on mobile.
- No device test performed; claims limited to code/settings.

## 14. Risk assessment

| Risk | Mitigation |
|---|---|
| Visual inspection blocked | Human review required |
| Performance regression | Profile mesh counts |
| Gameplay breakage | Preserve contracts, run tests |
| Excessive scope | Implement in stages |

## 15. Measurable visual acceptance checklist

- [ ] Island composition resembles reference.
- [ ] Terrain and coastlines natural.
- [ ] River visible and integrated.
- [ ] Landmarks recognizable.
- [ ] Vegetation balanced.
- [ ] Mission journey readable.
- [ ] Portrait composition readable.
- [ ] All 512 tests pass.
- [ ] No critical defects.

## 16. Recommended implementation sequence

1. Terrain and island reconstruction.
2. River and water improvements.
3. Vegetation redesign.
4. Landmark identity improvements.
5. Camera and portrait optimization.
6. Capture and inspect screenshots.
7. Run regression tests.
8. Report results.

## 17. Files and systems expected to be affected

- `scripts/world/adventure_map_3d.gd`
- `assets/shaders/water_adventure.gdshader`
- `scripts/screens/world_map_screen.gd` (camera/marker tweaks only if needed)

## 18. Explicitly excluded systems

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
- `project.godot`
- Previous phase reports and screenshots (paths only; images not viewable)

## Git status

- Branch: `wip/pre-world-map-transform`
- HEAD: `24253d26cd32039a1d2c9d6904f17632951925ae`
- Modified: `adventure_map_3d.gd`, `water_adventure.gdshader`
- Untracked: planning/screenshot directories and reports

## Visual inspection status

**VISUAL INSPECTION BLOCKED** — This model cannot open or view image files. No visual comparison or acceptance claim is made.

## Final acceptance status

**PLANNING COMPLETE** — Reconstruction plan documented. No implementation performed in this phase. Awaiting review and authorization before implementation.