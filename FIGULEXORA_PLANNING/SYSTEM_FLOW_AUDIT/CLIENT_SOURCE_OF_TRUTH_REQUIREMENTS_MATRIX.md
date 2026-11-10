# CLIENT SOURCE OF TRUTH REQUIREMENTS MATRIX — FIGULEXORA

**Date:** 2026-11-08  
**Mode:** Audit only (no application code changes). Evidence-based.  
**Sources inspected (actual files):**
- `D:\FIGURIXORA\TAGORA_10_SESSIONS-REVISED.docx` (32 pages, 13,273 words per prior metadata; creator Dean Marcho Rosal). Complete text extracted to `_docx_extract.txt` (81,621 chars) via `word/document.xml` + `word/header1.xml`. Embedded images (3 PNGs) have unrecoverable CRCs in the zip — text is authoritative; images not recoverable. **Note:** User referenced `TAGORA_10_SESSIONS-REVISED(4).docx`; only `TAGORA_10_SESSIONS-REVISED.docx` exists in the project. Same base document name; content treated as the available client source.
- `D:\FIGURIXORA\Blue Yellow Y2K Project Presentation.pdf` (8 pages, 1440×810 pt, 16:9 landscape). Text extraction is limited (largely visual). Rendered page PNGs available at `D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\pdf_pages\page_01-08.png`. Visual requirements derived from rendered-page evidence described in `VISUAL_UPGRADE/PDF_VISUAL_REFERENCE_AUDIT.md` and `PDF_PAGE_BY_PAGE_VISUAL_ANALYSIS.md`, plus prior audit artifacts. **This audit does not claim pixel-level visual inspection** (image viewing unavailable to the agent); visual items are marked UNVERIFIED where not confirmable from code/structure.

**Name note:** Source documents use TAGORA/Tagongon context; current app is FIGULEXORA. Requirements preserved; app not renamed.

---

## A. Application Flow

| ID | Requirement (source) | Expected behavior | Evidence |
|---|---|---|---|
| FLOW-001 | Startup → splash/brand → entry | App launches to splash/brand experience then routes to entry (new/returning). | PDF p1 splash/brand; `project.godot` main scene `splash.tscn`; `splash_screen.gd` routes to name/home. |
| FLOW-002 | New player identity + mode | Player selects SOLO/GROUP, selects survivor, enters name(s), proceeds to adventure. | PDF p2 SOLO/GROUP + survivor selection; DOCX narrative assumes Explorer; `home`→`survivor`→`name`→story/intro flow in code. |
| FLOW-003 | Introductory mini-lessons (before adventure) | 6-page mini-lesson intro covering readiness + Simile/Metaphor/Personification definitions/examples/remember + “put knowledge to test”. NEXT advances; final START completes intro. SKIP available (with confirmation in app). | DOCX sessions reference narrative; PDF p4 mini-lesson flow (5+ transition elements); `lessons_screen.gd` 6 pages, `intro_seen`/`intro_lesson_page` persistence. |
| FLOW-004 | Crash Site / opening story | Crash Site opens Plane Crash story; YES/continue proceeds. After intro/story, routes to SIMILE mission context. | DOCX S1 Story Intro (plane crash, survivors, 3 places); `world_map` crash marker → `story/story.tscn` (if not seen) or SIMILE mission map; `story_intro`/`story` scenes. |
| FLOW-005 | World map / adventure hub | Map shows narrative landmarks: Crash Site → Jungle Mission (SIMILE) → River Hunt (METAPHOR) → Repair Mission (PERSONIFICATION) → MASTERY → HOME, with journey/progress context and navigation to key screens. | PDF p5 world map + YOUR JOURNEY; `world_map_screen.gd` 6 landmarks, journey tracker, bottom bar. |
| FLOW-006 | Mission progression (locked chain) | Simile unlocked after entry; Metaphor after Simile complete; Personification after Metaphor complete; Mastery after Personification complete; Home/finish after Mastery complete. | DOCX mission endings bridge to next; PDF p5/p6 progression; `Progress.region_unlocked` / `mission_complete` chain in `world_map_screen._is_landmark_open`. |
| FLOW-007 | Per-mission session flow | Each mission has 10 levels across 3 sessions (bands) with LEARN → EXPLORE → SIMULATE → PLAY structure per session; Mastery has 5 levels. | DOCX S1–S10 structure; `sessions.json` 10 sessions; `session_hub` stages; `mission_map`/`mastery` screens. |
| FLOW-008 | Session stage gating | PLAY gated behind LEARN + EXPLORE (figure missions). SIMULATE optional/untimed. | DOCX describes 4 activities per session; `session_hub._play_ready()` requires learned+explored; `play_screen` enforces gate for non-mastery. |
| FLOW-009 | Mission completion bridges | Simile complete → Metaphor bridge; Metaphor complete → Personification bridge; Personification complete → Mastery/torn map; Mastery complete → ending/finale/home. | DOCX S3/S6/S9/S10 endings; `session_end_screen`, `content.story_intro` (car_breakdown/metaphor_complete/map_damaged/final_congrats), `finale`. |
| FLOW-010 | Return/Home navigation | Back/close/navigation returns to appropriate context (hub/map/home) without breaking progress. | PDF UI nav elements; app uses `Flow.return_scene` in multiple screens. |

## B. Screens and Navigation

| ID | Screen (expected) | Reached via | Displays | Actions | Back behavior | App scene/script |
|---|---|---|---|---|---|---|
| NAV-001 | Splash/brand | App launch | Brand/logo/key art, continue affordance | Tap/OK → entry | N/A | `splash/splash.tscn` |
| NAV-002 | Home | Post-splash/identity or nav | Mode selection (SOLO/GROUP), logo, bottom nav (How to Play/My Badges/My Progress/Explorer Bag), settings/exit affordances | SOLO/GROUP → survivor; nav buttons → screens | Exit/app-specific | `home/home.tscn` |
| NAV-003 | Survivor selection | Home (SOLO/GROUP) | 8 survivor characters, selection, START | Select 1 (solo) or 2–4 (group) → START → name | Back → Home | `survivor/survivor.tscn` |
| NAV-004 | Name entry | After survivor | Name input (solo/group sequential) | OK/NEXT/START → story/intro/map | Contextual | `name/name.tscn` |
| NAV-005 | Intro lessons (6 pages) | New player / lessons flow | Mini-lesson pages with NEXT/START/SKIP | NEXT/START/SKIP(confirm) → map/mission context | N/A (linear) | `lessons/lessons.tscn` |
| NAV-006 | Story / crash intro | Crash Site or story bridge | Narrative text + YES/NEXT | Continue → map/mission | Return scene | `story/story.tscn`, `story/story_intro.tscn` |
| NAV-007 | World map | Post-intro/home continue | 6 landmarks, journey tracker, bottom bar, top bar | Tap landmarks → mission/story; bottom nav → utility screens | Home button | `world_map/world_map.tscn` |
| NAV-008 | Mission map (per figure) | World map mission tap / crash | 10 level nodes/bands (or figure-appropriate), session access | Tap nodes/bands → session hub (gated) | Back to world map | `mission_map/mission_map.tscn` |
| NAV-009 | Session hub | Mission map | 4 stage cards (LEARN/EXPLORE/SIMULATE/PLAY), progress, nav to progress/bag/badges | Open stages (PLAY gated) | Back to mission map | `session_hub/session_hub.tscn` |
| NAV-010 | LEARN | Session hub | Briefing/lesson/examples/reminder pages | NEXT/prev, finish marks learned | Back to hub/return | `learn/learn.tscn` |
| NAV-011 | EXPLORE | Session hub | Interactive activity by mode (hotspot/match/passage/sort/classify) | Complete items marks explored | Back to hub/return | `explore/explore.tscn` |
| NAV-012 | SIMULATE | Session hub | Untimed practice, no points/progress impact | Answer with hints/retries; finish | Back to hub/return | `simulate/simulate.tscn` |
| NAV-013 | PLAY | Session hub (gated) | Timed challenges, HUD, feedback | Answer, retry per rules, complete → session end | Leave/back | `play/play.tscn` |
| NAV-014 | Session end | Play completion | Milestone/ending copy, stats, next action | Continue to next session/bridge | Contextual | `session_end/session_end.tscn` |
| NAV-015 | Mastery | After personification / world map | 5-level mastery challenge (torn map context) | Complete 5 levels → finale | Back/leave | `mastery/mastery.tscn` |
| NAV-016 | Finale/ending | Mastery complete | Two-stage completion → home | NEXT/FINISH | Returns home | `finale/finale.tscn` |
| NAV-017 | How to Play | Home/world map bottom bar | 6/7 steps (app has 6) | Back/close | Return scene | `how_to/how_to.tscn` |
| NAV-018 | My Badges | Home/world map/hub | 5 badges, earned/locked | Back/close | Return scene | `badges/badges.tscn` |
| NAV-019 | My Progress | Home/world map/hub | Progress bars, records, feedback | Back/close | Return scene | `progress/progress.tscn` |
| NAV-020 | Explorer Bag | Home/world map/hub | Sections/items, collected/next/locked | Back/close | Return scene | `bag/bag.tscn` |
| NAV-021 | Settings | Home/top bar | Sound/volume/theme/font/category (and any PDF-specified rows) | Toggles/sliders persist | Return scene | `settings/settings.tscn` |

## C. Buttons and Functions (inventory)

| ID | Button/Control | Screen | Expected behavior (source) | App location (evidence) |
|---|---|---|---|---|
| BTN-001 | Tap/OK (splash) | Splash | Continue to entry | `splash_screen` |
| BTN-002 | SOLO | Home | Start solo flow | `home_screen` |
| BTN-003 | GROUP | Home | Start group flow | `home_screen` |
| BTN-004 | Settings (gear) | Home/world map | Open settings | `home_screen`, `world_map_screen` |
| BTN-005 | How to Play | Home/world map | Open how-to | `home_screen`, `world_map_screen` |
| BTN-006 | My Badges | Home/world map/hub | Open badges | `home_screen`, `world_map_screen`, `session_hub` |
| BTN-007 | My Progress | Home/world map/hub | Open progress | `home_screen`, `world_map_screen`, `session_hub` |
| BTN-008 | Explorer Bag | Home/world map/hub | Open bag | `home_screen`, `world_map_screen`, `session_hub` |
| BTN-009 | Survivor card select | Survivor | Select survivor(s) | `survivor_screen._toggle_select` |
| BTN-010 | START (survivor) | Survivor | Confirm selection → name | `survivor_screen._on_start` |
| BTN-011 | OK/NEXT (name) | Name | Save name(s), proceed | `name_screen._on_identity_ok/_on_group_next` |
| BTN-012 | YES/START/NEXT/SKIP (intro lessons) | Lessons | Advance pages; SKIP confirms; final completes intro | `lessons_screen` |
| BTN-013 | YES/NEXT (story) | Story/story_intro | Advance narrative | `story_screen`, `story_intro_screen` |
| BTN-014 | Landmark markers (crash/simile/metaphor/personification/mastery/home) | World map | Route to story/mission/mastery/finale if unlocked; locked feedback | `world_map_screen._on_marker_pressed` |
| BTN-015 | Mission/session node | Mission map | Open session hub (gated) | `mission_map_screen` |
| BTN-016 | LEARN/EXPLORE/SIMULATE/PLAY stage cards | Session hub | Open stage; PLAY gated | `session_hub_screen._open` |
| BTN-017 | NEXT/BACK/finish (LEARN) | Learn | Page nav; finish marks learned | `learn_screen` |
| BTN-018 | Explore interactions (hotspot/match/passage/sort/toggles/check) | Explore | Complete activity; marks explored | `explore_screen` |
| BTN-019 | HINT/SKIP/NEXT/TRY AGAIN (SIMULATE) | Simulate | Untimed practice controls | `simulate_screen` |
| BTN-020 | Answer controls, HINT/feedback (PLAY) | Play | Submit answer, timer, retry/next/end | `play_screen` |
| BTN-021 | Continue/NEXT (session end) | Session end | Proceed to next session/bridge | `session_end_screen._on_next` |
| BTN-022 | Back/Close (utility screens) | Settings/badges/progress/bag/how-to | Return to `Flow.return_scene` or Home | respective screens |
| BTN-023 | Settings controls (sound/volume/theme/font/category) | Settings | Persist settings; apply | `settings_screen`, `SaveService`, `UIKit.apply_settings` |

## D. Solo and Group Mode

| ID | Requirement | Expected (source/approved) | App evidence |
|---|---|---|---|
| MODE-001 | Solo selection | Solo mode available from Home | `home_screen`, `Flow.play_mode`, `SaveService.mode` |
| MODE-002 | Group selection | Group mode available from Home | same |
| MODE-003 | Survivor/character selection | 8 named survivors (PDF p2): Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie. Solo picks 1; group picks 2–4. | `GameData.characters()` (verify names), `survivor_screen` (4 columns grid, group 2–4, solo 1) |
| MODE-004 | Player identity/naming | Real names collected (not silent defaults). Group sequential naming. | `name_screen` collects names; `survivor_screen` routes to name; `SaveService.set_identity/set_group_players` |
| MODE-005 | Group progression/turns | Pass-and-play turn indicator; per-player scoring context. | `session_hub` shows "PASS TO"; `play_screen` turn chip in group mode; `SaveService` group/active player |
| MODE-006 | Group restrictions | 2–4 players | `survivor_screen` enforces `< 4` add, confirm requires `>=2` |
| MODE-007 | Returning player | Continue/resume to appropriate state; progress persists | `splash/home` routing, `SaveService` persistence, `intro_seen`/progress flags |
| MODE-008 | Session persistence | Save/load progress, settings, identity across restarts | `SaveService` cfg, schema v2 |

## E. Educational Content (10 sessions)

| ID | Session | Figure | Title (DOCX/app) | Levels | App session |
|---|---:|---|---|---|---|
| CONTENT-001 | 1 | Simile | The Jungle Trail / Recognizing similes | 1–10 (10) | `simile_1` |
| CONTENT-002 | 2 | Simile | Shared Qualities | 11–20 (10) | `simile_2` |
| CONTENT-003 | 3 | Simile | Analyze and Construct | 21–30 (10) | `simile_3` |
| CONTENT-004 | 4 | Metaphor | River Hunt | 1–10 (10) | `metaphor_1` |
| CONTENT-005 | 5 | Metaphor | Shared Qualities | 11–20 (10) | `metaphor_2` |
| CONTENT-006 | 6 | Metaphor | Analyze and Construct | 21–30 (10) | `metaphor_3` |
| CONTENT-007 | 7 | Personification | Repair Mission | 1–10 (10) | `personification_1` |
| CONTENT-008 | 8 | Personification | What It Really Means | 11–20 (10) | `personification_2` |
| CONTENT-009 | 9 | Personification | Analyze and Construct | 21–30 (10) | `personification_3` |
| CONTENT-010 | 10 | Mastery | The Torn Map | 1–5 (5) | `mastery_1` |

Three adventures: Simile = Jungle Trail, Metaphor = River Hunt, Personification = Repair Mission. Total 95 questions. (Verified in app JSON counts.)

## F. Activity Structure

| ID | Requirement | DOCX | App |
|---|---|---|---|
| ACT-001 | LEARN per session | Story intro/mini lesson/examples/reminder (Step 1) | `learn_screen` renders `sessions.json.learn` pages; marks learned |
| ACT-002 | EXPLORE per session | Interactive activity (hotspot/match/passage/toggles) (Step 2) | `explore_screen` modes: hotspot, hotspot_classify, hotspot_personification, match, passage, sort; marks explored |
| ACT-003 | SIMULATE per session | Untimed practice, **5 random questions from the session pool (Levels X–Y), one per level, using that level's question type**; no countdown; stars up to 5 (1 per level correct on first try in DOCX text); results **not counted** in trail/fish/repair progress. | `simulate_screen` uses `Content.session_questions(_sess)` = **all 10 session questions** (not 5 random). Untimed, no points, no progress impact. **DISCREPANCY** (see GAME-007). |
| ACT-004 | PLAY per session | **10 timed challenges** (Levels X–Y). MCQ 10s; typed/identification 10s in some text? (DOCX: "Multiple choice: tap an answer within 10 seconds"; "Identification: learners will type..." shows countdown; "Sentence construction: ... within 30 seconds"). Correct = progress (explorer moves/fish caught/part repaired). Wrong = "Try again!" with hint. | `play_screen` 10 questions per session, timed via `Content.time_limit` (mcq/mastery 10s; typed/typed2/arrange 30s per m4 conformance). Awards points on first-try; retry system present. |
| ACT-005 | Mastery structure | 5 levels (Level 1 Simile, 2 Metaphor, 3 Personification, 4 Personification per DOCX map cards vs sample shows mixed; 5 Metaphor in cards?) — DOCX S10 has internal inconsistencies (map cards list vs PLAY sample). 5-level practice progression + sentence construction/mixed. | `mastery_1` 5 questions (arrange/arrange/arrange/mcq/arrange per app JSON); session hub/mastery flow. |

## G. Questions and Answers (source count)

| ID | Requirement | Expected | App | Status basis |
|---|---|---:|---:|---|
| QA-001 | Total question count | 95 (30 simile + 30 metaphor + 30 personification + 5 mastery) | 95 verified (`simile.json` 30, `metaphor.json` 30, `personification.json` 30, `mastery.json` 5) | Counts PASS |
| QA-002 | Per-session distribution | 10 per S1–S9, 5 per S10 | Verified by session/type breakdown | PASS |
| QA-003 | Question types | mcq, typed/identification, typed2 (two things), arrange (sentence construction) | All supported in `Content`/`QuestionCard`/play/simulate | PASS |
| QA-004 | Timers | MCQ 10s; sentence construction 30s; mastery 10s (all items per app rule; DOCX S10 states "within 10 seconds" for arrange in PLAY text but SIMULATE shows no countdown — see GAME-002) | `Content.time_limit`: mastery 10s; else `time_limit` from data (10/30) | m4 conformance PASS |
| QA-005 | Full text fidelity (every question/choice/answer/feedback) | Must match DOCX | Automated comparison found 2 parser-miss cases (simile_03, simile_20 exist in both — parser artifact), 24 arrange-prompt representation differences (app uses direction as prompt; DOCX shows direction+words separately — content/answer/tiles align structurally), mastery prompt phrasing includes "repair map piece" in app. **Complete row-by-row human/script diff not fully executed.** | PARTIAL/UNVERIFIED |

## H. Gameplay Rules and Progression

| ID | Requirement | DOCX (revised) | PDF p3/p7 | App (current) | Classification |
|---|---|---|---|---|---|
| GAME-001 | Points awarded for correct answers | Yes (implied by progress/rewards) | Points and Hearts | First-try awards points; replay 0 | PASS (intent) |
| GAME-002 | Timers (PLAY) | MCQ 10s countdown; sentence construction 30s; mastery PLAY says "within 10 seconds" for arrange (and shows MCQ L4) — **internal DOCX tension** | — | mcq/mastery 10s, typed/typed2/arrange 30s | PASS (m4) / note DOCX mastery text inconsistency |
| GAME-003 | Hearts / Heart Jar | Not specified as cap in PLAY; SIMULATE unlimited retries; PLAY says "Try again!" with hint (no explicit heart count). Pilot context previously stated "no hearts". | "Points and Hearts", "Heart Jar", "Three Attempts" | 3 hearts/session, HUD chip, game over at 0; 3 attempts/question | **CLIENT CLARIFICATION** (PDF vs DOCX conflict) |
| GAME-004 | Attempts / lives | "Try again!" with hint (unlimited not explicitly stated for PLAY, but no cap stated; SIMULATE unlimited). | "Three Attempts" | 3 attempts per question; 3rd wrong reveals answer and consumes heart | **CLIENT CLARIFICATION** |
| GAME-005 | SIMULATE scoring/progress | Untimed, no countdown; stars up to 5; results **not counted** in progress | — | Untimed, no points, no progress; uses all 10 questions (not 5 random) | PARTIAL (progress rule OK; question count/selection differs) |
| GAME-006 | Wrong answer feedback | "Try again!" with hint; explanation after answer | Wrong Answer Feedback, Try Again | Hints, explanations, retry/feedback overlay | PASS (intent) |
| GAME-007 | SIMULATE question selection | 5 random questions from session pool, one per level, using level's question type | — | All 10 session questions shown sequentially | **PARTIAL / FAIL vs DOCX** |
| GAME-008 | Mastery play mechanics | 5 levels; DOCX says "all items are sentence construction" but sample shows L4 MCQ; SIMULATE states 4 arrange + L4 MCQ | — | 4 arrange + 1 MCQ (matches SIMULATE/sample) | PARTIAL (DOCX internal inconsistency; app follows plausible intent) |
| GAME-009 | Unlock/progression | Complete missions/sessions to unlock next | Progressive levels | `Progress.region_unlocked/mission_complete`, session completion gates | PASS |
| GAME-010 | Save/resume | Progress saved (DOCX end-of-session notes) | — | `SaveService` persistence | PASS |
| GAME-011 | Replay | Replay behavior not fully specified | — | Replay awards 0 points (first-try tracked) | UNVERIFIED vs explicit client requirement |

## I. Maps, Characters, and Assets

| ID | Requirement | Source | App evidence | Status |
|---|---|---|---|---|
| MAP-001 | World map with narrative destinations | PDF p5 | `world_map_screen` 6 landmarks (crash, simile, metaphor, personification, mastery, home) | PASS (structure) / UNVERIFIED (visual) |
| MAP-002 | Jungle Mission SIMILE map (10 nodes) | PDF p5 panel 3 | `mission_map` (figure simile) | PASS (structure) / UNVERIFIED (visual) |
| MAP-003 | River Hunt METAPHOR (10 fish/nodes) | PDF p5 panel 5 | `mission_map` (figure metaphor) | PASS (structure) / UNVERIFIED (visual) |
| MAP-004 | Repair Mission PERSONIFICATION (10 parts) | PDF p6 panel 1 | `mission_map` (figure personification) + explore/play context | PASS (structure) / UNVERIFIED (visual) |
| MAP-005 | Mastery (5 map pieces/cockpit context) | PDF p6, DOCX S10 | `mastery` screen | PASS (structure) / UNVERIFIED (visual) |
| MAP-006 | 8 survivors: Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie | PDF p2 | Verify `GameData.characters()` / assets | UNVERIFIED (names/portraits need explicit check) |
| MAP-007 | Explorer/guide character art | PDF p1/p4/p5 | `explorer_hero.svg`, guide in world map/lessons | UNVERIFIED (visual match) |
| MAP-008 | Badges (5 named in PDF p3) | PDF p3 My Badges | `SaveService`/badges screen | UNVERIFIED (names/count match) |
| MAP-009 | Explorer Bag sections/items (7/15 in PDF mock) | PDF p3 | Bag screen implementation | UNVERIFIED (structure/content vs PDF) |
| MAP-010 | No replacement of client-approved artwork with unrelated placeholders | Constraint | Existing assets preserved; no substitutions made in audit | PASS (process) |

## J. Visual Design and UI/UX

| ID | Requirement | PDF evidence | App evidence | Status |
|---|---|---|---|---|
| UI-001 | Blue/Yellow Y2K visual identity (checkerboard, chrome/pink accents, arched logo) | PDF p1/p2 global language | App uses parchment/wood/navy/sky/jungle/orange/gold palette (Baloo2/Nunito, wood/parchment components) | **PARTIAL / CLIENT CLARIFICATION** (major visual divergence) |
| UI-002 | Parchment panels, wooden signs/medallions, bottom nav plank bar | PDF p2-p6 | UIKit wood/parchment components present | PARTIAL (style differs) |
| UI-003 | Landscape-first, readable, no clipping | PDF 16:9; Android target | 1920×1080 canvas, expand aspect, safe margins used in screens | UNVERIFIED on device |
| UI-004 | Buttons/labels match intent (YES/START/NEXT/OK/LEARN/EXPLORE/SIMULATE/PLAY etc.) | PDF/DOCX | Present in screens; some labels differ (e.g., How to Play 6 steps vs PDF 7) | PARTIAL |
| UI-005 | Color palette consistency and contrast | PDF palette approx | UIKit palette defined; theme toggle partial | PARTIAL |
| UI-006 | P7 feature cards (Settings/Four Learning Categories/Progressive Levels/Interactive Challenges/Points and Hearts/Rewards/Wrong Answer Feedback/Try Again) | PDF p7 | Features partially reflected; Hearts/Try Again conflict with DOCX | UNVERIFIED (visual) + CLIENT CLARIFICATION (mechanics) |
| UI-007 | How to Play steps count/content | PDF p3 shows 7 steps | `Content.how_to_steps()` returns 6 steps | **PARTIAL** |

## K. Client Document Conflicts / Ambiguities (register seeds)

| ID | Conflict | References |
|---|---|---|
| CLR-001 | Hearts/Heart Jar/Three Attempts (PDF) vs unlimited retries / no hearts (DOCX/pilot context) | PDF p3/p7; DOCX SIMULATE unlimited; PLAY "Try again!" no cap stated |
| CLR-002 | SIMULATE "5 random questions... one per level" vs app shows all 10 | DOCX S1–S10 Step 3 |
| CLR-003 | Mastery: DOCX says "all items are sentence construction" (PLAY) but sample includes L4 MCQ; map cards list S/M/P/S/M vs sample S/M/P/P/M | DOCX S10 |
| CLR-004 | Push ON/OFF in PDF Settings mockup — required feature or mockup-only? | PDF p2; no DOCX mention |
| CLR-005 | Visual direction: Blue/Yellow Y2K (PDF) vs parchment/wood implementation — which is authoritative? | PDF global identity vs current app theme |
| CLR-006 | User-requested filenames `TAGORA_10_SESSIONS-REVISED(4).docx` / `Blue Yellow Y2K Project Presentation(1).pdf` not found; non-suffixed versions used | Workspace search |

## L. Source coverage

- **DOCX:** All 10 sessions (S1–S10) extracted and inspected for objectives, LEARN/EXPLORE/SIMULATE/PLAY, level questions, endings. 95 PLAY questions structurally present in app; 93 DOCX PLAY blocks parsed by session+level (2 parser misses verified present in text).
- **PDF:** 8 pages rendered to PNG; visual requirements recorded from rendered-page audit artifacts and code/scene mapping. Pixel-level comparison **not performed** by agent.