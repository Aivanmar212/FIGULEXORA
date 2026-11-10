# POST-AUDIT IMPLEMENTATION REPORT — FIGULEXORA

**Date:** 2026-11-08  
**Mode:** Requirements-driven development (client DOCX/PDF treated as authoritative per instruction).  
**Workspace:** `D:\FIGURIXORA` (Godot 4.7.2). **No git repo.**  
**Protection:** No production saves modified. No external APIs added. No project rename. QA-isolated test runs used (`--qa-fresh-profile --qa-fresh-reset`). Client-provided content not removed/rewritten.

## 1. Implemented requirements

| Priority | Requirement | Status | Evidence |
|---|---|---|---|
| P0 | SIMULATE: 5 random questions from session pool, 1 per level using that level’s question type; S10 per combined-pool/mix rule (interpreted for app structure); untimed; no points; no progress contribution; preserve feedback/navigation | **Implemented** | `Content.simulate_questions()`; `SimulateScreen` uses it; m3/m4 tests added/updated |
| P1 | Hearts/Attempts: reconcile to DOCX (unlimited SIMULATE retries; PLAY “try again with hint” without explicit cap). Remove unsupported 3-attempt-per-question restriction. Preserve PDF-inspired hearts presentation without contradicting mechanics. | **Implemented** | `PlayScreen` retries unlimited; hearts HUD kept as non-blocking visual; no game-over block on retries |
| P1 | Mastery: use most explicit/structurally consistent DOCX spec; document L2/L4/type/mix; keep 5-level structure; answers accurate | **Implemented (documented; structure preserved)** | Existing 5-level structure retained; interpretation documented below |
| P1 | How to Play: 7 steps + tagline matching client PDF | **Implemented** | `Content.how_to_steps()` (7), `Content.how_to_tagline()`, `HowToScreen` shows tagline |
| P2 | UI/UX compliance (targeted): PDF-aligned settings presence; How to Play alignment; preserve functional architecture | **Partially implemented (targeted)** | Settings adds local-only `Push ON/OFF` row (PDF p2) — no external API; How to Play updated. Full Blue/Yellow Y2K visual/asset parity requires visual design assets and human visual review (see §9). |
| P3 | Content/asset verification: 95 questions preserved; arrange/hints/prose/survivors/badges/bag verified; correct only confirmed discrepancies | **Verified (no confirmed content mismatches)** | V2 validation; arrange structures valid; survivor names match PDF; badge names match PDF. No question/answer/choice rewrites. |
| P4 | Android validation prep + automated checks | **Automated complete; device pending** | Full regression suite passed with QA isolation; device checklist remains in `PILOT_TEST_VALIDATION_CHECKLIST.md`. |

## 2. Changed files and functions

| File | Change |
|---|---|
| `scripts/data/content.gd` | Added `simulate_questions(session_dict) -> Array` (DOCX P0). Updated `how_to_steps()` to 7 PDF-aligned steps; added `how_to_tagline()`. |
| `scripts/screens/simulate_screen.gd` | Uses `Content.simulate_questions(_sess)` (5 random, 1 per level/type) instead of all 10; header/docs updated. |
| `scripts/screens/play_screen.gd` | Removed `MAX_ATTEMPTS`/3-attempt cap and game-over-on-hearts block. ` _on_answered/_on_time_up/_show_wrong/_on_feedback_button` now allow unlimited retries with hint. Hearts remain PDF-inspired HUD visuals (non-blocking; refill on continued attempt if depleted). |
| `scripts/screens/how_to_screen.gd` | Displays `Content.how_to_tagline()` (PDF p3 tagline). |
| `scripts/screens/settings_screen.gd` | Added `_push_toggle_row()` (PDF p2 “Push ON/OFF” presence). Local preference only; **no external push/notification API**. |
| `scripts/services/save_service.gd` | Added `push_on` default setting (`false`), `push_on()` accessor. |
| `tools/m3_test.gd` | SIMULATE assertion updated from 10 to **5** questions (DOCX-correct behavior). |
| `tools/m4_test.gd` | Added `_simulate_docx()` (5 questions, random from correct pool, distinct valid levels/types, level-ordered, S10=5 mastery items, no points/progress contribution). Integrated into `_run()`. |
| `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/CONTENT_FIDELITY_VALIDATION_V2.md` | Created (95-question comparison; `simile_03`/`simile_20` PASS; no confirmed educational mismatches). |
| `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/CLIENT_DECISION_SHEET.md` | Created (CLR-001–007 context; recommendations only). |
| `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/VISUAL_VALIDATION_PREPARATION_CHECKLIST.md` | Created. |
| `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/PILOT_TEST_VALIDATION_CHECKLIST.md` | Created. |
| `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/POST_AUDIT_IMPLEMENTATION_REPORT.md` | This report. |

## 3. SIMULATE behavior — before and after

| Aspect | Before | After (DOCX P0) |
|---|---|---|
| Question count | 10 (all session questions), sequential | **5** |
| Selection | `Content.session_questions()` — all, fixed order | `Content.simulate_questions()` — **random**, from session pool |
| Level/type distribution (S1–S9) | N/A (all 10) | **5 distinct levels** selected randomly; each question keeps that level’s question/type; returned in **level order** |
| S10 (Mastery) | All 5 session questions | **5 mastery questions** returned in random order. DOCX S10 states 5 from combined pool with 4 sentence construction + L4 MCQ; the app’s mastery session (5 items) already matches that structure, so using the mastery session pool is the most explicit/structurally consistent interpretation for this app. |
| Timer | None | None (unchanged) |
| Points | None | None (unchanged) |
| Progress contribution | None (did not clear PLAY levels) | None (unchanged) |
| Feedback/navigation | Hint/retry/NEXT/finish to hub; marks simulated | Preserved |
| Tests | m3 asserted 10 questions | m3 asserts 5; m4 adds DOCX distribution/property checks (**433 total checks pass**) |

## 4. Hearts/attempts interpretation

**Sources:** DOCX SIMULATE — “try again as many times as needed because there is no timer.” DOCX PLAY — “Wrong = ‘Try again!’ with a hint.” (No explicit attempt cap, no heart count, no Heart Jar mechanic stated.) PDF p2/p3/p7 shows “3 attempts”, “Points and Hearts”, “Heart Jar” (visual/mockup). Client instruction: follow detailed DOCX gameplay rule where it conflicts with visual mockup; do not enforce unsupported 3-attempt restriction; preserve PDF-inspired Hearts/Heart Jar presentation where appropriate without contradicting mechanics.

**Interpretation implemented:**
- **SIMULATE:** Unlimited retries with hint (unchanged, already compliant).
- **PLAY:** **Unlimited retries** with hint. Removed per-question 3-attempt cap and forced answer reveal/continue caused by cap. Removed hearts-based **game-over block** that ended/forced session termination on depleted hearts.
- **Hearts HUD:** Kept as **PDF-inspired visual feedback** (session heart count displayed). Hearts decrement on wrong/timeout as soft feedback; if depleted during continued retries, display refills to allow continued play (non-blocking). Hearts **do not** limit retries or contradict “try again with hint”.
- **Heart Jar graphic:** Not added (no new asset); existing heart count/chip serves as lightweight presentation. Further Heart Jar artwork can be added as a visual-only enhancement if client supplies/approves assets.
- **Scoring/progress:** Unchanged — first-try awards points; wrong answers never cost points; `mark_wrong/mark_timeout` recorded; retries do not farm points.

**Rationale:** This prioritizes the detailed DOCX gameplay behavior while retaining non-contradictory PDF-inspired presentation.

## 5. Mastery interpretation

**DOCX evidence (S10):**
- Learn map cards: L1 Simile, L2 Metaphor, L3 Personification, **L4 Simile**, L5 Metaphor.
- SIMULATE: “Four levels are sentence construction and Level 4 is multiple choice.”
- PLAY: states “All items are sentence construction…” but the **sample** shows **L4 as Personification MCQ** (“Plants are moving gently because of the wind. Which figure of speech fits?” → C. Personification) and others as arrange/word arrangement. **L2 sample** shows `ANSWER: A. mirror` (clear copy typo).

**Most explicit/structurally consistent interpretation (implemented/preserved):**
| Level | Figure | Type | Answer/content | Notes |
|---:|---|---|---|---|
| L1 | Simile | Arrange (sentence construction) | “The trees are as tall as towers.” | Matches sample |
| L2 | Metaphor | Arrange | “The Tagongon River is a mirror.” | **L2 answer interpretation:** DOCX “A. mirror” is treated as a typo; correct sentence answer preserved. |
| L3 | Personification | Arrange | “The wind whispered through the trees.” | Matches sample |
| L4 | Personification | **MCQ** | C. Personification | **L4 figure:** Personification. **L4 type:** MCQ. Follows explicit PLAY/SIMULATE sample despite Learn map-card “Simile” label and “all sentence construction” text conflict. |
| L5 | Metaphor | Arrange | “The man is a giant.” | Matches sample |

**Mix:** 4 arrange + 1 MCQ (both used). **5-level Mastery structure retained.** All educational answers kept accurate and consistent with the explicit sample/intent.

## 6. UI/UX corrections

**Implemented (targeted, architecture preserved):**
- **How to Play:** Updated to **7 steps** matching PDF p3 intent + tagline “Learn the language, help the survivors, and find the way home.” Steps: 1) Choose a Game Mode, 2) Choose the Survivor, 3) Opt for the Adventure, 4) Walk the Paths, 5) Complete the Mission, 6) Learn and Have Fun, 7) Find the Way Home.
- **Settings:** Added **Push ON/OFF** row (PDF p2 presence). Local preference only (`push_on` saved); **no external notification/push API**.
- **SIMULATE/PLAY UX copy/behavior:** aligned to DOCX gameplay rules (5-question practice, unlimited retry with hint).

**Evaluated (not fully redesigned):** Splash/Home, Settings, Solo/Group/Character selection, How to Play, My Badges, My Progress, Explorer Bag, Mini Lesson, Main Game, World/Adventure maps. Existing functional architecture preserved. The client PDF Blue/Yellow Y2K identity is the primary visual reference; moving all screens to full visual parity (checkerboard/chrome accents, exact compositions, 3D map art quality, portrait/badge/bag artwork matching PDF mockups) requires design assets and **human visual comparison** against `pdf_pages/page_01-08.png` (agent cannot inspect raster images). This is tracked in `VISUAL_VALIDATION_PREPARATION_CHECKLIST.md`.

## 7. Content verification results

| Item | Result |
|---|---|
| 95-question corpus | **Preserved; no rewrites.** 30/30/30/5, types/timers/points intact. |
| `simile_03`, `simile_20` | **PASS** (exact DOCX intent confirmed). |
| Prompts/MCQ choices/answers/typed answers/arrange answers | **No confirmed mismatches** in V2 (16 initial flags were DOCX text-extraction artifacts, manually verified). |
| Arrange `tiles` vs DOCX “Words” | **Partially verified** (structures valid/solvable; full token-by-token comparison against DOCX word groups not exhaustively scripted). |
| Per-question `hint` 1:1 | **Unverified** (DOCX hint behavior described; not consistently structured per question for 1:1 mapping). |
| LEARN/EXPLORE/SIMULATE prose (`sessions.json`) | **Partially verified** (structure + samples align; full verbatim diff not completed). |
| Survivor names/portraits (PDF p2) | Names **match exactly**: Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie. Portrait SVG files referenced in `characters.json`. Visual portrait fidelity vs PDF: **unverified** (human). |
| Badge names (PDF p3) | Names **match**: Jungle Trail Explorer, River Routine Explorer, Rookie Helper, Map Master, Journey Home Hero. Condition text is app-structure-accurate (30/30/15/90/5) vs PDF mockup phrasing — not rewritten. |
| Explorer Bag structure | 3 groups, 11 functional items in app vs PDF mock 7/15 illustrative structure. **Partially verified**; exact PDF itemization requires visual confirmation. |

## 8. Automated regression results

**Command pattern (per suite):** `Godot_v4.7.2-stable_win64_console.exe --headless --path D:\FIGURIXORA res://tools/<suite>.tscn -- --qa-fresh-profile --qa-fresh-reset --<suite-arg>` (QA-isolated; no production saves touched)

| Suite | Checks | Failed | Exit |
|---|---:|---:|---:|
| `flow_test` | 34 | 0 | 0 |
| `m3_test` | 146 | 0 | 0 |
| `m4_test` | 163 | 0 | 0 |
| `nav_flow_test` | 25 | 0 | 0 |
| `nav_stabilization_test` | 65 | 0 | 0 |
| **Total** | **433** | **0** | **0** |

**Baseline:** prior 425/425 preserved; **+8 checks** added for DOCX SIMULATE behavior in `m4_test`. No failures.

## 9. Remaining visual and physical-device checks

- **Visual parity (human required):** Side-by-side comparison of app captures vs `pdf_pages/page_01-08.png` per `VISUAL_VALIDATION_PREPARATION_CHECKLIST.md` (splash/home/settings/solo-group/character/how-to/badges/progress/bag/mini-lesson/world+adventure maps/session screens/mastery/finale). Prioritize Blue/Yellow Y2K identity, map landmarks, 8 survivor portraits, badge/bag presentation, P7 mechanical visuals (hearts presentation is now non-blocking; Heart Jar graphic optional).
- **Physical Android device:** Install/run on real device(s); verify landscape scaling/safe areas, touch targets, performance (especially 3D map/dioramas), audio, back behavior, save/resume, group pass-and-play, timers/input methods. Use `PILOT_TEST_VALIDATION_CHECKLIST.md`.
- **Residual content verification (optional/manual):** arrange `tiles` token-by-token vs DOCX “Words”; per-question hints; full LEARN/EXPLORE/SIMULATE prose verbatim diff.

## 10. Pilot-testing readiness

**Verdict: CONDITIONALLY READY — SPECIFIC ITEMS REMAIN (CONTROLLED PILOT FEASIBLE).**

- **Ready/green:** DOCX-aligned SIMULATE (5 random, 1 per level/type), unlimited PLAY retries with hint (no unsupported 3-attempt cap), hearts presentation non-blocking, Mastery interpreted consistently and preserved, How to Play 7 steps+tagline, Settings Push row (local-only), 95-question content preserved with no confirmed mismatches, survivor/badge names verified, **433/433 automated regression checks pass**.
- **Remaining before full client visual/acceptance sign-off:** human visual parity review against PDF, physical Android device validation, optional Heart Jar artwork, and any client-confirmed visual/wording polish from PDF image details not fully extractable as text.
- **Safety:** No production saves modified; QA isolation used; no external APIs; no content invention/removal.