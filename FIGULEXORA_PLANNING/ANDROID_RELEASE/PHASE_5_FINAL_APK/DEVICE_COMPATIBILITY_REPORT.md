# Device Compatibility Report — Phase 5

**Date:** 2026-11-09 · No physical device attached (`adb devices` → empty). Emulator not installed. **No device testing is claimed.**

## 1. Compatibility reasoning (static)

| Axis | Requirement | FIGULEXORA |
| :--- | :--- | :--- |
| ABI | arm64-v8a (`lib/arm64-v8a/libgodot_android.so`) | ✅ Modern Android phones/tablets (Android 7.0+/`sdkVersion 24`, Vulkan level via `aapt`) |
| Screen | 5"–7" phones + tablets, `support_small/normal/large/xlarge=true`, landscape, immersive | ✅ 1920×1080 design + safe margins; captures at 960×540 prove hero fit |
| Text | Baloo 2 + Nunito (OFL bundled, ETC2/ASTC) | ✅ offline, scalable |
| Permissions | None requested (no INTERNET) | ✅ fully offline (SaveService/Content/AudioManager local) |
| Storage | ~54 MB APK, Godot textures imported | ✅ installs on typical classroom tablets |
| Touch | ≥88 px buttons, 88 px icon hits, node discs 108 px, sliders 340×56 | ✅ thumb-safe |

## 2. Known limits

- **arm64-only:** 32-bit legacy devices (armeabi-v7a) will not install. If pilot hardware is 32-bit, flip `architectures/armeabi-v7a=true` and re-export (no code changes needed).
- **v2 until device-verified:** install/launch/save/resume acceptance (`adb install`, cold launch log, `userData` round-trip) requires a physical device or emulator — not claimed here.

## 3. Verification performed without a device

- `aapt dump badging`: package, label, version, SDK, icons, game flag — all correct.
- `apksigner verify`: v2+v3 valid (see signature report).
- `jar tf` (APK entries): ARM64 libs, `classes.dex`, adaptive icons, `AndroidManifest.xml`, packaged scene/script data.
- All 26 screens render headless-desktop (Phase 4 set) — Android render path differs only in GPU drivers.
