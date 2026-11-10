# FIGULEXORA — PREMIUM UI/UX IMPLEMENTATION REPORT

**Date:** 2026-11-09
**Engine:** Godot 4.7.2 stable (`D:\FIGURIXORA`)
**Design language:** deep-navy glass HUD, white rounded cards, Duolingo-style depth buttons, Baloo 2 display + Nunito body, blue/yellow client palette.

---

## 1. Strategy

The application had 25 screens all built on one shared helper module. Rather than restyling each screen independently (which is how the old look drifted), the redesign replaced the **visual layer of `UIKit` first**, keeping every function and constant name intact so all 25 screens kept compiling and all logic kept running. Then each screen's *composition* was rebuilt on top of those primitives, one batch at a time, verifying with the 512-check baseline after each batch.

Legacy semantic names were remapped rather than renamed:

| Legacy name | New meaning |
|---|---|
| `WOOD_DARK / WOOD_MID / WOOD_LIGHT` | navy `#0A1730 / #14315F / #2F6BFF` |
| `CREAM`, `PARCHMENT_EDGE` | white surfaces, light blue borders |
| `style_wood()`, `make_wood_panel()` | glass panel |
| `make_parchment()`, `style_parchment()` | white elevated card |
| `make_wooden_button()` | primary/secondary depth button |
| `make_wood_sign()` | glass title plate |

This kept ~2,000 lines of screen logic untouched while replacing the entire appearance.

---

## 2. Files changed in this redesign

### Shared system
| File | Change |
|---|---|
| `scripts/ui/ui_kit.gd` | full visual rewrite: palette, type, `style_card`, `style_glass`, `_button_style`, chips, pills, inputs, medallions, sliders, dividers, gradients, glow. All public names preserved; new helpers `apply_slider_theme()`, `_knob_icon()` added. |
| `scripts/ui/figulexora_screen.gd` | new `build_page(title, subtitle, on_back, on_close)` scaffold used by all secondary screens (safe margins → glass HUD → content column). |
| `scripts/ui/question_card.gd` | choice rows, typed answer, arrange tray rebuilt. |
| `scripts/ui/theme_bootstrap.gd` | default theme aligned with the new tokens. |
| `scripts/ui/character_stage_3d.gd` | podium lighting/material tuning for the new card background. |

### Screens rebuilt
`home`, `splash`, `welcome`, `survivor`, `name`, `session_hub`, `learn`, `explore` (header), `simulate`, `play`, `session_end`, `story`, `story_intro`, `lessons`, `mini_lesson`, `how_to`, `settings`, `badges`, `progress`, `bag`, `mastery`, `finale`, `world_map`, `mission_map`.

### UI modals
| File | Change |
|---|---|
| `scripts/ui/adventure_transition_modal.gd` | rebuilt: centred card, brand art panel, banner chip, scroll body, depth buttons, entrance tween, full-rect anchoring fix. |
| `scripts/ui/crash_story_modal.gd` | rebuilt surface: white card, art panel, warm banner, depth buttons, full-rect anchoring fix. |

### World / art
| File | Change |
|---|---|
| `scripts/world/adventure_map_3d.gd` | terrain vertex colours converted to linear (fixes the washed-out mint), darker terrain palette, lighting/exposure re-tuned, ambient 0.30 / sun 0.96 / exposure 0.88. |
| `assets/art/backgrounds/bg_splash_v2.svg` | new splash backdrop (sky, sea, headland, gulls). |
| `assets/art/backgrounds/bg_map_jungle_v2.svg`, `bg_map_river_v2.svg`, `bg_map_repair_v2.svg` | new mission-map environments. |
| `assets/art/backgrounds/bg_mastery_v2.svg` | new night-sky mastery backdrop. |
| `assets/art/backgrounds/bg_ending_v2.svg` | new sunset finale backdrop. |

### Project / tooling
| File | Change |
|---|---|
| `project.godot` | explicit `handheld/orientation=0` (landscape); viewport and stretch settings unchanged. |
| `tools/shot_runner.gd` | modernization sequence extended with EXPLORE and the mini-lesson captures (23 screens). |

---

## 3. Component library as implemented

All components are functions in `scripts/ui/ui_kit.gd` (autoloaded as `UIKit`), so screens compose rather than duplicate styles.

**Surfaces**
* `style_card(radius, accent, elevated)` — white 0.0 alpha-tint surface, 1px `#E6EEF9` border, soft 30px shadow, radius 14/22/30/38.
* `style_glass(radius, tint, alpha)` — translucent navy HUD surface with a light inner border.
* `make_card(accent, radius)`, `make_glass_panel(alpha)`, `make_scrim(alpha, tint)`.

**Typography**
* `make_display()` — Baloo 2, used for every heading and numeric stat.
* `make_label()` / `wrap_label()` — Nunito, body and captions.
* `make_outlined()` — display text with outline for over-art headings.
* `make_eyebrow()` — 13px uppercase, `#8FA3C4`, section labels.

**Controls**
* `make_button(text, kind, size)` — kinds `orange` (primary), `blue`, `green`, `light`, `red`, `gold`; each has a 6–8px darker bottom lip plus pressed/hover/focus/disabled states.
* `make_medallion(glyph, accent, size)` — circular icon buttons (back, close, settings, hint) with a near-white accent guard so glyphs never disappear.
* `make_node_disc()` — level markers (locked/next/cleared) with a real disabled stylebox.
* `make_input()` — rounded white field, 88px min height, blue focus ring.
* `apply_slider_theme()` — rounded track, solid knob, generated knob texture.

**Feedback**
* `make_stat_chip()` (on-card), `make_stat_chip_dark()` (on-HUD), `make_chip()`, `make_pill(kind)`.
* `make_progress_bar(value, max, fill, height)` — rounded track and fill.
* `show_toast()` on every screen.

**Layout**
* `make_spacer_h/v`, `make_divider`, `make_sky_gradient`, `make_glow`, `build_page`.

Every control enforces `TOUCH_MIN = 88` / `TOUCH_COMFORT = 104` where it is the tap target.

---

## 4. Motion

Kept deliberately cheap for Android:

* Splash: brand/hero fade-and-rise, gold progress fill over 2.2s.
* Home / Welcome: looped hero bob, card entrance fade.
* World map: slow camera sway and pin pulse on the next mission; pin hover scale on desktop.
* Buttons: stylebox swap on press (no animation cost).
* Transition modal: 0.18s fade + 0.22s back-eased scale.
* Mastery: pulse on the next repairable piece.
* No per-frame shader work added beyond the existing water shader.

---

## 5. Gameplay preservation evidence

* All five suites re-run after the final change:
  * `flow_test` **34 / 34**
  * `m3_test` **146 / 146**
  * `m4_test` **163 / 163**
  * `nav_flow_test` **49 / 49**
  * `nav_stabilization_test` **120 / 120**
  * **Total 512 / 512, 0 failed.**
* Node-name contracts used by the tests are unchanged; the redesign only altered parents' styling and add-time ordering that the tests do not assert.
* No content JSON was edited in this phase; all question/answer/ending text is read from `Content`.
* Save keys and flags untouched; `SaveService` was not migrated.
* Two compile errors introduced during the rewrite were caught by the suites (`_stat_tile` missing return; `style_card` called with a Color) and fixed before any capture was accepted.

---

## 6. Known visual limitations (honest)

1. **Screenshot fidelity.** Captures are 960×540 images of the 1920×1080 canvas, i.e. a 2× downscale. Text below ~18px design size looks soft in the documents even though it is crisp at device resolution.
2. **World-map diorama.** The island is procedural low-poly with flat-shaded materials. Colour and lighting were corrected, but it remains a stylised diorama rather than a hand-painted environment.
3. **Character art.** Hero and survivor portraits are the approved project SVGs. They were not redrawn; the premium feel comes from composition, framing and surfaces around them.
4. **3D podium.** When no rigged GLB is installed the SubViewport shows the faint portrait fallback. The podium is not a substitute for a real character model.
5. **Emoji glyphs.** Bag/badge lock icons use the platform emoji font; rendering varies by device (verified on Windows only).
6. **Slider styling** relies on `HSlider` theme overrides; knob size is fixed rather than scaling with the font-size setting.
7. **No physical Android device was available** in this environment — see `ANDROID_UI_VALIDATION_REPORT.md` for exactly what that leaves unverified.
