# Interaction and Animation Report — Phase 2

**Date:** 2026-11-09
**Principle:** Purposeful and short. Press/hover/modal feedback only — no blocking flair during timed questions. All tweens are non-blocking, skippable by nature (they finish in ≤0.5 s and never gate input).

## 1. Motion tokens (unchanged + extended)

| Token | Value | Role |
| :--- | :--- | :--- |
| `ANIM_FAST` | 0.14 s | Scene fade, quick lifts |
| `ANIM_NORMAL` | 0.22 s | Modal fade/rise baseline |
| `ANIM_SLOW` | 0.36 s | Hero intro |
| `ANIM_PULSE` | 1.1 s | `next` shimmer |
| Press | 0.06 s squash 0.94 + 0.12 s back-ease return | Every button family (was 0.96 — slightly stronger tactile) |
| Hover | 0.08 s to 1.03, 0.08 s back | **New** — every button family (was none) |
| Hero pulse | 0.85 s ×2 to 1.045, `TRANS_SINE` | Hero primaries only (`OK!`, `START ADVENTURE`, `YES!`, `VIEW SESSION ENDING`) |
| Modal | fade 0.22 + rise **26 px** (was 18) + scale **0.94→1.0** back 0.30 s | `animate_modal_enter` + Crash modal (already 0.96/back — aligned to 0.94/back) |
| Stagger | 0.07 s step, fade 0.3 s | `animate_stagger` for hero VBoxes (available; Splash uses explicit panel-pop instead) |

## 2. What animates where

| Element | Animation | Code |
| :--- | :--- | :--- |
| `OK!` (Splash), `START ADVENTURE` (Welcome), `YES!` (Crash), `VIEW SESSION ENDING` (Hub) | Pulse breathing 1.045 loop | `UIKit.add_pulse(btn)` — heroes call it after `make_button` |
| Every `make_button` / `make_medallion` / `make_plank_button` / `make_node_disc` / MCQ choice | Hover lift 1.03 + press squash 0.94 | `add_hover_lift` + `add_press_animation` (wired inside factories) |
| Splash panel | Pop: fade 0.35 + scale 0.95→1.0 back 0.5 s; brand 0.9→1.0 back, hero 0.92→1.0 back | `SplashScreen._play_intro` (pivot guarded for 0 size) |
| Welcome panel | Fade 0.35 s + hero rise 12 px | `welcome_screen.gd` (fade on self + hero tween — retained) |
| Crash modal | Dim fade 0.22 + panel fade/rise 20 + scale 0.96→1.0 back | `crash_story_modal.gd` (retained, scale now matches global 0.94 family) |
| Transition/confirm modals | Fade + rise 26 + scale 0.94→1.0 back | `UIKit.animate_modal_enter` (enhanced) |
| World map `next` pin, Mastery `next` card, Home explorer float | Scale pulse 1.06/±6% loops (retained) | Unchanged |
| Scene changes | Navy fade 0.14 s | `FigulexoraScreen.change_scene` (retained) |
| `build_page` content | Fade 0.14 s (retained; no slide — avoids scroll displacement) | `figulexora_screen.gd` |

## 3. Feedback details (states are visual, not just logic)

- **Hover:** 1.03 scale + brighter face (hover stylebox lightened/whitened in factories) + pointing-hand cursor. Cards/choices tint their rim to the accent (MCQ per-choice, mode cards, medallions).
- **Pressed:** 0.94 scale + darkened face + lip contraction (12→5 px buttons, 8→3 planks) + shadow shrink — reads as physical press even at 540 px.
- **Selected:** Survivor blue 4 px ring, MCQ jungle/red fill on answer reveal, mastery `next` modulate shimmer — all retained.
- **Disabled/locked:** grey face + `#9AA7BD` rim + grey text + `disabled=true` + toast/shake (World map `_shake_marker` retained). Pulse/hover guards return early on invalid instances.
- **Correct/wrong:** jungle/red fills + `play_correct`/`play_wrong` SFX (retained); no new particles/popups (audio is the juice channel).

## 4. Usability kept

- Touch floors unchanged (88/104 px, disc 108, slider 340×56, toggle 160×72). Primary buttons are 68–96 px tall on heroes (not oversized); dock 80–88 px; compact 76 px.
- Text sizes unchanged for body (20–34 px); titles 34–76 px display with shadows (readable at 960×540).
- No new scrolling introduced; splash/welcome fit without scroll (chips counted in the fit budget — fixed by icon 268→152/188 px, buttons 96→68–76 px).
- Rapid scene changes: tweens are per-Control and die with the scene; `add_press_animation` guards `is_instance_valid`.

## 5. What to verify on device (not in this harness)

- Pulse on actual hardware (60 fps loop is trivial; no shader cost).
- Hover lift is mouse-only — touch devices get press squash (correct).
- Modal scale pivot on 7" tablets (pivot uses `size*0.5` with fallback).
