# DESIGN_SYSTEM_DOCUMENTATION

**Project:** FIGULEXORA (Godot 4.7.2, 1920×1080 reference, `canvas_items`/`expand`)  
**Date:** 2026-11-08  
**Sources:** `scripts/ui/ui_kit.gd`, `scripts/ui/theme_bootstrap.gd`, `scripts/ui/figulexora_screen.gd`, client PDF visual reference (`pdf_pages/page_01-08.png`, `PDF_PAGE_BY_PAGE_VISUAL_ANALYSIS.md`).  
**Visual verification:** Agent **did not** perform pixel-level comparison of app renders vs PDF raster images. Design targets are derived from code inspection + PDF text/structural analysis.

## 1. Visual identity (client reference)
- **Primary brand:** Blue/Yellow **Y2K** identity — blue/white checkerboard framing, wavy/chrome/pink accent feel, arched/strong FIGULEXORA branding, bright readable adventure presentation (PDF p1, global palette).
- **In-app UI language (PDF mockups p2–p6):** parchment/cream panels, wood signs/frames/planks, medallions (gear/compass/back/red X), rounded cards, clear status pills, jungle/river/repair adventure motifs. This is complementary to Y2K branding, not an unrelated direction.
- **Rule:** Preserve client-provided assets and working artwork; do not replace required characters/maps/illustrations with arbitrary stock art. Keep Blue/Yellow accents and readable hierarchy prominent.

## 2. Color system (UIKit tokens)
| Token | Hex | Use |
|---|---|---|
| `Y2K_BLUE` / `CHECKER_A` | `#8FC8EE` | Y2K checker/brand accents |
| `CHECKER_B` | `#F7F3EA` | Checker alternate |
| `Y2K_YELLOW` | `#FFF1A8` | Bright Y2K highlight |
| `Y2K_NAVY` | `#17357F` | Brand/navy text/accents |
| `Y2K_PINK` | `#E2488C` | Y2K accent |
| `CREAM` / `CREAM_DEEP` | `#F7EED4` / `#EFE0B8` | Parchment/panels |
| `WOOD_DARK/MID/LIGHT` | `#4A2C14`/`#8A5A2B`/`#B07B3F` | Wood frames/planks/buttons |
| `NAVY`/`SKY` | `#17357F`/`#2E8BD0` | Headers, info, actions |
| `JUNGLE`/`ORANGE`/`GOLD`/`RED` | `#3FA34D`/`#F28C28`/`#FFC93C`/`#D93B32` | Success/action/highlight/error-close states |
| `INK`/`MUTED`/`LOCKED` | `#2A2418`/`#6E5B3E`/`#8D8D86` | Body text/secondary/locked |

**Guidance:** Use Blue/Yellow/Navy as primary brand accents; reserve wood/parchment for in-app containers where it matches PDF mockups. Maintain contrast for child-readable text. Use status colors with text/icons (not color alone).

## 3. Typography
- **Display:** `ThemeBootstrap.display_font` (Baloo 2 Variable, bundled OFL) — headers, wood signs, buttons, key labels.
- **Body:** `ThemeBootstrap.body_font` (Nunito Variable, bundled OFL) — body text, descriptions, questions.
- **Scaling:** `UIKit.apply_settings()` applies `font_scale` from `SaveService.font_step()` (small 0.85 / normal 1.0 / large 1.18).
- **Hierarchy:** Hero/brand > screen title > section/card title > body/question > supporting/meta. Outlines used for legibility on busy backgrounds (`make_outlined`).

## 4. Components (UIKit)
| Component | Factory/style | Notes |
|---|---|---|
| Primary button | `make_button(text, kind, font_size)` / `style_primary` | Kinds: orange/blue/navy/green/gold/red/pink/wood/ghost; normal/hover/pressed/disabled states |
| Wooden button | `make_wooden_button` | Settings/secondary actions, wood style |
| Plank nav button | `make_plank_button` | Bottom bars/home utility actions |
| Medallion | `make_medallion` | Circular gear/back/close actions |
| Node disc | `make_node_disc` | Mission/map states: cleared/next/open/locked |
| Parchment panel | `make_parchment`/`style_parchment` | Content cards |
| Scroll panel | `make_scroll_panel`/`style_scroll_panel` | Scrollable containers |
| Chip/pill | `make_chip`/`make_pill` | HUD/status (Collected/Next/Locked) |
| Progress bar | `make_progress_bar` | Category/progress visualization |
| Item card | `make_item_card` | Icon + title + description + optional pill |
| Wood sign | `make_wood_sign` | Title/banner |

## 5. Layout, spacing, and touch
- **Anchoring:** Screens extend `FigulexoraScreen` (full-rect Control). Most use `MarginContainer` + safe margins.
- **Safe areas:** `safe_margins()` computes insets from display safe/usable rect with min 16px and cap 180px (defensive). **Physical Android notch/rounded-corner validation required.**
- **Touch targets:** UIKit defines `TOUCH_MIN=56`, `TOUCH_COMFORT=72` guidance tokens. Key interactive controls in reviewed screens generally use large custom sizes (e.g., 72–110+); full audit across every control remains recommended.
- **Scrolling:** Major content screens use `ScrollContainer` with vertical scroll and disabled horizontal scroll where appropriate (How to Play, Settings, badges/progress/bag/list contexts) — reduces overflow risk.
- **Android portrait:** Project is currently **landscape 1920×1080** (`canvas_items`/`expand`). Portrait-specific reflow is **not implemented** (would be a major architectural/layout change). Responsive behavior under `expand` and scroll containers provides partial adaptability; physical Android portrait/landscape device testing required.

## 6. Screen base and transitions
- `FigulexoraScreen`: backdrop/scrim helpers, `safe_margins()`, `change_scene()` with fade overlay, `show_toast()`.
- Transitions should remain short and non-blocking for learning flow.

## 7. Implemented this pass
- Added Y2K palette tokens + touch target tokens to `UIKit`.
- Improved `safe_margins()` to consider usable/safe rect insets more robustly (still defensive; device validation needed).
- Added Blue/Yellow Y2K decorative framing accents to splash (`checkerboard` strips + soft accent dots) while preserving `OkButton`/flow.

## 8. Recommended next refinements (asset/human-review dependent)
- Final Blue/Yellow Y2K splash/background art alignment with PDF p1 key art (if client assets provided).
- Portrait/badge/bag icon artwork matching PDF mockups (preserve approved assets; add only if available/licensed).
- Per-screen spacing/typography tuning after human screenshot-vs-PDF review.
- Explicit Android portrait layout variants only if product orientation requirement is confirmed.