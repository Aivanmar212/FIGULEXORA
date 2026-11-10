# FIGULEXORA — Adventure Map Visual Audit

**Scope:** `AdventureMap3D` diorama (`scripts/world/adventure_map_3d.gd`) and its host screen (`scripts/screens/world_map_screen.gd`).
**Date:** 2026-11-09.

---

## 1. Brief requirements (map)

- Naturally flowing river, clean blue/turquoise water, detailed banks and shoreline transitions.
- Lush but controlled jungle: trees, ferns, rocks, flowers, ground detail.
- Natural elevation, hills, small water features, wooden bridges or stone crossings.
- Recognisable landmarks, a clear adventure path between levels.
- Clear start point, numbered markers, consistent path, readable labels, good camera framing, smooth zoom/pan, touch-friendly.

## 2. Audited state before this phase

### 2.1 Terrain
- Single displaced mesh (44×44 divisions) with three flat green tones and a narrow sand ring at low altitude.
- **No river**: the "metaphor" landmark carried its own 3.2 × 8.8 blue slab, visually a floating swimming pool detached from the island's hydrology.
- No bank/shoreline transition, no rocky high ground, no elevation-based colouring.

### 2.2 Vegetation
- 84 random trees (three canopy variants), 42 rocks, bushes; all procedural low-poly spheres/cylinders.
- Placement could land in the pocket where the metaphor slab sits; no shoreline vegetation, no flowers.

### 2.3 Landmarks and path
- Six landmarks: crash site, simile jungle, metaphor river, personification repair, mastery summit, home.
- Dirt path built from flat boxes between fixed points, with a summit branch.
- Locked landmarks were greyed **with 0.15 transparency**, which made them read as glass plates rather than inaccessible terrain.

### 2.4 Camera and input
- Fixed orbit camera; `focus_figure()` panned and changed FOV per landmark.
- **No user zoom or pan.** On a phone the player could only tap markers; nothing let them explore the diorama.
- The FOV breathing in `_process` overwrote any FOV set elsewhere, so `focus_figure`'s zoom was effectively cancelled.

### 2.5 Composition problems observed in captures
| # | Defect | Severity |
|---|---|---|
| M1 | Metaphor slab dominates the centre of the default view | High |
| M2 | No river — the island has no readable water story | High |
| M3 | Terrain reads as flat green felt | High |
| M4 | Locked landmarks look like translucent glass | Medium |
| M5 | No touch zoom/pan | High (Android) |
| M6 | Vegetation repetition at close zoom | Medium |
| M7 | No flowers / shoreline detail | Low |

## 3. Design direction chosen

- **One river system** carved into the terrain rather than an object placed on top: smooth Catmull-Rom centreline, sandy banks, a dark wet bed, a water ribbon at −0.06 with the existing water shader.
- **Shoreline storytelling:** stones along both banks, palms and flowering ground cover near water, sand band around the island edge.
- **Crossing:** a wooden plank bridge with rails and posts over the river, connected by a trail from the simile clearing to the south beach, so the water is crossable and the bridge is discoverable.
- **Terrain readability:** altitude bands (beach → grass → rock), noise variation, wet-bed darkening under the water.
- **Camera:** keep the authored framing, let the player pinch/drag, and fix the FOV ownership bug.
- **Density control:** vegetation is excluded from the river channel, the bridge trail and every landmark radius, keeping markers readable.

## 4. Acceptance criteria for Phase C

1. River visibly flows from the mastery ridge to the southern sea, with banks and water.
2. A wooden bridge crosses the river on a walkable trail.
3. Terrain shows at least four distinguishable bands (beach, grass, bank sand, rock).
4. Palms and flowers visible near the water without covering markers.
5. Pinch/drag pans and zooms; marker taps still land on the intended landmark.
6. 512-check suite stays green.
