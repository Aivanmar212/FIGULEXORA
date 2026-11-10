# ANDROID_RESPONSIVENESS_REPORT

**Date:** 2026-11-08  
**Project config:** 1920×1080 viewport, `stretch/mode=canvas_items`, `stretch/aspect=expand`, `rendering_method=mobile` (`project.godot`).  
**Verification method:** Code inspection + GUI screenshot capture run (`current_app_screens`) at project settings. **No physical Android device testing performed. No Android emulator/device preview run in this pass.**

## Inspected areas (code-level)
| Area | Status | Notes |
|---|---|---|
| Safe areas | **Improved (defensive)** | `FigulexoraScreen.safe_margins()` updated to derive insets from display safe/usable rect with min/cap; many screens apply these margins. Physical notch/cutout/rounded-corner validation still required. |
| Screen margins | **Generally applied** | Most screens use `MarginContainer` with `safe_margins()` plus padding. |
| Vertical overflow | **Mitigated in key screens** | Settings, How to Play, and other list-heavy screens use `ScrollContainer` (vertical enabled, horizontal disabled). Exhaustive per-screen overflow testing on small devices not performed. |
| Horizontal overflow | **Partially mitigated** | Horizontal scroll typically disabled in content lists; fixed `custom_minimum_size` values exist in several screens (e.g., dialogs/panels) and may need tuning on narrow aspect ratios. |
| Font scaling | **Supported** | `SaveService.font_step()` + `UIKit.apply_settings()` scale UI fonts (0.85/1.0/1.18). |
| Button dimensions / touch targets | **Largely comfortable in reviewed screens** | Many controls use 72–110px+ heights and medallions 84–108px; UIKit adds `TOUCH_MIN/TOUCH_COMFORT` tokens. A full automated touch-target audit was not run. |
| Scroll behavior | **Present** | Used in major list/content screens. |
| Touch targets | **Not fully audited** | Recommend manual/device pass across all interactive elements (maps, question options, chips, back/settings/close). |
| Dialog positioning | **Code-based; unverified on device** | Panels/dialog overlays use centered anchors/offsets in some screens; verify on varied aspect ratios and with safe areas. |
| Keyboard overlap during player naming | **Not tested** | `name_screen.tscn/gd` not device-tested with software keyboard; requires Android validation. |
| Different portrait aspect ratios | **Not implemented as portrait reflow** | Project targets landscape reference. `aspect=expand` may adapt, but **Android portrait-specific layout/responsiveness is not fully implemented**; user request specified Android portrait — this is a **known gap requiring product confirmation and/or major layout work**. |

## Risks / gaps
- **Orientation mismatch risk:** App configured as 1920×1080 landscape; explicit Android portrait reflow not implemented.
- **3D/map/performance:** World/mission maps and 3D elements need real-device performance testing.
- **Small-screen text wrapping/clipping:** Not verified on physical low-resolution/high-DPI devices.
- **Input/timers/audio during lifecycle events:** Not verified on device.

## Status
**Implemented but not physically verified. Requires physical Android device testing** (and product decision if true portrait UI is required vs. landscape on Android).