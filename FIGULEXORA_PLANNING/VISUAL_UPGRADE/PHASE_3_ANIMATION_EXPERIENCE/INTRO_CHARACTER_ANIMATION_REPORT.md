# Intro Character Animation Report — Phase 3

**Date:** 2026-11-09
**Files:** `scripts/ui/character_stage_3d.gd` (states), `scripts/ui/ui_kit.gd` (`make_stage_viewport`, `install_stage_in_frame`, `svg_*`), `scripts/screens/splash_screen.gd`, `scripts/screens/welcome_screen.gd`
**Evidence:** `screenshots/01_splash_reference.png`, `02_welcome_new.png`, `03_welcome_returning.png`

## 1. Rig inspected (prove-it-works first)

Probe-confirmed: aivan (and all 7 others) = 62-bone `CharacterArmature`, **no `AnimationPlayer`**, Z-up. No clips to use — procedural states on verified bones only. Head (eye blink) unsupported (no face bones) → head nod/tilt is the expression channel. All angles ≤1.35 rad via rest-basis world-swing conversion (no random rotations).

## 2. Splash (first impression)

- Gold frame (152 px) now hosts a **live 3D explorer** (`install_stage_in_frame(frame, SaveService.survivor() or "aivan", 152)`) instead of only static SVG: `set_spin(false)` (frontal, never turns away), `play_state("greeting")` (R-arm raise + hand wave + head nod, 2.4 s) over the existing breathing idle.
- SVG (`explorer_hero.svg`) remains visible if no rig (fallback path untouched).
- Panel pop (0.95→1.0 back) + brand back-ease + hero back-ease entrance retained.
- `OK!` pulses (1.045 breathing); pressing it triggers `svg_celebrate` pop (scale hops + slight tilt, container-safe) + 0.35 s reaction before `change_scene` — navigation contract (`_gui_input`, idempotent `_go_next`, 2.6 s auto-advance) unchanged.
- Render `01`: 3D figure on podium (green ring visible) inside gold frame, centered between brand and chips. Figure is small (152 px frame fits 540 px height) but clearly a posed character, not a vector clip-art — reads “alive” next to the static stickers.

## 3. Welcome

- Same live stage in the 188 px gold frame: `set_spin(false)`, `play_state("waving")` (1.8 s wave). Gold divider, chips, `CONTINUE` blue / `START` yellow (pulsing) unchanged.
- Renders `02` (new) and `03` (returning): figure waves in frame, chips read, both CTAs fully visible. The frame crop is identical to Phase 2 fit logic (icon 188 px, buttons 68 px) — no layout regression.

## 4. Framing & identity

- Character is framed entirely inside the gold icon frame (no overlap onto text/buttons): `make_stage_viewport` 512² transparent, camera (Y 1.18, Z 3.15, FOV 33°) reused from the shipped stage — same 1.72 m podium framing as Survivor preview.
- Proportions/orientation/identity preserved (same model, same podium, same materials); only pose changes. `TARGET_HEIGHT` untouched.
- Blink: N/A (documented). Hand/eye: arms + head nod carry it; fingers fringe-static (no finger animation — bones exist but deltas stay on arms/head for readability).

## 5. Interrupt/cleanup

- Stage tweens/procedural ticks live in `_process` on the `Node3D` — freed with the scene. Pulse/press latches are meta-guarded. `play_state` preempts instantly (e.g. OK! celebrate supersedes greeting).
