# Android Readiness Report — Phase 4

**Date:** 2026-11-09
**Scope:** Config + design-space audit only. **No APK exported.**

## 1. Config (verified)

| Item | Value | Verdict |
| :--- | :--- | :--- |
| Engine/features | Godot 4.7, `Mobile`, `renderer/rendering_method="mobile"` | ✅ Android-compatible renderer |
| Display | 1920×1080 viewport, override 960×540, `canvas_items` + `expand`, `handheld/orientation=0`, preset `screen/orientation="landscape"`, `immersive_mode=true` | ✅ Landscape Android |
| Filesystem | `import/blender/enabled=false` | ✅ no runtime Blender |
| Textures | `import_etc2_astc=true` (VRAM compression for Android) | ✅ |
| Export preset | `arm64-v8a=true`, `armeabi-v7a=false`, `x86/x86_64=false`; `support_small/normal/large/xlarge=true`; `screen/immersive_mode=true` | ⚠️ arm64-only — drops 32-bit legacy devices (observation, not a Phase 4 fix; flip `armeabi-v7a=true` if pilot hardware is 32-bit) |
| Export path (not run) | `PILOT_DELIVERY/FIGULEXORA_v1.0.2_UI_FINAL_android.apk`, `version/code=5`, `version/name="1.0.2-pilot"`, package `ph.educ.figulexora` | ⚠️ Stale version vs `project.godot` `1.0.1-pilot` (bump only at APK preparation, not here) |
| Keystore | `C:\Users\aivan\AppData\Roaming\Godot\keystores\debug.keystore` (debug) | — not an export issue |
| Autoloads | `SaveService`, `Content`, `ThemeBootstrap`, `AudioManager` (all local) | ✅ No APIs |

## 2. Viewport / scaling / safe areas

- Design 1920×1080, window override 960×540 (captures prove hero fit at the narrowest tested size). `stretch/mode=canvas_items` + `aspect=expand` keeps HUD anchored on ultrawide/phone ratios (UI halves expand, 3D camera `preserve`).
- `FigulexoraScreen.safe_margins()` reads `DisplayServer.get_display_safe_area()` clamped 16–180 px — notches/cutouts/system bars honoured; hero panels ≥40 px screen margins; dock/buttons ≥88 px touch floors (104 primary).
- Smallest rendered copy 15–16 px captions (survivor role) — readable, not required for play; body/prompts ≥19 px. Text-scale `font_step` 0/1/2 (0.85/1.0/1.18) multiplies all `make_label` sizes.

## 3. 3D / performance (host: Intel UHD Vulkan; target: Android GPU)

- Character viewports: ≤1 live at a time (512² transient, 62 bones, 4 meshes) + diorama 1280×720 where hosted. Single-skeleton procedural math per frame (<0.02 ms); no shaders added besides existing water `TIME`.
- Diorama: shared primitives + `StandardMaterial3D`, shadows OFF (sun) — cheap. AdventureMap: MultiMesh nature, parallel-split shadows, glow 0.16 — pre-existing budget untouched.
- No per-frame allocations beyond small dicts; no new particle/overlay layers (2 static gradient `TextureRect`s on heroes).

## 4. Save / pause / resume

- `SaveService` (ConfigFile, schema v3) untouched; no reset; `m4` persistence suite passes. Timers pause naturally with `_process` (no custom pause hooks — Android process-suspend yields Godot pause). Tweens die with scenes; stage `_process` stops on free. No double-activation on snap-back (guards).

## 5. Verdict

✅ **Ready for final APK preparation** with two prep-time notes (not blockers): confirm pilot hardware is arm64 (else enable `armeabi-v7a`), and bump `1.0.1-pilot`→`1.0.2-pilot` at export. No APK built and no pilot started in this phase.
