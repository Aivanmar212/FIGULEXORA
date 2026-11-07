# PHASE 1 REPORT — FRAMEWORK SELECTION AND ARCHITECTURE (FIGULEXORA)

**Date:** 2026-11-07 · **Mode:** PLAN/PREPARE only · **Production implementation:** NOT started
**Approved so far this turn:** direction A1–A19, content rules B, recommendations C (partially). This report **is not** approval of Phase 2.

---

## 1. What was done (this session, Phase 1)

### 1.1 Completed and verified ✅
| Item | Evidence |
|------|----------|
| Workspace integrity re-verified; empty project skeleton created at `D:\FIGURIXORA\{assets,data,scenes,scripts,shaders,tools,docs}\…` | directory listing (empty dirs only; zero game files; zero `project.godot`) |
| Eight-character roster feasibility — **PASS** | `survivor_screen.gd` renders `GameData.characters()` dynamically; `characters.json` is data-driven; no code change needed beyond 5 added entries + 8 portraits |
| Portrait-specific surface mapped | viewport 1080×1920; all 7 backdrop SVGs 1080×1920; all 21 screens inventoried with redesign classes A–E (PHASE1_ROSTER_SCREENS_REUSE.md §2) |
| Reusable dependency inventory complete | 7 managers + 12 UI components + data layer + world layer (34 files) catalogued with reuse/rebuild verdicts and exact obsolete-file exclude list (PHASE1_ROSTER_SCREENS_REUSE.md §3) |
| Timer rules vs DOCX — **CONFIRMED** | `time_limit` data extracted: MCQ=10 (all), typed/typed2/arrange=30 (S2/S3/S5/S6/S8/S9), mastery all=10; matches DOCX verbatim (PHASE1_CONTENT_MIGRATION_VALIDATION.md §4) |
| Question type × level matrix — **CONFIRMED** | JSONs match DOCX exactly for all 95 items (PHASE1_CONTENT_MIGRATION_VALIDATION.md §4) |
| 95 questions source-to-data preliminary conformance | **Executed** read-only check: 71/95 OK; 24 flags, all explained (19 false positives — arrange directions text verbatim in DOCX; 5 mastery items lack DOCX-source explanations; 1 S10 L2 documented answer-form anomaly). Zero wrong answers vs DOCX (PHASE1_CONTENT_MIGRATION_VALIDATION.md §5) |
| Session endings — all 10 confirmed present & faithful | `sessions.json.ending` diffed against DOCX text (S1…S10) ✔; wiring gap (9 of 10 unwired) confirmed (§8) |
| Content inconsistency catalog consolidated | 20 items C-1…C-20 with dispositions (§10 same doc) |
| Requirements vs mockup examples separated | §9 same doc |
| Offline evaluation of every Phase-1 deliverable document | this folder `FIGULEXORA_PLANNING/PHASE1/` (11 files) |

### 1.2 Proposed (awaiting your §D ratifications) 🟡
Empty-skeleton → real project in Phase 2 · Android config values in PHASE1_LANDSCAPE_ANDROID_CONFIG (green-lit only after approval) · git remotes/hooks · asset pipeline budgets · Y2K UI component kit · test harness ports · Phase acceptance gates as written.

### 1.3 Assumed ⚪
- DOCX > PDF on conflicts; PDF = art direction; DOCX = content (ratified §A.18–19)
- New save namespace; no TAGORA import (ratified §C.2)
- English-only v1.0 (ratified §C.10)
- Mobile renderer; Compatibility fallback only on device-test failure (ratified §A.8 + D-20)
- 3D dioramas for Jungle/River/Repair + 2D cockpit for Mastery (D-21)

### 1.4 Not tested ❌
On-device orientation lock · manifest permission merge · APK/AAB sizes · FPS/memory · TTS voices on target devices · all new suites (none exist yet) · any visual result (nothing rendered yet) · Unity comparison (skipped by your instruction).

### 1.5 Requires user decision 🔴 (blocking Phase 2 *kickoff*)
**D-01** application id (`ph.educ.figulexora`?) · **D-03** keystore custody · **D-06** Play vs internal APK · **D-04** orientation lock strictness · **D-20** fallback trigger · **D-21** diorama mix · **D-23** icon art origin · **D-24** git remote.
Phase 4 gate adds: D-12 mastery timer · D-16 mastery L2 answer accept · D-17 non-source content policy · D-25 typo correction policy.

## 2. Deliverable manifest (this folder)
`PHASE1_REPORT.md` (this file) · `PHASE1_TECHNICAL_ARCHITECTURE.md` (ADRs 001–013) · `PHASE1_FOLDER_STRUCTURE_AND_GIT.md` · `PHASE1_LANDSCAPE_ANDROID_CONFIG.md` · `PHASE1_ASSET_PIPELINE.md` · `PHASE1_CONTENT_MIGRATION_VALIDATION.md` · `PHASE1_ROSTER_SCREENS_REUSE.md` · `PHASE1_UI_COMPONENT_ARCHITECTURE.md` · `PHASE1_TEST_STRATEGY.md` · `PHASE1_ACCEPTANCE_CRITERIA.md` · `PHASE1_DECISIONS_UPDATE.md`
Planning artifacts preserved at `D:\FIGURIXORA\FIGULEXORA_PLANNING\`; source PDF/DOCX untouched; `D:\TAGORA_dev` untouched (read-only inspection only, hashes not altered).

## 3. Explicit limitations & honesty notes
1. I did **not** re-run TAGORA_dev's compiled/test harnesses; their "PASS" records are self-reported (boot 79, reliability 27, session-flow 33 — from IMPLEMENTATION_REPORT.md). They will be re-executed under the FIGULEXORA namespace in Phases 3–4.
2. The preliminary content check was **read-only analysis**, not the Phase-4 CI validator; final verdict requires the upgraded diff (PHASE1-02 §6).
3. "✅ 71/95 OK" means: answers/explanations match DOCX after normalization; it is **not** a claim the questions are pedagogically sound.
4. The DOCX's 3 embedded images are CRC-corrupt; no DOCX visuals exist to migrate. All art derives from the PDF or new creation.
5. Time estimates in DEVELOPMENT_ROADMAP.md remain unvalidated against team capacity.
6. No image was generated; Phase 5 art does not exist yet.

## 4. What happens after your approval
Phase 2 only: `git init`; application id + landscape preset applied to a real `project.godot`; Splash→Home→world-scene→one-MCQ-timer slice APK; device profiling; `landscape_smoke_test` + compile check on FIGULEXORA; PoC perf report; **stop for your Phase 2 sign-off**. Nothing beyond Phase 2 until approved.

## 5. Direct questions to you (short form)
1. Ratify D-01, D-03, D-04, D-06, D-20, D-21, D-23, D-24 (Phase-2 blockers)?
2. Ratify D-12, D-16, D-17, D-25 (Phase-4 blockers) now or later?
3. Any §D correction outstanding I should fold into these documents before Phase 2?
