# PHASE 2 — PERFORMANCE REPORT

**Honesty statement:** No FPS, startup-time, or memory measurements were taken on Android. No benchmark tool was available or run. Figures below are observations from the editor/desktop windowed run only, plus APK binary metrics. Anything labelled "budget" is a target, not a measurement.

## 1. Measured (this machine, 2026-11-07)
| Metric | Value | Method | Confidence |
|--------|-------|--------|------------|
| APK size | 28,720,165 B (27.4 MiB) | filesystem | ✅ exact |
| APK architecture payload | arm64-v8a only (libc++_shared.so, libgodot_android.so) | aapt list | ✅ exact |
| DEX files | classes2..13.dex (12 files) | aapt list | ✅ exact |
| Desktop renderer | Vulkan 1.3.240, Forward Mobile, Intel UHD Graphics | engine stdout | ✅ exact |
| Desktop window resolution | 960×540 (dev override) | project.godot | ✅ exact |
| Desktop interactivity | all 4 screens rendered and responded during capture runs; no frame-timing logged | ShotRunner run logs | ✅ qualitative |
| Cold start (desktop) | not measured | — | ❌ |
| FPS (desktop) | not measured; no frame-drops visible in captures; Intel UHD is a floor, not representative | — | ❌ |
| Memory (desktop) | not measured | — | ❌ |
| Points chip logic cost | trivial (2 int ops) | code | ✅ |

## 2. Budgets (targets — unproven)
| Metric | Target | Phase 7 gate |
|--------|--------|--------------|
| Install size (release strip) | ≤ 30 MB (debug is 27.4 MB already close) | Phase 7 |
| Cold start → interactive | ≤ 4 s | Phase 7 |
| RAM | ≤ 250 MB | Phase 7 |
| FPS mid-tier | ≥ 55 | Phase 7 |
| FPS low-end | ≥ 40 or degrade (disable shadows/fog) | Phase 7 |

## 3. Desktop observations worth noting
- Crash-site scene built ~70 nodes procedurally at startup; no visible frame hitch on Intel UHD (qualitative).
- Fog density 0.008 and real-time shadows (single directional) were affordable on the integrated GPU; Android equivalents unverified.
- SVG textures rasterized once at import; negligible runtime cost.
- Capture pipeline showed no rendering errors in 5/5 screenshots.

## 4. Measurement plan for the device session
```
adb shell am start -W -n ph.educ.figulexora/com.godot.game.GodotApp     # startup time (waitTime)
adb shell dumpsys meminfo ph.educ.figulexora | findstr TOTAL            # memory
adb shell gfxinfo ph.educ.figulexora framestats > %TEMP%\gfx.txt        # frame timings
adb shell gfxinfo ph.educ.figulexora reset                               # then replay mission and re-dump
```
Log FPS overlay next iteration: Godot `Performance.monitor` toggle (sc_diag UI element or `RenderingServer` print) — not yet implemented; tracked as Known Issue #7.

## 5. Renderer decision evidence (D-20)
No evidence yet of Vulkan failure on target hardware — decision evidence is pending the device test. Do **not** flip to Compatibility pre-emptively.
