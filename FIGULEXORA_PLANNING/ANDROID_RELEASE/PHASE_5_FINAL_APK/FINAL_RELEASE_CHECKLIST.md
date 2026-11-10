# Final Release Checklist — Phase 5 (v1.0.3 ACCEPTED candidate)

**Date:** 2026-11-09

## 1. Release identity

| Item | Value |
| :--- | :--- |
| APK path | `D:\FIGURIXORA\PILOT_DELIVERY\FIGULEXORA_v1.0.3_ACCEPTED_android.apk` |
| File size | 54,017,841 bytes |
| SHA-256 | `470128D18D39074F76BC5ECF132494321C111E4F2D390F42FB08EEF7C26C5292` |
| Package | `ph.educ.figulexora` |
| Label | `FIGULEXORA` (localized in all locales) |
| Version | `1.0.3-pilot`, versionCode **6** |
| Architecture | arm64-v8a only |
| Platform | targetSdk 36, minSdk 24 |
| Signature | v2+v3 valid (Godot debug cert — pilot) |

## 2. Verification results (post-build, per brief checklist 1–10)

| # | Check | Result |
| :--- | :--- | :--- |
| 1 | APK exists, nonzero size | ✅ 54,017,841 bytes |
| 2 | Package id correct | ✅ `ph.educ.figulexora` (`aapt dump badging`) |
| 3 | Label FIGULEXORA | ✅ (`application-label:'FIGULEXORA'`, `application: label='FIGULEXORA'`) |
| 4 | Version name/code | ✅ `1.0.3-pilot` / `6` |
| 5 | Signature valid | ✅ `apksigner verify` — v2+v3, 1 signer (RSA 2048) |
| 6 | Architecture | ✅ arm64-v8a libs only |
| 7 | Installation possible | ⏸ n/a — no device attached (`adb devices` empty) |
| 8 | Launches | ⏸ n/a — no device/emulator |
| 9 | Intro/Home/maps/lessons/gameplay load | ⏸ n/a — desktop 26/26 renders prove scene loads; device load unproven |
| 10 | Save/resume | ⏸ n/a — `SaveService` (ConfigFile, schema v3) unchanged; `m4` persistence logic passes; on-device round-trip unproven |

## 3. Preserved (strict)

Educational content (95 questions), correct answers, rules/hearts/scoring, Solo/Group, progression/saves, UI/UX, animations, branding — untouched. Only `project.godot` (`1.0.1→1.0.3-pilot`) + `export_presets.cfg` (path/name/code) edited for release.

## 4. Not done (explicit)

- **No physical-device install/launch/save test** (no device/emulator — honestly not claimed).
- **No APK signature change** (debug cert kept for pilot; swap for production store).
- **arm64-only** (flip `armeabi-v7a=true` if pilot hardware is 32-bit).

## 5. Next step

Connect/install on a test device, record `adb install -r`, cold-launch log, and a 5-minute play-through (intro → home → map → lesson → Play → return + relaunch for resume). Then pilot may proceed — **this candidate is built and statically verified, but not yet device-proven**.
