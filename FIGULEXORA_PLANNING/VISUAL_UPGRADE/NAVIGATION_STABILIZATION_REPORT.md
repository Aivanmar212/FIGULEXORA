# Navigation Stabilization Report

**Project:** `D:\FIGURIXORA` (Godot 4.7.2, Android landscape)  
**Branch:** `main`  
**Starting commit (actual HEAD before this stabilization edit set):** `9b973dc` (checkpoint `checkpoint/nav-stabilization-pre-9b973dc` created).  
**Ending commit:** see git log after stabilization commit(s).  
**Unrelated local change preserved (not committed):** `scenes/splash/splash.tscn` (modified before this milestone).  
**No APK built.** No changes to releases, `FIGULEXORA_v1.0.0_PILOT_android.apk`, saves, client PDF/DOCX, or TAGORA files.

## Corrected regression totals (fixes prior "251" arithmetic error)
Prior report incorrectly stated 251. **Correct arithmetic for the four named suites:** 25 + 146 + 155 + 25 = **351**.

| Suite | Assertions/checks | Failed | Exit code (captured) | Relevant warnings/errors | Affects result? |
|---|---:|---:|---:|---|---|
| `flow_test -- --flow-test` | 25 | 0 | 0 | none captured in filtered run | No |
| `m3_test -- --m3-test` | 146 | 0 | 0 | `SaveService: rename(tmp) failed: 1` / `save(tmp) failed: 12` (headless temp/save churn); `ERROR: 2 resources still in use at exit` | **No** — assertions 0 failed; warnings are headless environment/resource cleanup, not gameplay logic failures |
| `m4_test -- --m4-test` | 155 | 0 | 0 | `SaveService` rename/save warnings; `ERROR: 4 resources still in use at exit` | **No** |
| `nav_flow_test -- --nav-flow-test` | 25 | 0 | 0 | `ERROR: 2 resources still in use at exit` | **No** |
| **Named total** | **351** | **0** | — | — | — |
| `nav_stabilization_test -- --nav-stabilization-test` (added/focused) | 42 | 0 | 0 | `ERROR: 1 resources still in use at exit` | **No** |
| **All suites run in this pass** | **393** | **0** | — | — | — |

SaveService warnings were investigated: they occur under rapid headless test save churn on Windows temp paths; tests do not depend on those specific filesystem flushes for pass/fail and all functional assertions pass. Not suppressed.

## Part A — Save-state migration
**Actual migration behavior tested** (not getters only): `SaveService._cfg` manipulated, `_ensure_defaults()` invoked.

| Case | intro_seen | crash_story_seen key | Expected | Result |
|---|---|---|---|---|
| 1 New profile (missing keys) | missing→false | missing→false | defaults false; neither auto-completes other | **PASS** |
| 2 Legacy: intro_seen=true, no crash key | true preserved | migrated to true (additive) | no forced repeat for existing player; key added | **PASS** (+ progress/points preserved) |
| 3 Legacy: intro_seen=false, no crash key | false | false default | no auto-complete | **PASS** |
| 4 Both present true | true | true | preserved | **PASS** |
| 5 intro_seen=true, crash_story_seen=false (present) | true | **false preserved** | existing value not overwritten | **PASS** (+ session progress preserved) |
| 6 intro_seen=false, crash_story_seen=true (present) | false | true | independent states preserved | **PASS** |
| 7 Existing progress (points/badges/group/sessions) | migrated as applicable | additive | no reset of gameplay progress | **PASS** |

## Part B — Crash intro transient state hardening
- `Flow` helpers: `begin_crash_intro()`, `clear_crash_intro()`, `consume_crash_intro_for_simile()`, `crash_intro_pending`/`from_crash_site`.
- `world_map_screen`: clears stale pending at safe hub boundary (world map never between story→lessons valid transition); Home/mission-marker navigation clears stale state; Crash Site revalidates from saved `intro_seen`/`crash_story_seen`.
- `story_screen`: sets only `crash_story_seen`; preserves pending through story→lessons when intro lessons incomplete.
- `lessons_screen`: sets only `intro_seen`; consumes pending only on full completion to SIMILE mission map.
- `save_service`: back-compat migration only when `crash_story_seen` key absent and legacy `intro_seen=true`.

| Abandoned/stabilization case | Expected | Result |
|---|---|---|
| Abandon from opening story, return to world map | no false completion; Crash Site reopens story | **PASS** |
| Re-enter Crash Site after abandon | follows saved states | **PASS** |
| Abandon lesson page 1 (after story) | crash_story_seen true, intro_seen false; re-enter resumes lessons | **PASS** |
| Abandon middle lesson page | no intro_seen false completion; resumes lessons | **PASS** |
| Abandon final lesson page before START | intro_seen not set; resumes lessons | **PASS** |
| Navigate to another mission with stale pending | opens correct mission map; stale pending cleared; no inherited transition | **PASS** |
| Complete introduction normally | story+lessons states saved; pending consumed; SIMILE mission map | **PASS** |
| Relaunch/saved complete intro | Crash Site resumes to SIMILE map, no repeat | **PASS** |

## Part D/E — Visual comparison & screenshots
- **Raster inspection:** **NOT performed** (image-input limitation). No visual compliance claimed.
- Comparison package: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/CLIENT_UI_UX_COMPARISON_PACKAGE.md` (screen↔PDF mapping, comparison table, human-review checklist).
- Screenshots (12, actual running scenes, GUI `err=0`): `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/navigation_stabilization/` (01 Main Adventure Map, 02 Crash Site opening story, 03–07 intro lessons p1–5, 08 Jungle SIMILE Mission Map, 09 SIMILE completion, 10 River METAPHOR Mission Map, 11 METAPHOR completion, 12 PERSONIFICATION destination).
- Contact sheet: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/contact_sheets/navigation_stabilization_contact_sheet.png`.

## Remaining
- Human visual comparison against PDF p4–p6/p5/p6 references required.
- Android device validation (save/resume relaunch on device, touch/safe area, perf, back button behavior) not performed. No APK built.
- `scenes/splash/splash.tscn` has unrelated local modifications preserved uncommitted.
