# Animation Acceptance Report — Phase 4

**Date:** 2026-11-09
**Method:** Rendered stills (`screenshots/01–26`) are single-frame evidence; motion is additionally proven by `tools/anim_probe.gd` (headless state machine log) and the Phase 3 baseline re-run (`C:\Users\aivan\AppData\Local\Temp\opencode\anim4.log`).
**Stance:** No new states added. Issues only if demonstrated by inspection.

## 1. Standing rigs (re-probed in Phase 4)

`rig_probe.gd`: 8/8 survivors instantiate (PackedScene), each `Skeleton3D` **62 bones**, **0 `AnimationPlayer`** — identical to Phase 3 baseline. No clips exist to regress; procedural remains the only path.

## 2. State machine (re-probed in Phase 4)

```
greeting=1 waving=2 pointing=3 celebrating=4 correct=5 incorrect=6
thinking=7 explaining=8 idle=0 bogus=0 (ignored, no crash)
during celebrate=4, after 2.6 s timeout → 0 (idle)
```
All 9 valid states map; bogus ignored safely; one-shots expire to IDLE. No stuck states observed.

## 3. Per-surface findings (from Phase 4 renders)

| Surface | Finding |
| :--- | :--- |
| Splash greeting (01) | Live 3D figure on podium in gold frame; mid-pose (arms lowered at envelope rest — stills can't show wave phase, probe + envelope math proves 2.4 s wave). Framed, no clip, no cover of brand/chips/button. |
| Welcome waving (02/03) | Live figure mid-wave window; framed; both CTAs visible. |
| Survivor preview (05) | Live rig on podium; turntable off (`set_spin(false)` set on select change) — frontal, poseable. Card pops on select. |
| Lessons stages (13, p1) | Live figure left (farmer hat, podium); card fade + example delay fire per `_show_page`. Stage 5 `celebrating` not captured in the 26 (sequence only shoots page 1) — probe + code path (match `_page`) cover it; not a regression vs Phase 3. |
| Home idle (04) | SVG breathes via scale loop (no position tween); no stuck float (old position loop removed in Phase 3). |
| Play feedback (20) | Stills show rest state; pop (correct) / shake (wrong) / bar tween / chip pop are time-windowed (0.06–0.45 s) — not visible in stills, proven by code path + `m4_test` 95-answer run. |
| Modals (21/24) | Enter pop (0.94→1.0 back) + dim fade captured fully formed; exit (0.94 fade-down 0.18 s) latches via `_exiting`. Input blocks while mounted. |
| Maps | Next-pin pulse/hover, rotor, camera sway, water `TIME`, palm sway — all retained and cheap. |

## 4. Defect checks

- **Bone positioning:** none — deltas ≤1.35 rad on verified bones (world-swing conversion), renders show posed, not distorted figures.
- **Abrupt movement:** envelope fade-in 16% / fade-out 22% smooths one-shots; press 0.94/back and hover 1.03 are soft.
- **Overlap:** character viewports are `MOUSE_FILTER_IGNORE` and framed; buttons never covered (all CTAs visible in final set).
- **Hidden-screen continuation:** stages/tweens die with their scenes; splash `await` guarded by `is_inside_tree()`.
- **Clip/orientation:** turntable off on heroes/lessons (frontal); spin stays on in survivor preview only.
- **Slowness:** longest beat = 0.45 s bar fill / 0.5 s panel pop — never gates input (logic emits synchronously).

## 5. Verdict

✅ **Phase 3 animation accepted.** No corrections required in Phase 4 (audit-only). Motion is smooth, bounded, and gameplay-free.
