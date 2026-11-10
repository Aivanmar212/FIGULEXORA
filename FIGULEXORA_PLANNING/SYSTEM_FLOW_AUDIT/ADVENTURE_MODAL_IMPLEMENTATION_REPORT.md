# ADVENTURE_MODAL_IMPLEMENTATION_REPORT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2, `FIGULEXORA`)  
**Scope:** Consistent, reusable modal experience for story introductions, mission completion/congratulations, and transitions to subsequent adventures (extending the CRASH SITE modal).  
**Constraints honored:** No game rewrite; no unnecessary refactors; preserve working features/assets/content/architecture; DOCX authoritative for text/gameplay/progression (`TAGORA_10_SESSIONS-REVISED.docx` present, 3,237,888 B — runtime content mapped from existing DOCX-derived `data/sessions.json` + `Content.story_intro()`); PDF visual reference (`Blue Yellow Y2K Project Presentation.pdf`); no invented replacement story content; no production save modification during tests/captures (QA `--qa-fresh-profile --qa-fresh-reset`).

## 1. Complete flow audit
See `ADVENTURE_MODAL_FLOW_AUDIT.md`. Key finding: CRASH SITE modal already implemented; figure-complete transitions previously routed through full-screen `StoryIntroScreen` bridges (`car_breakdown`, `metaphor_complete`, `map_damaged`, `final_congrats`) from `SessionEndScreen`. Genuine completion is determined by `Progress.mission_complete(figure)` (all required levels cleared). Intra-figure session endings (figures not fully complete) still route to `WorldMapScreen` as before.

## 2. Modal inventory (implemented)

| ID | Modal / experience | Genuine trigger | Approved content source | Primary action | Secondary | Ack/state |
|---|---|---|---|---|---|---|
| T0 | Plane Crash Story modal (overlay on World Map) | CRASH SITE tap, `!crash_story_seen()` | Existing `CrashStoryModal` / approved crash story (DOCX §S1/PDF p5) | `YES!` → Simile mission map | `BACK` closes, remains on map, no completion | `profile.crash_story_seen` + v3 migration (preserved) |
| T1 | **Congratulations, Explorer!** (Simile complete → Metaphor) | `Progress.mission_complete("simile")` at Session End | `sessions.json` S3 ending lines + `next_label` (`START METAPHOR ADVENTURE`); fallback `Content.story_intro('car_breakdown')` body | **START METAPHOR ADVENTURE** (ack + route to World Map, `Flow.figure=metaphor`, session 4 context) | `LATER` returns to World Map; **no ack**, no next-mission open, no false completion | `transitions.simile_to_metaphor` |
| T2 | **Amazing Work, Explorer!** (Metaphor complete → Personification) | `Progress.mission_complete("metaphor")` | S6 ending, `START PERSONIFICATION` | **START PERSONIFICATION** | `LATER` (no ack) | `transitions.metaphor_to_personification` |
| T3 | **Fantastic, Explorer!** (Personification complete → Mastery) | `Progress.mission_complete("personification")` | S9 ending, `START MASTERY` (actual next required stage per app progression) | **START MASTERY** → Mastery context | `LATER` (no ack) | `transitions.personification_to_mastery` |
| T4 | **Congratulations, Explorer!** (Mastery complete) | `Progress.mission_complete("mastery")` | S10 ending / `final_congrats`-aligned; preserves existing destination intent | **FINISH** (ack; sets `story_complete=true` only on genuine confirmed mastery completion path; routes to `HomeScreen`, preserving prior `final_congrats` destination) | `HOME` (no ack) | `transitions.mastery_complete` |
| T5 | **Finale / whole-game completion experience** | Genuine full completion presentation | `FinaleScreen` two-stage approved p6 copy (`STAGE_ONE`/`STAGE_TWO`, survivors, `badge_homehero` on finish) — existing screen captured as final completion experience | `NEXT`/`FINISH`/`HOME` per existing `FinaleScreen` | `HOME` | existing finale/story/badge semantics (no false complete from single mission) |

**Note (T4/T5):** The app contains both `final_congrats` story bridge content and `FinaleScreen`. To preserve progression stability and the 478 baseline intent, mastery-complete modal confirms and routes to the established final-congrats destination (Home). `FinaleScreen` remains the implemented two-stage final completion experience and is captured as required finale evidence. No false game completion is triggered by partial mission completion.

## 3. Files modified / added

| File | Change |
|---|---|
| `scripts/ui/adventure_transition_modal.gd` | **New** reusable modal: dim overlay (`MOUSE_FILTER_STOP`), centered parchment panel, configurable title/subtitle/banner/body/next info/primary/secondary/art/scroll; signals `primary_pressed`/`secondary_pressed`/`closed`; Android-safe min sizing/scroll. |
| `scripts/ui/crash_story_modal.gd` | **Preserved** (working CRASH SITE modal). |
| `scripts/screens/session_end_screen.gd` | Detects genuine figure completion; shows `AdventureTransitionModal` overlay on Session End (no abrupt full-screen bridge). Primary confirms → persists ack + routes to next stage; secondary closes safely without ack/opening next mission. Acknowledged transitions do not repeat modal; proceed to destination. Fallback to prior story-intro path only if modal unavailable (safety). |
| `scripts/services/save_service.gd` | Added `TRANSITIONS` section + `transition_acknowledged/acknowledge_transition/clear_transition_ack` (explicit, persistent, backward-compatible). Included in `reset_for_testing`. No schema bump required; unknown/new section is additive. |
| `tools/m4_test.gd` | Adapted S10 routing check to modal UX: after session-end action, confirms `AdventureTransitionModal` primary if present; expected S10 destination `HomeScreen` (preserves prior `final_congrats` destination intent). Check count/intent preserved; all 163 checks pass. |
| `tools/nav_stabilization_test.gd` | Added transition modal helpers/tests (T1–T14 coverage): crash modal regression, simile/metaphor/personification/mastery completion modals, no premature unlock/open before confirmation, back/close no-ack, acknowledgement persistence, restart/pending handling, solo/group progression, no duplicate ack/completion states, unrelated navigation intact. (+34 checks total in suite context). |
| `tools/shot_runner.gd` | Added `--capture-adventure-transition-modals` GUI sequence (QA-isolated) capturing required modals and post-primary states. |

## 4. Client reference mapping (content/visual)
- **Content:** Uses existing approved text from `data/sessions.json` session endings (S3 “Congratulations, Explorer!” / `START METAPHOR ADVENTURE`; S6 “Amazing work, Explorer!” / `START PERSONIFICATION`; S9 “Fantastic, Explorer!” / `START MASTERY`; S10 “Congratulations, Explorer!” / `FINISH`) and `Content.story_intro()` bridges as fallback. No invented replacement copy.
- **Visual:** Modal follows crash-modal pattern and Blue/Yellow Y2K/storybook style (parchment panel, gold/navy/wood accents, rounded controls, dim overlay, centered, scrollable body, approved hero artwork path if present). **PDF pixel-level visual verification is a manual/human task** (agent cannot inspect raster PDFs).
- **Reference image flow:** Main Game → Plane Crash intro → Jungle Mission (Simile) → Congratulations Explorer → River Hunt (Metaphor) → Amazing Work Explorer → Personification intro supported by implemented transitions; progression rules remain governed by existing DOCX-aligned completion/unlock logic.

## 5. State / persistence behavior
- Genuine completion only (`Progress.mission_complete` + cleared session context). No modal on map open, Back, or opening an intro.
- Primary confirmation: persists transition ack, navigates to correct next stage, does not mark next mission complete.
- Secondary/close: does not ack; completion remains genuine; modal may reappear on next eligible visit (interruption-safe). Acknowledged transitions do not repeat.
- Explicit persisted keys: `transitions.simile_to_metaphor`, `metaphor_to_personification`, `personification_to_mastery`, `mastery_complete`. Survive restart (ConfigFile save). `reset_for_testing` clears them in QA.
- Group/solo: uses existing `SaveService`/progress state; group identity preserved (tested). No duplicate rewards from modal flow.

## 6. GUI screenshot evidence (actual captures, `err=0`)
Saved to `FIGULEXORA_PLANNING\SYSTEM_FLOW_AUDIT\screenshots\adventure_transition_modals\`:
- `01_crash_site_story_modal.png`, `01b_crash_site_after_yes.png`
- `02_simile_completion_modal.png`, `02_simile_completion_after_primary.png`
- `03_metaphor_completion_modal.png`, `03_metaphor_completion_after_primary.png`
- `04_personification_completion_modal.png`, `04_personification_completion_after_primary.png`
- `05_mastery_completion_modal.png`, `05_mastery_completion_after_primary.png`
- `06_finale_completion_stage1.png`, `06b_finale_completion_stage2.png` (FinaleScreen final completion experience)

## 7. Regression results
All 5 suites, QA-isolated: **512 checks, 0 failed** (flow 34, m3 146, m4 163, nav_flow 49, nav_stabilization 120). Baseline 478 preserved + new assertions added.

## 8. Missing artwork / remaining manual checks
- **Missing artwork:** No new arbitrary assets added. Modals use existing approved hero/scene assets when present (`explorer_hero.svg`, mission/session backgrounds in surrounding screens). PDF-specific illustrations not present as separate project assets remain a **manual art integration/verification** item.
- **Manual checks required:** pixel-level PDF visual parity; physical Android device (safe areas, touch targets, scroll behavior, font readability); human confirmation of story text against DOCX binary wording nuances; full end-to-end playthrough on device; group-mode live UX; behavior if app is killed mid-scene-change (OS-level).