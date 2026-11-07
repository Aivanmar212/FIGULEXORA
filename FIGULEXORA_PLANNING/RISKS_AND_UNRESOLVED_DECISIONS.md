# RISKS AND UNRESOLVED DECISIONS — FIGULEXORA

Consolidates every conflict and open question raised in the audit. Items marked **DECISION REQUIRED** block the corresponding phase gate; items marked **ASSUMED** proceed unless the user vetoes.

---

## A. Decisions required before Phase 1

| ID | Question | Options | Recommendation |
|----|----------|---------|----------------|
| D-01 | **Android application ID** (`package/unique_name`) | (a) `ph.educ.figulexora` (b) `com.figulexora.app` (c) reuse `com.tagora.tagora` (not viable — brand) | (a) or (b); user chooses |
| D-02 | **Save namespace**: new empty save vs import TAGORA_dev save | (a) new save, no import (b) one-time import offer | (a) — cleanest; TAGORA_dev real save belongs to the old identity |
| D-03 | Release keystore custody & alias | user holds keystore; passwords never in repo | mandatory — user must generate/hold |
| D-04 | Orientation behavior: hard-lock landscape vs sensorLandscape | (a) landscape lock (b) sensorLandscape | (a) lock — "strict landscape" requirement |
| D-05 | Unity comparison slice | (a) skip (b) run a timeboxed Unity slice in Phase 2 | (a) skip — existing Godot proof outweighs; run only if mandated |
| D-06 | Distribution target: Google Play (AAB) vs sideloaded APK / internal share | (a) Play (b) internal APK | (a) preferred — requires $25 dev account; else (b) |

## B. Decisions required before Phase 4 / 6

| ID | Question | Options | Recommendation |
|----|----------|---------|----------------|
| D-07 | **"EDT CATEGORY LEVEL"** row meaning (Settings, PDF p2) | (a) category difficulty selector (b) translation of an editor affordance — drop it (c) rename to "Category Level" showing mastery per figure | (c) with real function, or (b) drop |
| D-08 | **"Hot Style — Default/Colored"** | (a) UI theme variant toggle (Default = current palette; Colored = per-category accents) (b) drop | keep if cheap (two palettes already exist); else drop — user chooses |
| D-09 | **Difficulty pills Safe / Beginner / Intermediate / Mastery** | (a) global difficulty affecting timers (b) labels for Mastery-unlock visibility (c) drop | (a) inverts DOCX unlimited-retry model → **drop**; or (b) re-purpose as cosmetic profile tag |
| D-10 | **8 survivors (PDF: Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie) vs 3 TAGORA_dev roles (explorer/scientist/medic)** | (a) ship 8 named roster — portraits + selection (b) keep 3 role characters | (a) matches PDF visual source (hierarchy A) — art cost 8 portraits; user confirms roster of 8 names |
| D-11 | **Badge set**: PDF names (Jungle Trail Explorer / River Routine Explorer / Rookie Helper / Map Master / Journey Home Hero) vs TAGORA_dev (Jungle/River/Repair/Language/Tagora Master) | (a) union/merged 5-badge set (names TBD) (b) PDF set (c) TAGORA_dev set | (a): Jungle Trail (S3) / River (S6) / Repair (S9) / Language Explorer (all 3 figures) / Tagora Master (S10) — keeps DOCX award hooks with PDF-ish naming |
| D-12 | **Timer for Mastery**: DOCX says "all items … 10 seconds" incl. construction, but S1–S9 arrange = 30 s | (a) 10 s all mastery (b) 30 s arrange / 10 s MCQ (consistent rule) | (b) consistent, kinder to learners; record deviation from DOCX verbatim line |
| D-13 | **Session endings**: approve `session_complete.tscn` + wiring all 10 (closes TAGORA_dev gap #1) | yes / no / defer | **yes** — required by DOCX End-of-Session texts |
| D-14 | In-app copy language | (a) English only (b) English + Filipino toggle | (a) v1.0; (b) Phase-8 stretch |
| D-15 | Store content rating & age band | Everyone / 5+ | Everyone — educational, no UGC |

## C. Conflict register (documented, not resolved unilaterally)

| ID | Conflict | Evidence | Proposed resolution |
|----|----------|----------|---------------------|
| C-1 | "Points and Hearts System", "Heart Jar", "Three Attempts" (PDF p7 cards V & VIII) | vs DOCX: "learners may try again as many times as needed", "without hearts", "no timer" in SIMULATE — repeated 20+ times | Follow DOCX (revised, dated 2026-10). Drop hearts/attempts; keep **points** reward + optional star system from DOCX |
| C-2 | MY PROGRESS shows "Attempts Used 3/3 — you used all 3 attempts" & attempt columns (PDF p3) | Same source revision conflict | Progress screen tracks **attempt classes** (first-try/second-try/3+ try) which is DOCX-compatible data; remove "3 attempts max" copy |
| C-3 | PDF mock = 10 levels per figure + progress "8/10"; DOCX = 30 per figure (3 sessions × 10) + Mastery 5 | PDF p3/p5/p6 vs DOCX all sessions | Follow DOCX; PDF mock numbers not binding; bars show 30 |
| C-4 | PDF totals "24/30 challenges completed", accuracy 67% | mock arithmetic inconsistent (18/30 actual sum) | mockup only — not implemented |
| C-5 | Badge availability shown "0/5" with Jungle badge "Earned!" pre-game | illustrative mock | real state from save |
| C-6 | Jungle map node duplication ("3" appears twice) | PDF p5 | mockup defect; correct 1–10 sequence |
| C-7 | RRL header duplicated on PDF p8 | cosmetic mockup | keep one; no action |
| C-8 | DOCX S10 internal: "All items are sentence construction… 10 seconds" vs Level 4 = MCQ | DOCX §S10 | L4 = MCQ (matches answer data + SIMULATE description); time per D-12 |
| C-9 | DOCX S5 narration "progress shows 3/10 fish caught" | vs "20/30" end-of-S5 | fictional narration preserved; not a data bug |
| C-10 | DOCX "Levels 21/30" (S3) and "Levels 20/30" (S6) | typos | interpreted as 21–30; recorded |
| C-11 | DOCX typos: "METHAPOR" (S10 L5), "Tagason Rescue" (PDF p3), "correctly explaining of figures" (S10 obj C), "completing the Repair Mission of Tagongon more vivid" (S9 obj C) | source text | preserved in source quotes; corrected in app copy with note in content audit |
| C-12 | DOCX S10 L2: "✅ ANSWER: A. mirror" vs arranged sentence | DOCX §S10 L2 | accepted answer = full sentence "The Tagongon river is a mirror." (per TAGORA_dev decision #2); pending user ratification |
| C-13 | PDF shows portrait screenshots in landscape deck | pages 2–3 | deck is the *reference*, not the spec; landscape re-layout mandatory |
| C-14 | "Points" exist in TAGORA_dev (235 pts) — PDF keep? DOCX no points for SIMULATE, PLAY points only | TAGORA_dev; PDF card VI praise | **Points retained for PLAY only**, no leaderboard, no currency |
| C-15 | Persistence of TAGORA real save (beta tester "Aivan") | prior logs | new namespace by D-02; no silent import |

## D. Risks (technical & product)

| ID | Risk | Severity | L | Mitigation / trigger |
|----|------|----------|---|----------------------|
| R-01 | **Copyright/licensing of art mockups** — PDF images look AI-generated; final art must be re-created, not traced 1:1 if licensing unclear | Medium | M | Commission/create original "in the style of" art; document provenance; user confirmation of AI-assistance policy |
| R-02 | PDF ≠ editable spec; small text unreadable | Medium | H | This audit captured readable content; remainder marked `[unreadable]`; user may supply higher-res slides |
| R-03 | New project folder creation accidentally lands inside TAGORA_dev | High | L | Create ONLY at `D:\FIGURIXORA\` per instruction; path assertions in scripts |
| R-04 | Mobile renderer incompatibility on budget Android (Vulkan missing) | High | M | Phase-2 device test; Compatibility fallback export; ASTC/ETC2 split |
| R-05 | Android TTS voices missing/unsuitable per device (Filipino words) | Medium | M | Graceful degradation (silent + captions always visible); Settings toggle "Narration" |
| R-06 | Verbatim question drift during JSON porting | High | M | Automated DOCX→JSON diff (Phase 4 gate); 0 mismatch acceptance |
| R-07 | Release keystore lost/leaked | High | L | User custody; never in git; backup offline; AAB re-sign impossible — treat as critical asset |
| R-08 | Asset pipeline overload (illustration quality bar of PDF) | High | H | Phase-5 style frames approved early; scope cap: 4 biomes, 8 portraits, 15 items, 5 badges |
| R-09 | Timeline slip from art dependency | Medium | H | Parallelize Phase 5 from Phase 3; weekly art checkpoints |
| R-10 | Scope creep (new features not in sources) | Medium | H | Freeze rule: only audit-approved scope; new ideas → backlog after v1.0 |
| R-11 | Data migration bug wiping player progress | High | L | Backup-then-migrate (existing pattern); migration unit tests; never test on real save |
| R-12 | Group-mode defects found post-freeze | Medium | M | Phase-6 group E2E; roster with 2–4 fake profiles |
| R-13 | Store rejection (metadata/privacy) | Low | M | Offline declaration; "Data safety" form; content rating |
| R-14 | Self-reported TAGORA_dev test results are taken as guarantee | Medium | H | All harnesses re-run against the FIGULEXORA namespace before Phase-3 gate is called "green" |
| R-15 | FIGURIXORA folder-name branding leaks into APK (app label) | Low | M | `config/name=FIGULEXORA`; icon/name checked at Phase-8 checklist |

## E. Assumptions (proceed unless user objects)

1. **A-1** FIGULEXORA is a fresh derivative codebase copied/adapted from TAGORA_dev; TAGORA_dev itself is never edited.
2. **A-2** DOCX is authoritative for educational content; PDF is authoritative for visual design; on direct conflict the DOCX wins for content, PDF for visuals, except C-1/C-2 where both documents lose to the *revised* DOCX.
3. **A-3** Godot 4.7.2 Mobile is the renderer; Unity comparison skipped unless D-05 = (b).
4. **A-4** English-first ship; Filipino place names preserved; Filipino narration optional via TTS if voices exist.
5. **A-5** No backend, accounts, ads, analytics; fully offline; no personal data collected.
6. **A-6** Existing TAGORA_dev SVG assets may be used as temporary in-Phase placeholders but must be replaced before release art sign-off.
7. **A-7** Workspace folder `D:\FIGURIXORA` keeps its name forever; APK-visible name is "FIGULEXORA".
8. **A-8** `FIGULEXORA_PLANNING/` is kept in the repo as project documentation and excluded from APK exports (`export_filter`).
9. **A-9** DOCX media is unrecoverable; all visuals derive from the PDF; no DOCX figures will be recreated by guesswork.
10. **A-10** Test device(s) for Phase 2/7 to be provided by user (minimum-spec Android).

## F. Open content questions

1. **OQ-1** Exact badge icons/order and the wording "Badges Earned: 0/5" — approve D-11 or revise.
2. **OQ-2** Survivor roster: 8 named (PDF) vs 3 roles (TAGORA_dev) — D-10; also gender balance and Filipino-name spellings (Dimple, Flor, Kate, Marie, Kai, Adrian, Ruby, Aivan ✔ all present in Zulk… in PDF; confirm "Aivan" spelling — matches the save file owner's name).
3. **OQ-3** Chapter/session select UX: PDF has no session hub; TAGORA_dev does. Keep the hub (superior navigation, already built) or mirror the PDF's mission-map-only flow? **Recommended: keep hub** — it implements the DOCX S1–S10 structure; document deviation.
4. **OQ-4** Adaptive icon art: derive from PDF key art or commission new?
5. **OQ-5** "Explorer Flashlight", "Helicopter Part", "Map Pieces" item *functions* (usable vs cosmetic) — PDF implies collectible statuses only; recommended: cosmetic + checklist, no power-ups (keeps educational integrity). Confirm.
6. **OQ-6** Mastery lock message copy ("Complete all three adventures…" vs progress-gated sequentially) — copy finalization in Phase 4.
7. **OQ-7** Home red **X** behavior: exit-confirm dialog vs no-op. (a) exit confirm (Android-typical) (b) hide X. Recommended (a).
8. **OQ-8** Settings "Push ON/OFF (Play sound / Music)" vs separate Sound toggle — merge into one "Music" + one "Sound effects" toggle; final labels in Phase 4.

## G. Process / governance
- **G-1** Approval of this audit = authorization to start Phase 1 only; each later phase requires its gate.
- **G-2** Any change to accepted answers/explanations in `questions/*.json` requires a written diff note reviewed against this report.
- **G-3** All test claims in future reports must state what was executed vs inferred.
- **G-4** This file is updated (new IDs appended) whenever a decision is taken; decisions are never deleted, only superseded with a note.

## H. Known technical debt carried from TAGORA_dev (to fix in FIGULEXORA)
1. Session-ending interstitials unwired (only S10 finale) — fix in Phase 3 (D-13).
2. `time_limit` not enforced at runtime — fix in Phase 3.
3. Android preset portrait + `handheld orientation=1` — fix in Phase 1.
4. Paint/theme was placeholder SVG in places — replaced by Phase 5.
5. `tools/flow_test.gd` obsolete (old 4-mission model) — delete/replace in the port; do not port stale harness.
6. Group gameplay untested; map-3D interaction with new bands untested; TTS untested on-device — all scheduled in Phases 6–7.
7. Real save `tagora.cfg` was mutated historically by testing (recovered) — irrelevant for FIGULEXORA (new namespace) but a process lesson: `save_guard` pattern mandatory.

---

## Decision log (empty until user signs off)
| Date | ID | Decision | By |
|------|----|----------|----|
| 2026-11-07 | — | Audit presented; awaiting approval | — |
