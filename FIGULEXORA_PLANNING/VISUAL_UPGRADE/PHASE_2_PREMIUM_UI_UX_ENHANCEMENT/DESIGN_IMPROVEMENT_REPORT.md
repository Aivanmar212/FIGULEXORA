# Design Improvement Report — Phase 2 Shared System

**Date:** 2026-11-09
**Owner:** `scripts/ui/ui_kit.gd` (central) + `scripts/ui/figulexora_screen.gd` (header) + hero screens
**Rule preserved:** one factory, all screens. No per-screen button/card reinvention.

## 1. Premium tokens (new / changed)

| Token / helper | Before | After (Phase 2) |
| :--- | :--- | :--- |
| Checker | 120 px hard, no blend | 96 px, 35% edge blend (anti-moiré), cached 1920×1080 |
| `make_hero_backdrop` | — (plain `make_checkerboard`) | Checker + sky wash (top white 16%) + warm bottom wash + center radial glow (1240×840) |
| `style_cream` / `make_cream_panel` | 2 px 10% border, hard offset only | 3 px 16% navy, r40, soft (0,10) + hard offset 16–18 px, inner `CREAM_SOFT` highlight sheet (r30 inset) |
| `make_icon_frame` | gold 10 px r36, shadow 16 | gold 12 px r44, shadow (0,12) 22 — deeper lift |
| `make_sticker` | outline 4–8, no shadow | navy 75% outline 6–10 + (3,4) drop shadow |
| `make_arch_title` | single label 84 px | label + shadow cut (3,5) 22% + gold rule 140×10 |
| `style_card` | 3 px 14%, (0,10) 20 | 3 px 18% (5 px accent), r+2, (0,13) 26 |
| `style_glass` | 3 px 35%, (0,8) | 3 px 55% + 6 px bottom edge, r+2, (0,12) 24 — HUD reads as glass, not flat navy |
| Display type | flat | shadow (2,3) 18% on all `make_display` |
| Eyebrow | 20 px thin | 22 px + shadow, gold rule 160×6 in section headers |

## 2. Button family (all rendered in `screenshots/01, 02, 04, 16, 20, 25`)

| Factory | Premium treatment |
| :--- | :--- |
| `make_button` (all kinds) | 4 px rims + **12 px lip** (5 pressed), r28, gloss lift on face, (0,8) shadow; **sticker label**: outline dark shade (e.g. `#B07E00` on yellow, `darkened(0.28)` on blue/green) size `font/8` + (2,3) shadow. Disabled: `#9AA7BD` rim (was `#C3CFE2`). Every `make_button` now gets press (0.94) + hover lift (1.03). |
| `make_game_primary` / `make_game_secondary` / `make_game_compact` | Inherit above. Hero primaries (`OK!`, `START ADVENTURE`, `YES!`, `VIEW SESSION ENDING`) get `add_pulse` breathing 1.045 (0.85 s loop). |
| `make_medallion` / `make_game_icon` | 5 px navy rim, hard (4,6) shadow, glyph 42% of size, press + hover lift (new — previously press only). |
| `make_plank_button` | 4 px rim + 8 px lip, r28, (0,5) shadow, press + hover lift. |
| `make_node_disc` | Navy 5–6 px rim (was white halo), (0,9) shadow, text outline on dark faces, press + hover lift. |
| MCQ choices (`QuestionCard`) | 4 px navy + 8 px lip, r28, (0,6) shadow; **per-choice hover accent** (Sky/Jungle/Pink/Orange/Blue cycle); press + hover lift; 108 px tall. Correct jungle / wrong red retained. |
| `make_pill` / `make_stat_chip` / `make_chip` / `make_stat_chip_dark` | 3 px rims (accent or navy), (0,3–4) shadows, dark chips solid `(0.05,0.10,0.20,0.64–0.72)` with shadowed labels; pill dark-text outline. |
| `make_progress_bar` | 3 px navy track rim + (0,3) shadow; fill 2 px dark rim + shadow. |
| `make_input` / toggle / slider | Input 4 px focus + gold-leaning shadow; toggle (0,4) shadow; slider track 3 px navy rim + 38–42 px knob with navy ring (was 30/34 flat). |

**Sizing preserved:** touch floors unchanged (88/104/88/76, medallion 88 hit, disc 108 user-overridable, slider 340×56). No oversized buttons introduced — MCQ stayed 108 px, dock 84–88 px.

## 3. Cards, panels, headers

- `make_card`/`make_game_card`/`make_item_card` inherit new `style_card` depth; item medals now solid accent + navy 4 px + white outlined glyph (was 14% tint).
- `make_ribbon_card` (new, unused-by-force): accent 12 px stripe + `CardBody` host for future stage cards (kept additive; session hub uses enhanced medallions instead to avoid layout rewrites).
- `make_settings_row`: medal 72 px, card padding 22/16; rows inherit deeper card + heavier medallion.
- `make_section_header`: 22 px + shadow, gold 160×6 rule (was 120×4 55%).
- `make_modal_panel`: cream (was white) + offset 16 px shadow — matches Crash/Transition modals.
- `FigulexoraScreen.build_page`: cream header + **gold left accent bar 10 px** + 34 px/70 px header (was 32/68, no bar) — 11 screens gain the gold spine.
- `make_display` shadow + `make_eyebrow` 22 px propagate to every title.

## 4. Motion (see `INTERACTION_AND_ANIMATION_REPORT.md`)

- Press: 0.96→**0.94** (0.06 s) + back-ease return 0.12 s (all primaries/secondaries/medallions/planks/discs/choices).
- Hover: **new** 1.03 lift on every button family (0.08 s).
- Heroes: panel pop (0.95→1.0 back, 0.5 s), brand back-ease, hero back-ease, chips/buttons stagger available via `animate_stagger` (0.07 s step).
- Modals: fade + rise **26 px** (was 18) + scale **0.94→1.0** back (was scale-less in `animate_modal_enter`; Crash already had 0.96/0.22).
- `add_pulse`: 1.045 breathing for hero primaries (OK!, START).
- Untouched: scene fade (0.14 s), node pulse loops (World map next, Mastery next), float loops (Home explorer).

## 5. Color discipline

- New uses only: gold `#FFC53D` (rules, rims, mastery light chip), navy rims `#1E3A5F`, deep glass `(0.08,0.15,0.28)`. No new hues beyond the Phase 1 palette + gold emphasis.
- Dark glass retained **only** over 3D (World/Mission/Hub/Learn/Explore/Simulate/Play/Mastery/Lessons). Everything else cream/white. Scrim lightened on list screens 0.62→0.40 so art reads (badges/bag/name/progress/settings/survivor/how-to/session-hub 0.62→0.52).
- Accessibility kept: white-on-navy HUD text + shadows, ink-on-cream body, yellow-with-navy-text primaries, icon+text for green/red (✓/★/🔒).

## 6. What was deliberately not done

- No gradient `StyleBoxTexture` buttons (flat + gloss + sticker outline is safer across Godot versions and already reads premium at 540 px).
- No SVG sticker pack (font glyphs `✦★✚❤` + outline/shadow are acceptable; tofu risk remains decorative-only).
- No explorer redraw (identity locked; glow framing instead).
- No arch restoration (per-letter fragments at 960×540 — straight brand + gold rule is the premium form factor).
