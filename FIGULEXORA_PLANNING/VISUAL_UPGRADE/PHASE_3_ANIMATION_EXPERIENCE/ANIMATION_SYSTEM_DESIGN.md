# Animation System Design — Phase 3

**Date:** 2026-11-09
**Owner:** `scripts/ui/character_stage_3d.gd` (3D procedural states) + `scripts/ui/ui_kit.gd` (`make_stage_viewport`, `install_stage_in_frame`, `bind_svg_idle`, `svg_wave/celebrate/react/point`, `animate_modal_enter/exit`, `animate_stagger`, press/hover/pulse) + `scripts/world/diorama.gd` (sway) + `scripts/ui/question_card.gd` / `scripts/screens/play_screen.gd` (feedback)

## 1. Architecture (why procedural, honestly)

No clips exist (probe-verified, 0/8 `AnimationPlayer`s), so Godot `AnimationTree/StateMachine` with clip tracks has nothing to play. The system is:

- **Base:** existing procedural idle (breathing/weight/head/sway, turntable) in `_process`.
- **Overlay:** `play_state(name)` state envelope (fade-in 16%, hold, fade-out 22%) adding small euler deltas to the idle poses each frame. Deterministic (`sin(t·k)`), gameplay-free, auto-returns to idle.
- **2D fallback:** `svg_*` tweens (scale/rotation/modulate only) for SVG-only screens. Never touches layout positions.
- **UI:** `UIKit` tween helpers (press 0.94, hover 1.03, modal 0.94→1.0 back, exit 0.94 fade, stagger 0.07 s, pulse 1.045).

State API: `stage.play_state("greeting"|"waving"|"pointing"|"celebrating"|"correct"|"incorrect"|"thinking"|"explaining"|"idle")`, `stage.set_spin(bool)`, `stage.current_state()`, `stage.has_rig()`. Bogus names are ignored.

## 2. States (all rig-supported, all verified in `tools/anim_probe.gd`)

| State | Duration | Bones moved (safe small deltas) | Read |
| :--- | :--- | :--- | :--- |
| IDLE | ∞ (base) | Chest/Torso/Hips/Abdomen/Neck/Head/Arms (existing) | breathing, sway, look-around |
| GREETING (2.4 s) | UpperArm.R Z −1.05 + LowerArm.R wave sin·7·0.28 + Head X 0.06 | raise + wave hello |
| WAVING (1.8 s) | same without head | friendly wave |
| POINTING (2.0 s) | UpperArm.R X −1.35 + LowerArm.R −0.05 + Chest/Head X 0.05 | extend toward lesson/illustration |
| CELEBRATING (2.6 s) | Both UpperArms Z ±1.25 + Lowers −0.30 + Head −0.08 + **hop** `|sin(t·6)|·0.05` on `_proxy` | arms-up cheer + hops |
| CORRECT (1.4 s) | Arms Z ±0.45 + Head nod sin·5·0.07 | confirming nod |
| INCORRECT (1.4 s) | Head Y sin·4·0.16 + Arms X 0.08 | gentle shake (never punitive) |
| THINKING (2.2 s) | UpperArm.R X −0.55/Z −0.45 + LowerArm −0.75 + Head tilt | chin-hand/tilt |
| EXPLAINING (2.4 s) | Alternating arms sin·1.6 ±0.45/0.55 + Head sway | teaching emphasis |
| TRANSITION | → IDLE (alias) | return home |

Arm angles stay ≤1.35 rad (≤77°) — no hyperextension, no random rotations (same world-swing rest conversion as the pre-existing relax pose).

## 3. Durations & easing (guideline compliance)

| Class | Duration | Easing |
| :--- | :--- | :--- |
| Button press | 0.06 + 0.12 (total ~0.18 s) | `BACK_OUT` return |
| Hover lift | 0.08 s | `SINE_OUT` |
| Modal enter | 0.30 s scale + 0.22 s fade | `BACK_OUT` + `SINE_OUT` |
| Modal exit | 0.18 s fade+scale down | `SINE_IN` + `CUBIC_IN` |
| Panel pop (splash) | 0.50 s | `BACK_OUT` |
| Hero pulse | 0.85 s ×2 loop | `SINE_IN_OUT` |
| Character one-shots | 1.4–2.6 s incl. 0.16/0.22 envelopes | relative `sin` (deterministic) |
| Character idle | continuous | none (looping `sin`) |
| Screen fade | 0.14 s | `SINE` |
| Progress fill | 0.45 s | `CUBIC_OUT` |
| Element stagger | 0.07 s step, 0.3 s fade | `SINE_OUT` |

## 4. Containers rule

Tween **only** `modulate`, `scale`, `rotation` on layout-owned `Control`s; `position` only on manually anchored nodes (stage pivots, map markers, hero globes). `animate_modal_enter` no longer tweens `position` (was container-unsafe); lesson card uses modulate-only fade. Progress uses `value` (not position). Dots pop via scale, not movement.

## 5. Interruption & cleanup

- `play_state()` resets `_state_t/_weight` instantly — new state preempts cleanly.
- One-shots self-expire to IDLE (probe-verified: celebrate → idle after 2.6 s).
- Tweens die with their `Control`/`Node3D` (scene exit frees them); `add_press_animation` guards `is_instance_valid`; hover/pulse use `has_meta` one-shot latches.
- `set_process` on diorama gated by `orbit` (map/diormama never ticks when free'd).

## 6. Reduced-motion / performance

No system reduce-motion flag ships; all amplitudes are small and durations short so the game passes as-is. Perf: no per-frame allocation (static delta dicts, cached `Quaternion` sin math), ≤3 `SubViewport`s (Splash, Welcome, Lessons/Survivor one at a time), rotor/orbit already ship. See `ANDROID_PERFORMANCE_REPORT.md`.
