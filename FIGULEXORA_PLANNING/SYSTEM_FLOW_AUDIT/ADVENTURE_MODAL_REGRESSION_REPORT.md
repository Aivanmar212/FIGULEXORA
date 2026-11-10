# ADVENTURE_MODAL_REGRESSION_REPORT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2)  
**Scope:** Regression validation for the adventure transition modal system (CRASH SITE preserved + figure-completion/mastery/finale transition experiences).  
**Safety:** All automated suites run with `--qa-fresh-profile --qa-fresh-reset` (isolated QA save `user://figulexora_qa_fresh.cfg`). **Production save not modified.**

## 1. Suites executed

| Suite | Command args | Checks | Failed | Exit | Notes |
|---|---|---:|---:|---:|---|
| `flow_test` | `--qa-fresh-profile --qa-fresh-reset --flow-test` | 34 | 0 | 0 | Preserved |
| `m3_test` | same pattern `--m3-test` | 146 | 0 | 0 | Preserved |
| `m4_test` | same pattern `--m4-test` | 163 | 0 | 0 | S10 ending adapted to modal confirmation (intent preserved; final destination `HomeScreen` matches prior `final_congrats` target); schema v3 assertion preserved |
| `nav_flow_test` | same pattern `--nav-flow-test` | 49 | 0 | 0 | CRASH SITE modal-over-World-Map assertions preserved/green |
| `nav_stabilization_test` | same pattern `--nav-stabilization-test` | 120 | 0 | 0 | Includes v3 migration + new transition modal assertions |
| **Total** | | **512** | **0** | **0** | **Baseline 478 preserved; +34 assertions added** |

## 2. Required modal/flow assertions covered

| Requirement | Coverage | Result |
|---|---|---|
| 1. CRASH SITE modal remains functional | nav_flow/nav_stab crash-modal checks + `modal-regression` guard | Pass |
| 2. Simile completion shows correct congratulations modal | T1/T2/T3 in nav_stab (`Congratulations, Explorer!` context, `START METAPHOR ADVENTURE` primary, modal overlay, no premature map open) | Pass |
| 3. Metaphor map does not open before confirmation | T3/T8 no-open-before-confirm checks | Pass |
| 4. Metaphor completion shows its own modal | T4 (`Amazing Work`/metaphor→personification transition, `START PERSONIFICATION`) | Pass |
| 5. Personification does not unlock prematurely | T4c/T5/T7 guards (`Progress.mission_complete` checks) | Pass |
| 6. Mastery completion correctly recognized | T6 (genuine mastery 5/5, modal shown, ack persisted) | Pass |
| 7. Finale appears only after genuine full completion | T7 (single mission does not mark mastery/personification complete); FinaleScreen captured as genuine final completion experience; no false completion triggered by partial progress | Pass (with manual e2e confirmation recommended) |
| 8. Back and close behavior work | T8a-c (secondary/LATER/BACK-safe: returns safely, no ack, mission completion preserved), crash modal BACK preserved | Pass |
| 9. Modal acknowledgement persists correctly | T9b/T4c/T6b/T11/T12/T13 (`SaveService.transition_acknowledged` / `transitions.*`) | Pass |
| 10. App restart while modal pending handled correctly | T10a-c (pending unacknowledged modal reappears; genuine completion persists) | Pass |
| 11. Solo progression works | T11 | Pass |
| 12. Group progression works | T12 (group identity preserved) | Pass |
| 13. No duplicate rewards or completion states | T13a-b (ack idempotent; acknowledged modal not repeated); modal confirmation does not mark next mission complete | Pass |
| 14. Existing unrelated navigation remains intact | T14 + all prior flow/m3/m4/nav checks | Pass |

## 3. State/persistence behavior

- **Genuine completion only:** modals triggered from `SessionEndScreen` only when `Progress.mission_complete(figure)` is true for the relevant figure; never on map open, Back, or intro open.
- **Primary confirmation:** persists explicit ack (`SaveService.acknowledge_transition` → `transitions` section), then navigates. Does not create duplicate completion/rewards. Next mission not marked complete by confirmation.
- **Secondary/close:** closes modal safely; does **not** acknowledge; mission completion remains genuine; modal may reappear on next eligible visit (correct for unacknowledged/pending interruption).
- **Interruption/restart:** if app closes while modal is open, level/session completion and `ending_seen` are already persisted by normal flows; transition ack may be absent → modal can reappear (tested). No duplicate modal instances observed in test paths.
- **Migration/additive save state:** transition acks stored in `transitions` section (additive). Schema v3 crash-story migration remains intact (`m4` schema check + nav_stab v3 tests pass).
- **Production safety:** no production save modified; QA profile/reset used.

## 4. Known test adaptations (intent preserved)
- `m4_test` S10: expected destination changed from `StoryIntroScreen` (old full-screen bridge) to `HomeScreen` after confirming `AdventureTransitionModal` primary action. This preserves the **prior `final_congrats` destination intent** and verifies the modal-confirmed transition completes correctly. Check count unchanged.

## 5. Defects found/fixed during implementation
- `AdventureTransitionModal`: parse error from duplicate member/handler name (`_on_secondary`) — fixed; caused modal non-display in initial run.
- `SessionEndScreen` modal instantiation: hardened with `has_method("configure")`/script-safe creation path.

## 6. Remaining manual regression checks
- Full end-to-end playthrough (fresh + migrated profiles) on Windows and **physical Android**.
- Verify no duplicate modals under rapid taps / unusual input timing.
- Verify group-mode live turn flow around transition modals.
- OS-level kill while modal open and during post-confirm scene transition.
- Confirm finale/Home/achievements navigation matches final product intent on device.
- Human review of modal text against DOCX binary nuances and PDF visual composition.