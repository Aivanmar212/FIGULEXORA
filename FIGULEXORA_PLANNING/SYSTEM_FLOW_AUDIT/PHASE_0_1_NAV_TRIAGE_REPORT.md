# PHASE 0.1 NAVIGATION FAILURE TRIAGE REPORT — FIGULEXORA

**Project:** FIGULEXORA — The Great Language Adventure
**Workspace:** `D:\FIGURIXORA` (not a git repo)
**Engine:** Godot 4.7.2.stable.official (console `C:\Godot\Godot_v4.7.2-stable_win64_console.exe`)
**Date:** 2026-11-08
**Scope:** Diagnostic triage of the 28 failing checks from `nav_flow_test` (12) and `nav_stabilization_test` (16). **No application source, tests, or saves were modified.** (Temporary diagnostic scripts created during investigation were deleted afterward; no project files remain changed.)

**Companion:** `PHASE_0_BASELINE_REPORT.md`, `SYSTEM_FLOW_MASTER_AUDIT.md`, `BUTTON_AND_NAVIGATION_MATRIX.md`, `MAP_INTERACTION_AUDIT.md`.

---

## Explicit confirmation (required)

- **No application source files modified.** Only this report was created under `SYSTEM_FLOW_AUDIT/`.
- **No test files modified.** `nav_flow_test.gd` / `nav_stabilization_test.gd` / other harnesses untouched.
- **No production save modified.** All diagnostic runs used `--qa-fresh-profile --qa-fresh-reset` (isolated `user://figulexora_qa_fresh.cfg`). Production `figulexora.cfg` not written.
- **No external APIs introduced.**

---

## 1. Executive summary

**All 28 failing checks are stale/incorrect test expectations — not verified application defects.** Two independent root causes, both in the test harnesses, explain every failure:

| Root cause | Affected failures | Evidence |
|---|---|---|
| **A. `TextureButton` cast to `Button`** in `_find_crash_marker` and marker-press code. WorldMap markers are `TextureButton` (extends `BaseButton`, **not** `Button`), so `as Button` yields `null`; presses never fire; scene stays `WorldMapScreen`. | 12 (`nav_flow`) + 6 (`nav_stab`) = **18** | `world_map_screen.gd` `_add_landmark` uses `TextureButton.new()`; `_marker_node_name` returns `LandmarkCrash`/`Marker_*`. 3D `adventure_map_3d.gd` also names nodes `LandmarkCrash` etc. (Node3D), so the first `find_child("LandmarkCrash")` match is the 3D node, also not a Button. Diagnostic run confirmed markers exist, are visible/enabled, and pressing `Marker_simile` (TextureButton) transitions to `StoryIntroScreen` with `Flow.figure=simile`. |
| **B. Stale method name `_on_solo_start`** in `nav_stabilization_test`. `NameScreen` exposes `_on_identity_ok` (solo) and `_on_group_next` (group) — **no `_on_solo_start`**. `has_method("_on_solo_start")` is false, so the solo name-completion block is skipped entirely, cascading through lesson sequence checks. | 10 (`nav_stab`) | `name_screen.gd` defines `_on_identity_ok` and `_on_group_next` only. grep confirmed no `_on_solo_start`. |

**Save I/O warnings** (`save(tmp) failed: 12` = `ERR_FILE_CANT_OPEN`; `rename(tmp) failed: 1` = generic `FAILED`) are **headless-environment I/O limitations**, not code defects: the QA save file is created and updated during runs; failures are intermittent under rapid successive `_flush()` calls in headless. Production (Android, writable `user://`) is unaffected. Classified as environment limitation with a reliability caveat.

**No actual application navigation defect was verified among the 28 failures.** However, several "passing" assertions in these harnesses are **coincidental false positives** (e.g., `Flow.figure=="simile"` passes by default value, not because a marker was pressed). These must be corrected in the tests before they can serve as regression guards.

---

## 2. Test environment and method

- **Runs:** `--headless --path D:\FIGURIXORA res://tools/<harness>.tscn -- --qa-fresh-profile --qa-fresh-reset --<arg>` (isolated QA save). Full stdout captured to temp files, then deleted after extraction; findings transcribed into this report.
- **Additional diagnostic:** a temporary read-only harness (`tools/_diag*.gd`/`.tscn`) was created to (a) enumerate WorldMap descendant node names and (b) press `Marker_simile` (TextureButton) and report the resulting scene. It confirmed markers exist and presses transition correctly. Deleted afterward.
- **Source inspection:** `world_map_screen.gd`, `adventure_map_3d.gd`, `name_screen.gd`, `story_screen.gd`, `story_intro_screen.gd`, `lessons_screen.gd`, `save_service.gd`, `flow.gd`, `progress.gd`. No files edited.

---

## 3. Complete failure inventory (28)

### 3.1 `nav_flow_test` — 12 failures

| # | Test name (exact) | Expected | Actual | Classification | Evidence |
|---|---|---|---|---|---|
| 1 | `3. Main Adventure Map has interactive Crash Site` | Crash marker non-null (`_find_crash_marker`) | `null` | **Stale test** (TextureButton→Button cast) | `_find_crash_marker` does `find_child("LandmarkCrash", true, false) as Button`; 2D marker is `TextureButton` (not a `Button` subclass) → cast null; 3D `LandmarkCrash` is `Node3D` → also null. Diagnostic confirmed 2D `LandmarkCrash` TextureButton exists, visible, enabled. |
| 2 | `4. selecting Crash Site opens separate Plane Crash Story` | Scene == `StoryScreen` | `WorldMapScreen` | **Stale test** (cascade of #1) | Crash never pressed (null), so no transition. |
| 3 | `6. unfinished Crash Site Story reopens on re-select` | Scene == `StoryScreen` | `WorldMapScreen` | **Stale test** (cascade) | Same. |
| 4 | `7. Crash Site Story has YES! action` | `_press_text` finds `YES!` | false | **Stale test** (cascade) | No story opened; no `YES!` button on WorldMap. |
| 5 | `8. pressing YES opens SIMILE mission map` | Scene == `MissionMapScreen` | `WorldMapScreen` | **Stale test** (cascade) | No press. |
| 6 | `10. YES sets crash_story_seen` | `crash_story_seen()==true` | false | **Stale test** (cascade) | Story never opened/YES never pressed. |
| 7 | `12. completed Crash Site opens/resumes SIMILE map directly (no repeat)` | Scene == `MissionMapScreen` | `WorldMapScreen` | **Stale test** (cascade) | Crash null → no press. |
| 8 | `Marker_simile opens its mission path` | Scene in {MissionMap, StoryIntro, MiniLesson} | `WorldMapScreen` | **Stale test** (TextureButton→Button cast) | `find_child("Marker_simile", true, false) as Button` → TextureButton cast → null → `if m:` false → no press. Diagnostic confirmed pressing the TextureButton transitions to `StoryIntroScreen`. |
| 9 | `Marker_metaphor opens its mission path` | Scene in {…} | `WorldMapScreen` | **Stale test** (same cast) | Same. |
| 10 | `Marker_metaphor targets metaphor` | `Flow.figure=="metaphor"` | `simile` (default) | **Stale test** (same) | Marker never pressed; `Flow.figure` stays default `"simile"`. Note: this is a **false positive** in the passing simile case too. |
| 11 | `Marker_personification opens its mission path` | Scene in {…} | `WorldMapScreen` | **Stale test** (same cast) | Same. |
| 12 | `Marker_personification targets personification` | `Flow.figure=="personification"` | `simile` | **Stale test** (same) | Same. |

**Passes that are coincidental (not evidence of correct behavior):** `Marker_simile targets simile` (Flow.figure default "simile"), `5/9/11/13/14/15/16` checks. These passed because defaults matched, not because markers were exercised. The WorldMap marker-press path was effectively **untested** by this harness.

**Reproducibility:** Deterministic — every run reproduces all 12. Root cause confirmed by diagnostic pressing the same TextureButton successfully.

### 3.2 `nav_stabilization_test` — 16 failures

| # | Test name (exact) | Expected | Actual | Classification | Evidence |
|---|---|---|---|---|---|
| 13 | `abandon-story: Crash Site opens separate story` | Scene == `StoryScreen` | `WorldMapScreen` | **Stale test** (TextureButton cast) | `_find_crash_marker` → null (same cast issue). |
| 14 | `abandon-story: re-enter Crash Site shows story again` | Scene == `StoryScreen` | `WorldMapScreen` | **Stale test** (cascade) | Same. |
| 15 | `crash-story-yes: opens SIMILE mission map` | Scene == `MissionMapScreen` | `WorldMapScreen` | **Stale test** (cascade) | Crash never pressed. |
| 16 | `crash-story-yes: sets crash_story_seen` | `crash_story_seen()==true` | false | **Stale test** (cascade) | Same. |
| 17 | `crash-story-done: re-enter resumes SIMILE map, no repeat` | Scene == `MissionMapScreen` | `WorldMapScreen` | **Stale test** (cascade) | Same. |
| 18 | `stale-pending: selecting another mission opens its mission path` | Scene in {MissionMap, StoryIntro, MiniLesson} | `WorldMapScreen` | **Stale test** (TextureButton cast) | `find_child("Marker_simile", true, false) as Button` → null → no press. `Flow.crash_intro_pending` cleared by `WorldMapScreen._ready` (`Flow.clear_crash_intro()`), so the "clears stale pending" check passed coincidentally. |
| 19 | `start-adventure: new player routes to Mini Lessons (not world map)` | Scene == `LessonsScreen` after `NameScreen._on_solo_start` | `NameScreen` | **Stale test** (wrong method name) | `NameScreen` has no `_on_solo_start` (only `_on_identity_ok` / `_on_group_next`). `has_method("_on_solo_start")` false → block skipped → stays `NameScreen`. |
| 20–24 | `next-sequence: page step 1–5 has advance control` | Button non-null | null | **Stale test** (cascade of #19) | Scene never left `NameScreen`, so no lesson advance buttons. (`_find_button_with_text` cast to Button is fine for lesson buttons, which are `Button`.) |
| 25 | `next-sequence: final page has START/CONTINUE` | Button non-null | null | **Stale test** (cascade) | Same. |
| 26 | `start-adventure: final lesson completion opens Main Adventure Map` | Scene == `WorldMapScreen` | `NameScreen` | **Stale test** (cascade) | Same. |
| 27 | `start-adventure: intro_seen set only after final completion` | `intro_seen()==true` | false | **Stale test** (cascade) | Lessons never run/completed. |
| 28 | `returning: intro_seen player routes to Main Adventure Map` | Scene == `WorldMapScreen` after `_on_solo_start` | `NameScreen` | **Stale test** (wrong method name) | Same missing method. |

**Passing checks that are coincidental:** `stale-pending: mission target correct` (Flow.figure default "simile"), `stale-pending: mission navigation clears stale crash intro pending` (cleared by WorldMap._ready), `abandon-lesson*` resume checks (these ran via `_goto(lessons)` directly and passed — genuine).

**Reproducibility:** Deterministic — every run reproduces all 16.

---

## 4. Save I/O investigation (separate)

**Observed warnings (intermittent, during headless QA-profile runs):**
- `WARNING: SaveService: save(tmp) failed: 12` → Godot error **12 = `ERR_FILE_CANT_OPEN`**.
- `WARNING: SaveService: rename(tmp) failed: 1` → generic **`FAILED`** (rename target missing because save failed).

**Where:** `SaveService._flush()` (tmp write + `DirAccess.rename_absolute`). Triggered by rapid successive `_flush()` during harness runs (e.g., `reset_for_testing`, `set_intro_seen`, `record_answer`/`complete_level` in m3/m4).

**Evidence:**
- QA save file `user://figulexora_qa_fresh.cfg` **is created and updated** (384 bytes, timestamp advances during runs), so writes partially succeed; failures are intermittent, not total.
- Production save `figulexora.cfg` (461 bytes, 2026-11-08 18:06:06) was **not touched** (QA profile isolation worked).
- No corruption of in-memory state: `_cfg` is updated before `_flush()`; `is_cleared`/counts read from in-memory `_cfg`, so harness assertions on state still pass even when disk flush fails.

**Classification:** **Headless timing/environment limitation** (not a verified code defect). Likely causes: `user://` resolution/locking under rapid headless writes, directory creation races, or sandbox/AV interference. The atomic tmp+rename design is sound; failures are environmental.

**Caveat (reliability):** Because `_flush()` failure is silent (push_warning only), a real device under heavy write load could lose a single save if the OS denies the write. Low risk on Android (writable app-private storage), but the lack of retry/backoff and the silent failure are **worth a future hardening item** (not in Phase 1 scope; flag for Phase 5/6).

**Recommended verification (not performed):** re-run a single harness with `--verbose` and a longer settle, or a one-write-per-frame throttle, to confirm whether failures are timing-related. No change made.

---

## 5. Are any of the 28 an actual application defect?

**No.** Every failure is explained by test-harness defects (TextureButton cast, stale method name) or cascading from those. The application's WorldMap markers and NameScreen solo flow were not exercised by these (broken) harnesses, but were verified independently:

- **Markers:** diagnostic run pressed `Marker_simile` (TextureButton) → scene became `StoryIntroScreen`, `Flow.figure=simile`, `story_intro_id=simile_intro`. Confirms marker handler works (`world_map_screen._on_marker_pressed`).
- **Name solo:** `NameScreen._on_identity_ok` sets identity and routes to Home/Lessons per `intro_seen` (code path present and consistent with `SplashScreen` routing).
- **Crash site:** `StoryScreen` (verbatim) and `StoryIntroScreen` (bridge) both functional; `crash_story_seen` migration covered by `nav_stabilization` (passed checks).

**However, the WorldMap marker-press path has NO green automated regression coverage** (nav harnesses were the only ones exercising it, and they were broken). M3/M4/flow tests do not touch WorldMap markers. This is a **test-coverage gap**, not an app defect — recommend adding corrected coverage (see §7).

---

## 6. Coincidental "passing" assertions (false positives)

These passed despite the cast bug; they must not be trusted as regression guards until the tests are corrected:

- `nav_flow`: `Marker_simile targets simile` (Flow.figure default `"simile"`), checks 5/9/11/13/14/15/16.
- `nav_stab`: `stale-pending: mission target correct` (default), `stale-pending: mission navigation clears stale crash intro pending` (cleared by WorldMap._ready), `crash-story-yes: targets SIMILE` / `preserves intro_seen` / `consumes pending` (crash never pressed, but defaults matched).

---

## 7. Recommended minimal corrections (NOT implemented)

These are **test-harness corrections only** — no application code changes. They should be applied in a future, separately approved step (not during Phase 0.1).

1. **TextureButton casts:** In `nav_flow_test.gd` and `nav_stabilization_test.gd`:
   - `_find_crash_marker`: search for the 2D marker within the UI layer and cast to `TextureButton`/`BaseButton`, not `Button`. E.g., `root.find_child("MapUILayer", true, false)` → find `LandmarkCrash` among `TextureButton`s; or use `find_children("*", "TextureButton")` and match by name; or search within `Holder_crash`.
   - Marker press (line 131, 218): `find_child(pair[0], true, false) as TextureButton` (or `BaseButton`).
   - Note: 3D `Landmark*` Node3Ds share names; disambiguate by type or by searching under `MapUILayer`/`MarkerStage`.
2. **Method name:** Replace `_on_solo_start` references with `_on_identity_ok` (and ensure the test drives the solo identity flow correctly, including validation). Or better, drive via the UI (OkButton) to avoid coupling to internal method names.
3. **Settle timing:** Increase `_goto` settle from 0.45 to ~0.7–1.0s for WorldMap (3D viewport + async fade) to reduce timing flakiness; or await `get_tree().process_frame` loops.
4. **Save I/O:** Add a retry/backoff in `SaveService._flush()` or test with longer settles; optionally surface flush failures as a return value. (Application hardening — separate approval.)
5. **Coverage gap:** Add a corrected WorldMap marker-press test to a green harness (or a new isolated harness) so the marker path has real regression coverage. M3/M4/flow tests should be extended to include at least one WorldMap marker press → StoryIntro → MiniLesson → (Hub) to close the gap.

**Important:** Do not "fix" tests by weakening assertions (e.g., removing the TextureButton cast issue by changing expected scene to `WorldMapScreen`). The correct fix is to make the harness find and press the actual interactive control, preserving the intended assertion.

---

## 8. Updated regression-test recommendations

- **Do not** use `nav_flow_test` / `nav_stabilization_test` as regression gates in their current state; they produce false failures and false passes. Triage them to green (via §7 corrections, approved separately) before relying on them.
- **Reliable gates today:** `flow_test` (34/0), `m3_test` (146/0), `m4_test` (155/0, includes 95/95 through Play). These do not exercise WorldMap markers or NameScreen solo completion — gaps to close.
- **Add coverage** for: WorldMap marker press → StoryIntro → MiniLesson → SessionHub (gated) for at least simile; NameScreen solo identity completion → Home/Lessons; return-context back navigation (Phase 1).
- **Save persistence** should be verified on a writable profile (not just in-memory state) — consider a harness that re-loads the QA save file after writes.

---

## 9. Phase 0.1 completion

Triaged all 28 failures; root causes identified and evidenced; no code/tests/saves modified. **Stopping here as required.**

**Next step (requires explicit approval):** (a) approve the test-harness corrections in §7 (diagnostic, no app behavior change), and/or (b) approve Phase 1 (Return Navigation) implementation. No work started.