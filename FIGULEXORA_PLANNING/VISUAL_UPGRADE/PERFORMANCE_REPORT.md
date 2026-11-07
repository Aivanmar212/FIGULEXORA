# Performance Report (Visual Upgrade)

## Method
No on-device profiling was executed in this environment (Android testing deferred). Assessment is based on implementation choices and Godot Mobile renderer constraints.

## 3D adventure map (`scripts/world/adventure_map_3d.gd`, WorldMap backdrop)
- **Geometry:** procedural low/moderate primitive meshes (boxes/cylinders/spheres/plane) with shared/cached `StandardMaterial3D` materials. No imported high-poly models added.
- **Lighting/shadows:** 1 shadow-casting directional sun (bounded `directional_shadow_max_distance`) + 1 non-shadow fill; fog and light glow configured conservatively.
- **Animation:** simple `_process` updates (camera pivot sway, rotor rotation, water UV offset) — low CPU cost.
- **Rendering path:** SubViewport (1920×1080 target) in `SubViewportContainer`; `own_world_3d=true`. This adds an offscreen render pass for the world map screen — acceptable for a hub screen but should be profiled on target Android hardware.

## UI
- StyleBox-based modernized controls (shadows/borders) — generally cheap; avoid excessive nested panels in hot paths. Question UI remains simple/readable.

## Risks / recommendations
1. **Profile on Android** (GPU frame time, draw calls, memory, battery/thermal) on representative low/mid devices.
2. If needed: reduce SubViewport resolution on low-end devices, disable shadows/glow on mobile quality tier, simplify distant props, or bake a static fallback backdrop while keeping 2D markers interactive.
3. Keep texture sizes reasonable for any future imported assets; prefer compressed/mobile-friendly formats.
4. **No performance improvements are claimed without measurements.** Device validation is required.