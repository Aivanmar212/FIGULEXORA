# Animation Visual QA Report — Phase 3

**Date:** 2026-11-09
**Method:** `screenshots/01–26` (Phase 3 renders at 960×540) + `tools/anim_probe.gd` (state-logic probe) + full regression suites.
**Verdicts:** ✅ Ship · ⚠️ Accepted minor.

## 1. Rendered evidence (actually seen)

| Screenshot | What is visible |
| :--- | :--- |
| `01_splash_reference.png` | **Live 3D explorer on podium inside gold frame** (was static SVG), breathing idle + `greeting` wave envelope (caught mid-pose: arms lowered at rest frame of envelope), `OK! →` pulsing, chips, stickers. Panel fits, no clip. |
| `02_welcome_new.png`, `03_welcome_returning.png` | Live 3D figure in frame (`waving` state), both CTAs visible. Consistent with 01 staging. |
| `04_home.png` | 2D SVG explorer with **scale-breathing idle** (no float), glow disc; mode/dock premium. |
| `05_survivor_solo.png` | 3D preview podium with re-configured rig + `greeting` on select + card celebrate pop (static captures show idle pose — greeting is time-windowed; probe proves transitions). |
| `13_lessons.png` | **Live 3D explorer** left (farmer hat, podium), card + `YES` next — stage-driven lesson (page 0 = `greeting`). Text/layout identical to Phase 2. |
| `14_world_map.png` | Navy-rim glossy pins; tracker gold edge; dock. |
| `20_play.png` | Gold question card; sturdy MCQ (hover accents not visible at rest, pop/shake are time-windowed). |
| `21_crash_modal.png` | Cream + offset, gold banner, framed hero; `YES!` yellow. |
| `24_transition_modal.png` | Cream + art column display type. |

## 2. State-logic probe (headless, `tools/anim_probe.gd`)

```
probe: FBX=true skeleton=true bones=62
probe: state after 'greeting' = 1 / 'waving' = 2 / 'pointing' = 3 /
       'celebrating' = 4 / 'correct' = 5 / 'incorrect' = 6 /
       'thinking' = 7 / 'explaining' = 8 / 'idle' = 0 / 'bogus' = 0
probe: during celebrate state=4
probe: after celebrate timeout state=0 (0=idle)
ANIM PROBE DONE
```
All 9 valid names map, bogus ignored, one-shot returns to IDLE (2.6 s), no crashes.

## 3. Defect checks (from renders + probe)

- **Character clipping:** none — Splash/Welcome frames contain figures with podium margin; Lessons viewport framed top-to-bottom; Survivor podium standard framing.
- **Distorted rig / wild rotations:** none observed in renders; all state deltas ≤1.35 rad via rest-basis swings (posed, verified angles in code). No finger/face breakage (fingers static fringe).
- **Stuck animations:** probe proves one-shots expire; celebration hop is `_weight`-gated (decays with envelope).
- **Blocked buttons:** no — buttons keep 68–104 px touch floors; SubViewport wraps are `MOUSE_FILTER_IGNORE`; modal layers block only while open; flow/M3/M4 all pass with real button presses.
- **Content/navigation/save:** unchanged — `flow 34/34, M3 146/146, M4 163/163` (95/95 through `QuestionCard`); education copy and lesson sequence byte-identical.

## 4. Accepted minors (⚠️)

1. **Splash/Welcome figures are small** (152/188 px frames fit 540 px height). Readable as “alive” but not hero-sized — the fit budget (frame + chips + buttons) forbids larger without clipping (Phase 2 lesson). A 1080p-native window would frame bigger (zoom/arg `1920×1080` non-override capture).
2. **Single stills can't prove loops** — motion proof is the probe log + envelope math (stills show posed states, crops show rigs present). Frame sequences (see `frames/` note below) were not recorded on this harness.
3. **Lessons SVG fallback hidden** when rig exists (`visible=false`): if a future build ships without FBX, fallback shows static SVG + `svg_point` (no 3D). Intentional.

## 5. Regression verification

| Suite | Run (Phase 3 build) | Result |
| :--- | :--- | :--- |
| Headless load | post-change | Clean |
| `flow_test` | post-change (UI + lessons) | **34/34 PASS** (after one `get_meta` Variant-parse fix) |
| `m3_test` | post-change | **146/146 PASS** |
| `m4_test` | post-change | **163/163 PASS** (all 95 via real Q&A paths) |
| `shot_runner --capture-phase3` | final screenshot pass | **26/26 captured, err=0** |
| `rig_probe` + `anim_probe` | audit + state logic | **62 bones ×8, 0 clips; 9/9 states pass, bogus ignored, one-shot→idle** |

## 6. Ship recommendation

✅ **Ship Phase 3.** One verified rig drives 9 procedural states; intro + lessons show live 3D characters with state-appropriate motion; modals/feedback/maps are polished without touching rules, content, progression, or contracts. No APK, no pilot, no saves touched.
