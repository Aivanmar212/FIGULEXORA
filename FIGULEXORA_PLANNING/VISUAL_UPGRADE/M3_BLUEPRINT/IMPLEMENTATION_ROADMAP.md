# FIGULEXORA — IMPLEMENTATION ROADMAP

**Milestone:** M3.0 · **Type:** Read-only phased implementation plan · **Classification:** CONDITIONALLY COMPLETE

## Phased Implementation Plan

### Phase 1: Environment and Terrain Foundation (Weeks 1–2)

| Item | Detail |
|---|---|
| **Objectives** | Island silhouette, terrain layers, beach/shoreline |
| **Visual result** | Natural island with distinct regions, readable from fixed camera |
| **Files likely affected** | `scripts/world/adventure_map_3d.gd` (terrain mods), `scripts/screens/world_map_screen.gd` (marker projections adjusted) |
| **Dependencies** | Reference image analysis; terrain geometry planning complete |
| **Risks** | Terrain clips camera frustum; solution: verify projection bounds (0.04–0.96 clamped) |
| **Performance considerations** | Low-poly terrain, minimal draw calls (target: 40–50 per frame) |
| **Acceptance criteria** | Island visible from camera; all six landmarks projected within viewport |

### Phase 2: Water and Coastline (Weeks 3–4)

| Item | Detail |
|---|---|
| **Objectives** | Water shader enhancement, coastline design, shallow/deep water gradation |
| **Visual result** | Turquoise shallows, deep blue ocean, defined shoreline |
| **Files likely affected** | `assets/shaders/water_adventure.gdshader` (enhancements within protected status); coastline geometry |
| **Dependencies** | Phase 1 terrain completed |
| **Risks** | Shader modification conflicts with protected status; solution: overlay illustrated water on top, no shader code modification |
| **Performance considerations** | Water shader fragment cost; keep within Tier 1 baseline |
| **Acceptance criteria** | Water visually appealing from fixed camera; shoreline clearly defined |

### Phase 3: Vegetation and Natural Details (Weeks 5–6)

| Item | Detail |
|---|---|
| **Objectives** | Tropical vegetation system, distribution, placement |
| **Visual result** | Cohesive palm/broad-leaf/fern/bush system, natural (not random) distribution |
| **Files likely affected** | New mesh/material concepts (document only for now); vegetation placement logic |
| **Dependencies** | Phase 1 terrain completed |
| **Risks** | Overly dense vegetation obscures landmarks; solution: landmark zone density control, clear projection paths |
| **Performance considerations** | Instancing, LOD, shader complexity; target: ~60–70 actual meshes, ~130 instanced |
| **Acceptance criteria** | Vegetation visible; all six landmarks readable against vegetation backdrop |

### Phase 4: Landmark Visual Transformation (Weeks 7–8)

| Item | Detail |
|---|---|
| **Objectives** | Six individual landmark visual identities, pathway integration |
| **Visual result** | Each landmark uniquely identifiable; pathway connection visible |
| **Files likely affected** | `scripts/screens/world_map_screen.gd` (marker textures/styles); landmark projection logic |
| **Dependencies** | Phases 1–3 completed; reference image approval |
| **Risks** | Markers visually indistinct; solution: distinct color palettes, unique shapes per landmark, height variation |
| **Performance considerations** | Marker texture size, draw call impact; minimal (6 additional draw calls max) |
| **Acceptance criteria** | Each landmark instantly recognizable; six distinct visual identities |

### Phase 5: Adventure Pathways (Weeks 9–10)

| Item | Detail |
|---|---|
| **Objectives** | Winding trails, stone paths, wooden bridges, progression markers |
| **Visual result** | Connected pathway system guiding player through map from crash → home |
| **Files likely affected** | Terrain splat maps, pathway geometry, marker posts along path |
| **Dependencies** | Phases 1–4 completed |
| **Risks** | Pathway obscures landmarks or gets lost; solution: distinct pathway color/edge markers, numbered progression markers |
| **Performance considerations** | Pathway geometry draw calls, LOD; minimal impact (20 segments × 100 tris) |
| **Acceptance criteria** | Pathway connects all six landmarks in sequence; direction of travel clear |

### Phase 6: Lighting and Atmosphere (Weeks 11–12)

| Item | Detail |
|---|---|
| **Objectives** | Warm tropical sunlight, atmospheric depth, color balance |
| **Visual result** | Consistent lighting, readable composition, atmospheric depth from fixed camera |
| **Files likely affected** | Shader modifications (within protected status); light configuration; atmospheric fog distance |
| **Dependencies** | Phases 1–5 completed |
| **Risks** | Lighting makes landmarks hard to read; solution: landmark accent colors compensate; sufficient contrast |
| **Performance considerations** | Essential vs. recommended vs. optional tiers; directional light only as baseline |
| **Acceptance criteria** | Warm tropical lighting; all six landmarks readable; atmospheric depth perceivable |

### Phase 7: HUD Visual Redesign (Weeks 13–14)

| Item | Detail |
|---|---|
| **Objectives** | Wood/parchment HUD, readable labels, reduced obstruction |
| **Visual result** | Subtle HUD; environment remains main attraction |
| **Files likely affected** | `scripts/screens/world_map_screen.gd` (HUD styling); panel textures; marker labels |
| **Dependencies** | Phases 1–6 completed; M7 findings incorporated as documented guidance |
| **Risks** | HUD obscures island; solution: transparency (70–90% opacity), scale adjustment, auto-hide during exploration |
| **Performance considerations** | UI draw calls minimal; transparency cost negligible; <5 additional draw calls |
| **Acceptance criteria** | HUD readable; does not cover >20% of island area from fixed camera; coherent wood/parchment style |

### Phase 8: Environmental Storytelling (Weeks 15–16)

| Item | Detail |
|---|---|
| **Objectives** | Huts, boats, decorative details, selective animations |
| **Visual result** | World feels lived-in and narrative-rich without performance compromise |
| **Files likely affected** | New mesh placements (document only); particle effects; environmental objects |
| **Dependencies** | Phases 1–6 completed |
| **Risks** | Performance impact from too many details; solution: essential-only first (2 huts, 1 boat), recommend/polish later as Tier 2/3 |
| **Performance considerations** | Particle count ≤20; shader complexity minimal; acceptable overdraw 10–15% |
| **Acceptance criteria** | Essential details present (2 huts, 1 boat, 3–5 rocks, 3–5 mushrooms); no FPS drop below target tier |

### Phase 9: Performance Optimization and Final Verification (Weeks 17–18)

| Item | Detail |
|---|---|
| **Objectives** | Profile on target devices, quality tier configuration, final bug fixing |
| **Visual result** | Consistent experience across target Android device tiers |
| **Files likely affected** | All above — optimization passes, quality settings configuration |
| **Dependencies** | All previous phases completed |
| **Risks** | Device-to-device variation; solution: quality tiers, user-adjustable settings, graceful degradation |
| **Acceptance criteria** | Game runs at 30fps minimum on Tier 1, 60fps on Tier 3; all six landmarks navigable; save-data compatible |

---

## Roadmap Summary Table

| Phase | Duration | Key Deliverable | Critical Risk | Mitigation |
|---|---|---|---|---|
| 1. Environment/terrain | W1–2 | Island silhouette, beach | Terrain clips camera | Verify projection bounds |
| 2. Water/coastline | W3–4 | Water, shoreline | Shader modification conflict | Overlay approach; no code mod |
| 3. Vegetation | W5–6 | Tropical system, distribution | Landmarks obscured | Zone density control |
| 4. Landmark visuals | W7–8 | 6 unique identities | Markers indistinct | Distinct color/shape/size |
| 5. Pathways | W9–10 | Connected trail system | Path obscures landmarks | Distinct markers, numbered posts |
| 6. Lighting/atmosphere | W11–12 | Warm tropical light | Hard to read landmarks | Accent colors provide contrast |
| 7. HUD redesign | W13–14 | Subtle HUD | HUD obscures island | Transparency, scale, auto-hide |
| 8. Storytelling | W15–16 | World life | Performance impact | Essential-only first, tiers later |
| 9. Optimization | W17–18 | Device verification | Device variation | Quality tiers, scalable features |

---

## Critical Path and Phase Gates

**Hard prerequisites before any phase begins:**
1. Stakeholder approval of visual direction and `target_reference.png` as visual authority
2. Seven protected modifications confirmed unchanged (already verified: git status)
3. Godot 4.7.2 runtime verified and available (M2.5 completed)
3. Explicit go-ahead to begin implementation (beyond M3.0's read-only scope)
4. Production save integrity confirmed (md5: ffe2b571fc1f9f1a8b51f7271e111fd2; sha256: 40a4e73c…)

**Phase gates (must pass before proceeding):**
- **Gate after Phase 4:** Landmark visuals approved — critical pivot; if markers indistinct, restart Phase 4 with revised color/shape choices
- **Gate after Phase 7:** HUD redesign approved — must not cover >20% of island from fixed camera
- **Gate after Phase 9:** Performance verification on target devices — if below target FPS, adjust quality tier defaults

**No phase begins without explicit approval of its deliverables.**

---

## Do Not

- Modify production scripts, scenes, shaders, or materials beyond protected status
- Import assets, download assets, replace textures
- Change camera values, landmark positions, navigation, or gameplay
- Perform Git cleanup or destructive operations
- Begin implementation without explicit stakeholder approval
- Skip phase gates — each gate is a go/no-go decision point

---

## Acceptance Criteria Summary

**Overall M3.0 acceptance:** All nine acceptance criteria across phases 1–9 must pass before classification shifts from CONDITIONALLY COMPLETE to COMPLETE (implementation begins).

**Per-phase minimums:**
1. Island visible from camera, all six landmarks projected within viewport
2. Water visually appealing, shoreline clearly defined from fixed camera
3. Vegetation present, all six landmarks readable against backdrop
4. Each of six landmarks has unique, instantly recognizable visual identity
5. Pathway connects all six landmarks in sequence (crash → home)
6. Warm tropical lighting; all landmarks readable with sufficient contrast
7. HUD readable, covers ≤20% of island area from fixed camera, wood/parchment coherent style
8. Essential environmental storytelling present (2 huts, 1 boat, 3–5 rocks, 3–5 mushrooms)
9. Game runs at 30fps min Tier 1, 60fps Tier 3 on target devices

---

**Classification:** CONDITIONALLY COMPLETE — roadmap is documented; implementation requires explicit approval and cannot begin until authorized.