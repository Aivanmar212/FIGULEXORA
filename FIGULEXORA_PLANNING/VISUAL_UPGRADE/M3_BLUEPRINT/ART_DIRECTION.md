# FIGULEXORA — ART DIRECTION

**Milestone:** M3.0 · **Type:** Read-only art direction documentation · **Classification:** CONDITIONALLY COMPLETE

## Visual Style Statement

The FIGULEXORA World Map is a tropical illustrated adventure environment brought to life in gentle 3D. The visual style combines hand-illustrated aesthetic elements with Godot 4.7.2's 3D capabilities, creating one carefully designed world that feels cohesive and intentionally crafted. The client's reference image (`target_reference.png`) is the primary visual authority for all design decisions.

## Core Principles

1. **Cohesive illustrated identity** — all elements belong to the same visual world; nothing feels from a different game or style
2. **Readable at gameplay scale** — landmarks, pathways, and HUD elements must be recognizable during gameplay
3. **Android performance aware** — proposed features classified by quality tier; no expensive effects without performance consideration
4. **Faithful to reference** — all design decisions trace back to `target_reference.png`
5. **Preserve gameplay** — no changes to navigation, progression, landmark IDs, camera values, or save-data compatibility

## Color Palette

| Color | HEX | Usage |
|---|---|---|
| Warm sand beige | #E3D2B5 | Primary ground/beach tones |
| Turquoise shallow water | #64B5F2 | Coastal waters |
| Deep ocean blue | #1565C0 | Open water |
| Tropical green | #A5D6A7 | Vegetation, varying shades |
| Warm accent | #FFB74D | Landmark centers, pathway highlights |
| Earth brown | #8D6E63 | Terrain, rocks, logs |
| White/cream | #F5F5DC | HUD highlights, sails |
| Dark brown | #5D4037 | Wooden structures, driftwood |
| Flower accents | — | Red, yellow, pink in vegetation |
| Royal purple | #673ABD | simile landmark accent |
| Teal | #009688 | metaphor landmark accent |
| Deep orange | #FF9800 | personification landmark accent |
| Deep blue | #1976D2 | mastery landmark accent |
| Forest green | #2E7D32 | home landmark accent |

## Reference Image Authority

**Primary:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` (661 × 529 px)  
**Secondary:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/current_map.png` (1020 px wide) for comparison

All design decisions must trace visual characteristics back to the reference image. If a design element cannot be justified by reference image analysis, it must be documented as a proposed decision subject to stakeholder approval.

## Do Not

- Modify production scripts, scenes, shaders, or materials
- Import assets, download assets, replace textures
- Change camera values, landmark positions, navigation, or gameplay
- Perform Git cleanup or destructive operations
- Begin any implementation phase

---

**Classification:** CONDITIONALLY COMPLETE — art direction direction is documented; implementation requires explicit approval.