# FIGULEXORA — ANDROID UI VALIDATION REPORT

**Date:** 2026-11-09
**Engine:** Godot 4.7.2 stable
**Target:** Android, landscape
**Build:** `build/android/FIGULEXORA_v1.0.0_PILOT_android.apk` (55,787,792 bytes, signed debug)

---

## 1. Orientation — established from evidence

| Source | Finding |
|---|---|
| Client PDF mockups | all screens shown in **landscape** (16:9 panels) |
| Client DOCX flow | no portrait requirement; screen-by-screen flow matches the landscape mockups |
| Existing project | `viewport 1920×1080`, `window_width_override 960`, `window_height_override 540` |
| Project setting before this pass | no explicit `handheld/orientation` key (engine default) |

**Decision:** landscape is correct. This pass made it explicit:

```
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
handheld/orientation=0      # landscape
```

`canvas_items` + `expand` keeps 1 unit = 1 design pixel on the 1920×1080 canvas and lets wider/taller devices see more rather than distorting.

---

## 2. Safe areas

* `safe_margins()` in `scripts/ui/figulexora_screen.gd` reads `DisplayServer.get_display_safe_area()` against `screen_get_usable_rect()` and returns per-edge insets, clamped to `SAFE_MIN` and capped at 180px so a bad platform metric cannot destroy the layout.
* Every screen offsets its root `MarginContainer` by those insets plus a fixed 16–64px visual margin.
* HUD bars, docks and modals are inset on all four edges; no interactive element is anchored to the physical screen edge.
* **Not verified on hardware:** notch/cutout behaviour on a real device (the desktop build reports zero insets). Flagged for device QA.

## 3. Touch targets

Design-space constants: `TOUCH_MIN = 88`, `TOUCH_COMFORT = 104`.

| Element | Height (design px) | Assessment |
|---|---|---|
| Primary/secondary buttons | 88–104 | good |
| Choice rows | 96+ | good |
| Inputs | 88–100 | good |
| Level nodes / pins | 108–164 | good |
| Header medallions (back/close/settings/hint) | 68–92 | **smallest risk** |

At 1920 design width on a 6.4" landscape phone (~142mm of screen width) one design pixel ≈ 0.074mm, so a 70px medallion is ≈ 5.2mm across — below Google's ~7mm recommendation. This is a deliberate trade-off to keep the HUD compact and it is the one measurement that should be re-checked on device. Recommended mitigation if testers mis-tap: raise the medallion floor from 70 to 84 and re-run the home/world-map captures.

## 4. Scrolling

* Long content (How to Play, Settings, Progress breakdown, Bag, Explore analysis, lesson text, endings) is inside `ScrollContainer` with `SCROLL_MODE_DISABLED` horizontally.
* Scroll regions are inside cards, so the page frame stays fixed while content moves — no nested vertical scroll of the same content.
* Touch drag scrolling is native `ScrollContainer` behaviour; no custom gesture code was added, so no regression risk to input handling.
* **Not verified on hardware:** fling feel and scrollbar visibility with touch input.

## 5. Keyboard / text entry

* Three text surfaces: player naming (`name_screen.gd`, solo and group), typed answers (`question_card.gd`), and no numeric inputs.
* Fields use `UIKit.make_input()` with 88–100px height and centred text.
* Validation lives in the screens (`_validate`), not in the theme.
* **Unverified:** soft-keyboard show/hide does not resize the viewport by default in Godot 4 (`display/window/handheld` has no `adjust_resize`), so on a phone the keyboard may cover the input on the naming screen. This needs a physical-device test; if it does, the remedy is to scroll the focused field into view or set the window to resize on keyboard. No change was made blindly because it cannot be validated here.

## 6. Modal sizing

| Modal | Design size | Fit on 1920×1080 |
|---|---|---|
| Adventure transition | 1240 wide, content-driven height | fits with ≥ 300px vertical margin |
| Crash story | 1300 × 740 | fits |
| Skip confirmation | 760 wide | fits |
| Category levels | 940 wide | fits |

All overlays now use `set_anchors_and_offsets_preset(PRESET_FULL_RECT)` on the root, the dim, and the centring container, so they are immune to stale offsets after a scene change (this was the cause of the off-centre transition modal).

## 7. Text scaling

The Settings font-size step feeds `UIKit.font_scale`, which multiplies every `make_label` / `make_display` / `make_button` size and the theme's default font size. Container spacing is fixed, so "Large" is the state to re-check on a small phone for overflow (cards grow taller and scroll regions absorb it).

## 8. Resolution / aspect behaviour

* 16:9 (1920×1080) is the design target and captures confirm correct composition.
* 20:9 and 19.5:9 phones get extra horizontal canvas with `aspect=expand`; the HUD bars are `TOP_WIDE`/`BOTTOM_WIDE` with edge insets, so they stretch correctly, and the world map's marker positions are normalised (`UI_POS`) so they re-space.
* Tablets (4:3) get extra vertical space; centred columns stay centred.
* **Not verified:** actual tablet/20:9 captures. Only the 16:9 canvas was rendered here.

## 9. Build result

```
godot --headless --path . --export-debug "Android" \
  build/android/FIGULEXORA_v1.0.0_PILOT_android.apk
```

* Package: `ph.educ.figulexora`
* Version: `1.0.0-pilot`
* Size: 55,787,792 bytes (~53.2 MiB)
* Signed with the debug keystore (`apksigner`, build-tools 35.0.1)
* Export completed with `[ DONE ] export` and no missing-resource warnings.
* The earlier APK was replaced by this build after the final `project.godot` and UI changes.

## 10. What remains to be validated on a physical Android device

1. Install and cold-start the APK; confirm landscape lock and no letterboxing.
2. Notch/cutout: verify the HUD and dock respect the safe area on a device with a punch-hole camera.
3. Touch targets: specifically the 70–78px header medallions and the world-map pins when two markers are close.
4. Soft keyboard on the naming screen and on typed answers — does the field stay visible?
5. Scroll fling, overscroll and scrollbar affordance in How to Play / Settings / Progress / Bag.
6. Text-size = Large overflow pass on a 6.1" phone.
7. 20:9 and tablet aspect check (composition, dock spacing, world-map labels).
8. Frame pacing on a mid-range device while the 3D world map is idle (the diorama renders in a SubViewport with `UPDATE_ALWAYS`).
9. Audio focus/ducking behaviour when the keyboard or another app takes focus.

None of the above can be honestly claimed from a Windows desktop run; they are listed as **open device checks**, not as passes.
