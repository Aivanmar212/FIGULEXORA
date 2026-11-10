# PILOT TEST VALIDATION CHECKLIST — FIGULEXORA

**Date:** 2026-11-08  
**Build under test:** Current `D:\FIGURIXORA` codebase (package `ph.educ.figulexora`, v1.0.0-pilot; confirm APK matches if using `FIGULEXORA_RELEASES/FIGULEXORA_v1.0.0_PILOT_android.apk`).  
**Baseline:** Automated 425/425 reported preserved (no code changes in this audit).  
**Rule:** Do **not** fabricate results. Mark each item `PASS / FAIL / BLOCKED / N/A / NOT RUN` with tester, device, date, and evidence.

## Legend
- **[A]** Automated / can be run in CI or headless (Godot test harness).
- **[D]** Requires **physical Android device**.
- **[H]** Requires **human observation** (visual, educational judgment, usability).

---

## 1. Pre-pilot setup
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 1.1 | Correct build installed | [D][H] | Install target APK/build; confirm app name FIGULEXORA, version, icon launches. |  |  |
| 1.2 | Clean install test path | [D] | Uninstall or clear data (test device only); verify fresh start. |  |  |
| 1.3 | Upgrade/returning path (if applicable) | [D] | Install over prior test data only if planned; verify no unintended loss. **Never modify production player saves.** |  |  |
| 1.4 | Automated regression baseline | [A] | Run `flow_test`, `m3_test`, `m4_test`, `nav_flow_test`, `nav_stabilization_test` with QA profile isolation. Expect 425/425, 0 failures. |  |  |

## 2. Android device and layout
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 2.1 | Device matrix | [D] | Test on ≥2 Android devices/OS versions if possible (record model, Android, resolution, DPI). |  |  |
| 2.2 | Landscape orientation | [D][H] | App displays in landscape; no forced portrait breaks. |  |  |
| 2.3 | Screen scaling/safe areas | [D][H] | No clipping at notches/rounded corners/gesture bars; UI within safe margins. |  |  |
| 2.4 | Text readability | [H] | Body, questions, choices, buttons readable at default and Settings font sizes (if applicable). |  |  |
| 2.5 | Touch target size | [D][H] | Buttons, markers, choices, drag/tap targets easy to hit. |  |  |
| 2.6 | Performance | [D][H] | Acceptable load times; no sustained freezing; world/map/3D scenes usable. |  |  |
| 2.7 | Audio (if enabled) | [D][H] | SFX/music/volume behave per Settings; no crashes when toggled. |  |  |

## 3. Core navigation and flow
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 3.1 | Splash → entry | [A][D] | Fresh launch reaches splash then name/home as designed. |  |  |
| 3.2 | Home actions | [D] | SOLO, GROUP, How to Play, My Badges, My Progress, Explorer Bag, Settings all open correctly. |  |  |
| 3.3 | Back navigation | [A][D] | Back/close returns to expected context (hub/map/home) without dead ends. |  |  |
| 3.4 | World map routing | [A][D] | Crash/SIMILE/METAPHOR/PERSONIFICATION/MASTERY/HOME markers route correctly; locked markers show appropriate feedback. |  |  |
| 3.5 | Mission/session hub flow | [A][D] | LEARN/EXPLORE/SIMULATE open; PLAY locked until LEARN+EXPLORE complete (non-mastery). |  |  |
| 3.6 | Completion bridges | [D][H] | Session/mission endings lead to correct next step (simile→metaphor→personification→mastery→finale). |  |  |

## 4. Solo and Group
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 4.1 | Solo: select survivor, name, proceed | [A][D] | 1 survivor selected; name saved; flow continues. |  |  |
| 4.2 | Group: select 2–4 survivors | [A][D] | Cannot start with <2; cannot select >4; can start with 2–4. |  |  |
| 4.3 | Group naming | [D] | Each player prompted/named; names persist in session context. |  |  |
| 4.4 | Pass-and-play / turn indicator | [D][H] | Active player/turn shown where implemented; handoff clear. |  |  |
| 4.5 | Scoring/progress attribution | [D][H] | Points/progress behave as designed for solo/group (verify no unintended sharing bugs). |  |  |

## 5. Save / resume
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 5.1 | Settings persistence | [A][D] | Change sound/volume/theme/font; restart app; settings retained. |  |  |
| 5.2 | Progress persistence | [A][D] | Complete part of a session/mission; restart; progress retained. |  |  |
| 5.3 | Intro/lesson resume | [D] | If intro mid-way, resume behaves reasonably (or restarts per design). |  |  |
| 5.4 | Interrupted session | [D] | Background/close app during PLAY or navigation; reopen; state is recoverable/not corrupted. |  |  |
| 5.5 | No production save tampering | [A] | Test runs use QA profile isolation (`--qa-fresh-profile --qa-fresh-reset`). **Do not run destructive diagnostics against production saves.** |  |  |

## 6. Lesson progression and educational flow
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 6.1 | LEARN content displays | [A][D][H] | Briefing/lesson/examples/reminder render; text readable; NEXT works. |  |  |
| 6.2 | EXPLORE completes and marks progress | [A][D] | Complete required interactions; EXPLORE marked done; PLAY eligibility updates. |  |  |
| 6.3 | SIMULATE behavior | [A][D][H] | Untimed; no points; no mission progress. **Known discrepancy (CLR-002):** DOCX specifies 5 random questions; app currently shows 10. Verify current behavior and record. |  |  |
| 6.4 | PLAY gating | [A][D] | Cannot enter PLAY before LEARN+EXPLORE (non-mastery). |  |  |
| 6.5 | PLAY progression | [A][D] | 10 challenges per S1–S9, 5 for mastery (or as implemented); completion advances session/mission. |  |  |
| 6.6 | Mastery flow | [A][D] | 5 mastery levels; completion triggers finale/ending path. |  |  |

## 7. SIMULATE and PLAY mechanics
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 7.1 | Question types | [A][D] | MCQ, typed, typed2, arrange all function (selection, input, drag/arrange, submit). |  |  |
| 7.2 | Timers | [A][D] | PLAY timers run (MCQ/mastery 10s; typed/typed2/arrange 30s per current rules); timeout handled. |  |  |
| 7.3 | Correct/incorrect feedback | [D][H] | Clear feedback, explanations/hints appear appropriately. |  |  |
| 7.4 | Attempts/hearts (current behavior) | [A][D] | **Current:** 3 attempts/question, 3 hearts/session, 3rd wrong reveals answer and consumes heart, game over at 0. **CLR-001 unresolved** — record actual behavior; do not treat as final until client decides. |  |  |
| 7.5 | Scoring | [A][D] | First-try awards points as designed; replay does not farm points. |  |  |
| 7.6 | SIMULATE end action | [D][H] | “Finish practice” returns/stays as implemented (DOCX mentions “Go to PLAY” in sample; app currently routes to hub context — note). |  |  |

## 8. Educational content accuracy
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 8.1 | Spot-check questions vs DOCX | [H] | Sample questions across all figures/sessions: prompt, choices, correct answer, explanation match DOCX intent. (V2 found no confirmed mismatches; residual hint/arrange-tile/prose verification remains.) |  |  |
| 8.2 | simile_03, simile_20 | [H] | Confirm in-app: simile_03 = “Which sentence contains a simile?” answer “The clouds are like cotton.”; simile_20 = trees/dancers typed2. |  |  |
| 8.3 | Mastery L4/L2 | [H] | Confirm L4 is Personification MCQ per current sample-aligned implementation; L2 answer is correct sentence (not “A. mirror”). **CLR-003 pending client confirmation.** |  |  |
| 8.4 | No unintended content edits | [A][H] | Content changes only if separately authorized; this audit made none. |  |  |

## 9. Visual consistency (human review required)
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 9.1 | Theme consistency | [H] | Screens share consistent styling; no broken/misaligned layouts. |  |  |
| 9.2 | PDF comparison captures | [H] | Capture screenshots per `VISUAL_VALIDATION_PREPARATION_CHECKLIST.md`; compare to `pdf_pages/page_01-08.png`. **Do not mark parity PASS without visual comparison.** |  |  |
| 9.3 | Client visual direction | [H] | Record gaps vs PDF Blue/Yellow Y2K (CLR-005 pending decision). |  |  |

## 10. Error handling and robustness
| # | Check | Type | Steps / Expected | Result | Evidence |
|---|---|---|---|---|---|
| 10.1 | Invalid/empty name input | [D] | Validation prevents bad input; clear message. |  |  |
| 10.2 | Rapid taps/double submits | [D] | No duplicate progression, crashes, or stuck states. |  |  |
| 10.3 | Locked content access | [A][D] | Locked missions/PLAY show feedback; no bypass. |  |  |
| 10.4 | Missing/slow asset load | [D][H] | No crash; acceptable fallback/loading behavior. |  |  |
| 10.5 | Recovery after failure | [D] | After wrong answers/game-over path, user can continue appropriately. |  |  |

## 11. Pilot sign-off
| Field | Value |
|---|---|
| Tester(s) |  |
| Device(s) / Android versions |  |
| Build/APK hash or version |  |
| Date(s) |  |
| Automated baseline result | 425/425 PASS / other: ____ |
| Critical defects found |  |
| CLR decisions applied? | 001__/002__/003__/004__/005__/006__/007__ |
| Recommendation | Proceed / Fix required / Client decision required |