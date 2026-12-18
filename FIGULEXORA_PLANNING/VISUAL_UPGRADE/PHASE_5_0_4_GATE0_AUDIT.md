# FIGULEXORA — Phase 5.0.4 Gate 0: Bridge Geometry Audit

**Date:** November 11, 2026
**Project:** `D:\FIGURIXORA`
**Branch:** `wip/pre-world-map-transform`

---

## 1. Bridge Inventory

### Bridge 1: River Crossing (Main)

| Property | Value |
|----------|-------|
| Function | Crosses the river channel (east-west flow) |
| Center | (-3.5, 0.24, -5.9) |
| North end | (-3.5, 0.24, -3.9) |
| South end | (-3.5, 0.24, -7.9) |
| Span (length) | ~4.0 units |
| Width | 4.8 (oversized — wider than river at 4.6) |
| Deck height | 0.24 (fixed, above water at -0.06) |
| Deck thickness | 0.18 |
| Rails | 0.12 tall, at deck_y + 0.72 |
| Ropes | 0.05 × 0.05, at deck_y + 0.86 |
| Posts | 0.14 × 0.82 × 0.14, at deck_y + 0.35 |
| Planks | 9 planks, 0.07 tall, width+0.15 |
| Cross beams | 3 beams, 0.12 tall |
| Abutments | 2, width+0.6=5.4 wide, 0.18 tall, 0.7 deep |
| Terrain at north end | -1.00 (below water) |
| Terrain at south end | -0.96 (below water) |
| Water level | -0.06 |
| River distance at center | 0.34 (near center) |
| River distance at north end | 2.30 (near bank) |
| River distance at south end | 1.61 (in river) |

**Issues identified:**
- Width 4.8 is oversized (wider than the river at 4.6 units).
- Abutments at y=0.19 are 1.1+ units above terrain (floating).
- Abutments don't connect to solid terrain.
- South end (z=-7.9) is still in the river (river_dist=1.61 < 2.3 half-width).

### Bridge 2a: Simile → Metaphor (Extra)

| Property | Value |
|----------|-------|
| Function | Connects simile landmark to metaphor landmark |
| Start | (-3.8, 3.46, 1.1) |
| End | (-1.0, 5.15, 2.0) |
| Length | ~3.0 units |
| Width | 1.6 |
| Deck height | max(3.46, 5.15) + 0.12 = 5.27 (flat, no slope) |
| Deck thickness | 0.14 |
| Rails | 0.10 tall, at deck_y + 0.62 |
| Planks | 6 planks, 0.06 tall |
| Posts | 0.12 × 0.7 × 0.12, at ends |
| Abutments | 2, width+0.4=2.0 wide, 0.16 tall, 0.6 deep |
| Terrain at start | 3.41 |
| Terrain at end | 5.10 |
| Height difference | 1.69 units (significant slope) |

**Issues identified:**
- Flat deck at 5.27 creates 1.86 gap at start (simile end, terrain 3.41).
- Abutments at terrain+0.02 (3.43, 5.12) are far below deck (5.27).
- Width 1.6 may be slightly oversized for island-to-island bridge.

### Bridge 2b: Metaphor → Personification (Extra)

| Property | Value |
|----------|-------|
| Function | Connects metaphor landmark to personification landmark |
| Start | (2.0, 4.24, 2.8) |
| End | (5.2, 2.90, 5.8) |
| Length | ~4.0 units |
| Width | 1.6 |
| Deck height | max(4.24, 2.90) + 0.12 = 4.36 (flat, no slope) |
| Terrain at start | 4.19 |
| Terrain at end | 2.85 |
| Height difference | -1.34 units (descending) |

**Issues identified:**
- Flat deck at 4.36 creates 1.51 gap at end (personification, terrain 2.85).
- Abutments at terrain+0.02 are far below deck.
- Width 1.6 may be slightly oversized.

### Bridge 2c: Mastery → Home (Extra)

| Property | Value |
|----------|-------|
| Function | Connects mastery landmark to home landmark |
| Start | (6.8, -0.92, -4.0) |
| End | (9.6, 3.09, 5.9) |
| Length | ~10.4 units |
| Width | 1.6 |
| Deck height | max(-0.92, 3.09) + 0.12 = 3.21 (flat, no slope) |
| Terrain at start | -0.97 (below water, near river) |
| Terrain at end | 3.04 |
| Height difference | 4.01 units (steep) |

**Issues identified:**
- Flat deck at 3.21 creates 4.18 gap at start (mastery, terrain -0.97).
- This is the most severe gap — bridge floats far above the mastery landmark.
- Abutments at terrain+0.02 (-0.95, 3.06) are extremely far below deck.
- Width 1.6 is too narrow for a 10.4-unit span (looks spindly).

---

## 2. Summary of Root Causes

1. **Bridge 1 (river):** Width 4.8 is oversized relative to river width 4.6. Abutments don't extend to terrain/water level, creating floating appearance.

2. **Bridge 2 (extra):** Flat decks (no pitch) on sloped terrain create large gaps at lower ends. Abutments placed at terrain+0.02 don't reach the flat deck. Width 1.6 is uniform regardless of span length.

3. **All bridges:** Abutments are too short (0.16-0.18 tall) to connect deck to terrain. They sit at terrain level but don't extend up to the deck.

---

## 3. Terrain Height Reference

| Location | Height | Notes |
|----------|--------|-------|
| Water level | -0.06 | River/ocean surface |
| River center (at bridge) | -1.00 | Below water (channel carved) |
| Simile landmark | 3.41 | Elevated island |
| Metaphor landmark | 4.19-5.10 | Ridge |
| Personification landmark | 2.85 | Mid-elevation |
| Mastery landmark | -0.97 | Near river (below water) |
| Home landmark | 3.04 | Elevated |
| North of river (z=-2.0) | 0.08 | Low land |
| South of river (z=-8+) | -0.9 | Ocean floor |

---

## 4. Corrective Plan

### Bridge 1 (River Crossing)
- Width: 4.8 → 2.6 (proportional to river width 4.6)
- Deck height: keep 0.24 (good water clearance)
- Abutments: extend from water level (-0.06) to deck (0.24), height ~0.48
- Keep all other elements, adjust to new width

### Bridge 2 (Extra Bridges)
- Width: 1.6 → 1.3
- Deck: tilt with pitch to follow terrain slope (average height as center)
- Planks: tilt with deck, height lerped along bridge
- Rails: tilt with deck
- Posts: height from terrain to deck at each end
- Abutments: extend from terrain to deck at each end

### Bridge 2c (Mastery→Home) Special Consideration
- 10.4-unit span with 4.01 height difference — steep bridge
- Consider slightly wider (1.4) for visual stability on long span
- Posts and abutments need significant height at mastery end
