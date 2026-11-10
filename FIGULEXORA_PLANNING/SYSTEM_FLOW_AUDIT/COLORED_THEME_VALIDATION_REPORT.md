# COLORED THEME VALIDATION REPORT — FIGULEXORA

**Date:** 2026-11-08

---

## 1. Implementation

- `SaveService` persists `hot_style` (`"default"` / `"colored"`) in `settings` section; default `"default"`.
- `UIKit.hot_style` static var; `UIKit.apply_settings()` reads `SaveService.hot_style()` and sets it.
- `UIKit.style_primary()` (used by all primary buttons): when `hot_style == "colored"`, the `"orange"` kind renders as `SKY`/`NAVY` instead of `ORANGE`/`#A85E12`.
- `ThemeBootstrap._ready()` calls `UIKit.apply_settings()`; `SettingsScreen` calls it on theme toggle (and font/volume/sound changes).
- `UIKit.font_scale` similarly driven by `font_step` (0→0.85, 1→1.0, 2→1.18) and applied in `make_label`/`make_display`.

## 2. Coverage check (colored mode)

| Surface | Colored-mode behavior | Status |
|---|---|---|
| Primary buttons ("orange" kind) | Sky blue bg / navy border | PARTIAL (only orange kind swaps) |
| Blue buttons | Unchanged (sky) | PARTIAL |
| Green/gold/red/pink buttons | Unchanged | PARTIAL |
| Backgrounds | Unchanged (backdrop SVGs) | PARTIAL |
| Cards/panels (parchment/wood) | Unchanged | PARTIAL |
| Text/headings | Unchanged | PARTIAL |
| Icons | Unchanged | PARTIAL |
| Borders/separators | Unchanged | PARTIAL |
| Dialogs/modals | Unchanged | PARTIAL |
| Feedback messages | Unchanged | PARTIAL |
| Navigation elements | Unchanged | PARTIAL |

## 3. Persistence

- `hot_style` and `font_step` persist via `SaveService.set_setting` + `_flush()` (atomic). Verified by settings screen round-trip (value_lbl updates; `UIKit.apply_settings()` called).
- On app restart, `ThemeBootstrap._ready` → `UIKit.apply_settings()` reads saved values. **PASS** for persistence; effect is partial (see above).

## 4. Contrast / readability

- Colored-mode primary buttons: sky blue (`#2E8BD0`) bg with white text + navy outline — adequate contrast (similar to default blue buttons). Default mode: orange bg with white text. Both readable.
- Font scale 0.85 (small) may reduce readability on small devices; 1.18 (large) may overflow some fixed-size panels. **UNVERIFIED** on device.

## 5. Classification

- Theme preference persists and partially affects UI: **PARTIAL**.
- Full palette swap (backgrounds/cards/icons/borders) for colored mode: **NOT IMPLEMENTED** — would require broader UIKit refactor and asset variants; deferred to a future polish pass with client color approval.
- No arbitrary colors introduced beyond existing palette (SKY/NAVY already in palette).