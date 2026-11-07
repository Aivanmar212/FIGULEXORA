# M7 — Full QA & Pilot Build Report

**Date:** 2026-11-08  
**Build:** `FIGULEXORA_v1.0.0_PILOT_android.apk` (debug/testing signed, Godot debug keystore; **no production keystore**)  
**Path:** `FIGULEXORA_RELEASES/FIGULEXORA_v1.0.0_PILOT_android.apk`  
**SHA-256:** `90104F00311F0722646CB13A1FF828D88ACEF426D92F5B5044165BCD21D036B6`  
**Size:** 30,730,656 bytes

## A. Functional / automated (Windows/headless)
| Suite | Result | Evidence |
|---|---:|---|
| M4 gameplay hardening (content conformance matrix, engine edges, timers/scoring, save v2, all 10 endings + once-only/routing, group pass-and-play/no-farm, **all 95 via real PLAY/QuestionCard**) | **155 pass / 0 fail** | `tools/m4_test.gd`, logs `m4_test.log`/`m4_reg2.log` |
| M3 systems/integration | **146 pass / 0 fail** | `tools/m3_test.gd` |
| M2 navigation regression | **25 pass / 0 fail** | `tools/flow_test.gd` |
| Headless import/boot | pass (clean scripts) | Godot 4.7.2 console |

**Content note:** validated against ported JSON + manifest matrix (95 records). **Live DOCX-binary row diff not executed** in this environment.

## B. Visual QA (Windows engine output)
- M3 screenshots: `PHASE3/screenshots/m3/` (16). M5 screenshots: `PHASE3/screenshots/m5/` (16). Engine-captured; **human pixel review not performed** in this environment. Layout regressions not claimed absent.

## C. Technical / APK verification
| Check | Result |
|---|---|
| APK exists & valid zip (DEX present) | **pass** |
| `apksigner verify --print-certs` | **pass** (debug signer: Godot/Stichting Godot) |
| Package / version | `ph.educ.figulexora`, versionCode **3**, versionName **1.0.0-pilot** |
| SDK | minSdk **24**, targetSdk **36** |
| ABI | **arm64-v8a** lib present (zip check). `aapt badging` native-code line not captured in filtered output; arm64 confirmed by archive contents. |
| Orientation | project/preset set to **landscape**; manifest dump showed `android:screenOrientation=0x0` on the inspected activity (same observation as v0.2.0). **On-device landscape behavior unverified this session** — confirm in pilot. |
| Old releases | v0.1.0, v0.2.0 **preserved** (not overwritten) |

## D. Android optimization / device (NOT executed)
- **Android-device-tested:** **no** (explicitly deferred to final pilot by project decision). No on-device FPS/memory/battery/touch/safe-area/background-resume measurements. **No fabricated benchmarks.**

## E. Overall status (per required labels)
| Area | Status |
|---|---|
| Implemented | M3 core + M4 hardening + M5 UI/UX/navigation polish + M6 audio wiring/original loops + M7 build/QA artifacts |
| Automated-tested | **Yes** (155+146+25) |
| Windows-tested | **Yes** (headless logic, engine runs/captures) |
| Android-built | **Yes** — `v1.0.0-pilot` APK built, signed (debug), verified |
| Android-device-tested | **No — pending pilot** |
| Pending verification | Device render/touch/perf/safe-area/orientation behavior, live DOCX-binary diff, human screenshot review, full manual touch playthrough, per-variant typed2 phrasing in the wild, fine audio mix on device, full Blender/GLB realistic-asset production pass |

## F. Pilot readiness
The build is **prepared for pilot testing** with the known limits above. **Do not treat as fully pilot-validated** until device testing closes critical items (install/launch, landscape/touch usability, stability, save/resume, core learning flow). Critical known issues are tracked in `M3_KNOWN_ISSUES.md` and this report.
