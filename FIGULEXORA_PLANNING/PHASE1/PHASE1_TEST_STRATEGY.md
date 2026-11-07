# PHASE 1 — TEST STRATEGY

Binding: **all results reported as executed / not executed; nothing is "verified" without a run log.** TAGORA_dev's self-reported results are inputs, not evidence.

---

## 1. Harness inventory (port, adapt, extend)

| Suite | File (port from TAGORA_dev) | Checks | Port action |
|-------|------------------------------|--------|-------------|
| Compile check | `tools/compile_check_scene.gd(.tscn)` | 86 scripts compile clean | adapt paths; assert new FIGULEXORA script count |
| Reliability | `reliability_test` | 27 (back-taps, retry-unlimited, no-heart) | adapt to FIGULEXORA ids |
| Boot/navigation | `boot_test` | 79 (fresh/returning/save handling/auth) | adapt save paths (`user://figulexora_test.cfg`) |
| Session flow | `session_flow_test` | 33 (hub→LEARN→…→COMPLETE→HOME) | adapt to `figulexora` namespace |
| Save guard | `save_guard.gd` | snapshot/restore real save | adapt; real save is TAGORA's — treat as read-only relic, never touch |
| **NEW** Session endings | `session_ending_test` | 10 endings route correctly; badges granted (S6/S9); S10 → completion → FINISH → Home | new |
| **NEW** Timer | `timer_test` | countdown decrements; expiry ⇒ wrong-answer flow; SIMULATE shows no timer | new |
| **NEW** Landscape | `landscape_smoke_test` | viewport 1920×1080; aspect expand; rotation keeps landscape; safe margins respected | new |
| **NEW** Content diff | `content_diff.py` (python, CI) | 95 items verbatim-vs-DOCX per PHASE1-02 §6; exits 0 at freeze | new |
| **NEW** Save migration | `save_migration_test` | v1 saves (synthetic fixtures) migrate to v2 without loss | new |
| E2E scripted run | `e2e_solo_run.gd` | one full playthrough S01→S26 with save asserts | new |

## 2. Test pyramid & schedule
| Phase | Suites that must exist & pass |
|-------|-------------------------------|
| 1 | none can run (no project yet) — this strategy approved instead |
| 2 | `landscape_smoke_test`, compile check; manual device PoC |
| 3 | compile, boot, session_flow, session_ending, timer, reliability |
| 4 | all above + `content_diff` at freeze + unit tests (pool draw, stars, isolation) |
| 5 | asset load test (no missing/texture errors in headless boot) |
| 6 | `e2e_solo_run` + group pass-and-play manual run |
| 7 | device matrix, soak (30 min), migration-from-fixture |
| 8 | release-build smoke; checksum verification |

## 3. Device matrix (Phase 7)
| Device | Android | RAM | GPU | Purpose |
|--------|---------|-----|-----|---------|
| Low-end phone (~2016, e.g. Galaxy J-class) | 8–9 | 2 GB | Adreno 3xx/4xx | floor; may fail Vulkan → fallback decision D-20 |
| Mid phone | 12–13 | 4–6 GB | Adreno 6xx+ | primary target |
| Tablet 8–10″ | 11+ | 4 GB | — | landscape reflow QA |
| Emulator API 34 | — | — | — | optional; only with x86_64 preset (🟡) |

## 4. Non-functional tests
| Concern | Method | Target |
|---------|--------|--------|
| Cold start | stopwatch on device (release build) | ≤ 4 s |
| Memory | `adb shell dumpsys meminfo` | ≤ 250 MB |
| Frame rate | Godot profiler / `adb shell gfxinfo` | ≥ 55 fps mid-tier; ≥ 40 fps low-end or degrade gracefully |
| APK/AAB size | package inspection | §Landscape config §6 budgets |
| ANR/crash | 30-min scripted play; `logcat` scan | 0 in soak |
| Save integrity | kill -9 mid-write; relaunch | last-good save loads; no corruption |
| Orientation lock | rotate device 8× | stays landscape; no relayout bugs |
| Accessibility | large font mode; TTS on/off; contrast spot-check | text ≥ 28 px remains legible |

## 5. CI (optional, local-only)
On `git tag`: run all headless suites; block tag if any exit ≠ 0; `content_diff` prints a 95-row conformance table into the release notes. No cloud CI required (privacy-friendly); a GitHub Action MAY be added later (🔴 D-24 ties to remote choice).

## 6. Explicitly out of scope (untested, by design)
- Real TTS audio quality/voice availability per device (device-by-device observation, not automatable)
- Store review outcome (Google) — Phase 8 risk
- Physical tablet OEM skins (Samsung DeX etc.) — optional spot checks

## 7. Reporting protocol (applies to every report incl. mine)
Every result table states: suite | command | result | date | executor. "PASS" only for executed runs. Everything else is "PROPOSED" or "NOT TESTED".
