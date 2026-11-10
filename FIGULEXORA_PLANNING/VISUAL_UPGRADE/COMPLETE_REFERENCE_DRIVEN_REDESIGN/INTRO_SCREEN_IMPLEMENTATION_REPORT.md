# Intro Screen Implementation Report — Splash (Highest Priority)

**Date:** 2026-11-09
**Files:** `scripts/screens/splash_screen.gd` (rebuilt), `scripts/ui/ui_kit.gd` (checker/cream/sticker/icon-frame/arch/candy), `tools/shot_runner.gd` (`--capture-reference`)
**Screenshot:** `screenshots/01_splash_reference.png` (fresh capture, 960×540 override)

## 1. What was built

The splash was rebuilt from a scenic-over-photo layout (`bg_splash_v2` + white wordmark + 3D podium + loading bar + `CONTINUE`) into the reference dialog:

```
Checkerboard (110 px, procedural 1920×1080, UIKit.checker_texture, cached)
└─ CenterContainer → CreamPanelWrap (1120 px, hard offset shadow 16 px #1E3A5F)
   └─ CreamPanel (#FFF3C0, radius 40)
      ├─ Stickers: ✦ pink 100 px (TL), ★ pink 64 px (TL inset),
      │            ✚ sky 56 px (TR), ❤ pink 64 px (BL, silvered)
      └─ VBox (center, sep 6)
         ├─ FIGULEXORA 76→64 px navy, Baloo 2 (BrandLabel)
         ├─ Gold frame 210 px + explorer_hero.svg (SplashHero)
         ├─ THE GREAT LANGUAGE ADVENTURE 24 px navy (TaglineLabel)
         ├─ OK! yellow candy 300×84, 34 px (OkButton)
         └─ TapHint (hidden — tap-anywhere preserved)
```

- **Checkerboard:** `UIKit.make_checkerboard(parent, 110)` — `Image.create(1920,1080)` alternating `#6FA8DC`/`#FFFFFF`, `STRETCH_KEEP_ASPECT_COVERED`. Cached in `_checker_tex` (one upload per run).
- **Cream + offset:** `UIKit.make_cream_panel(Vector2(1120,0), 16)` — shadow `PanelContainer` (`#1E3A5F`, radius 40, offsets 16) behind `CreamPanel` (`style_cream`). The offset is visible bottom-right in the capture.
- **Branding:** `UIKit.make_arch_title("FIGULEXORA", 64, NAVY)` → centered Baloo 2 label (straight, not per-letter arc — see `REFERENCE_DESIGN_ANALYSIS.md` §4).
- **Icon:** `UIKit.make_icon_frame("res://assets/art/characters/explorer_hero.svg", 210)` — 10 px gold `#FFC53D`, 36 px radius, cream matte. Reuses the approved explorer (straw hat + backpack, same identity as the reference boy); no new character art.
- **Stickers:** `UIKit.make_sticker` — pink `✦`/`★` top-left, sky `✚` top-right, pink `❤` bottom-left overlapping the panel edge. Mirrors the reference sticker placement (star TL, plus TR, heart BL).
- **Button:** `UIKit.make_button("OK!", "orange", 36)` — yellow `#FFD23F`, navy text, 3 px lip + 10 px bottom lip + (0,6) shadow, 300×84. Bottom-center inside the panel, matching the reference’s overlapping confirmation position (scaled to sit inside the panel so it never clips at 540 px height).

- **Removed:** scenic `bg_splash_v2`, 3D `SubViewport` podium + `character_stage_3d`, loading bar, `CONTINUE` CTA, visible `TAP TO CONTINUE`. Removal was visual-only; the 3D stage code remains in the project and is still used by Survivor selection.

## 2. Behavior preserved (verified)

| Contract | Evidence |
| :--- | :--- |
| Tap / touch / Enter advances (`_gui_input`) | Unchanged; `OkButton` (`_go_next`) also advances |
| `_go_next` idempotent (`_advanced` guard), 2.6 s timer → `welcome.tscn` | Unchanged; `_go_identity` alias retained |
| Node names `BrandLabel`, `TaglineLabel`, `TapHint`, `SplashHero`, `OkButton`, `SplashRoot` | All present (TapHint `visible=false` after QA — see §4) |
| Intro tween (scale-back + fade) | Retained; pivot uses `size*0.5` (arch-safe) |
| Audio: `play_open` on entry, `play_select` on advance | Unchanged |

## 3. Capture and inspection (actual renders, not source)

Three capture iterations at 960×540 override (Godot 4.7.2 Vulkan, `shot_runner --capture-reference`):

1. **v1 — FAILED.** Arch title (per-letter, 92 px) rendered as scattered glyphs overlapping the 400 px icon; panel overflowed, OK! + hint clipped. Root causes: per-letter `Label`s collapse under `CenterContainer` at 960 px; 400+92+104 exceeded 540 px height.
2. **v2 — MOSTLY PASS.** Straight 76 px brand + 300 px icon fit, but OK! still half-clipped and `TAP TO CONTINUE` sat on the panel border (clipped). Arch fixed; heights still too tall.
3. **v3 — PASS (shipped).** 64 px brand + 210 px icon + 84 px button + 40/20 margins. OK! fully visible with cream padding below; checkerboard, gold frame, heart/star stickers, offset shadow all read correctly. `TapHint` hidden (tap affordance is redundant — the whole screen taps; the OK! is the affordance).

Final `01_splash_reference.png` shows: checkerboard full-bleed, cream panel centered with navy offset shadow bottom-right, `FIGULEXORA` navy centered, gold-framed explorer, tagline, yellow `OK!`, heart bottom-left, star top-left edge. No clipped text, no overlap, balanced whitespace. The top-left `✦` sits partially off-panel (sticker intent) and remains legible.

## 4. QA fix log (splash only)

| Issue | Fix | Re-captured |
| :--- | :--- | :--- |
| Per-letter arch fragments/overlaps at 960 px | Replaced with single centered label (`make_arch_title` v2) | v2 |
| Icon 400 px → panel overflow, OK! clipped | 400 → 300 → 240 → 210 px in three steps; brand 92 → 76 → 64 px; button 104 → 92 → 84 px; panel 1280 → 1120 px; margins 60/40 → 40/20 | v3 |
| `TAP TO CONTINUE` on panel border | Hidden (`visible=false` on label + wrapper); tap behavior unchanged; node name retained for tween/compat | v3 |
| Welcome returning (two CTAs) also overflowed | Icon 340 → 260 px, buttons 104/100 → 88 px, panel 1480 → 1400 px (see `SCREEN_BY_SCREEN_VISUAL_QA.md`) | v3 |

## 5. Reference fidelity check

| Requirement (brief §5) | Result |
| :--- | :--- |
| Checkerboard language | ✅ Full-bleed flat checker `#6FA8DC`/`#FFF` |
| Cream panel, rounded, layered shadow | ✅ `#FFF3C0` r40 + 16 px navy offset |
| FIGULEXORA logo prominent | ✅ 64 px navy Baloo, centered (arch → straight, documented) |
| Approved icon/artwork | ✅ `explorer_hero.svg` in gold frame (same boy identity) |
| Decorative elements | ✅ 4 stickers, edge placement + rotation |
| Attractive confirmation button | ✅ Yellow candy `OK!` (grey pixel → yellow per Y2K brand) |
| Balanced, readable composition | ✅ Centered, single column, no overlap/clipping in 01 |
| Onboarding/navigation preserved | ✅ Tap/OK/timer → Welcome; idempotent |
| Not a stretched screenshot | ✅ Nodes/textures only; zero screenshot pixels |

## 6. Open items (none blocking)

- The reference arch curvature is not reproduced (straight title). If the client insists on literal arch, the fallback is per-letter labels inside a fixed 1120 px holder sized for 1080p and verified on a 1920×1080 window (not the 960×540 override). At phone sizes the straight title is the correct call.
- The reference chrome heart (silver bevel) is approximated by a pink `❤` glyph with silvered fill + navy outline. A dedicated SVG heart is possible but would add an asset for marginal gain; the sticker system accepts any new SVG via `make_sticker` replacement later.
