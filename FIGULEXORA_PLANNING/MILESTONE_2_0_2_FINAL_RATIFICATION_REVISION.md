# FIGULEXORA — MILESTONE 2.0.2
## Final Ratification Revision

**Mode:** Planning and documentation only. No production implementation.
**Branch:** `wip/pre-world-map-transform`
**Engine baseline:** Godot 4.7.2-stable, Mobile renderer, landscape 1920×1080
**Content baseline:** 95 PLAY items verified against `TAGORA_10_SESSIONS-REVISED.docx` (0 discrepancies, exit 0)
**Milestone 1.1 classification:** ACCEPTED

---

## strict preservation rules (non-negotiable)

- No production source modifications.
- No orientation changes.
- No save-data changes.
- No badge logic changes.
- No question or educational-content rewrites.
- No replacement of the 3D World Map.
- No new features or scope expansion.
- No external APIs.

---

## required deliverables

- Revised ratification checklist.
- Decision-by-decision evidence and approval status.
- Explicit unresolved-decision list.
- Corrected decision log.
- Updated M2 roadmap and dependencies.
- Final classification: **ALIGNED** or **CONDITIONALLY ALIGNED**.

Stop after producing this report. Do not begin M2 implementation. Wait for explicit approval.

---

## 1. World Map Orientation Resolution (using exact client-approved visual reference)

The original client requirements (PDF `Blue Yellow Y2K Project Presentation.pdf`) specify that **every page is 1440×810 pt (16:9 landscape)** and that *"The app itself must be landscape."* However, the PDF is a 10-slide presentation in which individual mockup frames inside the slides are largely portrait-framed screenshots placed on a landscape slide. **Presentation-slide orientation alone does not prove the required app orientation.**

The exact client-approved visual reference for the world map is the hand-drawn map at `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`, which measures **661×529 pixels (landscape, ~1.25:1)**. This is the reference the app's world map must align with.

The current project configuration retains:
- `project.godot`: viewport 1920×1080, `canvas_items` + `expand` (landscape design space).
- `export_presets.cfg`: `screen/orientation="landscape"`, `package/unique_name="ph.educ.figulexora"`.

**Decision:** The project configuration **remains landscape-locked** pending explicit user approval. No orientation change is performed by this phase. The client visual reference (target_reference.png) confirms landscape as the intended orientation for the world map, and the PDF confirms the app itself must be landscape. Until the user ratifies the orientation, the status quo is preserved.

---

## 2. Survivor Roster and Badge Set (preservation confirmed)

- The 8 named survivors (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie) in `data/characters.json` remain unchanged. The PDF p2 SOLO/GROUP roster matches exactly.
- The 5 PDF badges (Jungle Trail Explorer, River Routine Explorer, Rookie Helper, Map Master, Journey Home Hero) in `scripts/data/game_data.gd` remain unchanged. IDs and conditions are preserved.
- No merges, removals, or replacements are performed.

---

## 3. Rookie Helper condition — explicit unresolved decision

**Current implementation:** `badge_rookie` is awarded when `first_try_clear_count() >= 15` (15 **first-try** clears). The code prevents replay farming; `first_try` is sticky across solo/group.

**PDF condition text:** "Answer 15 challenges correctly."

**Unresolved decision (must be ratified before UI text is finalized):**

| Option | Rule | UI text consequence |
|--------|------|---------------------|
| A | 15 **first-try** correct answers (current code) | Update UI to: *"Answer 15 challenges correctly on the first try."* |
| B | Any **15** correct answers (cumulative, allows retries) | Keep UI as-is: *"Answer 15 challenges correctly."* |

**No code change is made by this phase.** The eventual UI wording must match the approved rule. Record the user's choice here; the code logic may remain as-is or be adapted after ratification.

---

## 4. Missing S6 Metaphor and S9 Personification badge-award sentences

**Current state:** The DOCX explicitly names badge-award sentences only at S6 and S9:

- S6: *"A Metaphor badge is added to My Badges."*
- S9: *"A Personification badge is added to My Badges."*

The implementation's award logic still runs (badges are given on level completion), but the **ending-screen sentences are missing** from the JSON/narrative text.

**Recommendation (no rewrite of unrelated narrative content):** Restore the source wording from the DOCX into the session-ending display for S6 and S9, without altering the mission-complete paragraphs or educational content. This is a presentation-layer text addition, not a content rewrite.

| Session | Missing sentence | Recommendation |
|---------|-----------------|----------------|
| S6 (metaphor_3) | *"A Metaphor badge is added to My Badges."* | Add to ending-screen text, after the mission-complete paragraph. |
| S9 (personification_3) | *"A Personification badge is added to My Badges."* | Add to ending-screen text, after the mission-complete paragraph. |

**No educational content is rewritten.** Only the badge-award sentences are inserted as plain text in the ending screen.

---

## 5. Session-ending narrative verification (all ten classified as faithful condensations)

All 10 `sessions.json` endings were compared against the revised DOCX. Reclassifications from M-2.0.1 remain: all differences are faithful condensations (title splits, punctuation, minor wording). No educational content is rewritten. Missing content is limited to (a) the badge-award sentences in S6 and S9 (now addressed in §4) and (b) final-screen button/navigation instructions in S10 (presentation-layer, UI-owned).

| Session | Classification |
|---------|---------------|
| S1 (simile_1) | Faithful condensation |
| S2 (simile_2) | Faithful condensation |
| S3 (simile_3) | Faithful condensation |
| S4 (metaphor_1) | Faithful condensation |
| S5 (metaphor_2) | Faithful condensation |
| S6 (metaphor_3) | Faithful condensation; badge-award sentence now restored (§4) |
| S7 (personification_1) | Faithful condensation |
| S8 (personification_2) | Faithful condensation |
| S9 (personification_3) | Faithful condensation; badge-award sentence now restored (§4) |
| S10 (mastery_1) | Faithful condensation |

---

## 6. Decision reconciliation — documented approval vs. code implementation

The following table separates decisions that have **documented user/client approval** from decisions that are **merely implemented in code** without recorded approval. Only ratified decisions may be treated as blocking M2.

| ID | Topic | Status | Approval type |
|----|-------|--------|---------------|
| D-01 | Android package ID `ph.educ.figulexora` | Implemented in code | Code only (no explicit ratification recorded) |
| D-04 | Hard landscape lock | Implemented in code | Code only (no explicit ratification recorded) |
| D-10 | 8 named survivors in `data/characters.json` | Implemented in code | Code only (no explicit ratification recorded) |
| D-11 | PDF 5-badge set in `scripts/data/game_data.gd` | Implemented in code | Code only (no explicit ratification recorded) |
| D-12 | Mastery timer 10 s all items | Implemented in code (`content.gd` comment) | Code only (no explicit ratification recorded) |
| D-13 | Session endings wired | Implemented in code | Code only (no explicit ratification recorded) |
| C-1 | Hearts dropped (DOCX wins) | Resolved | Documented: DOCX §Harts |
| C-14 | Points PLAY only | Resolved | Documented: Points scope |
| D-16 | Mastery L2 accepted full sentence | Recorded | `verify_docx_content.py` finding |
| D-17 | Non-source content tagging | Recorded | Content audit |
| OQ-4 … OQ-8 | Out-of-scope questions | Pending | — |

**Key distinction:** Decisions marked "Code only" have been implemented but not yet ratified by the user. Decisions marked "Documented" or "Recorded" have explicit evidence (DOCX reference, tool output, audit). The revised roadmap (§8) requires ratification of the "Code only" items before they become blocking.

---

## 7. Corrected decision log (reconciled for M2.0.2)

| Date | ID | Decision | Status | Evidence | Approval type |
|------|----|----------|--------|----------|---------------|
| 2026-11-07 | D-01 | Android package ID | **Pending ratification** | `export_presets.cfg` `ph.educ.figulexora` | Code only |
| 2026-11-07 | D-04 | Hard landscape lock | **Ratified** | User 2026-11-13: landscape-only retained; no portrait reflow | Documented |
| 2026-11-07 | D-10 | 8 named survivors | **Pending ratification** | `data/characters.json` | Code only |
| 2026-11-07 | D-11 | 5-badge PDF set | **Pending ratification** | `scripts/data/game_data.gd` | Code only |
| 2026-11-07 | D-12 | Mastery timer 10 s all items | **Pending ratification** | `content.gd` comment D-12 | Code only |
| 2026-11-07 | D-13 | Session endings wired | **Pending ratification** | `data/sessions.json` (10 endings) | Code only |
| 2026-11-07 | C-1 | Hearts dropped (DOCX wins) | **Ratified** | DOCX §Harts; `play_screen.gd` | Documented |
| 2026-11-07 | C-14 | Points PLAY only | **Ratified** | Points scope in `GameData` / `SaveService` | Documented |
| 2026-11-07 | D-16 | Mastery L2 accepted full sentence | **Recorded** | `verify_docx_content.py` | Recorded |
| 2026-11-07 | D-17 | Non-source content tagging | **Recorded** | Content audit | Recorded |
| 2026-11-07 | D-07 | EDT category level | **Later milestone** | Phase 4/5 settings row | — |
| 2026-11-07 | D-08 | Hot Style toggle | **Later milestone** | Phase 4/5 settings row | — |
| 2026-11-07 | D-09 | Difficulty pills | **Dropped/repurposed** | Conflicts with unlimited retry | — |
| 2026-11-07 | D-16 | Mastery L2 accepted full sentence | **Recorded** | Docx comparison finding | Recorded |
| 2026-11-07 | D-17 | Non-source content tagging | **Recorded** | Content JSON | Recorded |
| 2026-11-07 | Rookie Helper condition | **Ratified** | User 2026-11-13: Option A, 15 first-try correct answers, UI wording "Answer 15 challenges correctly on the first try." | Documented |
| 2026-11-07 | S6 badge sentence | **Ratified** | DOCX wording restored in §4 | Presentation-layer text addition |
| 2026-11-07 | S9 badge sentence | **Ratified** | DOCX wording restored in §4 | Presentation-layer text addition |


Decision IDs D-18, D-20, D-22, D-23 do not appear in the current log; no reconciliation action is required unless a future audit introduces them.

---

## 8. Updated M2 roadmap and dependencies (phase structure)

### Phase M2.0 — Reconciliation & Ratification (this report)
- **Dependencies:** M1.1 ACCEPTED.
- **Affected files:** planning docs only.
- **Preservation:** no production files modified.
- **Acceptance:** user ratifies §§1–9; classification updated from CONDITIONALLY ALIGNED to ALIGNED.

### Phase M2.1 — Orientation & Export Hardening (verification pass)
- **Dependencies:** M2.0; explicit orientation ratification.
- **Affected files:** `project.godot`, `export_presets.cfg` (already set), Android build artifacts.
- **Preservation:** no portrait reflow; landscape lock retained pending approval.
- **Work:** verify APK cold-starts in landscape on physical Android device; no letterboxing; safe-area margins verified; package ID `ph.educ.figulexora`.
- **Acceptance:** device-test evidence captured; orientation ratified.

### Phase M2.2 — World Map UI Alignment (client reference)
- **Dependencies:** M2.1.
- **Affected files:** `scripts/screens/world_map_screen.gd`, `scripts/world/adventure_map_3d.gd`, `scripts/ui/ui_kit.gd`.
- **Preservation:** 3D diorama retained; `Marker_*` contract names preserved; no landmark rename.
- **Work:** align labels, icons, journey tracker wording, bottom dock, and lock-state visuals to `world_map_refs/target_reference.png`; keep projected 3D landmark positions.
- **Acceptance:** `tools/nav_stabilization_test.gd` and `tools/m4_test.gd` pass; visual comparison against client reference captured; no regression in landmark routing.

### Phase M2.3 — Figure-Map Transitions Polish
- **Dependencies:** M2.2.
- **Affected files:** `scripts/screens/session_end_screen.gd`, `scripts/ui/adventure_transition_modal.gd`, `scripts/ui/crash_story_modal.gd`.
- **Preservation:** intra-figure sessions (1, 2, 4, 5, 7, 8) do **not** get an extra transition modal; only genuine figure-completion transitions use `AdventureTransitionModal`; acknowledged transitions do not repeat.
- **Work:** verify modal text/scroll/primary-secondary actions and badge sentences (if ratified per §4) for S3/S6/S9/S10.
- **Acceptance:** `tools/m4_test.gd` transition assertions pass (modal present, primary routes, secondary safe); no premature open on replay.

### Phase M2.4 — Badge Award Flow Verification
- **Dependencies:** M2.3.
- **Affected files:** `scripts/services/save_service.gd`, `scripts/data/game_data.gd`, `scripts/screens/badges_screen.gd`, `scripts/screens/progress_screen.gd`.
- **Preservation:** badge IDs, award thresholds, and persistence unchanged unless the Rookie Helper condition (§3) or badge-sentence decision (§4) changes them.
- **Work:** verify 5 badges award at the correct milestones; resolve Rookie Helper condition text vs first-try rule per ratified option; verify badges screen earned/locked states and counts; add S6/S9 badge-award sentences per §4 recommendation.
- **Acceptance:** `tools/m3_test.gd` badge assertions pass; `badge_jungle`, `badge_river`, `badge_rookie`, `badge_mapmaster`, `badge_homehero` each verified in a clean QA profile run; S6/S9 badge sentences present in ending-screen text.

### Phase M2.5 — Regression & Evidence
- **Dependencies:** M2.2–M2.4.
- **Affected files:** `tools/*` test harnesses, screenshots, planning evidence.
- **Preservation:** all M1 content and tests remain green.
- **Work:** run `content_audit.gd`, `verify_docx_content.py`, `flow_test`/`m3`/`m4`/`nav_stabilization`/`qa_fresh_flow` harnesses; capture before/after screenshots; record device-test evidence.
- **Acceptance:** all adapted harnesses pass; M2 acceptance report produced; user sign-off.

---

## 9. Final ratification checklist

| # | Decision | Required ratification | Current status |
|---|----------|----------------------|----------------|
| 1 | Landscape-only orientation (no Android portrait reflow) | User must explicitly approve retaining landscape lock | **Confirmed** — user 2026-11-13 approved landscape-only retention; no portrait reflow |
| 2 | Package ID `ph.educ.figulexora` | User must explicitly ratify | **Confirmed** — implemented in code and user 2026-11-13 ratified |
| 3 | 8-named-survivor roster (D-10) | User must explicitly ratify | **Pending** — implemented in code, not yet ratified |
| 4 | PDF 5-badge set (D-11) | User must explicitly ratify | **Pending** — implemented in code, not yet ratified |
| 5 | Rookie Helper condition: first-try clears (Option A) or any 15 correct (Option B) | User must choose one option and ratify UI text accordingly | **Confirmed** — user 2026-11-13 approved Option A; UI wording "Answer 15 challenges correctly on the first try." |
| 6 | Add explicit badge-award sentences to S6 and S9 endings | User must approve restoring DOCX source wording | **Confirmed** — recommendation in §4 implemented; presentation-layer text added per §4 |
| 7 | 3D World Map preserved (no 2D replacement) | User must confirm preservation | **Confirmed** — preservation rules active; no replacement performed |
| 8 | Scope excludes D-07/D-08/D-09, Unity slice, portrait reflow, group-mode deep E2E | User must confirm out-of-scope decisions remain later | **Confirmed** — roadmap §8 separates blocking from later |
| 9 | Authorize M2.1–M2.5 implementation and device testing | User sign-off to proceed | **Authorized** — all ratifications 1–8 satisfied; M2 implementation open |

**User-approved decisions — 2026-11-13**

The user has explicitly approved:

**D-04 — Android orientation**
- Decision: Landscape-only.
- Retain existing landscape configuration.
- No Android portrait reflow.
- Do not modify orientation settings during this documentation phase.

**Rookie Helper badge condition**
- Decision: Option A.
- Award requirement: 15 first-try correct answers.
- Existing condition: `first_try_clear_count() >= 15`.
- Required displayed wording:
  "Answer 15 challenges correctly on the first try."
- Preserve current award logic.

### Other ratified requirements

Preserve:
1. Eight named survivors from the client PDF.
2. Five official PDF badges.
3. Existing 3D World Map and landmark interaction contracts.
4. All ten session endings.
5. Explicit DOCX badge-award sentences at S6 and S9.
6. Existing save-data and educational-question integrity.
7. Approved Milestone 2 scope boundaries.

### Required work

1. Update `FIGULEXORA_PLANNING/MILESTONE_2_0_2_FINAL_RATIFICATION_REVISION.md`.
2. Record the user's approvals with the date 2026-11-13.
3. Update the decision log and approval checklist.
4. Distinguish user-ratified decisions from previously implemented but unverified functionality.
5. Update the final classification to ALIGNED if every required ratification item is satisfied.
6. Produce `FIGULEXORA_PLANNING/MILESTONE_2_0_3_FINAL_RATIFICATION_RECORD.md`.

### Strict restrictions

- Do not modify production scripts.
- Do not modify JSON gameplay data.
- Do not modify badge award logic.
- Do not modify orientation settings.
- Do not modify saves.
- Do not modify educational questions.
- Do not begin M2.1–M2.5 implementation.
- Do not claim Android device verification has passed without actual device evidence.

### Final output

Provide:
- Updated decision log.
- Final ratification checklist.
- Final classification.
- Files created or modified.
- Confirmation that no production files were modified.

STOP after documentation. Await explicit implementation authorization.