# MAP 3D Upgrade Report

## Objective (highest priority)
Upgrade FIGULEXORA’s map experience into a beautiful, cohesive 3D adventure world while preserving progression, save integration, routing, and test contracts.

## Implemented
- **Refinement pass 2 (current):** `scripts/world/adventure_map_3d.gd` rewritten for stronger game-world composition (original/procedural, no external 3D model pack imported).
  - `SurfaceTool`/`ArrayMesh` terrain with `FastNoiseLite` height variation, island falloff, key ridges/summit, vertex-color ground/sand blending.
  - `MultiMeshInstance3D` instanced foliage/rocks/bushes (seeded, path-aware) for density with controlled counts.
  - Water `PlaneMesh` + `assets/shaders/water_adventure.gdshader` (simple mobile spatial shader) with StandardMaterial fallback.
  - More composed landmarks: crash fuselage/wings/glass/sign, jungle canopy+gate, river channel+boat+sail, repair road markings/SUV/cone/toolbox, mastery pad+helicopter+animated rotor+glow, home cottage+roof/door/window/flag.
  - Improved lighting (shadow splits, fill, rim), fog/aerial perspective, tonemap/glow/saturation, composed camera motion.
- **Earlier pass:** initial procedural 3D backdrop integrated into `WorldMapScreen` (SubViewport) — foundation retained and upgraded.
- **Integrated into World Map hub:** `scripts/screens/world_map_screen.gd`
  - Adds `SubViewportContainer` + `SubViewport` (`own_world_3d`, `UPDATE_ALWAYS`, 1920×1080 target) rendering `adventure_map_3d.gd` as the backdrop.
  - **Preserved contracts/logic:** `BuildWorldUI()`, `_build_markers()`, `_build_journey()`, `_build_nav()`, all routing (`mission_map`, `mastery`, `finale`, `home`), lock/prerequisite checks via `Progress`/`SaveService`, toast feedback, next-region pulse.
  - **Preserved marker names:** `Marker_simile`, `Marker_metaphor`, `Marker_personification`, `Marker_mastery`, `Marker_home` (created in `_add_marker`, verified by M3 test).
  - Marker plaques restyled for readability over 3D.

## Progression/save/routing integrity
- Marker states, counts, lock chain, journey ribbon, and navigation all still read live `Progress`/`SaveService`/`Flow` data.
- No mission routing, session flow, or save semantics changed.

## Mobile/performance notes
- Procedural low/moderate geometry, shared `StandardMaterial3D` cache, limited overdraw choices, simple animation (UV offset, rotor, camera sway), shadows enabled on key light with bounded distance. Godot Mobile renderer target preserved.
- **Not measured on device** (Android device testing deferred); see `PERFORMANCE_REPORT.md`.

## Known limitations / follow-ups
- 3D landmark placement is artistic/procedural, not pixel-aligned to every 2D marker; 2D markers remain the authoritative interactive layer (intentional for touch accuracy + test stability).
- Optional future: import custom GLB landmarks/textures (original/licensed) for higher fidelity if profiling allows; keep LOD/draw-call budget.
- Verify landscape safe areas, touch hit targets, and 3D backdrop performance on real Android hardware.