# FIGULEXORA — PREMIUM DESIGN SYSTEM

**Version:** 2.0 (2026-11-09)
**Implementation:** `scripts/ui/ui_kit.gd` (autoload `UIKit`), `scripts/ui/figulexora_screen.gd` (`build_page` scaffold)

This is the single source of truth for the redesigned interface. Every screen uses these tokens and helpers; a screen that hard-codes a colour, radius or button style is a defect.

---

## 1. Principles

1. **One product, one surface language.** White elevated cards for content, deep-navy translucent glass for HUD/chrome, gold for the single most important action.
2. **Depth over outline.** A 3–7px darker bottom lip + soft shadow communicates "pressable" without thick borders.
3. **Type does the hierarchy work.** Baloo 2 display for headings/numbers, Nunito for body; no decorative frames around text.
4. **Colour is meaningful.** Green = learned/mastered, blue = explore/learn, orange = act now, gold = reward, red = destructive/close, grey = locked.
5. **Thumb-first.** Primary actions are ≥88px tall and reachable at the bottom of the safe area.

---

## 2. Colour tokens

### Brand / semantic
| Token | Hex | Use |
|---|---|---|
| `YELLOW` | `#FFD23F` | primary CTA fill, reward accents |
| `GOLD` | `#FFC53D` | stars, points, mastery |
| `BLUE` | `#2F6BFF` | interactive blue, explore |
| `BLUE_DEEP` | `#1C4FD6` | pressed blue, links on white |
| `SKY` | `#2F9CF0` | metaphor accents |
| `AQUA` | `#2ED3C3` | water / secondary accent |
| `JUNGLE` | `#2BB673` | success, learned, simile |
| `JUNGLE_DEEP` | `#16915A` | success text on light |
| `ORANGE` | `#FF8A3D` | personification, warning action |
| `RED` | `#F04452` | close, wrong answer |
| `PINK` | `#FF5FA2` | group-mode accent, badges |

### Surfaces & text
| Token | Hex | Use |
|---|---|---|
| `WHITE` | `#FFFFFF` | card surface |
| `SURFACE_ALT` | `#F4F8FF` | inset rows |
| `PARCHMENT_EDGE` → `#D8E3F5` | — | 1px card borders |
| `INK` | `#0E1A33` | body text |
| `MUTED` | `#6B7A99` | captions, secondary |
| `NAVY` | `#132A55` | headings on white |
| `NAVY_DEEP` | `#0A1730` | HUD tint, glyph on white |
| `LOCKED` | `#9AA7BD` | disabled text/icons |

HUD glass is `rgba(3,23,51,0.80–0.90)` with a 1px `rgba(255,255,255,0.12)` inner border and a white outer border at 0.08.

---

## 3. Typography

| Role | Helper | Size | Font |
|---|---|---|---|
| Hero (splash/welcome/finale) | `make_display` | 48–56 | Baloo 2 |
| Screen title (page header) | `make_display` | 36 | Baloo 2 |
| Card title | `make_display` | 24–30 | Baloo 2 |
| Big number / stat | `make_display` | 34–72 | Baloo 2 |
| Body | `wrap_label` | 20–26 | Nunito |
| Caption | `make_label` | 15–18 | Nunito |
| Eyebrow | `make_eyebrow` | 13 | Nunito caps, +1.5 tracking |
| Button | `make_button` | 19–34 | Baloo 2 |

All helpers multiply by `font_scale`, which is driven by the Settings font-size step (small / normal / large). Text over artwork always gets either an outline (`make_outlined`) or a glass/chip backing.

---

## 4. Shape, spacing, elevation

**Radii:** `RADIUS_SM 14` (pills, inputs), `RADIUS_MD 22` (buttons, HUD blocks), `RADIUS_LG 30` (cards), `RADIUS_XL 38` (hero/modal cards). Circles use `999`.

**Spacing scale:** 6, 8, 10, 12, 14, 18, 20, 26, 34, 40. Page margins = safe-area inset + 32; modal padding 34–40.

**Elevation**
| Level | Shadow | Use |
|---|---|---|
| Card | 30px, 40% offset 14, colour `rgba(10,26,55,0.10)` | content cards |
| Button | 14px, offset 7, 18% | all buttons |
| Medallion | 10px, offset 4 | icon buttons |
| HUD | none (translucent fill only) | chrome |

---

## 5. Components

### Buttons — `make_button(text, kind, font_size)`
* Kinds & accents: `orange` `#FFC53D`/`#E9A21B` (primary, navy label), `blue` `#2F6BFF`, `green` `#2BB673`, `light` white/`#E4EBF6`, `red` `#F04452`, `gold`, `ghost`.
* Height ≥ 88px, radius 22, horizontal padding 34.
* States: normal (7px lip, shadow 14/7), pressed (3px lip, 2px down, shadow 5/2), disabled (grey `#DCE4F0`, `#8B99AD` label), focus = normal + blue outline from the theme.
* Labels are always Baloo 2, sentence case or uppercase per screen.

### Medallion — `make_medallion(glyph, accent, size)`
White circle, 2px accent-tinted border, coloured glyph. If the accent is near-white it is darkened so the glyph stays visible. Used for back (‹), close (✕), settings (⚙), hint (?).

### Cards — `make_card(accent, radius)`
White surface, 1px `#E6EEF9` border, soft shadow. `accent` (e.g. `JUNGLE`, `BLUE`, `GOLD`) tints the frame of "special" cards (results, selected, stage). Locked/empty surfaces use `#F1F5FB` instead of transparency.

### Chips & pills
* `make_stat_chip(text, accent)` — light accent-tinted chip for numbers on white cards.
* `make_stat_chip_dark(text, accent)` — dark translucent chip for HUD bars.
* `make_chip(text, accent)` — over-art rounded label.
* `make_pill(text, kind)` — status: `collected` green, `next` gold, `locked` grey.

### Inputs — `make_input(placeholder, size)`
White, 1px `#E6EEF9`, radius 14, 88px min height, blue focus ring (4px) + 10px glow, placeholder `#D8E3F5`, centred text on naming screens.

### Sliders — `apply_slider_theme(slider, accent)`
Rounded 16px track (`#E4EBF6`), accent fill, generated circular knob (30/34px).

### Progress
`make_progress_bar(value, max, fill, height)` — rounded track `#EAF0F9`, accent fill, min height 20; used at 20 (breakdown), 30 (overall), 38 (hero).

### Page scaffold — `build_page(title, subtitle, on_back, on_close)`
Returns the content column. Provides: safe margins, glass HUD with back medallion (`BackButton`), title + subtitle, points chip, optional close (`CloseButton`), and an expanding content area. Secondary screens must use this rather than hand-rolling a header.

---

## 6. Screen composition rules

1. **Header** = glass HUD, 78–98px tall, back/close at the edges, title stack left-aligned, one stat chip on the right.
2. **Content** = 1–2 white cards, 12–16px apart, inside the safe area; scroll only the region that can overflow.
3. **Primary action** sits at the bottom of the content column, width 280–520, gold or orange.
4. **Never** place text directly on illustration art without an outline, chip, glass or scrim.
5. **Locked** states get a grey surface + pill + one explanatory line; never just reduced opacity on white.
6. **Overlays** are always full-rect anchored (`set_anchors_and_offsets_preset(FULL_RECT)`), dimmed 0.70, and centred.

---

## 7. Motion tokens

| Interaction | Duration / curve |
|---|---|
| Button press | style swap, instant |
| Screen entrance | 0.35–0.5s ease-out fade (+12px rise) |
| Modal entrance | 0.18s fade, 0.22s `TRANS_BACK/EASE_OUT` scale 0.96→1 |
| Splash progress | 2.2s sine in-out |
| Hero idle | 0.12Hz bob, 2.4s |
| Next-mission pulse | 1.2s loop, sine |
| Toast | 2.4s hold, 0.35s fade |

Nothing animates layout or repaints large surfaces per frame.

---

## 8. Accessibility & legibility

* Minimum body size 15 (captions) / 20 (reading text) at 1920×1080 design space.
* Contrast: navy `#132A55` on white ≈ 12:1; white on 0.85 glass over art ≥ 7:1; muted `#6B7A99` reserved for non-essential captions.
* Tap targets ≥ 88px; icon buttons 70–92px diameter with an invisible 8px pad.
* Status is never colour-only: pills carry text ("LOCKED", "REPAIRED", "EARNED").
* Font-size setting scales the whole type ramp, not individual labels.

---

## 9. Extension recipe

```gdscript
func _ready() -> void:
    super()
    add_backdrop("res://assets/art/backgrounds/bg_home.svg")
    add_scrim(0.62)
    var content := build_page("MY SCREEN", "Supporting line", _back)   # glass HUD
    var card := UIKit.make_card(UIKit.JUNGLE, UIKit.RADIUS_LG)         # white card
    content.add_child(card)
    var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12)
    card.add_child(v)
    v.add_child(UIKit.make_eyebrow("SECTION"))
    v.add_child(UIKit.make_display("Title", 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
    v.add_child(UIKit.wrap_label("Body copy", 22, UIKit.INK))
    var cta := UIKit.make_button("CONTINUE", "orange", 28)
    cta.pressed.connect(_continue)
    content.add_child(cta)
```
