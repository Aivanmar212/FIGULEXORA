# VISUAL_REGRESSION_REPORT

**Date:** 2026-11-08  
**Environment:** `C:\Godot\Godot_v4.7.2-stable_win64_console.exe`, `--headless --path D:\FIGURIXORA`, QA isolation `--qa-fresh-profile --qa-fresh-reset`.  
**Production saves:** **Not modified.**

## Automated suites (post visual-polish changes)
| Suite | Command arg | Checks | Failed | Summary line |
|---|---|---:|---:|---|
| `flow_test` | `--flow-test` | 34 | 0 | `FLOW TEST SUMMARY: 34 checks, 0 failed` |
| `m3_test` | `--m3-test` | 146 | 0 | `M3 SUMMARY: 146 checks, 0 failed` |
| `m4_test` | `--m4-test` | 163 | 0 | `M4 SUMMARY: 163 checks, 0 failed` |
| `nav_flow_test` | `--nav-flow-test` | 25 | 0 | `NAV FLOW SUMMARY: 25 checks, 0 failed` |
| `nav_stabilization_test` | `--nav-stabilization-test` | 65 | 0 | `NAV STAB SUMMARY: 65 checks, 0 failed` |
| **TOTAL** |  | **433** | **0** | **All passed (exit 0 observed in run)** |

## Visual capture regression check
- `--capture-current-app` (GUI, non-headless) completed: **31/31 screenshots saved, `err=0`** to `current_app_screens/`. Confirms major scenes load under QA setups after changes.

## Functional areas preserved (by existing automated coverage + unchanged gameplay logic)
- Navigation/flow contracts covered by flow/nav suites (per prior harness design).
- Content/save/session/mastery/SIMULATE/PLAY rules covered by m3/m4 suites (including DOCX SIMULATE 5-question behavior added previously).
- Splash `OkButton`/routing, survivor contracts, settings/save logic, How to Play content — no test failures introduced.

## Not verified (requires human/device)
- Pixel-level visual correctness vs client PDF.
- Android portrait layout/touch/keyboard/safe-area/performance on physical devices.
- Every interactive hover/pressed/disabled state and in-play feedback overlay appearance.

## Result
**PASS (automated baseline maintained: 433/433).** Visual parity remains **not visually verified** and requires human review.