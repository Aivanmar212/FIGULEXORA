# FIGULEXORA — ISLAND COMPOSITION BLUEPRINT

**Milestone:** M3.0 · **Type:** Read-only investigation and planning · **Classification:** CONDITIONALLY COMPLETE

## Island Silhouette

**Shape:** Irregular, organic tropical island — not geometric
- South-facing orientation (sunlight from upper-right)
- North coast: Slightly indented with small bays
- East coast: Prominent peninsula/cove
- West coast: Larger open bay
- Overall: Naturally shaped, varies from circular/rectangular

**Implementation:** Low-poly terrain planes or MeshInstance3D displaced planes
- 3–4 terrain layers (beach, hillside, cliff, valley)
- LOD simplification for distance
- Verify all six landmark projections within viewport (0.04–0.96 clamped)

## Elevation Regions

| Region | Position | Characteristics |
|---|---|---|
| Foreground | Near camera | Beach shoreline, detailed ground cover, immediate landmark placements |
| Middle ground | Mid-screen | Rolling hills, gentle slopes, tree clusters at varying elevations |
| Background | Horizon | Elevated cliffs/highlands, distant silhouette |

**Beach transition zone:** Sand-colored gradient from shoreline inland (5–10m)
**Coastal cliffs:** Darker terrain at water's edge, north and west sides
**Interior hills:** Gradually rising center to northeast and southwest corners

## Shoreline Design

**Beach zone (0–10m from water):**
- Sand gradient from water's edge inland
- Subtle foam at water's edge
- Small rocks and driftwood scattered along shore

**North coast:** Rocky outcrops, small coves, calmer water
**East peninsula:** Beach on both sides, small beachside settlement hint
**West bay:** Larger open area, gentle shoreline curve

**Readability:** Water-land boundary must be clear from fixed camera angle — no ambiguous color transitions.

## Implementation Notes

- Terrain geometry must not clip camera frustum from fixed CAM_AIM (2.2, 0, 3.1)
- All six landmark world positions (from adventure_map_3d.gd) must project within viewport
- No flat green carpet — distinct regions with natural variation
- Preserve existing architecture: SubViewport + 2D HUD + marker system