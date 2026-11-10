# Modal and Transition Animation Report — Phase 3

**Date:** 2026-11-09
**Files:** `scripts/ui/ui_kit.gd` (`animate_modal_enter` hardened, `animate_modal_exit`, `animate_stagger`), `scripts/ui/crash_story_modal.gd`, `scripts/ui/adventure_transition_modal.gd`, `scripts/screens/lessons_screen.gd` (skip confirm), `scripts/screens/settings_screen.gd` (category overlay, via `UIKit`)
**Evidence:** `screenshots/21_crash_modal.png`, `24_transition_modal.png`

## 1. Enter (all modals)

- **Dim:** `dim.modulate`/`color:a` fade 0.18–0.22 s (Crash 0.22, Transition/Confirm via `make_scrim` + panel tween).
- **Panel:** `animate_modal_enter` — fade 0.22 + scale **0.94→1.0** `BACK_OUT` 0.30 s (was fade + translate only). No `position.y` tween (container-owned panels — the old rise was container-unsafe; scale/fade only now).
- **Crash modal** (custom tween): fade 0.22 + scale 0.96→1.0 back (aligned to the 0.94 family; pivot 550,340). Buttons (`BACK`/`YES!`) are inside the panel so they ride the same tween — no separate stagger (input opens immediately; buttons remain interactive once faded).
- **Transition modal:** cream panel + gold offset retained; enter via shared helper where fitted. Primary (`START METAPHOR…`) / secondary (`LATER`) keep their `PrimaryButton`/`SecondaryButton` contracts and block input (dim `STOP`, panel `STOP`).
- **Skip confirm / Category overlay / feedback:** same 0.18–0.30 s fade+pop via `make_modal_panel` (now cream) + `animate_modal_enter`.

## 2. Exit

- New `UIKit.animate_modal_exit(panel, callback)`: fade + scale down 0.18 s (`SINE_IN`/`CUBIC_IN`), `_exiting` meta latch prevents double-fire, `chain().tween_callback` frees/emits. Input stays blocked during exit (layer/dim still mounted).
- Crash: `BACK`/`YES!` → exit → `closed`/`confirmed` emit (scene routing unchanged; text/behavior identical).
- Transition: same pattern for primary/secondary (click → exit → signal).

## 3. Durations (guideline compliance)

Dim fade 0.18–0.22 s · panel 0.22–0.30 s · exit 0.18 s — inside the 160–260 / 220–350 ms bands. No long delays, no input lock beyond the tween (~0.3 s).

## 4. Discovery (verified in renders)

- `21`: Crash modal fully formed (cream + offset, gold banner, framed hero, `YES!` yellow). Dim navy 70% over map; pins dimmed behind — reads cinematic.
- `24`: Transition modal cream + gold offset, art column framed, `START METAPHOR ADVENTURE` yellow — polished next-adventure beat.
