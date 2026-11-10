# FINAL REGRESSION TEST REPORT — FIGULEXORA

**Date:** 2026-11-08
**Engine:** Godot 4.7.2.stable.official console (`C:\Godot\Godot_v4.7.2-stable_win64_console.exe`)
**Workspace:** `D:\FIGURIXORA`
**Mode:** Headless, `--qa-fresh-profile --qa-fresh-reset` (isolated QA save; production save untouched).

---

## 1. Executed tests (final state)

| Harness | Scene | User arg | Checks | Failed | Exit | Status |
|---|---|---|---:|---:|---:|---|
| `flow_test` | `tools/flow_test.tscn` | `--flow-test` | 34 | 0 | 0 | **PASS** |
| `m3_test` | `tools/m3_test.tscn` | `--m3-test` | 146 | 0 | 0 | **PASS** |
| `m4_test` | `tools/m4_test.tscn` | `--m4-test` | 155 | 0 | 0 | **PASS** |
| `nav_flow_test` | `tools/nav_flow_test.tscn` | `--nav-flow-test` | 25 | 0 | 0 | **PASS** |
| `nav_stabilization_test` | `tools/nav_stabilization_test.tscn` | `--nav-stabilization-test` | 65 | 0 | 0 | **PASS** |

**Totals:** 425 checks, 0 failures, 5/5 harnesses green, 0 non-zero exits.

## 2. Coverage provided

- `flow_test` (34): Mini Lesson intro (6 stages + SKIP), Crash Site Story YES→SIMILE mission map, Home plank/gear nav, 8 survivor cards, save correct/reset.
- `m3_test` (146): Content DB counts, save schema v2, lock chain, M3 screens, full 10-question PLAY run via real QuestionCard, mastery/finale, Home CONTINUE visibility.
- `m4_test` (155): Content conformance, question-engine edges, timers/scoring rules, all session endings/routing, group flows, save integrity, **all 95 PLAY/Mastery items through Play**.
- `nav_flow_test` (25): Main map after intro, Crash Site marker (TextureButton) → Story → YES → SIMILE mission map, no repeat, save-state distinction, backward compat, mission markers (simile/metaphor/personification) → StoryIntro, SIMILE completion→next.
- `nav_stabilization_test` (65): Save migration (intro/crash flags), abandoned crash intro, abandoned lessons (resume page), stale pending, start-adventure identity→Home, 6-page next sequence, SKIP confirm/cancel, world_map guard, group routing, resume lesson, returning player.

## 3. Previously failing tests — final status

| Harness (Phase 0) | Checks | Failed | Final (post-fix) | Failed |
|---|---:|---:|---:|---:|
| `nav_flow_test` | 25 | 12 | 25 | 0 |
| `nav_stabilization_test` | 65 | 16 | 65 | 0 |

Root causes of original failures (documented in `PHASE_0_1_NAV_TRIAGE_REPORT.md`): `TextureButton` cast to `Button` (18), stale `_on_solo_start` method name (10). Corrected via test-only changes; assertions preserved and strengthened (actual scene transitions verified, not default values).

## 4. Newly added / modified tests

- Test harnesses corrected (not weakened): `tools/nav_flow_test.gd`, `tools/nav_stabilization_test.gd`.
- No new test files added beyond corrections. (WorldMap marker coverage now real, not coincidental.)

## 5. GUI / Android tests not verified (honest)

| Item | Status |
|---|---|
| `tools/qa_fresh_flow.tscn` (visible GUI, screenshots) | **NOT RUN** (GUI; skipped to protect production save and avoid headless GUI limitations) |
| `tools/save_probe.tscn` | **NOT RUN** (resets active profile; unsafe) |
| Android device: touch, safe area, layout, performance, background/resume, install | **UNVERIFIED** (no device in this session) |
| DOCX binary row diff (question/lesson text fidelity) | **UNVERIFIED** |
| P7 visual parity (PDF page 7 states) | **UNVERIFIED** (manual diff pending) |
| Headless SaveService I/O warnings | Observed (`save(tmp) failed: 12`, `rename(tmp) failed: 1`) under rapid writes; not a functional failure. |

## 6. Warnings observed (non-fatal)

- `SaveService: save(tmp) failed: 12` / `rename(tmp) failed: 1` (intermittent, headless QA profile).
- ObjectDB/resource leaks at exit (2–10 instances) across harnesses.
- No crashes, no watchdog timeouts, no Content load errors.

## 7. Verification of production save

- Production `user://figulexora.cfg` (461 bytes) inspected read-only; not modified by any test run (QA profile isolation confirmed). Backup `figulexora.v1.bak.cfg` present.

## 8. Conclusion

All safe automated regression suites pass (425/425). Previously failing nav suites are green. Remaining gaps are GUI/device/DOCX/visual verification requiring human or device execution. No test assertions were weakened.