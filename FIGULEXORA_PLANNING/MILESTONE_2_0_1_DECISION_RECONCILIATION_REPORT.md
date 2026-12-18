# FIGULEXORA — MILESTONE 2.0.1
## DECISION RECONCILIATION & CLIENT ALIGNMENT REVIEW

**Type:** Planning-only phase (no production file modifications)
**Branch:** `wip/pre-world-map-transform`
**Engine baseline:** Godot 4.7.2-stable, Mobile renderer, landscape 1920×1080
**Content baseline:** 95 PLAY items verified against `TAGORA_10_SESSIONS-REVISED.docx` (0 discrepancies, exit 0)
**Milestone 1.1 classification:** ACCEPTED

---

## 0. Executive Summary

Milestone 2 concerns three areas only: **World Map UI**, **Figure-Map Transitions**, and **Badge Award Flow**. The repository already contains substantial implementations of all three (3D world map, `AdventureTransitionModal`, 5-badge award logic). This report reconciles the remaining open decisions and client-reference questions before any Milestone 2 implementation is authorized.

**Final classification: CONDITIONALLY ALIGNED.** Implementation may proceed only after the user ratifies the approval checklist in §8. No production files were modified by this phase.

---

## 1. Deliverable 1 — Decision Reconciliation Report

### 1.1 Decisions essential to Milestone 2 (must be ratified before build)

| ID | Topic | Current state in repo | Recommendation |
|----|-------|----------------------|----------------|
| D-01 | Android application ID | `ph.educ.figulexora` already set in `export_presets.cfg` | Ratify as-is |
| D-04 | Orientation behavior | Landscape lock already set (`screen/orientation="landscape"`) | Ratify landscape-only; no portrait reflow |
| D-10 | Survivor roster (8 named vs 3 roles) | `data/characters.json` already has 8 named survivors | Ratify 8 named |
| D-11 | Badge set | `scripts/data/game_data.gd` already uses PDF 5-badge set | Ratify PDF 5-badge set (see §3 caveat) |
| D-13 | Session-ending interstitials | All 10 endings wired in `data/sessions.json` + `session_end_screen.gd` | Ratify wired endings |
| C-1 | Hearts / attempts | Hearts removed; unlimited retries retained | Ratify DOCX-wins resolution |
| C-14 | Points scope | Points awarded in PLAY only | Ratify |

### 1.2 Decisions required for later milestones (not blocking M2)

| ID | Topic | Target milestone |
|----|-------|------------------|
| D-07 | "EDT CATEGORY LEVEL" settings row | Phase 4/5 |
| D-08 | "Hot Style" toggle | Phase 4/5 |
| D-09 | Difficulty pills (Safe/Beginner/Intermediate/Mastery) | Phase 4/5 (recommend drop or cosmetic) |
| D-12 | Mastery timer 10 s all items | Already implemented; record deviation from DOCX |
| D-14 | In-app language (English first) | Phase 8 |
| D-15 | Store content rating | Release |
| D-16 | Mastery L2 accepted full sentence | Recorded; no change |
| D-17 | Non-source content tagging | Recorded; no change |
| OQ-4 | Adaptive icon art | Release |
| OQ-5 | Explorer Bag item functions (cosmetic vs usable) | Phase 4/5 |
| OQ-6 | Mastery lock message copy | Phase 4 |
| OQ-7 | Home red X behavior | Phase 4 |
| OQ-8 | Settings push/music merge | Phase 4 |

### 1.3 Optional / out of current scope

- D-05 Unity comparison slice (skip unless explicitly mandated).
- D-02 save import (new empty save already chosen; no import).
- D-03 release keystore custody (user-held; not a code task).
- D-06 distribution target (Play vs sideload) — release decision.
- Android portrait reflow — explicitly **not required** under the landscape lock; would be a major layout change and is out of M2 scope.
- 2D replacement of the 3D World Map — explicitly prohibited by preservation rules.
- Group-mode deep E2E and TTS on-device — Phases 6–7.

### 1.4 Updated decision log (reconciled)

| Date | ID | Decision | Status | Evidence |
|------|----|----------|--------|----------|
| 2026-11-07 | D-01 | Android package ID | Ratified/Implemented | `export_presets.cfg` `ph.educ.figulexora` |
| 2026-11-07 | D-02 | New empty save, no import | Ratified | `save_service.gd` new namespace |
| 2026-11-07 | D-03 | User holds release keystore | Open (release) | User custody |
| 2026-11-07 | D-04 | Hard landscape lock | Ratified/Implemented | `screen/orientation="landscape"` |
| 2026-11-07 | D-05 | Unity comparison slice | Skipped (default) | Report 11 §A |
| 2026-11-07 | D-06 | Distribution target | Open (release) | Pending user |
| 2026-11-07 | D-07 | EDT category level | Pending Phase 4 | Settings row |
| 2026-11-07 | D-08 | Hot Style toggle | Pending Phase 4 | Settings row |
| 2026-11-07 | D-09 | Difficulty pills | Dropped/re-purpose | Conflicts with unlimited retry |
| 2026-11-07 | D-10 | 8 named survivors | Ratified/Implemented | `data/characters.json` |
| 2026-11-07 | D-11 | 5-badge PDF set | Ratified/Implemented* | `scripts/data/game_data.gd` |
| 2026-11-07 | D-12 | Mastery timer 10 s all items | Ratified/Implemented | `content.gd` comment D-12 |
| 2026-11-07 | D-13 | Session endings wired | Ratified/Implemented | `data/sessions.json` (10 endings) |
| 2026-11-07 | D-14 | English-first ship | Ratified (v1) | A-4 |
| 2026-11-07 | D-15 | Content rating Everyone | Pending release | — |
| 2026-11-07 | D-16 | Mastery L2 accepted full sentence | Recorded | `verify_docx_content.py` |
| 2026-11-07 | D-17 | Non-source tagging | Recorded | Content JSON |
| 2026-11-07 | D-19 | Group mode names-only pass-and-play | Pending confirmation | Phase 3 note |
| 2026-11-07 | D-21 | Diorama strategy for mission scenes | Pending confirmation | Phase 3 note |
| 2026-11-07 | D-24 | Git remote | Blocked on Git install | — |
| 2026-11-07 | D-25 | Typo correction policy | Recorded | Content audit |
| 2026-11-07 | C-1 | Hearts dropped (DOCX wins) | Resolved | `play_screen.gd` |
| 2026-11-07 | C-14 | Points PLAY only | Resolved | `GameData` / `SaveService` |

\* D-11 caveat: `badge_rookie` is awarded on **15 first-try clears**, while the PDF condition text reads "Answer 15 challenges correctly." See §3.

Decision IDs D-18, D-20, D-22, D-23 do not appear in the current decision log; no reconciliation action is required unless a future audit introduces them.

---

## 2. Deliverable 2 — Client Visual Alignment Report

### 2.1 Intended orientation and aspect ratio

Evidence:
- `Blue Yellow Y2K Project Presentation.pdf` — all 8 pages are exactly 1440×810 pt (16:9 landscape).
- PDF cross-page finding: "Orientation: every page is 1440×810 (16:9 landscape). Individual mockups inside pages are largely portrait-framed screenshots placed on a landscape slide. The app itself must be landscape."
- Client world-map reference image `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` is 661×529 (landscape, ~1.25:1).
- Current runtime capture `world_map_refs/current_map.png` is 1904×902 (landscape).

### 2.2 Current project orientation settings

- `project.godot`: viewport 1920×1080, `canvas_items` + `expand` (landscape design space).
- `export_presets.cfg`: `screen/orientation="landscape"`, `package/unique_name="ph.educ.figulexora"`.
- Runtime portrait support exists only for intro screens via `UIKit.set_presentation(true)` (1080-wide adaptive canvas). The World Map and gameplay screens are landscape.

### 2.3 Recommendation (no settings changed by this phase)

1. **Orientation stays landscape.** This matches the client PDF (16:9), the world-map reference (landscape), and the existing gameplay layout.
2. **Android lock is already correct** in the export preset; the remaining work is physical-device verification (safe areas, notches, touch targets), not a settings change.
3. **Portrait reflow is not required** for M2 and is out of scope unless the user explicitly changes the orientation requirement.
4. **Tablet adaptation** is currently handled by `expand` aspect; no dedicated tablet layout exists. If tablet-specific composition is required, that is a separate, later task.

### 2.4 Can the current 3D map preserve the client's visual identity?

Yes, with alignment work rather than replacement:
- The client reference is a **2D hand-drawn map**; the current implementation is a **3D diorama** with projected 2D markers. Preservation rules prohibit replacing the 3D map.
- The landmark set already matches the client reference (Crash Site, Jungle Mission SIMILE, River Home METAPHOR, Repair Mission PERSONIFICATION & MASTERY, HOME, plus MASTERY).
- The HUD already mirrors the client reference: top bar title, journey tracker with Simile→Metaphor→Personification→Mastery→Home, bottom dock (Bag, Badges, How To, Progress), progress counts.
- Remaining alignment work for M2: verify label wording, iconography, spacing, and lock-state visuals against `target_reference.png` without altering the 3D diorama or marker contracts (`Marker_*` names used by tests).

---

## 3. Deliverable 3 — Survivor Roster Comparison

| Source | Roster | Count | Notes |
|--------|--------|-------|-------|
| PDF p2 SOLO/GROUP | Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie | 8 | Names exactly as printed; portraits per survivor |
| `data/characters.json` | Same 8 names, with roles/colors/portraits | 8 | Source field cites PDF p2; roster_version 1 |
| TAGORA_dev (legacy) | explorer / scientist / medic roles | 3 | Superseded by D-10 |
| Survivor selection implementation | Uses `GameData.characters()` | 8 | No 3-role fallback in FIGULEXORA |

**Conclusion:** The FIGULEXORA implementation already follows the client-approved 8 named survivors (D-10). No merge, removal, or replacement is recommended. Roles and colors are implementation-friendly labels derived from the PDF identities; the PDF supplies names and portraits only.

---

## 4. Deliverable 4 — Badge Specification Comparison

### 4.1 Correct badge count and official names

Source: PDF p3 "MY BADGES" screen (5 columns) and `PDF_PAGE_BY_PAGE_VISUAL_ANALYSIS.md` §page 3.

| # | PDF name (official) | Implementation ID | Implementation name | Implementation condition |
|---|---------------------|-------------------|---------------------|--------------------------|
| 1 | Jungle Trail Explorer | `badge_jungle` | Jungle Trail Explorer | Finish every Simile level (30) |
| 2 | River Routine Explorer | `badge_river` | River Routine Explorer | Finish every Metaphor level (30) |
| 3 | Rookie Helper | `badge_rookie` | Rookie Helper | Answer 15 challenges correctly |
| 4 | Map Master | `badge_mapmaster` | Map Master | Finish all three adventure missions (90 levels) |
| 5 | Journey Home Hero | `badge_homehero` | Journey Home Hero | Complete the Mastery challenge (5/5) |

Count: **5 badges**. Names match the PDF. IDs are internal and correctly namespaced.

### 4.2 Award conditions vs sources

- DOCX explicitly names badge award hooks only at **S6** ("A Metaphor badge is added to My Badges") and **S9** ("A Personification badge is added to My Badges"), plus final badge/progress/bag update at S10.
- S3 (Simile completion) has no explicit badge sentence in the DOCX, but the implementation awards `badge_jungle` when simile cleared ≥ 30. This is consistent with the PDF badge set and the 30-level Simile mission; it is an implied hook, not a discrepancy.
- PDF condition text uses mock numbers ("Complete all 10 challenges in Jungle Trail") which conflict with the DOCX 30-level structure (conflict C-3). The implementation correctly follows the DOCX 30/90/5 structure.

### 4.3 Badge rookie condition caveat (decision needed)

- PDF: "Answer 15 challenges correctly."
- Implementation: `first_try_clear_count() >= 15` (15 **first-try** clears).
- Rationale in code: prevents replay farming; `first_try` is sticky across solo/group.
- **Caveat:** The UI condition text says "Answer 15 challenges correctly." without "on the first try," so the displayed rule understates the actual rule. Either update the text to "Answer 15 challenges correctly on the first try." or change the rule to any correct answer. This is a M2-relevant wording decision; no code change is made by this phase.

### 4.4 Badge persistence

- Storage: `user://figulexora.cfg`, section `badges`, key `<badge_id>` = true, never revoked.
- APIs: `badge_earned(id)`, `award_badge(id)` (idempotent, flushes), `_evaluate_badges()` (recomputed on level completion).
- Save schema v3 includes badges; migration tests in `tools/nav_stabilization_test.gd` verify badge preservation.
- Branding: FIGULEXORA names throughout; no legacy "Tagora Master" badge.

---

## 5. Deliverable 5 — Session Narrative Verification

All 10 `sessions.json` endings were compared against the revised DOCX "End of Session" / "Ending Screen" / "Final Screen" text.

| Session | JSON title | DOCX source | Classification |
|---------|------------|-------------|----------------|
| S1 (simile_1) | "Great job, Explorer!" | "Great job, Explorer! The trail continues… Progress is saved (10/30 trail levels)." | Faithful condensation (title split; progress wording) |
| S2 (simile_2) | "Trail progress updated" | "The trail progress updates to 20/30." | Faithful condensation |
| S3 (simile_3) | "Simile Mission Complete!" | Full mission-complete paragraph + river/boat/fish paragraph + "Your next mission is METAPHOR…" | Faithful condensation; minor wording ("You completed" vs "You have completed"; omits "Because of your hard work"/"survivors can finally move forward" but retains path-clear and river paragraphs) |
| S4 (metaphor_1) | "Great catch, Explorer!" | "Great catch, Explorer! The river keeps flowing… Progress is saved (10/30 fish caught)." | Faithful condensation |
| S5 (metaphor_2) | "River progress updated" | "The river progress updates to 20/30 fish caught." | Faithful condensation |
| S6 (metaphor_3) | "Metaphor Mission Complete!" | Full mission-complete paragraph + broken car paragraph + "Every missing car part has a Personification Challenge…" + "A Metaphor badge is added to My Badges." | Faithful condensation; **missing content:** explicit "A Metaphor badge is added to My Badges." sentence (award logic still runs) |
| S7 (personification_1) | "Well done, Explorer!" | "Well done, Explorer! The car is getting better… Progress is saved (10/30 parts repaired)." | Faithful condensation |
| S8 (personification_2) | "Repair progress updated" | "The repair progress updates to 20/30 parts repaired." | Faithful condensation |
| S9 (personification_3) | "Personification Mission Complete!" | Full mission-complete paragraph + torn map paragraph + "Complete the final challenges…" + "A Personification badge is added to My Badges." | Faithful condensation; **missing content:** explicit Personification badge sentence (award logic still runs) |
| S10 (mastery_1) | "The Journey Home Is Complete!" | Two DOCX ending screens: "Congratulations, Explorer! You did it! … Mission Complete! You are now a Tagongon Language Explorer!" + "Final Screen: The Journey Home Is Complete! … Learner taps FINISH…" | Faithful condensation; combines two DOCX screens into one ending; omits NEXT/FINISH button instructions (UI owns navigation) and "My Badges/Progress/Bag updated" (save logic handles) |

**Summary:** No actual discrepancies in meaning or educational content. All differences are faithful condensations (title split, punctuation, minor wording). Missing content is limited to (a) badge-award sentences in S6 and S9 endings, and (b) final-screen button/navigation instructions in S10. These are presentation-layer items, not educational content. No rewrite of educational content is recommended or performed.

---

## 6. Deliverable 6 — Revised Milestone 2 Roadmap

### Phase M2.0 — Reconciliation & Ratification (this report)
- **Dependencies:** M1.1 ACCEPTED.
- **Affected files:** planning docs only.
- **Preservation:** no production files modified.
- **Acceptance:** user ratifies §8 checklist; classification updated from CONDITIONALLY ALIGNED to ALIGNED.

### Phase M2.1 — Orientation & Export Hardening (verification pass)
- **Dependencies:** M2.0; D-01, D-04 ratified.
- **Affected files:** `project.godot`, `export_presets.cfg` (already set), Android build artifacts.
- **Preservation:** no portrait reflow; landscape lock retained.
- **Acceptance:** APK cold-starts in landscape on a physical Android device; no letterboxing; safe-area margins verified; package ID `ph.educ.figulexora`.

### Phase M2.2 — World Map UI Alignment (client reference)
- **Dependencies:** M2.1.
- **Affected files:** `scripts/screens/world_map_screen.gd`, `scripts/world/adventure_map_3d.gd`, `scripts/ui/ui_kit.gd`.
- **Preservation:** 3D diorama retained; `Marker_*` contract names preserved; nav test contracts preserved; no landmark rename.
- **Work:** align labels, icons, journey tracker wording, bottom dock, and lock-state visuals to `world_map_refs/target_reference.png`; keep projected 3D landmark positions.
- **Acceptance:** `tools/nav_stabilization_test.gd` and `tools/m4_test.gd` pass; visual comparison against client reference captured; no regression in landmark routing.

### Phase M2.3 — Figure-Map Transitions Polish
- **Dependencies:** M2.2.
- **Affected files:** `scripts/screens/session_end_screen.gd`, `scripts/ui/adventure_transition_modal.gd`, `scripts/ui/crash_story_modal.gd`.
- **Preservation:** intra-figure sessions (1, 2, 4, 5, 7, 8) do **not** get an extra transition modal; only genuine figure-completion transitions use `AdventureTransitionModal`; acknowledged transitions do not repeat.
- **Work:** verify modal text/scroll/primary-secondary actions and badge sentences (if ratified) for S3/S6/S9/S10.
- **Acceptance:** `tools/m4_test.gd` transition assertions pass (modal present, primary routes, secondary safe); no premature open on replay.

### Phase M2.4 — Badge Award Flow Verification
- **Dependencies:** M2.3.
- **Affected files:** `scripts/services/save_service.gd`, `scripts/data/game_data.gd`, `scripts/screens/badges_screen.gd`, `scripts/screens/progress_screen.gd`.
- **Preservation:** badge IDs, award thresholds, and persistence unchanged unless the rookie-condition wording decision changes them.
- **Work:** verify 5 badges award at the correct milestones; resolve Rookie Helper condition text vs first-try rule; verify badges screen earned/locked states and counts.
- **Acceptance:** `tools/m3_test.gd` badge assertions pass; `badge_jungle`, `badge_river`, `badge_rookie`, `badge_mapmaster`, `badge_homehero` each verified in a clean QA profile run.

### Phase M2.5 — Regression & Evidence
- **Dependencies:** M2.2–M2.4.
- **Affected files:** `tools/*` test harnesses, screenshots, planning evidence.
- **Preservation:** all M1 content and tests remain green.
- **Work:** run `content_audit.gd`, `verify_docx_content.py`, `flow_test`/`m3`/`m4`/`nav_stabilization`/`qa_fresh_flow` harnesses; capture before/after screenshots; record device-test evidence.
- **Acceptance:** all adapted harnesses pass; M2 acceptance report produced; user sign-off.

---

## 7. Deliverable 7 — Updated Decision Log

See §1.4 (updated/reconciled decision log). All decision IDs D-01 through D-15 are accounted for, plus D-16, D-17, D-19, D-21, D-24, D-25 and conflicts C-1, C-14. Missing IDs (D-18, D-20, D-22, D-23) are not present in the current log and require no action.

---

## 8. Deliverable 8 — Final Recommendation and Approval Checklist

**Recommendation:** The Milestone 2 scope is well-defined and largely already implemented. The remaining work is alignment, verification, and wording decisions, not new feature construction. Proceed to M2.1–M2.5 only after the following are ratified:

- [ ] 1. Ratify landscape-only orientation (no Android portrait reflow).
- [ ] 2. Ratify package ID `ph.educ.figulexora`.
- [ ] 3. Ratify the 8-named-survivor roster (D-10).
- [ ] 4. Ratify the PDF 5-badge set (D-11).
- [ ] 5. Decide Rookie Helper condition: first-try clears (current) vs any 15 correct; update UI text accordingly.
- [ ] 6. Decide whether to add the explicit badge-award sentences to the S6 and S9 endings.
- [ ] 7. Confirm the 3D World Map is preserved (no 2D replacement).
- [ ] 8. Confirm scope excludes D-07/D-08/D-09 settings rows, Unity slice, portrait reflow, and group-mode deep E2E.
- [ ] 9. Authorize M2.1–M2.5 implementation and device testing.

---

## Final Classification

**CONDITIONALLY ALIGNED.**

Rationale: Orientation, survivor roster, badge count/names, session-ending wiring, and transition modal infrastructure are already implemented and consistent with the client references. Remaining conditions are ratification of D-01/D-04/D-10/D-11, the Rookie Helper condition wording, and the S6/S9 badge-sentence decision. No production files were modified by this phase. Implementation is not authorized until the §8 checklist is approved.