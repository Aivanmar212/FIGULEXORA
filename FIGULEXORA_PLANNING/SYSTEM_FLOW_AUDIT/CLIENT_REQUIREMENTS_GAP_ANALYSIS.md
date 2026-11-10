# CLIENT REQUIREMENTS GAP ANALYSIS — FIGULEXORA

**Date:** 2026-11-08  
**Mode:** Audit only. No application code modified.  
**Sources:** `TAGORA_10_SESSIONS-REVISED.docx` (complete text extract), `Blue Yellow Y2K Project Presentation.pdf` (8 rendered pages + prior visual audit artifacts), implementation at `D:\FIGURIXORA`.

**Status legend:** PASS (fully implemented and verified) | PARTIAL (implemented but incomplete/inconsistent) | FAIL (missing/incorrect) | UNVERIFIED (insufficient evidence) | CLIENT CLARIFICATION (genuine ambiguity/conflict).

---

## 1. Application Flow

| ID | Requirement | Source | Expected | Actual | Evidence (scene/script) | Status | Recommended correction |
|---|---|---|---|---|---|---|---|
| FLOW-001 | Startup/splash → entry | PDF p1 | Brand splash then entry routing | `project.godot` main=`splash.tscn`; splash routes based on profile/intro state | `scenes/splash/splash.tscn`, `scripts/screens/splash_screen.gd` | UNVERIFIED (visual); PASS (structure) | Human visual check vs p1 |
| FLOW-002 | Mode selection + survivor + naming | PDF p2, DOCX narrative | SOLO/GROUP → choose survivor → enter name(s) | Home offers SOLO/GROUP; Survivor selects 1 or 2–4; Name collects real names; routes to story/intro | `home_screen.gd`, `survivor_screen.gd`, `name_screen.gd` | PASS | — |
| FLOW-003 | Intro mini-lessons before adventure | PDF p4, DOCX intent | Multi-page lesson intro, NEXT/START; completes to map | `lessons_screen.gd` 6 pages (YES/START/SIMILE/METAPHOR/PERSONIFICATION/READY), SKIP with confirm, persists `intro_seen`/page | `lessons_screen.gd` | PARTIAL | Confirm 6-page structure vs PDF p4 exact panel mapping; visual parity review |
| FLOW-004 | Crash Site story | DOCX S1 | Plane crash narrative, YES → map/mission | World map crash marker routes to `story.tscn` if not seen, else SIMILE mission map; story intro payloads exist | `world_map_screen._on_marker_pressed`, `story_screen.gd`, `content.story_intro("plane_crash")` | PASS | — |
| FLOW-005 | World map hub | PDF p5 | 6 destinations + journey + nav | 6 landmarks (crash/simile/metaphor/personification/mastery/home), journey tracker, bottom bar, settings | `world_map_screen.gd` | PASS (structure) | Visual parity vs p5 |
| FLOW-006 | Mission lock chain | DOCX endings, PDF p5/p6 | Simile→Metaphor→Personification→Mastery→Home | `_is_landmark_open` enforces chain via `Progress.mission_complete/region_unlocked` | `world_map_screen.gd:254-269` | PASS | — |
| FLOW-007 | 10 sessions + mastery | DOCX S1–S10 | 3 figures × 3 sessions × 10 levels + 5 mastery | `sessions.json` 10 sessions; 95 questions | `data/sessions.json`, `data/questions/*.json` | PASS | — |
| FLOW-008 | LEARN→EXPLORE→SIMULATE→PLAY per session | DOCX Steps 1–4 | Four stages | Session hub shows 4 cards; LEARN/EXPLORE/SIMULATE/PLAY screens exist | `session_hub_screen.gd`, `learn/explore/simulate/play_screen.gd` | PASS (structure) | See ACT/GAME gaps |
| FLOW-009 | PLAY gated behind LEARN+EXPLORE | DOCX flow intent | Must complete briefing/explore before timed play | Hub disables/gates PLAY; `play_screen` redirects if not learned+explored (non-mastery) | `session_hub_screen.gd:205-233`, `play_screen.gd:61-65` | PASS | — |
| FLOW-010 | Mission completion bridges | DOCX S3/S6/S9/S10 | Story bridges between missions + mastery/finale | `session_end_screen` renders endings; `content.story_intro` has car_breakdown/metaphor_complete/map_damaged/final_congrats | `session_end_screen.gd`, `content.gd` | PARTIAL | Verify every bridge copy/route matches DOCX verbatim intent (some phrasing normalized) |

## 2. Screens and Navigation

| ID | Requirement | Source | Expected | Actual | Evidence | Status | Correction |
|---|---|---|---|---|---|---|---|
| NAV-001 | All client screens present | PDF/DOCX | Splash, Home, Survivor, Name, Lessons, Story, World Map, Mission Map, Session Hub, Learn, Explore, Simulate, Play, Session End, Mastery, Finale, How to Play, Badges, Progress, Bag, Settings | All present (25+ scenes) | `scenes/` dirs | PASS | — |
| NAV-002 | Back/return behavior | UX requirement | Returns to prior context | Many screens use `Flow.return_scene` with Home/hub fallback | settings/badges/progress/bag/how_to/learn/explore/simulate/play | PARTIAL | Audit remaining screens (splash/home/finale/mission_map edge cases) |
| NAV-003 | World map marker routing | PDF p5, corrected flow | Mission markers open mission path (not bypassing gates) | Markers route to `mission_map`/mastery via hub-gated path (post-fix) | `world_map_screen.gd:437-451` | PASS | — |
| NAV-004 | Bottom nav from Home/Map | PDF p2/p5 | How to Play, My Badges, My Progress, Explorer Bag | Present on world map and home (verify home) | `world_map_screen.gd:355-400` | PARTIAL | Confirm Home bottom bar matches PDF p2 exactly |

## 3. Buttons and Functions

| ID | Control | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| BTN-001 | SOLO/GROUP | Mode start | Implemented | `home_screen` | PASS |
| BTN-002 | 8 survivor selection + START | PDF p2 | Grid of characters, 2–4 group, START | `survivor_screen` | PASS (needs name/asset verification) |
| BTN-003 | Intro YES/START/NEXT/SKIP | PDF p4 | Implemented with skip confirm | `lessons_screen` | PASS |
| BTN-004 | Crash Site YES | DOCX S1/PDF p5 | Story YES/continue | `story/story_intro` | PASS |
| BTN-005 | Stage cards LEARN/EXPLORE/SIMULATE/PLAY | DOCX 4 activities | Implemented; PLAY gated | `session_hub_screen` | PASS |
| BTN-006 | SIMULATE HINT/SKIP/TRY AGAIN/NEXT | DOCX Step 3 | HINT, SKIP FOR NOW, feedback TRY AGAIN/NEXT/FINISH | `simulate_screen.gd` | PARTIAL | Missing "Go to PLAY" as primary end CTA per DOCX (app shows "STAY HERE" → hub) |
| BTN-007 | PLAY answer/feedback/retry | DOCX/PDF | Timer, submit, feedback, retry | `play_screen.gd` | PASS (mechanics need clarification — GAME-003/004) |
| BTN-008 | Settings: Sound, Volume, Theme, Font Size, Category Level | PDF p2 lists Sound, Volume, Hot Style, Font Size, Category Level, Push ON/OFF | Sound toggle, Volume slider, Theme (default/colored), Font Size slider, Category Level view | `settings_screen.gd` | PARTIAL | Missing **Push ON/OFF** (PDF) — client clarification required |
| BTN-009 | Utility back/close | UX | Return-aware in audited screens | multiple screens | PASS (audited set) |

## 4. Solo and Group Mode

| ID | Requirement | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| MODE-001 | Solo/Group modes | Both available | Implemented | `home/survivor/save_service` | PASS |
| MODE-002 | 8 named survivors | Adrian,Ruby,Kai,Aivan,Dimple,Flor,Kate,Marie | Requires `GameData.characters()` verification | `survivor_screen` uses `GameData.characters()` | UNVERIFIED |
| MODE-003 | Group 2–4 | PDF/DOCX intent | Enforced | `survivor_screen.gd:160,187` | PASS |
| MODE-004 | Real name collection | Not defaulted silently | Name screen collects; group sequential | `name_screen.gd` | PASS |
| MODE-005 | Turn/pass-and-play indicator | Group UX | Hub shows "PASS TO"; play shows turn chip | `session_hub.gd:74-75`, `play_screen.gd:149-151` | PASS |
| MODE-006 | Per-player/group persistence | Scores/progress | Group players stored in save; active player context | `save_service.gd` | PARTIAL | Group progression semantics vs DOCX not fully specified; verify against client intent |

## 5. Educational Content

| ID | Requirement | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| CONTENT-001 | 10 sessions, correct figures/titles | S1–S10 as DOCX | Matches `sessions.json` | `sessions.json`, DOCX | PASS |
| CONTENT-002 | 95 questions total | 30/30/30/5 | 95 verified | JSON counts | PASS |
| CONTENT-003 | LEARN content (intro/lesson/examples/reminder) | DOCX Step 1 per session | `sessions.json.learn` populated; learn screen renders | `learn_screen.gd`, `sessions.json` | PASS (structure); PARTIAL (verbatim fidelity unverified) |
| CONTENT-004 | EXPLORE activities by mode | DOCX Step 2 varies | hotspot/match/passage/sort/hotspot_classify/hotspot_personification implemented | `explore_screen.gd`, `sessions.json.explore` | PASS (structure) |
| CONTENT-005 | SIMULATE practice behavior | 5 random, untimed, not counted | All 10, untimed, not counted | `simulate_screen.gd:25` | **FAIL** (count/selection vs DOCX) |
| CONTENT-006 | PLAY 10 timed challenges | DOCX Step 4 | 10 per session, timed | `play_screen.gd`, `Content.session_questions` | PASS |
| CONTENT-007 | Mastery 5 levels | DOCX S10 | 5 questions | `mastery.json` | PASS (count/structure); PARTIAL (DOCX internal inconsistency) |

## 6. Questions and Answers (fidelity)

| ID | Requirement | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| QA-001 | Every PLAY question matches DOCX | Wording, choices, answer, feedback, concept, session, activity | Automated parse compared 95 app questions vs 93 parsed DOCX PLAY blocks (2 parser misses: simile_03/simile_20 — present in DOCX). 24 flagged items are arrange-prompt representation differences (app uses direction string; DOCX shows "Directions/Words/Answer" layout). Mastery L2 DOCX shows `ANSWER: A. mirror` (likely DOCX typo); app has correct sentence answer. | `_q_compare.txt`, DOCX extract, JSON | PARTIAL |
| QA-002 | Choices/correct answers | Exact | Spot checks align (S1 L1-3, mastery L4 MCQ). Full automated choice-level diff not completed. | JSON, DOCX | UNVERIFIED (full) |
| QA-003 | Explanations/feedback | Short explanations present | `explanation`/`hint` fields present; text not fully diffed | JSON | UNVERIFIED (full) |
| QA-004 | No silent rewrite/omit | Preserve client content | No evidence of omission; representation normalized for arrange prompts | compare results | PARTIAL |

## 7. Gameplay Rules and Progression

| ID | Requirement | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| GAME-001 | First-try points | Reward correct answers | First-try awards; replay 0 | `play_screen`, `SaveService`, m4 tests | PASS |
| GAME-002 | Timers | MCQ 10s, construction 30s (mastery 10s in app) | Implemented via `Content.time_limit` | `content.gd:451-455` | PASS |
| GAME-003 | Hearts/Heart Jar | PDF: hearts + Heart Jar; DOCX: no explicit cap, unlimited in SIMULATE | 3 hearts/session + HUD chip; no Heart Jar visual | `play_screen.gd:8-9,241-242` | **CLIENT CLARIFICATION** |
| GAME-004 | Three attempts | PDF: 3 attempts; DOCX PLAY: "Try again!" with hint | 3 attempts/question, 3rd reveals answer + consumes heart | `play_screen.gd:8,386-396` | **CLIENT CLARIFICATION** |
| GAME-005 | Unlimited retries (DOCX SIMULATE) | SIMULATE allows retries as needed | SIMULATE allows unlimited retries | `simulate_screen.gd:152-177` | PASS (SIMULATE) |
| GAME-006 | Feedback with hints/explanations | Required | Implemented | play/simulate | PASS |
| GAME-007 | Session/mission completion, badges, mastery | Required | Implemented; badges evaluated | `save_service`, `session_end`, `mastery`, `finale` | PASS (core) |
| GAME-008 | SIMULATE 5 random / 5 levels | DOCX | 10 sequential questions | `simulate_screen.gd:25` | **FAIL** |

## 8. Maps, Characters, Assets

| ID | Requirement | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| MAP-001 | 6 narrative map landmarks | PDF p5 | Present | `world_map_screen` | PASS (structure) |
| MAP-002 | 10 nodes/fish/parts per mission | PDF/DOCX | Mission maps/sessions structured as 10 levels | `mission_map`, sessions | PASS (structure) |
| MAP-003 | 8 named survivors with portraits | PDF p2 | Needs `GameData`/asset verification | `survivor_screen` | UNVERIFIED |
| MAP-004 | 5 badges named per PDF | PDF p3 | Needs badge definition verification | `badges_screen`, `SaveService` | UNVERIFIED |
| MAP-005 | Explorer Bag 7/15 sections | PDF p3 (mock) | Needs structure verification | `bag_screen` | UNVERIFIED |
| MAP-006 | No unrelated placeholder substitutions | Constraint | None observed | repo state | PASS |

## 9. Visual Design and UI/UX

| ID | Requirement | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| UI-001 | Blue/Yellow Y2K identity | PDF p1 global | Parchment/wood/jungle palette, different style | `ui_kit.gd`, screens | **PARTIAL / CLIENT CLARIFICATION** |
| UI-002 | Component consistency (wood/parchment/buttons/medallions) | PDF | UIKit provides wood/parchment; visual match unverified | `ui_kit.gd` | PARTIAL |
| UI-003 | Readability/contrast/landscape | PDF/Android | Canvas 1920×1080; safe margins; device unverified | `project.godot`, screens | UNVERIFIED |
| UI-004 | How to Play 7 steps (PDF) vs 6 | PDF p3 | 6 steps | `content.how_to_steps()` | **PARTIAL** |
| UI-005 | Settings rows incl. Push ON/OFF (PDF mock) | PDF p2 | No Push toggle | `settings_screen.gd` | **CLIENT CLARIFICATION** / FAIL vs PDF mock |
| UI-006 | P7 visual parity | PDF p7 | Not pixel-compared | rendered pages exist | UNVERIFIED |

## 10. Critical gaps (priority)

1. **GAME-008 / CONTENT-005 (FAIL/PARTIAL):** SIMULATE shows all 10 questions instead of 5 random (one per level/type) as specified in DOCX. Confirm whether to align to DOCX.
2. **GAME-003/004 (CLIENT CLARIFICATION):** Hearts (3) + 3 attempts + game over in app vs PDF (hearts/Heart Jar/3 attempts) vs DOCX (no explicit PLAY cap; SIMULATE unlimited). Resolve authoritative rule.
3. **UI-001/UI-005 (CLIENT CLARIFICATION):** Blue/Yellow Y2K PDF identity vs parchment/wood implementation. Confirm required visual direction.
4. **BTN-008/UI-005:** Push ON/OFF shown in PDF settings mockup; absent in app and DOCX. Clarify if required.
5. **QA-001 (PARTIAL):** Full 95-row DOCX text/choices/answers/explanations diff not completed (automated parse found representation differences; 2 parser misses verified present).
6. **MODE-002/MAP-003/004/005 (UNVERIFIED):** Survivor names/portraits, badge names/count, bag structure vs PDF require explicit verification.
7. **Device validation (UNVERIFIED):** Android physical testing pending.