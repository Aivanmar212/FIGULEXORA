# FIGULEXORA — Android Visual Performance Report

**Date:** 2026-11-09 · **Engine:** Godot 4.7.2 · **Target:** Android, landscape, mid-range phone class.

> **Honesty note:** no physical Android device was connected in this environment, so this report contains **design budgets, structural measurements from the project, and code-level mitigations** — not on-device FPS numbers. Anything that requires a phone is marked *pending*.

---

## 1. What was added and what it costs

| Addition | Rendering cost | Mitigation |
|---|---|---|
| 3D avatar stage (splash + survivor preview) | 1 skinned mesh (~62 bones), 3 lights, no shadows, 640×522 SubViewport | Rendered only on two screens; shadows off; one instance at a time; turntable is a node rotation |
| River water ribbon | ~112 vertices, one draw call | Reuses the existing water shader; no refraction/reflection probes |
| Bank stones | 1 `MultiMesh`, ~32 instances | Instanced, shadows off |
| Riverbank palms | 2 `MultiMesh` (trunk + frond), ~90 instances total | Instanced, fronds shadowless |
| Flowers | 2 `MultiMesh`, 90 instances | Instanced, shadowless, 6×3 sphere |
| Bridge + trail | ~20 small box meshes | Static, low poly |
| Terrain mesh | 64×64 divisions ≈ 4,225 vertices, one mesh | Single draw call; shader is a plain vertex-colour material |

Total added draw calls on the map: **≤ 8**. No new real-time lights were added to the map, no post-processing was enabled beyond the existing filmic tonemap and light glow.

## 2. Existing mobile budgets respected

- Terrain, nature, path and rocks all render through `MultiMesh` / single meshes, not per-object nodes.
- Shadows are off on vegetation, water, flowers, stones and the avatar; directional shadow coverage stays on landmark-scale geometry only.
- Water shader is the project's existing one (no screen-space refraction).
- UI uses 9-slice style boxes and shared fonts, no per-frame layout rebuilds in the captured flows.
- SubViewport render targets are static sizes (640×522 splash, 512×512 preview) and only exist while those screens are open.

## 3. Camera interaction cost

- `pan_by` / `zoom_by` mutate a pivot position and a FOV value — no scene rebuild, no re-instantiation.
- Panning is clamped to ±7.5 units so the camera cannot leave the island and expose empty background.
- Pinch is handled through `InputEventMagnifyGesture`; the desktop path uses the mouse wheel.

## 4. Risks to watch on device

| Risk | Impact | Current state |
|---|---|---|
| 3D avatar on the splash delays first frame | Perceived startup | Stage is built after the UI; the splash shows the logo, tagline and CTA immediately |
| Two SubViewports alive during character selection transition | Memory spike | Each viewport is small and freed with its screen |
| Terrain 64×64 rebuild at map open | 1–2 frame hitch on low-end devices | Built once in `_ready`, no per-frame work |
| Water shader transparency on mobile | Fill-rate cost in landscape | Ribbon is thin, ocean plane already existed |
| Emoji glyphs in the HUD | Font fallback cost | Unchanged from the shipped pilot |

## 5. Recommended on-device checks (pending)

1. Launch to splash: time-to-CTA and whether the avatar appears on the first visible frame.
2. World map: pinch and drag for 30 s, watch for frame drops while the terrain is on screen.
3. Session hub → PLAY → back: confirm no SubViewport leak (remote inspector, object count stable).
4. Character selection: tap through all 8 survivors quickly; the stage rebuild should not hitch.
5. Low-battery / thermal-throttled run of PLAY for 5 minutes.

## 6. Conclusion

The visual upgrade was implemented inside mobile-safe limits: instancing for vegetation, no new lights, no shadow casting on transparent or distant geometry, fixed small render targets, and clamped camera parameters. The structural checks and the 512-check regression suite pass. **On-device FPS and memory figures remain unmeasured** and must be captured before the next APK is declared release-ready.
