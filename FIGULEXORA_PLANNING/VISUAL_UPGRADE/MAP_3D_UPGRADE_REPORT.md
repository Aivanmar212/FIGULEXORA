# MAP 3D Upgrade Report

## Objective (highest priority)
Upgrade FIGULEXORA’s map experience into a beautiful, cohesive 3D adventure world while preserving progression, save integration, routing, and test contracts.

## Implemented
- **New procedural 3D world:** `scripts/world/adventure_map_3d.gd` (original, no external 3D assets).
  - Cohesive island/landmass with layered terrain relief, grass/sand/rock variation, surrounding water (transparent material, subtle UV offset animation).
  - Landmarks mapped to the educational journey: crash-site plane/sign, dense jungle (Simile), river channel + boat (Metaphor), repair road + vehicle/tools (Personification), rocky mastery summit + helicopter pad/rotor animation (Mastery), home/village + flag (Home).
  - Readable winding path with edge stones and a branch toward the mastery summit.
  - Vegetation clusters (trees/palms) and distant skyline props for depth.
  - Environment: sky color, ambient/fill + sun directional light with shadows, fog, filmic tonemap, light glow (mobile-conscious settings).
  - Subtle camera pivot sway for life; keeps important areas readable in landscape framing.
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