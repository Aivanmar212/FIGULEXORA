# M2 — TEST RESULTS

## Executed & passed (this machine, 2026-11-07)
| Check | Tool/method | Result |
|-------|-------------|--------|
| Git installation | winget install Git.Git | ✅ 2.56.0.4 installed; `git --version` OK |
| Repository init + baselines | git init -b main; 2 commits (cd7a4bb baseline, 886e241 M2) | ✅ 83 + 95 files; .gitignore verified (no APK/builds/releases/source docs staged) |
| Headless boot of full project | godot --headless --quit-after 300 | ✅ zero script errors |
| Editor import/class scan | godot --headless --editor --quit | ✅ all 18 global classes registered |
| Flow test — 25 checks | tools/flow_test.gd (headless; real-time waits) | ✅ **25 PASS / 0 FAIL** — story→lessons ×5→world; home plank×4; gear→settings→X→Home; all 8 survivor cards; save +10 → reset to 0 |
| Save round trip across restarts | save_probe + HOME screenshot chip | ✅ persisted; reset to 0 afterwards (prototype state clean) |
| Screenshot capture (13 screens) | tools/shot_runner.gd (windowed, Vulkan) | ✅ 13/13 saved |
| Rendering | Vulkan 1.3.240 Forward Mobile, Intel UHD | ✅ all screens render; no missing textures in captures |

## Explicitly NOT executed / pending
- **On-device Android tests** — still no device attached; every device claim remains open.
- **Long-session stability** — 25 checks cover navigation, not 30-min play.
- **Memory/FPS/startup measurements** — none taken; Phase 7 gate.
- **APK repackage with M2 changes** — deliberately not rebuilt this milestone (milestone order; M7 does it). Phase-2 APK + release copy remain the preserved deliverable builds.
- **Wrong-answer / timer-expiry UI** in the M2 build — code paths unchanged since Phase 2 (reviewed; exercised via PLAY screenshots only for happy path).
- **Group pass-and-play full turn rotation** — roster/names/individual-score routing is implemented and unit-observable via SaveService (record_answer group branch exercised in code), but a complete 4-player device session was not simulated visually; scheduled for M4/M7.

## Test inventory (new files)
`tools/flow_test.gd` (25 checks, reusable) · `tools/shot_runner.gd` (capture, dev-only) · `tools/save_probe.gd/.tscn` (save sanity, dev-only)
Run commands documented in M2_IMPLEMENTATION_REPORT.md and PHASE3 plan; all dev harnesses remain in-repo but are **inert in release** (no autoloads, not referenced by scenes).

## Exit-criteria vs M2 authorization (from PHASE3_NEXT_STEPS §3)
1 Git ✔ 2 Port baseline boots identically ✔ 3 Home client composition ✔ 4 Splash v2 ✔ 5 Settings opens+saves ✔ 6 Survivor 8 ✔ 7 Story chain verbatim ✔ 8 Mode flow wired ✔ 9 Zero dead buttons (25-check harness) ✔ 10 boot/compile/navigation suites run ✔ 11 baseline restorable (git tag/branch = cd7a4bb) ✔
