# FIGULEXORA — ANDROID PERFORMANCE PLAN

**Milestone:** M3.0 · **Type:** Read-only performance strategy and quality tiers · **Classification:** CONDITIONALLY COMPLETE

## Performance Evaluation Summary

### Mesh Complexity

| Element | Count | Triangles | Notes |
|---|---|---|---|
| Terrain planes | 3–4 | 500–1000 each | Low-poly, tiling textures |
| Trees (5 types × 3 variants) | ~30 instances | 300 each | Instanced where possible |
| Landmark signs | 6 | 200 each | Simple structures |
| Pathway segments | ~20 | 100 each | Along terrain |
| **Total typical view** | — | **~15,000–20,000** | Readable from fixed camera |

### Vegetation Instance Counts

| Type | Instances | Notes |
|---|---|---|
| Palm trees | 12 | 3 types × 4, scattered near water/landmarks |
| Broad-leaf trees | 20 | 5 types × 4, varied placement |
| Bushes | 25 | Clusters of 2–3, foundation planting |
| Palm fronds/foliage | 40 | Instanced planes |
| **Total actual meshes** | **~60–70** | | |
| **Total instanced** | **~130** | | |

### Texture Sizes

| Texture | Size | Notes |
|---|---|---|
| Terrain albedo | 512×512 | Repeated tiling |
| Tree bark | 256×256 | 3 variants |
| Tree leaf | 256×256 | 3 variants per tree type |
| Sand/beach | 512×512 | |
| UI textures | ≤256×256 | |

### Material Count

| Category | Count | Notes |
|---|---|---|
| Terrain material | 1 | Multi-texture, tiling |
| Tree materials | 9 | 3 bark × 3 leaf, instanced |
| Water material | 1 | Existing water_adventure.gdshader (unchanged) |
| UI materials | 3 | Parchment, wood, accent |
| **Total unique** | ~15 | Instancing reduces draw calls |

### Draw Calls (estimated per frame)

| Tier | Draw Calls | Notes |
|---|---|---|
| Tier 1 (essential) | 40–50 | Low-end Android |
| Tier 2 (recommended) | 50–60 | Mainstream Android |
| Tier 3 (optional polish) | 60–70+ | High-end Android |

### Shadow Costs

| Feature | Specification |
|---|---|
| Directional light shadow map | 1024×1024, low quality |
| Shadow distance | 50 units (sufficient for island) |
| Shadow render cost | Moderate — one directional light only |

### Transparency and Overdraw

| Aspect | Estimate |
|---|---|
| Transparent objects | Tree leaves, water surface, UI |
| Overdraw | 10–15% (acceptable on modern mobile GPUs) |
| Alpha test vs blend | Alpha test for foliage edges (performance-friendly) |

### Shader Complexity

| Shader | Complexity |
|---|---|
| Water (water_adventure.gdshader) | Existing, optimized, unchanged |
| Tree shaders | Simple Lambert + toon/cel (optional) |
| Terrain shader | Lightmap + one directional light |
| UI shaders | Godot UI4 built-in, minimal |

### Animation Costs

| Effect | Cost |
|---|---|
| Palm frond sway | Simple sin wave shader, negligible |
| Grass wind | Simple shader, negligible |
| Water waves | Already in water shader, performance-friendly |
| Particle effects (smoke) | ≤20 particles, minimal |

### Memory Usage

| Asset type | Estimated |
|---|---|
| Textures (compressed) | ~50–80 MB |
| Meshes | ~5–10 MB |
| Scripts | ~1–2 MB |
| **Total project size** | ~60–90 MB |

### Loading and Initialization

| Metric | Estimate |
|---|---|
| Load time (mid-range Android) | 5–10 seconds |
| Initialization scripts | < 2 seconds |
| Texture streaming | Priority: beach/nearlandmark first, distant later |

---

## Quality Tiers

| Tier | Features | Target Device | FPS Target |
|---|---|---|---|
| **Tier 1 (Low-end)** | Essential only | Entry-level Android (2019–2020) | 30fps |
| **Tier 2 (Mid-range)** | Essential + Recommended | Mainstream Android (2021–2023) | 60fps |
| **Tier 3 (High-end)** | All features + optional polish | Flagship Android (2023–2024) | 60fps + headroom |

### Tier 1 (Low-end) — Essential Only

- Directional light, basic shadows
- 3 tree types, ~15 vegetation instances
- Basic water shader (existing water_adventure.gdshader)
- Simple HUD (wood/parchment, minimal elements)
- No atmospheric fog, no reflections
- 30fps target

### Tier 2 (Mid-range) — Essential + Recommended

Tier 1 + 
- Atmospheric fog (subtle, very low density)
- Water reflections (simple, low-res cubemap or screen-space)
- 5 tree types, ~30 vegetation instances
- Enhanced HUD (transparent backgrounds, scale adjustment)
- Optional particle effects (hut smoke, minimal — ≤10 particles)
- 60fps target

### Tier 3 (High-end) — All Features

Tier 2 + 
- High-res shadow maps (1024×1024)
- Real-time reflections (very low-res cubemap, optional)
- Animated water waves (shader-based, low cost)
- Full environmental storytelling (huts: 4, boats: 2)
- Particle effects (palm sway, grass wind, smoke)
- 60fps target with headroom

---

## Quality Settings

- Stored in user preferences, persist across sessions
- Adjustable at runtime via Options menu
- Default to Tier 2 for balance of quality and performance
- User can downgrade to Tier 1 if experiencing performance issues
- Settings exposed in pause menu, not HUD during gameplay (preserves immersion)

---

## Do Not

- Modify production scripts, scenes, shaders, or materials
- Import assets, download assets, replace textures
- Change camera values, landmark positions, navigation, or gameplay
- Begin any implementation phase
- Hardcode quality settings without user configurability

---

**Classification:** CONDITIONALLY COMPLETE — performance plan is documented; implementation requires explicit approval.