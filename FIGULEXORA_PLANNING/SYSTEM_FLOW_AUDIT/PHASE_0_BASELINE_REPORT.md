# PHASE 0 BASELINE REPORT — FIGULEXORA

**Project:** FIGULEXORA — The Great Language Adventure
**Workspace:** `D:\FIGURIXORA` (not a git repo)
**Engine:** Godot 4.7.2.stable.official (console: `C:\Godot\Godot_v4.7.2-stable_win64_console.exe`)
**Date:** 2026-11-08
**Scope:** Phase 0 baseline verification only (per approved audit). **No fixes, no refactors, no UI/design changes, no gameplay changes, no content changes.**

---

## Explicit confirmation (required)

- **No application source files were modified.** Only this report was created under `D:\FIGURIXORA\FIGULEXORA_PLANNING\SYSTEM_FLOW_AUDIT\` (new file). No `.tscn`, `.gd`, `.json`, `.godot`, asset, or export file was changed.
- **No actual player saves were modified.** Production save `figulexora.cfg` (461 bytes, last modified **2026-11-08 18:06:06 local**) was inspected read-only (file metadata + first lines). All automated test runs that write state were launched with `--qa-fresh-profile --qa-fresh-reset`, directing `SaveService` to the isolated QA file `user://figulexora_qa_fresh.cfg` (separate from production). `save_probe.tscn` was **not run** (it resets the active profile). `qa_fresh_flow.tscn` was **not run** (GUI/visible flow; skipped to avoid unintended side effects and because headless GUI validation is limited).
- **No external APIs introduced.** Tests executed locally via Godot headless.

---

## 1. Test infrastructure inventory

| Harness | Scene / Script | Entry arg | Scope (from code) | Save safety note |
|---|---|---|---|---|
| Flow test | `tools/flow_test.tscn` / `flow_test.gd` | `--flow-test` | Mini Lesson intro (6 stages, SKIP), Crash Site Story YES→SIMILE mission map, Home plank nav, gear→Settings, 8 survivor cards, save correct/reset. | Calls `SaveService.reset_for_testing()` — **must use `--qa-fresh-profile --qa-fresh-reset`** to avoid production save. |
| M3 test | `tools/m3_test.tscn` / `m3_test.gd` | `--m3-test` | Content DB counts, save schema v2, lock chain, M3 screens, full 10-question PLAY run via real `QuestionCard`, mastery/finale. 150s watchdog. | Same — QA profile required. |
| M4 test | `tools/m4_test.tscn` / `m4_test.gd` | `--m4-test` | Content conformance, question-engine edges, timers/scoring, all session endings/routing, group flows, save integrity, **all 95 PLAY/Mastery items through Play**. 600s watchdog. | Same — QA profile required. |
| Nav flow | `tools/nav_flow_test.tscn` / `nav_flow_test.gd` | `--nav-flow-test` | Main map after intro, Crash Site marker → Story → YES → SIMILE mission map, no repeat, save-state distinction, backward compat, mission markers, SIMILE completion→METAPHOR. | Same — QA profile required. |
| Nav stabilization | `tools/nav_stabilization_test.tscn` / `nav_stabilization_test.gd` | `--nav-stabilization-test` | Save migration (intro/crash flags), abandoned crash intro, abandoned lessons, stale pending, start-adventure, SKIP confirm/cancel, world_map guard, group routing, resume lesson, returning player. | Same — QA profile required. |
| QA fresh GUI flow | `tools/qa_fresh_flow.tscn` / `qa_fresh_flow.gd` | `--qa-fresh-flow` (+ `--qa-fresh-profile --qa-fresh-reset`) | Visible/in-process fresh-player GUI, screenshots to `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_gui_qa`. | QA profile supported; **not executed** (GUI). |
| Save probe | `tools/save_probe.tscn` / `save_probe.gd` | (harness-specific) | Resets/testing state on active profile (per prior reports). | **Unsafe for production** — **not executed**. |
| Other tools | `content_audit.gd`, `shot_runner`, Python generators (`extract_pdf_visuals.py`, `generate_content.py`, etc.) | N/A | Audits/generation/asset tooling. | Not runtime player-flow tests; not executed. |

**Isolation mechanism (verified in `scripts/services/save_service.gd`):** `--qa-fresh-profile` switches save to `user://figulexora_qa_fresh.cfg` / backup `figulexora_qa_fresh.v1.bak.cfg`; `--qa-fresh-reset` resets **only** when QA profile is active (production reset via QA flag blocked). Headless runs used: `--headless --path D:\FIGURIXORA res://tools/<test>.tscn -- --qa-fresh-profile --qa-fresh-reset --<test-arg>`.

---

## 2. Test execution results (actual)

| Test | Command args (user args) | Checks | Failures | Exit | Result |
|---|---|---:|---:|---:|---|
| `flow_test` | `--qa-fresh-profile --qa-fresh-reset --flow-test` | 34 | 0 | 0 | **PASS** |
| `m3_test` | `--qa-fresh-profile --qa-fresh-reset --m3-test` | 146 | 0 | 0 | **PASS** |
| `m4_test` | `--qa-fresh-profile --qa-fresh-reset --m4-test` | 155 | 0 | 0 | **PASS** (includes 95/95 items through Play) |
| `nav_flow_test` | `--qa-fresh-profile --qa-fresh-reset --nav-flow-test` | 25 | 12 | 1 | **FAIL** |
| `nav_stabilization_test` | `--qa-fresh-profile --qa-fresh-reset --nav-stabilization-test` | 65 | 16 | 1 | **FAIL** |
| `qa_fresh_flow` | — | — | — | — | **SKIPPED** (GUI; not run) |
| `save_probe` | — | — | — | — | **SKIPPED** (unsafe for production profile) |

**Totals (executed):** 425 checks, 397 passed, 28 failed, 3 harnesses green, 2 harnesses red.

### Failing areas (observed)

**`nav_flow_test` (12 failures):** Cannot find interactive Crash Site marker (`LandmarkCrash`/`Marker_crash` lookup failed in test context), so crash-site → story → YES path assertions cascade-fail; marker routing checks for `Marker_simile/metaphor/personification` reported opening `WorldMapScreen` and wrong target for metaphor/personification in that run. SIMILE completion still reached `WorldMapScreen` and advanced flow (passes). **Interpretation:** likely stale test expectations vs current WorldMap/marker timing/structure, or headless interaction sensitivity — not treated as a confirmed implementation bug without further diagnosis.

**`nav_stabilization_test` (16 failures):** Failures in abandoned crash-site story path, crash-story-YES completion flags in that harness path, stale-pending mission selection, start-adventure/next-sequence (lesson page advance), skip/start routing expectations, and returning-player routing. Several migration/save-integrity checks **passed** (intro/crash flag migration, progress preservation, SKIP confirm/cancel core behavior in some assertions). **Interpretation:** mixed — some failures align with known routing complexity (F1/F5 in audit); others may be harness timing under headless + QA save I/O warnings.

---

## 3. Warnings and errors (observed)

| Source | Warning/Error | When | Baseline note |
|---|---|---|---|
| `SaveService` | `WARNING: SaveService: save(tmp) failed: 12` / `rename(tmp) failed: 1` | Intermittent during headless QA-profile runs (`flow_test`, `nav_stabilization_test`, `m3_test`, `m4_test`) | File I/O failures for QA save temp/rename in headless context. Assertions still passed in green harnesses (state often in-memory), but this reduces confidence in save-persistence assertions under that environment. **Not fixed.** |
| Godot | `ObjectDB instances were leaked at exit` (2, 6, 10) | End of `flow_test`, `m3_test`, `m4_test` | Common in headless scene-swap harnesses; non-functional for player app. |
| Godot | `resources still in use at exit` (1, 2, 4) | End of green harnesses | Same class of exit-leak warning. |
| PowerShell | `cd /d` positional-parameter error in my shell invocation | Harness launch attempts | Invocation quirk only; reran with `Push-Location`. No project impact. |

No crashes/hangs observed within watchdogs. No `Content` load errors reported by test output (m3/m4 include content-conformance checks that passed).

---

## 4. Save protection and integrity findings

### Locations (read-only)

| Path | Purpose | Observed |
|---|---|---|
| `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.cfg` | Production save (schema v2, per code) | **461 bytes, modified 2026-11-08 18:06:06**. Header begins `[progress]` (`points/correct/wrong/answered` visible). Not modified by this Phase 0 run. |
| `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.v1.bak.cfg` | v1→v2 migration backup (per `SaveService`) | 314 bytes, modified 2026-11-08 00:11:43. Present. |
| `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora_qa_fresh.cfg` | QA-isolated test save | 384 bytes, modified 2026-11-08 17:43:59 (from test runs with `--qa-fresh-profile`). Parsed by Python `configparser` as simple values: profile `Explorer/aivan/solo`, `intro_seen/crash_story_seen` true, 0 levels — consistent with post-reset/test state. **This is the only save file affected by executed tests, as intended.** |
| `%APPDATA%\Godot\app_userdata\TAGORA\tagora.cfg` | Historical/other project | Present (871 bytes); **not touched**. |

### Integrity notes
- Production `figulexora.cfg` could not be fully parsed by Python `configparser` due to Godot `ConfigFile` Variant serialization (e.g., Dictionary values spanning lines). This is **not** evidence of corruption; Godot `ConfigFile` is the authoritative format. File exists, non-empty, has expected section headers, and has a v1 backup.
- **Player data safety:** Tests ran with QA profile isolation; production timestamps/size observed before/after context indicate no write during this session (last modified 18:06:06, before this report creation). `save_probe` not run.
- **SaveService behavior (code):** atomic `tmp+rename`, schema v2 migration backup, QA profile blocks production reset — consistent with "no overwrite of actual player progress" when QA args are used. Headless QA I/O warnings (12/1) are an environment concern to monitor.

---

## 5. Critical flow baseline (current behavior, no fixes)

| Journey | Baseline (code + test evidence) | Status |
|---|---|---|
| Fresh player onboarding | `Splash.Ok/Enter` → `Name` if no profile, else `Home` (`splash_screen.gd`). `NameScreen` solo OK → `Home`. Home SOLO/GROUP → `Survivor` → sets `Flow.story_intro_id=plane_crash` → `StoryIntro` (sets `intro_seen`+`crash_story_seen` on plane_crash) → `WorldMap`. **Parallel path:** `LessonsScreen` (6 pages, NEXT/SKIP) completes to `WorldMap` (or `MissionMap` if `crash_intro_pending`) and sets `intro_seen` only. `flow_test` **PASS** for lessons→world map and crash-story YES flow. | **PASS (harnessed paths)** / **PARTIAL** (dual intro paths per audit F5) |
| Returning player startup | Splash routes to Home if `has_profile()`. Home CONTINUE: `intro_seen` → WorldMap; else → Lessons. `WorldMap._ready` defers to Lessons if `!intro_seen`. `nav_stabilization` returning-player routing check **FAILED** (1 case) — needs diagnosis. | **PARTIAL / UNVERIFIED** |
| WorldMap → StoryIntro → MiniLesson → Play | WorldMap mission markers route to `story_intro (*_intro)` → `mini_lesson` (`world_map_screen.gd`). `MiniLesson._start_gameplay` marks `learned+explored` (non-mastery) and routes to Play/Mastery — **gate bypass (audit F1)**. Not directly exercised as a full green nav test; `nav_flow_test` marker routing **FAILED** in headless. | **FAIL/PARTIAL** (code-known bypass; test mismatch) |
| LEARN → EXPLORE → SIMULATE → PLAY → RESULTS | Session Hub enforces `learned AND explored` for Play (`session_hub_screen.gd`). Learn marks learned→Hub; Explore complete marks explored→Hub; Simulate marks simulated→Hub; Play runs session questions→`SessionEnd`. `m3`/`m4` **PASS** for content/Play mechanics (m4 drove 95 through Play); hub-gated UI flow not fully covered by executed harnesses. | **PASS (mechanics)** / **UNVERIFIED** (full Hub UI gate journey in GUI) |
| Solo gameplay | Default mode solo; `SaveService` solo progress/points; Play uses `active_points()`. `m3`/`m4`/`flow` solo paths **PASS**. | **PASS** |
| Group gameplay | Home GROUP → Survivor multi-select (2–4) creates placeholder roster; Play pass-and-play overlay; `earned[]` anti-farm. `m4` includes group flows (**overall 155/0 PASS**). Naming UI reachability is a known issue (audit F4) — **not a passing user journey end-to-end**. | **PARTIAL** (scoring mechanics PASS; naming flow FAIL by code) |
| Session completion / progression unlocking | `Progress.region_unlocked` chain, `session_complete`, badges, `SessionEnd` bridges (simile→car_breakdown, personification→map_damaged, mastery→final_congrats; **metaphor bridge missing** per audit F3). `m3`/`m4`/`flow` completion-related checks **PASS**. | **PASS (mechanics)** / **FAIL** (metaphor bridge/copy gaps per audit) |
| Back navigation from secondary screens | Badges/Progress/Bag/HowTo/Settings Back → `home` (code). Mastery Briefing/Sort → Learn/Explore → Hub (not Mastery). Play Leave → `WorldMap`. No global back stack. Utility nav from Home planks **PASS** in `flow_test`; return-context cases (WorldMap/Hub→utility→back) **not tested**. | **PARTIAL** (Home-origin PASS; context-loss per audit F2) |

---

## 6. Known regressions / risks (baseline, do not fix)

1. **Nav harness failures (28 checks):** `nav_flow_test` and `nav_stabilization_test` red. Triage needed: stale tests vs implementation drift vs headless timing/QA-save I/O.
2. **QA save I/O warnings (error 12/1):** Headless + QA profile intermittently fails temp save/rename; may mask persistence issues in harness assertions.
3. **Audit-confirmed FAILs (P0):** F1 gate bypass, F2 broken back context, F3 missing metaphor/ending copy, F4 group naming, F5 intro flag divergence.
4. **Settings effect gap:** Theme/Font persist but do not render (F6). **UNVERIFIED** as a "regression" vs never-implemented effect — treat as baseline gap.
5. **Exit leaks:** ObjectDB/resource leaks at harness exit (non-player-facing baseline noise).

---

## 7. Untested functionality

- **`qa_fresh_flow` GUI** (visible fresh-player screenshots, real viewport) — skipped.
- **`save_probe`** — skipped (unsafe).
- **Full Hub-gated UI journey** in a visible run: Home → Survivor → Lessons/Story → WorldMap → MissionMap → SessionHub → Learn → Explore → Simulate → Play → SessionEnd (all 10 sessions) as a human/GUI flow.
- **Return-context back navigation** from WorldMap/SessionHub/Mastery into utility screens.
- **Android device**: install, touch, safe area, rotation/landscape behavior on device, background/resume, performance, audio latency.
- **DOCX binary row diff** (question/lesson text fidelity vs `TAGORA_10_SESSIONS-REVISED.docx`).
- **P7 visual parity** (PDF page 7 states vs app).
- **Accessibility/readability** at font-size steps (settings currently non-effective).

---

## 8. Regression baseline matrix (for future phases)

| Area | Baseline evidence | Must not regress |
|---|---|---|
| Navigation | `flow_test` 34/0; nav harnesses red (triage) | Splash/Home/Lessons/Story/WorldMap/MissionMap/Hub/Play/SessionEnd/Mastery/Finale routing; Crash Site YES→SIMILE map |
| Progression gates | `m3/m4` pass lock/content checks | Simile→Metaphor→Personification→Mastery unlock chain; band/session/level locks; Play gate (Hub) |
| Save/load | QA I/O warnings present; migration checks partially pass in nav_stab | Atomic writes, schema v2, no production overwrite, `ending_seen`/`learned`/`explored`/`simulated`/clears persist |
| Player identity | `flow_test` survivor cards; code audit | Solo name, survivor, 8-roster selection; group 2–4 |
| Group scoring | `m4` group flows pass | `earned[]` anti-farm, per-player points, pass-and-play rotation |
| Questions/answers | `m3/m4` content/engine pass; 95/95 through Play | 95 counts/types, mcq/typed/typed2/arrange checks, normalization, `display_tiles` stability |
| Hearts/attempts | Code + `m4`/play mechanics pass | 3 attempts, 3 hearts/session, hints, encouraging feedback, game-over continue |
| Timers/hints | `m4` timer rules pass | mcq/mastery 10s, typed/typed2/arrange 30s, hint shown |
| Results/milestones | `flow_test`/`m3` finale/mastery pass | SessionEnd stats, badges, finale 2-stage, `story_complete`, mission-complete routing (metaphor bridge gap is baseline) |

---

## 9. Recommended implementation order (for approval before Phase 1)

1. **Triage nav harness failures first** (confirm stale test vs real regression) — do not "fix" implementation to satisfy a stale harness without proof. Re-run with verbose/timing if approved; compare harness expectations to current `SCREEN_INVENTORY` contracts.
2. **Phase 1 — Return navigation** (F2/F7/F10): `Flow.return_scene` with Home fallback. Low risk, high UX value.
3. **Phase 2 — Gate unification** (F1/F5): remove MiniLesson force-marks; unify WorldMap routing to MissionMap→Hub; fix intro-flag divergence. **Highest product risk/impact — requires explicit design approval.**
4. **Phase 3 — Session endings** (F3): render `sessions.json` ending copy + metaphor bridge.
5. **Phase 4 — Identity** (F4/D6): group naming reachability + `has_profile` migration.
6. **Phase 5 — Settings/Progress surfacing** (F6/F8/F9): effect wiring and Progress buckets (after confirming client scope for Push/Music/Heart Jar).
7. **Phase 6 — Cleanup + pilot** (F11–F14, U1–U4): orphan removal/archive, docx diff, Android device pilot, P7 visual diff.

Each phase: headless harness baseline → targeted change → harness + fresh-profile GUI replay → approval gate.

---

## 10. Phase 0 completion

Phase 0 baseline verification is complete. **Stopping here as required.** No Phase 1 (or later) work has started.

**Next step (requires your explicit approval):** approve triage of `nav_flow_test`/`nav_stabilization_test` failures and/or approve Phase 1 return-navigation implementation plan.
