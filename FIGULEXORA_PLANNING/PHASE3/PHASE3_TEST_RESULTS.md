# PHASE 3 — TEST RESULTS (Consolidated through M7)

**Honesty rule:** only executed checks are reported with evidence. Windows engine output ≠ Android device proof.

## Summary
| Suite / check | Result | Evidence |
|---|---:|---|
| M4 gameplay hardening (conformance matrix, engine edges, timers/scoring, save v2, **all 10 endings + once-only/routing**, group pass-and-play/no-farm, **all 95 via real PLAY/QuestionCard**) | **155 pass / 0 fail** (exit 0) | `tools/m4_test.gd` — `C:\Users\aivan\AppData\Local\Temp\opencode\m4_test.log`, `m4_reg2.log` |
| M3 systems/integration | **146 pass / 0 fail** (exit 0) | `tools/m3_test.gd` |
| M2 navigation regression (scene-swap safe) | **25 pass / 0 fail** (exit 0) | `tools/flow_test.gd` |
| Headless import/boot (post M5/M6) | pass, clean scripts | Godot 4.7.2 console |
| M3 screenshots (engine output) | 16/16 saved (`err=0`) | `PHASE3/screenshots/m3/` |
| M5 screenshots (engine output) | 16/16 saved (`err=0`) | `PHASE3/screenshots/m5/` |
| Android export (debug/testing signed) | **built** | `build/android/FIGULEXORA_v1.0.0_PILOT_android.apk` |
| APK valid zip (DEX + arm64 lib present) | **pass** | archive inspection |
| `apksigner verify --print-certs` | **pass** | debug signer (Godot) |
| APK package/version/SDK | `ph.educ.figulexora`, code 3, `1.0.0-pilot`, min 24, target 36 | `aapt dump badging` |
| APK SHA-256 | `90104F00311F0722646CB13A1FF828D88ACEF426D92F5B5044165BCD21D036B6` | `Get-FileHash` / release copy |

## Content conformance note (M4)
- Validated **95 questions / 10 sessions / 5 mastery**: counts, unique IDs, required fields, valid answers, every arrange solvable, timer matrix (MCQ 10s; typed/typed2/arrange 30s; mastery 10s), session mapping/routing, ending presence, manifest spot-checks. **Automated full 95 playthrough** via real `QuestionCard`/PLAY.
- **Not executed:** live **DOCX-binary row diff** in this environment (content treated as the authoritative ported JSON + manifest).

## Not run / unverified
- **Android-device-tested:** **no** (deferred to final pilot). No on-device render/touch/perf/safe-area/battery/background-resume validation. **No fabricated benchmarks.**
- Human visual review of screenshots (engine output only).
- Full manual touch end-to-end playthrough on device.
- Row-by-row DOCX-binary diff; broad real-world `typed2` phrasing; fine audio mix on device.
- Orientation: preset/project set landscape; manifest showed `screenOrientation=0x0` on inspected activity (also observed on v0.2.0) — **confirm on device**.

## Detail reports
- `M4_GAMEPLAY_HARDENING_REPORT.md`, `M3_TEST_RESULTS.md`, `M5_UI_UX_REPORT.md`, `M6_AUDIO_POLISH_REPORT.md`, `M7_QA_AND_PILOT_BUILD_REPORT.md`, `FINAL_M4_M7_IMPLEMENTATION_REPORT.md`.
