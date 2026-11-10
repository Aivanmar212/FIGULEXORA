# FIGULEXORA — Android Black-Screen Fix & Compatibility Report

**Date:** 10 November 2026  
**Build:** `FIGULEXORA_ANDROID_COMPATIBILITY_FIX.apk`  
**Package:** `ph.educ.figulexora` · versionCode 7 · versionName 1.0.4-pilot  
**Baseline app:** `FIGULEXORA_ADVENTURE_MUSIC_TEST.apk` (versionCode 6, 1.0.3-pilot)

---

## 1. Executive summary

The black screen was **not** a rendering-quality problem, a crash in gameplay, or missing content. The shipped APK's
runtime script-class cache did not register the global class `UIKit`. Every screen in the project depends on `UIKit`
(and on `FigulexoraScreen`, which in turn resolves it), so the splash script failed to parse before any frame could be
drawn. The Android window background was `#000000`, so the result was a pure black screen with the process still alive.

This was reproduced from the **exact client APK** and from a desktop run with only the `UIKit` cache entry removed.
The defect is deterministic and device-independent, which is consistent with the black screen appearing on the client's
phone regardless of GPU.

The fix removes duplicate `class_name UIKit` scripts from Godot's scan (planning and backup folders are now marked with
`.gdignore`), regenerates the class cache, and re-exports. The delivered APK now registers `UIKit` from
`res://scripts/ui/ui_kit.gd` and contains no planning/backup references.

Secondary compatibility risks were also addressed: Vulkan-only Mobile renderer, runtime orientation forcing, 3D hero
construction before the first frame, black window/background colors, unbounded mobile 3D resolution, and a QOA music
loop-length bug.

**Verification:** all five automated suites pass, **512/512 checks, 0 failures**, after the fix. Physical-device and
logcat verification could not be performed (no device attached; emulator blocked by missing hypervisor) and is **not**
claimed. Release readiness is conditional on one physical low-end device boot test.

---

## 2. Root cause (confirmed)

### 2.1 Mechanism

1. Two copies of the UI kit with the same global class name existed inside `res://`:
   - `scripts/ui/ui_kit.gd` (live file)
   - `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_2_HERO_HOST/corrected_20261109/scripts/ui/ui_kit.gd`
     (planning backup, also `class_name UIKit`)
   - Additional copies existed under `FIGULEXORA_PLANNING/.../backup_20261109`, `build/`, and
     `.backup_20261110_black_screen_fix/`.
2. Godot's global class scan selected the planning copy for `UIKit` (and for `WorldMapScreen`). This is recorded in
   `.godot/global_script_class_cache.cfg`.
3. The Android preset excludes planning/build folders from the APK. During export, those excluded paths were pruned
   from the exported class cache but the scripts still referenced the class by name.
4. The exported APK therefore contained `assets/scripts/ui/ui_kit.gdc` but **no `UIKit` entry** in
   `assets/.godot/global_script_class_cache.cfg`.
5. At startup, `splash_screen.gd` uses `UIKit` and extends `FigulexoraScreen`, whose script also uses `UIKit`. GDScript
   parsing fails with `Identifier "UIKit" not declared` / `Could not resolve class "FigulexoraScreen"`. The splash
   scene never builds a frame.
6. The Android window background was `#000000` (`--background_color #000000` in `assets/_cl_`), so the failed frame
   presented as a black screen. This is also why the failure looked like a hang rather than a crash dialog.

### 2.2 Evidence from the exact client APK

`PILOT_DELIVERY/FIGULEXORA_ADVENTURE_MUSIC_TEST.apk`
(56,468,837 bytes, SHA-256 `e30451e5cc28fe71ec9d7e07ee002b525d3c5748bfb2e1cdfde5f070c5bd9b63`):

| Check | Result |
|---|---|
| Global class entries in APK cache | **31** |
| `UIKit` entries | **0** |
| `WorldMapScreen` entries | **0** |
| Planning/backup paths in APK cache | 0 (pruned at export) |
| `assets/scripts/ui/ui_kit.gdc` present | yes |
| Window background (`assets/_cl_`) | `--background_color #000000` |
| Renderer metadata | `mobile` (Vulkan Mobile) |
| ABI | arm64-v8a only |

The defensive exclusion of the planning path removed the class registration but left all dependent scripts in place.

### 2.3 Controlled reproduction

Removing only the `UIKit` entry from a good desktop class cache and launching the project reproduced:

```
SCRIPT ERROR: Parse Error: Identifier "UIKit" not declared in the current scope.
SCRIPT ERROR: Parse Error: Could not resolve class "FigulexoraScreen".
```

The splash never loaded. Restoring the entry fixed it immediately. This isolates the cause to class registration, not
to shaders, assets, or device hardware.

### 2.4 Why the earlier 497-check run happened

The poisoned cache also changed `UIKit.make_ribbon_card()`: the planning copy returned `PanelContainer > CardBody`
without the `CardRoot` wrapper that the live copy creates. On the LEARN reminder page,
`learn_screen.gd` looks up `CardRoot/CardBody`, received `null`, and raised a script error on `alignment`.
That error aborted the `_screens()` coroutine; the harness continued to the next section, silently skipping 15 checks:

- 2 LEARN checks: “learn reaches the final page”, “finishing LEARN marks session 1 read”
- 10 EXPLORE checks: “explore scene loads for session 1…10”
- 3 SIMULATE checks: screen loads, hint button, “simulate awards no points”

`512 − 15 = 497`, with `0 failed` because no failing `_check()` was reached. After the cache fix, m3 returns to
**146 checks** and the total is **512** again. The undercount was a harness-coroutine abort, not reduced coverage.

---

## 3. Fixes applied

### 3.1 Class-cache / startup fix (primary)

- Added `.gdignore` to every non-shipping folder that contained duplicate `class_name` scripts:
  - `FIGULEXORA_PLANNING/`
  - `FIGURIXORA_PLANNING/`
  - `.backup_20261110_black_screen_fix/`
  - `backup_20261109_172529/`
  - `build/`
  - `FIGULEXORA_RELEASES/`
- Deleted the poisoned `.godot/global_script_class_cache.cfg` and regenerated it with a headless editor scan.
- Verified the regenerated cache: `UIKit → res://scripts/ui/ui_kit.gd`, zero planning/backup paths, 33 project classes.
- Re-exported the APK and verified the embedded cache: 32 classes, `UIKit` registered from the live script, zero
  planning/backup references.

This is the fix that addresses the actual black screen. No feature, question, save field, or screen was removed.

### 3.2 Android renderer compatibility

- Base and mobile override renderer changed from `mobile` (Vulkan) to `gl_compatibility` (OpenGL ES 3).
- Rationale: the client build declared `android.hardware.vulkan.*` and `--rendering-method mobile`; a GLES3-only
  entry-level phone can fail before any UI exists. `gl_compatibility` is Godot's baseline Android renderer and does not
  require Vulkan.
- Visual cost is limited in this project: mobile already disables glow and real-time avatar shadows, and the 2D UI is
  the same. A Vulkan build can be produced separately after a device is confirmed Vulkan-capable.

### 3.3 Startup presentation

- Removed runtime `DisplayServer.screen_set_orientation()` calls on mobile. The Android manifest owns landscape;
  forcing orientation at runtime caused surface churn during cold start.
- `UIKit` now derives its logical canvas from the real window size on mobile.
- The branded splash background is built before any 3D work; the Explorer-head hero is created two frames later.
- Menu audio (`play_open`, `play_context("menu")`) is started only after the loading screen has been presented once, so
  audio loading cannot gate the first frame.
- Boot splash color, default clear color, Android window background and splash background are all `#081E38`
  (`0.0313726, 0.117647, 0.219608`) instead of black.
- Splash still auto-advances after 3 seconds; a failed optional 3D hero cannot hold the app on the loading screen.

### 3.4 Audio

- WAV files import as QOA (`format=3`). The previous loop end was computed from compressed byte size, cutting tracks
  short. `audio_manager.gd` now computes `loop_end` from `get_length() * mix_rate` for music and ambience.
- Adventure music and the Explorer-head splash remain in the APK (verified by asset presence).

### 3.5 Render / memory reductions on mobile

- Portrait stage SubViewports capped at 512 px (upscaled by the container) on mobile.
- MSAA, screen-space AA and TAA disabled in those SubViewports.
- Real-time avatar shadows disabled on mobile; the baked contact shadow disc remains.
- World-map diorama SubViewport reduced to 960×540 on mobile.
- Glow disabled in the world-map environment on mobile.

---

## 4. Files changed

Backups of every edited source file are in `.backup_20261110_black_screen_fix/`.

| File | Change |
|---|---|
| `project.godot` | `gl_compatibility` (base + mobile), landscape manifest orientation, boot splash color/no image, `#081E38` clear color, MSAA/AA/TAA off, version 1.0.4-pilot |
| `export_presets.cfg` | new output path, versionCode 7 / 1.0.4-pilot, `arm64-v8a` + `armeabi-v7a`, expanded excludes, `#081E38` screen/splash background |
| `scripts/screens/splash_screen.gd` | branded background/UI first, deferred audio and hero, no orientation forcing |
| `scripts/ui/ui_kit.gd` | mobile orientation/canvas handling, 512 px stage cap, AA/TAA off |
| `scripts/ui/character_stage_3d.gd` | real-time shadows off on mobile (contact disc retained) |
| `scripts/services/audio_manager.gd` | QOA-correct loop end via `get_length() * mix_rate` |
| `scripts/screens/world_map_screen.gd` | 960×540 mobile diorama, AA/TAA off |
| `scripts/world/adventure_map_3d.gd` | glow off on mobile |
| `FIGULEXORA_PLANNING/.gdignore` etc. (6 files) | keep planning, backup, build and release folders out of Godot's class scan |
| `PILOT_DELIVERY/FIGULEXORA_ANDROID_COMPATIBILITY_FIX.apk` | delivered build |

No question data, session data, save schema, navigation contract, group-mode logic, or approved copy was edited.

---

## 5. Regression verification

Command pattern:

```
Godot_v4.7.2-stable_win64_console.exe --headless --path . tools/<suite>.tscn \
  -- --<suite-flag> --qa-fresh-profile --qa-fresh-reset
```

Sequential run, after the class-cache fix and final export:

| Suite | Checks | Failed |
|---|---:|---:|
| `flow_test` | 34 | 0 |
| `m3_test` | 146 | 0 |
| `m4_test` | 163 | 0 |
| `nav_flow_test` | 49 | 0 |
| `nav_stabilization_test` | 120 | 0 |
| **Total** | **512** | **0** |

Content integrity confirmed by the suites: 30 simile + 30 metaphor + 30 personification + 5 mastery = **95 questions**,
**10 sessions**, lock chain, group pass-and-play, save persistence, and all screen loads.

---

## 6. Android device verification

**Not performed.** This is a limitation, not a silent omission.

- `adb devices` reported no attached device.
- An Android emulator was installed and an AVD was created, but it cannot boot on this machine:
  `x86_64 emulation currently requires hardware acceleration` / `Android Emulator hypervisor driver is not installed`.
  The unusable AVD was removed.
- Consequently there is **no logcat capture from a phone or emulator**, and scenarios 1–15 have not been executed on
  Android hardware.

What *is* verified without a device:

- the exact startup failure mechanism, reproduced from the client APK's cache and on desktop;
- the corrected APK class cache (`UIKit` present, live path, no planning references);
- Post-fix GL Compatibility splash render at 540×960 (Explorer head, blue gradient, three loading dots, no black frame); home and world map were smoke-checked during the fix;
- all 512 automated checks;
- APK manifest, assets, ABIs and signature.

Recommended device acceptance procedure:

```bash
adb install -r PILOT_DELIVERY/FIGULEXORA_ANDROID_COMPATIBILITY_FIX.apk
adb logcat -c
adb shell am start -n ph.educ.figulexora/com.godot.game.GodotApp
adb logcat -v time | grep -iE "godot|figulexora|AndroidRuntime|FATAL"
```

Confirm: splash appears within 1–2 s, advances by 3 s, home loads, no `Parse Error`, no `FATAL EXCEPTION`, music
starts, and the screen stays awake through the 10-session flow.

---

## 7. Remaining issues and risks

1. **No physical-device validation.** The blocking startup defect is fixed at artifact level, but only a real cold
   start can confirm OEM-specific behavior.
2. **Debug signing.** The APK is signed with the local debug keystore (`androiddebugkey`), suitable for pilot
   sideloading only, not Play Store distribution.
3. **GL Compatibility is a deliberate trade-off.** It removes the Vulkan requirement for entry-level phones. If the
   pilot devices are confirmed Vulkan-capable, produce a separate `mobile`-renderer build for higher-end visuals.
4. **APK size is 65.2 MB** because both `arm64-v8a` and `armeabi-v7a` are packaged. This improves entry-level
   compatibility but is larger than the 56.5 MB arm64-only client build. Per-ABI splits can reduce download size later.
5. **Harness fragility.** A script error inside an awaited test section can still abort the coroutine and silently
   reduce the check count (the 497 mechanism). Adding an expected-check-count assertion per suite would make this
   fail loudly; it was not added here to avoid changing test scope.
6. **Vulkan devices not re-tested.** The compatibility renderer is intentionally universal; no device-specific
   performance measurement (FPS, thermals, memory) exists yet.

---

## 8. Delivered artifact

| Property | Value |
|---|---|
| Path | `PILOT_DELIVERY/FIGULEXORA_ANDROID_COMPATIBILITY_FIX.apk` |
| Size | **65,202,338 bytes** (62.18 MiB) |
| SHA-256 | **`2a56b632c0e7ce54c520e1c0a8da6a7e8754ac30234098bac730d74b61cf53d2`** |
| Package | `ph.educ.figulexora` |
| versionCode / versionName | 7 / `1.0.4-pilot` |
| ABIs | `arm64-v8a`, `armeabi-v7a` |
| Renderer | `gl_compatibility` |
| Window / splash background | `#081E38` |
| Signing | APK Signature Scheme v2 + v3, debug keystore, 1 signer, verifies |
| Assets | 345 entries; 0 planning/nature/shot-runner entries |
| Required content | `ui_kit.gdc`, splash scene/script, `aivan.fbx` head, `adventure_theme` audio, 95-question data, fonts — all present |

### Release readiness

**Conditionally ready for one supervised low-end pilot device.** The deterministic black-screen cause is identified,
fixed, and verified in the artifact; all 512 automated checks pass; the APK is valid, signed, and contains the correct
class cache. It is **not** cleared for broad release until one physical phone completes the cold-start and 15-scenario
pass above, and until release signing replaces the debug keystore.
