# Mini-Lesson Animation Report — Phase 3

**Date:** 2026-11-09
**File:** `scripts/screens/lessons_screen.gd` (6 stages, educational content/flow untouched)
**Evidence:** `screenshots/13_lessons.png` (stage 1 render) + state probe (`tools/anim_probe.gd`)

## 1. Sequence preserved (do-not-modify honored)

`PAGES[0..5]` (ARE YOU READY? → BEGIN THE JOURNEY → SIMILE → METAPHOR → PERSONIFICATION → READY FOR THE ADVENTURE?), `NEXT`/`SKIP`/`YES`/`START` buttons, SKIP-confirm, `PageIndicator`, `Dot0..5`, `intro_seen` semantics (only final START or confirmed SKIP), crash-story separation — **all byte-identical**. Animations are additive visual overlays.

## 2. Character ("The explorer teaches")

- Left column replaced the static `_explorer` `TextureRect` stack with a **live 3D viewport** (`make_stage_viewport`, 280×430, `set_spin(false)` frontal) beside the untouched SVG (hidden when rig exists; `visible=false`, kept for fallback/first-frame paint).
- Stage mapping in `_show_page` (every page load, so back/next both animate):
  - **Stage 0 (ARE YOU READY?):** `greeting` — welcoming wave at the open.
  - **Stage 1 (BEGIN THE JOURNEY):** `waving`.
  - **Stages 2–4 (SIMILE/METAPHOR/PERSONIFICATION):** `pointing` — extended R arm toward the example box while the definition shows.
  - **Stage 5 (READY FOR THE ADVENTURE?):** `celebrating` — arms-up + hops + progress completion.
- Render `13`: farmer-hat survivor on white/green podium at stage 1 ("ARE YOU READY?") — clearly a posed 3D figure, framed fully, not covering the card.

## 3. Card, example, progress motion

- `_panel` fade-in 0.30 s `SINE_OUT` on every `_show_page` (modulate-only — container-safe; no position slide).
- `_example_box` delayed fade-in (0.18 s interval, 0.28 s) when text exists (stages 2–4) — the worked example ("Her smile is like the sun." etc.) appears after the definition, sequencing teaching beats without altering copy.
- `_progress` dots re-styled per page (existing `_dot_style`); active gold — fill timing is instant (dot logic), character celebration carries the completion feel on stage 5.
- SVG fallback path (`_explorer.visible==true` when no rig) gets `svg_point` tilt+scale per page.

## 4. What intentionally did not change

- No lesson copy, kicker/title/body/example/remember text, fonts, or button labels touched.
- No auto-advance timing added; NEXT remains manual (pedagogy unchanged).
- `intro_lesson_page` persistence still writes page index only (no animation state).
