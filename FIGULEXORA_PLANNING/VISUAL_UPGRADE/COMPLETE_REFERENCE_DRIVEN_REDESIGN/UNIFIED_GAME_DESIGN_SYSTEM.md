# Unified Game Design System — FIGULEXORA (Reference-Driven)

**Version:** Reference-driven redesign, 2026-11-09
**Owner:** `scripts/ui/ui_kit.gd` (factories) + `scripts/ui/figulexora_screen.gd` (scaffold) + `scripts/ui/theme_bootstrap.gd` (fonts)
**Rule:** No screen restyles ad hoc. If it is not in this document or `UIKit`, it does not ship.

## 1. Principles

1. **Playful game, not website.** Every interactive element has a frame, a lip, and a shadow. No flat rectangular buttons, no translucent tab bars, no hairline dividers as buttons.
2. **Hero vs. play registers.** Checkerboard + cream + stickers only on heroes (Splash, Welcome). White cards + cream headers + candy buttons on play screens (all others). Both are the same system at different doses.
3. **Readability over decoration.** Question text 28–34 px, choices 104 px tall, feedback 25 px — decoration never sits behind body copy.
4. **Consistent states.** Every control ships normal / hover / pressed / disabled / locked / selected. Locked is always grey + 🔒 + disabled, never just desaturated.
5. **Landscape-first.** 1920×1080 ref, 960×540 override verified by capture. Touch minima: 88 px (secondary), 104 px (primary), 88 px icon hit (68 px face). No clipped hero at 540 px height.

## 2. Color palette

### 2.1 Brand core (reference + Blue Yellow Y2K)

| Token | Value | Use |
| :--- | :--- | :--- |
| `CHECKER_A` | `#6FA8DC` | Checkerboard blue |
| `CHECKER_B` | `#FFFFFF` | Checkerboard white |
| `CREAM` | `#FFF3C0` | Hero panel, header, dock, modal |
| `CREAM_DEEP` | `#FFE9A8` | Cream pressed face |
| `CREAM_SOFT` | `#FFF9E3` | Medallion / plank resting face |
| `NAVY` | `#1E3A5F` | Branding, headings, rims, hard shadows |
| `NAVY_DEEP` | `#14294D` | Primary text on yellow, deep rims |
| `INK` | `#1A2F5A` | Body text on white/cream |
| `MUTED` | `#5B6B8A` | Secondary text, captions |
| `BLUE` | `#2F6BFF` | Metaphor / info accent |
| `SKY` | `#5AA7E0` | Secondary blue (buttons, chips) |
| `JUNGLE` | `#5CB860` | Simile / success / correct |
| `YELLOW` | `#FFD23F` | Primary CTA fill |
| `GOLD` | `#FFC53D` | Icon frame, stars, `next` |
| `PINK` | `#FF7AB6` | Stickers, Group, Play accents |
| `RED` | `#F04452` | Wrong / close |
| `LOCKED` | `#9AA7BD` | Locked pills, disabled text |

**Rules:** navy rims (3–4 px) on all cream/white faces; yellow fills take navy text (`NAVY_DEEP`); blue/green fills take white text. Green/red are never the sole signal — `✓`/`★`/`🔒` or explicit copy accompanies them. White-on-dark is reserved for 3D-HUD text (`style_glass` only) where the 3D legibility requirement wins.

### 2.2 Surfaces

| Surface | Spec | Use |
| :--- | :--- | :--- |
| `style_cream` / `make_cream_panel` | `#FFF3C0`, 2 px navy @ 10 %, radius 40, hard offset shadow `#1E3A5F` (16–18 px, same radius) | Heroes, headers, modals, home mode/dock |
| `style_card` (white) | `#FFFFFF`, 3 px navy @ 14 % (4 px accent when set), radius 32, shadow (0,10) navy @ 16 % | Lesson/question/bag/badge content |
| `style_glass` (3D HUD) | `rgba(26,46,80, .72)`, 3 px navy @ 35 %, radius 24 | Headers inside 3D diorama scenes only (Play, Learn, Explore, Mission/World maps, Mastery) |
| `SURFACE_ALT` | `#FFFDF5` | Scroll panels, example boxes |

Cream is never used as a body-text background for long reading (contrast); body copy sits on white.

## 3. Typography

| Role | Face | Size @1920 | Use |
| :--- | :--- | :--- | :--- |
| Branding | Baloo 2 (display) | 76 (splash), 48 (welcome), 44 (home), 32 (headers) | `FIGULEXORA`, screen titles |
| Headings | Baloo 2 | 34–52 | `Welcome, Explorer!`, card titles, feedback titles |
| Body / questions | Nunito (body) | 22–34 | Prompts (34), choices (28), body (22–24), captions (15–20) |
| Buttons | Baloo 2 | 22 (compact) – 40 (OK!) | All `make_button` labels |
| HUD / chips | Baloo 2 / Nunito | 16–22 | `LEVEL 1 OF 10`, `★ 0`, `10/10 CLEARED` |

- `ThemeBootstrap`: default Nunito 24 px; `UIKit.apply_font` per control; `font_scale` 0.85/1.0/1.18 from `SaveService.font_step`.
- **No outlines** on cream/white (navy fill is sufficient). Outlines (6–12 px) remain only in `style_glass` HUDs and `make_hero_text` over art.
- **No pixel/serif** — the reference `Ok` pixel face is reinterpreted as Baloo 2 bold; hierarchy is preserved, font is unified.

## 4. Button family (candy system)

All buttons share: **3 px navy/light outline, 10 px bottom lip, 24 px radius, hard offset shadow (0,6), 0.96 press scale** (`UIKit.add_press_animation`).

| Factory | Size (min) | Fill / text | Use |
| :--- | :--- | :--- | :--- |
| `make_button(kind)` | 88 px tall (touch floor) | `orange/gold/yellow` → yellow + `NAVY_DEEP`; `blue` → `#5AA7E0` + white; `green` → jungle + white; `light` → white + navy; `cream` → cream + navy | Universal CTA |
| `make_game_primary` | 360×104 | Yellow | `START`, `NEXT`, `YES!`, `FINISH`, `OK!` |
| `make_game_secondary` | 240×88 | White + navy rim | `BACK`, `CANCEL`, `BRIEFING` |
| `make_game_compact` | 220×76 | Per-kind | `HINT`, small actions |
| `make_medallion` / `make_game_icon` | 68 px face, 88 px hit | `CREAM_SOFT` face + navy 4 px rim + (5,7) hard shadow | Back `‹`, gear `⚙`, close `✕`, hint `?` |
| `make_plank_button` (dock) | 88 px tall, expand | `CREAM_SOFT` + navy 3 px + 7 px lip + shadow | Home dock, world-map bar, session-hub dock |
| `make_node_disc` | 108 px | Cleared jungle / next yellow / open white / locked grey | Mission path nodes |
| `QuestionCard` MCQ | 104 px tall | White + navy; hover blue rim; correct jungle; wrong red | A/B/C choices |
| `_tile_button` (arrange) | 66 px tall | Gold (bank) / green (tray) | Word tiles |

**States:** `hover` lightens/whitens; `pressed` darkens + lip 10→4 px + shadow shrinks; `disabled` = `#DCE4F0` + `#C3CFE2` lip + `#8B99AD` text; `locked` = grey + 🔒 + `disabled = true` (toast explains). Focus = hover face. Every state is explicit in `UIKit._button_style` / `make_button` — no screen adds its own button style.

**Sizing guidance:** primary only for the single forward action on a screen; secondary for back/cancel; compact for hint/skip; medallion for circular HUD; plank for dock rows. Do not make every button oversized — MCQ choices are 104 px (not 128), dock planks 88 px (not 104), mastery cards use pills + 88 px `OPEN`.

## 5. Cards, panels, and layout

| Component | Spec | Use |
| :--- | :--- | :--- |
| Cream hero (`make_cream_panel`) | wrap `Control` + `OffsetShadow` (navy, +16 px) + `CreamPanel` (40 px radius) | Splash, Welcome, Home mode/dock, headers, modals |
| Content card (`make_card` / `style_card`) | White, navy 3 px, 32 px radius, (0,10) shadow | Questions, lessons, survivor, bag, badges |
| Game card (`make_game_card`) | White + accent top stripe, 32 px radius | Stage cards, briefing, mission |
| Selection card (`make_selection_card`) | White; chosen = `#EAF2FF` + 4 px accent | Survivor / mode (where used) |
| Item card (`make_item_card`) | Medal tile + title + desc + `make_pill` | Bag, how-to steps |
| Modal (`make_modal_panel` + `animate_modal_enter`) | 900 px min, 40 px radius, fade+rise 0.22 s | Confirm, category, skip, feedback |

- **Margins:** `safe_margins()` (16 px floor + notch) + 20–60 px per-screen. Hero panels ≥ 40 px screen margin.
- **Spacing:** 8-pt grid (`SPACE_XS 6, SM 10, MD 16, LG 24, XL 36`). Column separations 6–18 px.
- **Radii:** SM 16, MD 24, LG 32, XL 40. Pills/chips/medallions 999.
- **Shadows:** hard offset for candy/cream (navy, 0–8 px blur); soft (0,10) 16 % for white cards. No outer glow.
- **Decorative:** `make_sticker` glyphs `✦ ★ ✚ ❤` (pink/sky, outline 4–10 px, rotate ±15–30°) overlapping panel corners; `make_icon_frame` gold 10 px. Stickers never sit behind body copy.

## 6. Interactive controls

| Control | Spec | Notes |
| :--- | :--- | :--- |
| Input (`make_input`) | White, 3 px navy, 24 px radius, (0,5) shadow; focus = blue 4 px + (0,5) | 104 px tall (`TOUCH_COMFORT`), placeholder `#9AA7BD` |
| Toggle (`make_toggle`) | 160×72 pill, navy 3 px, `ON` accent fill + white text / `OFF` `#E7EDF7` + mutual navy text | `set_toggle_visual` single source |
| Slider (`make_game_slider`) | 340×56, track `#E4EBF6` 10 px, fill accent, knob 30–34 px white-navy disc | `apply_slider_theme` |
| Progress (`make_progress_bar`) | Track `#E4ECF7`, fill accent 999, shadow 35 % | 22–40 px tall |
| Chips / pills | `make_stat_chip` (light) on cream/white; `make_stat_chip_dark` (dark) in 3D HUD; `make_pill` (navy 3 px + shadow) | `collected` jungle, `next` yellow, `locked` grey |
| Dots | 999 radius, current yellow (pad 8) / done jungle / todo white 30 % | Session progress, lesson pages |
| Toast (`show_toast`) | Cream `#FFF6DC`, accent border, 18 px radius, bottom-center | Locked/explainer |
| Scrim (`make_scrim`) | Navy 42–72 % | Modals, feedback overlays |

## 7. Backgrounds and decoration rules

- **Heroes:** `make_checkerboard` (110 px cell) full-bleed under the cream panel. Checkerboard is **never** used behind scrollable bodies.
- **Home / utility:** scenic SVG art (`bg_home`) + light grade (white 18 % → 0). Cream panels carry the contrast; no heavy scrim.
- **3D scenes:** `Diorama` / `AdventureMap3D` + `style_glass` HUD + `make_parchment` (white) question panels. Dark HUD text uses white + outline (exception to §2.1, documented).
- **Mastery / finale:** `bg_mastery_v2` / `bg_ending_v2` night art + white cards + yellow CTAs. Night celebration is allowed to read darker than play screens.
- **Never:** parchment/wood/medieval, unframed photos, stretched screenshot PNGs, external APIs, unlicensed art. All art is local SVG/FBX under `assets/`.

## 8. Motion

| Token | Value | Use |
| :--- | :--- | :--- |
| `ANIM_FAST` | 0.14 s | Page fade, press scale 0.06+0.10 s |
| `ANIM_NORMAL` | 0.22 s | Modal enter (fade + rise 18 px + scale 0.96→1.0 back-ease) |
| `ANIM_SLOW` | 0.36 s | Hero intro scale-back |
| `ANIM_PULSE` | 1.1 s | `next` node / mastery card shimmer (modulate ±6 %) |

Scene changes: navy fade (`change_scene`). Tooltips: `tooltip_text` only. No long blocking flair during timed questions.

## 9. Iconography

Single family: **Baloo 2 glyphs + emoji fallback**, bold geometric. Canonical: `⌂ ⚙ 📖 🧭 🔬 ▶ 🗺 ★ 🎒 🔊 ♪ ‹ ✕ ✓ 🔒 ?`. Icons sit inside medallions/tiles (never bare text on busy art). Fill vs. outline is consistent per surface (navy glyph on cream; white glyph on accent tile).

## 10. Implementation map

| Change | File |
| :--- | :--- |
| Tokens, checker, cream, stickers, icon frame, arch, candy buttons, medallions, planks, pills, input, toggle | `scripts/ui/ui_kit.gd` |
| Cream header scaffold, toast, safe margins | `scripts/ui/figulexora_screen.gd` |
| Splash hero | `scripts/screens/splash_screen.gd` |
| Welcome hero | `scripts/screens/welcome_screen.gd` |
| Home mode/dock/top | `scripts/screens/home_screen.gd` |
| MCQ candy choices | `scripts/ui/question_card.gd` |
| Cream modals | `scripts/ui/crash_story_modal.gd`, `scripts/ui/adventure_transition_modal.gd` |
| Capture (26 screens) | `tools/shot_runner.gd` (`--capture-reference`) |

All other screens inherit the system via `build_page` / `UIKit` with **zero per-screen rewrites** (see `COMPLETE_SCREEN_REDESIGN_REPORT.md`).
