# Regression Test Report — Phase 4 (vs Phase 3 Baseline)

**Date:** 2026-11-09
**Baseline:** `flow_test 34`, `m3_test 146`, `m4_test 163`, `shot_runner 26 screens`, `rig_probe 8 models × 62 bones / 0 clips`, `anim_probe 9 states`.

## 1. Phase 4 runs (this phase, screenshots: `screenshots/01–26 --capture-phase4`)

| Suite | Command | Result | vs baseline |
| :--- | :--- | :--- | :--- |
| Headless load | `--headless --quit-after 10` | Clean, no script errors | = |
| `flow_test` | `res://tools/flow_test.tscn -- --flow-test` | **34/34 PASS** | = (no regressions) |
| `m3_test` | `res://tools/m3_test.tscn -- --m3-test` | **146/146 PASS** | = |
| `m4_test` | `res://tools/m4_test.tscn -- --m4-test` | **163/163 PASS** (all 95 through real `QuestionCard`) | = |
| `shot_runner --capture-phase4` | 26-screen sequence | **26/26 captured, err=0** | = (fresh dir) |
| `rig_probe` | 8 FBX | **8×62 bones, 0 `AnimationPlayer`** | = |
| `anim_probe` | 9 states + bogus + expiry | **9/9 map, bogus ignored, celebrate→idle (2.6 s), spin setters pass** | = |

**Phase 4 code delta:** `tools/shot_runner.gd` only (`OUT_PHASE4`, `--capture-phase4` flag, `_phase4_seq` branch reusing `_run_reference_sequence`). Zero gameplay/content/save/navigation edits. RIDs/ObjectDB exit spam is pre-existing harness noise (identical counts to Phase 3 logs, not a failure).

## 2. Investigation

No regressions found. No failures to investigate. No suppressions. `m4` 163/163 includes timer rules (MCQ 10 s, typed/arrange 30 s, mastery 10 s), scoring (+10/+25 first-try, 0 duplicate/retry/timeout, no deductions), save integrity (v3), 10 endings routing, group leaderboard, and full 95-answer playback.
