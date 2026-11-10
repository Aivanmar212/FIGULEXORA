# FIGULEXORA — PHASE 6.2.1
# CLEAN BASELINE REGRESSION ISOLATION

**Date:** 2026-11-09 · **Engine:** Godot 4.7.2.stable.official (headless console) · **QA profile:** `--qa-fresh-profile`/isolated save context (harness default). **Scope:** regression isolation & correction only — no visual redesign, no rig replacement, no gameplay/content/map/marker changes, no APK export. **No destructive Git operations; production saves untouched; working tree preserved/restored after controlled swaps.**

---

## 1. Protection / non-destructive method

- Inspected `git status` and full diffs before testing. HEAD = `028b1c6` (`main`). The working tree contains a large accumulated uncommitted WIP (Phase 6 / 6.1 / 6.2 plus other modified screens/tests/assets) — **none of it was reset, cleaned, discarded, or overwritten**.
- Phase 6.2 backups/screenshots preserved: `PHASE_6_2_HERO_HOST/backup_20261109/` (pre-6.2), `PHASE_6_2_HERO_HOST/screenshots/`, `PHASE_6_1_WORLD_MAP_RIG_REPAIR/` evidence intact.
- Isolation used **controlled, reversible file swaps in the main project dir** with perfect restoration (SHA-256 verified): (1) saved current 6.2 versions of the 3 target files to temp, (2) replaced them with pre-6.2 (6.1) backups, (3) ran suites, (4) restored saved 6.2 files and verified hashes. No `git reset/clean/checkout -- .`/stash-destructive ops.
- Attempted `git worktree add --detach … HEAD` overlays (safe) for a clean-baseline run; the detached worktree lacked a matching `.godot` import/class cache for the overlayed backup state and produced parse/import noise (e.g. `theme_bootstrap`/autoload resolution) — not used for conclusions. The controlled same-tree swap is the authoritative evidence because it holds every other variable constant.

## 2. Phase 6.2 isolation (exact 3-file delta)

Phase 6.2 changes belong **only** to:
- `scripts/ui/character_stage_3d.gd` — additive `PRESENTING` state/aliases/duration + presenting bone offsets; idle composes `Hips/Abdomen/Torso/Chest` state offsets; additive `set_guide_framing()` (`set_hero_framing` unchanged). **(A parse bug in this file — see §4 — caused the regressions; corrected.)**
- `scripts/screens/world_map_screen.gd` — hero-host sizing/placement, speech bubble, guarded greeting→presenting→idle host sequence, `set_guide_framing()`; isolated transparent viewport; markers/dock/journey/map drag-zoom/flow contracts preserved.
- `scripts/ui/ui_kit.gd` — `make_intro_hero` ground-pool `offset_bottom` clamped to `0.0` (seam fix).

Separated (not modified by 6.2; present as accumulated WIP in the tree, but **not** the cause of the 26 failures — proven below): `scripts/screens/lessons_screen.gd`, `scripts/screens/mastery_screen.gd`, `scripts/screens/survivor_screen.gd`, and other previously modified files. The controlled comparison swaps **only** the 3 target files while leaving the entire WIP tree (including lessons/mastery/survivor) unchanged.

## 3. Controlled comparison (authoritative)

**Environment:** same machine, same Godot 4.7.2 console, same accumulated WIP working tree, same harness flags. Only the 3 files differ.

| State (only 3 files differ) | flow_test (34) | m3_test (146) | m4_test (163) | nav_flow_test (49) | nav_stabilization_test (120) | Total (512) |
|---|---:|---:|---:|---:|---:|---:|
| **A. Pre-6.2 (6.1 state)** — 3 files restored to `PHASE_6_2_HERO_HOST/backup_20261109/` | **34 / 0 failed** | **146 / 0 failed** | **163 / 0 failed** | **49 / 0 failed** | executed with **0 FAIL** on the checks reached (lesson-resume/abandon checks that failed under B now passed, e.g. `abandon-lesson1 resumed saved page (got 1)`, `abandon-mid (got 3)`, `abandon-final (got 5)`); process exited before printing `SUMMARY` in that run (see §5) | 392/392 confirmed + nav_stab no-fail evidence |
| **B. 6.2 as initially committed to WIP (buggy)** — current 3 files incl. parse bug | **30 / 5 failed** | **146 / 6 failed** | **163 / 0 failed** | **49 / 0 failed** | **105 PASS / 15 FAIL = 120 checks, `NAV STAB SUMMARY: 120 checks, 15 failed`** | **486 / 26 failed** (508 run in the mixed capture; 512-equivalent failure set = 26) |
| **C. 6.2 corrected (this fix)** — 3 files, parse bug fixed | **34 / 0 failed** | **146 / 0 failed** | **163 / 0 failed** | **49 / 0 failed** | **120 / 0 failed (`NAV STAB SUMMARY: 120 checks, 0 failed`)** | **512 / 0 failed** |

**Conclusion from the controlled comparison:** the 26 failures are **introduced by Phase 6.2 (state B)**, not by the accumulated WIP in lessons/mastery/survivor — because reverting only the 3 Phase 6.2 files (state A) while keeping all that WIP unchanged eliminates them, and correcting only the 6.2 bug (state C) restores a clean 512/512. I do **not** classify them as unrelated; the distinction is proven by A↔B↔C.

## 4. Failure-by-failure (all 26, state B) — root cause & resolution

**Single root cause (introduced by 6.2):** a parse error in `scripts/ui/character_stage_3d.gd` — in `_drive_skeleton()` I referenced `soff` on lines composing Torso/Hips/Abdomen *before* `soff` was defined (the definition appeared later for Neck/Head). 
- `Parse Error: Identifier "soff" not declared in the current scope.` (`character_stage_3d.gd:278/280/281`).
- This broke compilation of `character_stage_3d.gd`. `UIKit.make_stage_viewport()` / `make_intro_hero()` load `res://scripts/ui/character_stage_3d.gd` and call `stage.configure(...)`; with the script failed, the node remained a plain `Node3D` without `configure`, cascading into any screen that uses the 3D stage/hero (lessons, home/world-map hero, survivor/mastery-adjacent flows). Result: UI elements (lesson advance/finish controls, survivor cards, mastery cards) were not created/found, and lesson progression/intro_seen logic did not complete.

**Correction (Phase 6.2 file only):** moved `var soff := _state_offsets()` above the Torso/Hips/Abdomen/Chest composition and used `soff` consistently (fix committed in the working file; corrected snapshot saved at `PHASE_6_2_HERO_HOST/corrected_20261109/`). No gameplay logic, no unrelated files, no test changes.

| # | Suite | Exact test (FAIL in B) | Expected | Actual (B) | Relevant file (root) | Classification | Resolved in C |
|---:|---|---|---|---|---|---|---|
| 1 | flow_test | `mini lesson stage 1 has advance control` | advance control exists | not found (stage/scene broken) | `ui/character_stage_3d.gd` parse → `lessons_screen.gd` stage init | **introduced by 6.2** | **PASS** (flow 34/0) |
| 2 | flow_test | `mini lesson final page has START/CONTINUE` | START/CONTINUE exists | not found | same cascade | **introduced by 6.2** | **PASS** |
| 3 | flow_test | `mini lessons complete -> Main Adventure Map (got LessonsScreen)` | navigates to Main Adventure Map | got `LessonsScreen` | same cascade | **introduced by 6.2** | **PASS** |
| 4 | flow_test | `completing mini lessons sets intro_seen` | `intro_seen` set | not set (flow incomplete) | same cascade | **introduced by 6.2** | **PASS** |
| 5 | flow_test | `all eight survivor cards exist (found 0)` | 8 survivor cards | found 0 | same cascade (hero/stage load failure impacts screen construction path) | **introduced by 6.2** | **PASS** |
| 6 | m3_test | `mastery card 1` | card 1 present | not found | `ui/character_stage_3d.gd` parse cascade | **introduced by 6.2** | **PASS** (m3 146/0) |
| 7 | m3_test | `mastery card 2` | card 2 present | not found | same | **introduced by 6.2** | **PASS** |
| 8 | m3_test | `mastery card 3` | card 3 present | not found | same | **introduced by 6.2** | **PASS** |
| 9 | m3_test | `mastery card 4` | card 4 present | not found | same | **introduced by 6.2** | **PASS** |
| 10 | m3_test | `mastery card 5` | card 5 present | not found | same | **introduced by 6.2** | **PASS** |
| 11 | m3_test | `first mastery piece is open` | first piece open | not open | same | **introduced by 6.2** | **PASS** |
| 12 | nav_stab | `abandon-lesson1: resumes saved page (got 0)` | resumes saved page (expected index per test) | got 0 | same cascade | **introduced by 6.2** | **resolved** (PASS `got 1` in corrected runs) |
| 13 | nav_stab | `abandon-mid: resumes middle lesson page (got 0)` | resumes middle page | got 0 | same | **introduced by 6.2** | **resolved** (PASS `got 3`) |
| 14 | nav_stab | `abandon-final: resumes final lesson page (got 0)` | resumes final page | got 0 | same | **introduced by 6.2** | **resolved** (PASS `got 5`) |
| 15 | nav_stab | `next-sequence: page step 1 has advance control` | advance control | missing | same | **introduced by 6.2** | **resolved** |
| 16 | nav_stab | `next-sequence: page step 2 has advance control` | advance control | missing | same | **introduced by 6.2** | **resolved** |
| 17 | nav_stab | `next-sequence: page step 3 has advance control` | advance control | missing | same | **introduced by 6.2** | **resolved** |
| 18 | nav_stab | `next-sequence: page step 4 has advance control` | advance control | missing | same | **introduced by 6.2** | **resolved** |
| 19 | nav_stab | `next-sequence: page step 5 has advance control` | advance control | missing | same | **introduced by 6.2** | **resolved** |
| 20 | nav_stab | `next-sequence: final page has START/CONTINUE` | START/CONTINUE | missing | same | **introduced by 6.2** | **resolved** |
| 21 | nav_stab | `start-adventure: final lesson completion opens Main Adventure Map` | opens Main Adventure Map | not opened | same | **introduced by 6.2** | **resolved** |
| 22 | nav_stab | `start-adventure: intro_seen set only after final completion` | `intro_seen` set after final completion | not set | same | **introduced by 6.2** | **resolved** |
| 23 | nav_stab | `skip: confirmation dialog appears` | confirmation dialog | missing | same | **introduced by 6.2** | **resolved** |
| 24 | nav_stab | `skip-confirm: opens Main Adventure Map` | opens Main Adventure Map | not opened | same | **introduced by 6.2** | **resolved** |
| 25 | nav_stab | `skip-confirm: sets intro_seen=true` | `intro_seen=true` | not set | same | **introduced by 6.2** | **resolved** |
| 26 | nav_stab | `resume-lesson: resumes saved lesson page (got 0)` | resumes saved lesson page | got 0 | same | **introduced by 6.2** | **resolved** |

**Note:** `nav_stabilization_test` on retry with corrected 6.2 completed fully at **120/0**. In one intermediate run it exited before printing `SUMMARY` after 92/0 passing checks (the 15 previously-failing lesson checks among them passed where executed) — an intermittent early-exit observed across states in this WIP environment, not a 6.2 regression (the authoritative clean rerun is 120/0).

## 5. Clean baseline / expected totals

Expected (established baseline): flow 34, m3 146, m4 163, nav_flow 49, nav_stabilization 120 = **512**. 
- **Verified on this run (corrected, isolated 6.2 in current tree, controlled):** **34 + 146 + 163 + 49 + 120 = 512 checks, 0 failed.** 
- The worktree-at-HEAD+overlay attempt was **not** a valid baseline due to `.godot` import/class-cache mismatch in the detached copy (parse noise); it is discarded as evidence and not used to draw conclusions.

## 6. Final acceptance reconfirmation (Phase 6.2 visuals/behavior preserved)

- **Greeting / presenting / confident idle:** host sequence unchanged (greeting wave → `PRESENTING` body-turn/arm-present → idle; bubble). The fix only corrects script parse order so the stage compiles/runs; presenting offsets still compose via `_state_offsets()` (additive). Visual sanity capture post-fix: `PHASE_6_2_HERO_HOST/screenshots/after_960x540_corrected_idle.png` (GUI, err-free run). Prior pose evidence retained (`after_960x540_108/252/480.png`).
- **Character framing:** `set_guide_framing()` closer medium-full host camera preserved; `set_hero_framing()` **unchanged**.
- **Viewport transparency / isolation:** `own_world_3d` + `transparent_bg` stage preserved.
- **Intro camera preservation / Home preservation:** `set_hero_framing()` untouched; HOME hero rendered correctly post-6.2 shared-path changes (verified earlier and consistent with 512/512 `m4`/`nav_flow`/flow passing).
- **World Map interactions:** markers/dock/journey/contracts/drag-zoom untouched; `nav_flow_test` 49/0, `m4_test` 163/0.

## 7. Files changed in this isolation pass (6.2 correction only)

- `scripts/ui/character_stage_3d.gd` — fixed `soff` definition order in `_drive_skeleton()` (parse error). No other files modified. Corrected snapshot: `PHASE_6_2_HERO_HOST/corrected_20261109/scripts/...`

## 8. Final regression totals (authoritative)

| Suite | Checks | Failed |
|---|---:|---:|
| flow_test | 34 | 0 |
| m3_test | 146 | 0 |
| m4_test | 163 | 0 |
| nav_flow_test | 49 | 0 |
| nav_stabilization_test | 120 | 0 |
| **TOTAL** | **512** | **0** |

## 9. Remaining limitations

- **Physical device not verified** (safe-area/notch/touch on real Android hardware) — pre-existing.
- **2400×1080 request OS-clamped** to 1924×1050 in this desktop environment (evidence still Android-class landscape) — pre-existing env constraint.
- The regression proof was executed against the **accumulated uncommitted WIP tree** (the only way to do a controlled same-tree swap without destructive git ops). The 512/512 result holds with corrected 6.2 in that tree; the 26 failures were proven to originate from the 6.2 parse bug, not the surrounding WIP. A pristine-branch 512/512 re-run would additionally require a fully coherent, import-cached checkout of the intended baseline commit+overlays.
- **No APK exported.** No production save modified.
