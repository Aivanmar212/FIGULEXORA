# FIGULEXORA — Game UI Design System
**Central file:** `scripts/ui/ui_kit.gd` (class `UIKit`) + `scripts/ui/figulexora_screen.gd`

## Principles
- **Mobile-first, game-first.** Every control is sized for thumbs first; desktop is the fallback.
- **One hierarchy.** Primary (yellow), secondary (white/blue), icon (medallion), compact (blue/pink). No one-off styles per screen.
- **Blue/Yellow Y2K identity.** Deep navy `#0A1730`, primary blue `#2F6BFF`, yellow `#FFD23F`, jungle `#2BB673`, coral `#FF8A3D`. Fonts: Baloo 2 (display) + Nunito (body).
- **Depth without clutter.** 7px bottom lip + soft shadow on buttons; 24px radius cards; glass HUD `0.80-0.84`.

## Tokens (1920×1080 space)
| Token | Value | Use |
|---|---|---|
| `BTN_H_PRIMARY` | 104 | START/CONTINUE/PLAY/YES!/FINISH |
| `BTN_H_SECONDARY` | 88 | BACK/CANCEL/VIEW DETAILS |
| `BTN_H_COMPACT` | 76 | small actions |
| `BTN_W_PRIMARY_MIN` | 360 | ensures CTA doesn't collapse |
| `ICON_MD / LG` | 68 / 84 | HUD medallions, header |
| `ICON_TOUCH` | 88 | minimum hit area |
| `SPACE_XS-SXL` | 6/10/16/24/36 | 8pt grid |
| `ANIM_FAST/NORMAL/SLOW` | 0.14/0.22/0.36 | no long delays |
| `RADIUS_SM/MD/LG/XL` | 14/22/30/38 | cards/buttons |
| `TOUCH_MIN` | 88 | absolute minimum |

## Typography
- Display: Baloo 2, `make_display` 26-62, outline 6-14 on dark.
- Body: Nunito, `make_label/wrap_label` 16-34, `font_scale` from `SaveService.font_step()` (0.85/1.0/1.18).
- Eyebrow: 18-20 uppercase, `#8FA3C4` on light, `white 0.70` on dark.

## Components (factories in `ui_kit.gd`)
| Component | Factory | Spec |
|---|---|---|
| Primary button | `make_game_primary(text, icon, size)` | YELLOW bg `#FFD23F`, lip `#E0A400` 7px, radius 22, `360×104`, press scale 0.96 |
| Secondary | `make_game_secondary` | WHITE bg, lip `#D8E3F5`, `240×88` |
| Compact | `make_game_compact(kind)` | `220×76` |
| Icon | `make_game_icon(glyph, accent, size)` | circle medallion, `68` visual in `88` hit |
| Toggle | `make_toggle(on, accent)` + `set_toggle_visual` | pill `160×72`, ON accent / OFF grey, shadow |
| Slider | `make_game_slider(accent)` | `340×56`, rounded track, solid knob |
| Settings row | `make_settings_row(icon, accent, title, caption, control)` | medallion 64 + text + control in a card |
| Game card | `make_game_card(accent, radius)` + `make_card` | white, radius 30, shadow 24/12 |
| Modal panel | `make_modal_panel(w)` | radius 38, `36/36/28/24` padding, entrance anim |
| Section header | `make_section_header(text, accent)` | eyebrow + 4px rule 120 wide |
| HUD chip | `make_hud_chip` / `make_stat_chip_dark` | dark glass, accent border, 18-22 text |
| Progress | `make_progress_bar(value,max,fill,h)` | rounded 999, `20-40` height |
| Level disc | `make_node_disc(label, state, accent, size)` | `cleared` jungle, `next` yellow pulsing, `locked` muted |
| Input | `make_input` | `104` min height, focus ring blue + shadow |

## Motion
- `add_press_animation(btn)`: button_down → scale 0.96 (0.06s) → 1.0 back (0.10s). Attached to all game buttons/medallions.
- `animate_modal_enter(panel)`: fade 0→1 + slide up 20px + scale 0.96→1 (0.22s `CUBIC/BACK`).
- Screen entrance (`build_page`): content fade 0.14s.
- Scene change: overlay fade 0.14s.
- Next-level pulse: `scale 1.06 ↔ 1.0` loop 1.1s (world markers, mission discs).

## Color semantics
- `YELLOW` primary action; `BLUE` progress/info; `JUNGLE` success/cleared; `ORANGE` warning/lock; `RED` close/danger; `PINK` group/music; `SKY` water/explore.
- Locked: `#E3EAF4` bg + `#9AA7BD` text + 45% white charge. Never uses primary colors.

## Accessibility
- All interactive ≥88px hit, ≥20px body text, contrast: white on `#0A1730` = 15.2:1, navy on white = 12:1.
- `font_step` setting scales all `make_label/make_display` via `font_scale`.

## Usage rule
New screens must use `UIKit` factories only. No raw `StyleBoxFlat` per screen except for data-driven accents (map markers). If a new component is needed, add a factory here.
