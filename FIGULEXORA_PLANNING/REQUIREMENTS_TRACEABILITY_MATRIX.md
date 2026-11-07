# REQUIREMENTS TRACEABILITY MATRIX — FIGULEXORA

Maps every source requirement (PDF = hierarchy A, DOCX = hierarchy B) to planned design elements and to verification evidence. "PDF pN" = page; "DOCX §SN" = session block; "RPT-n" = this planning set.

Status legend: **COV** = covered · **PART** = partial · **GAP** = missing/undecided · **CONFLICT** = needs user decision (report 11).

---

## A. Visual / UI requirements (PDF)

| ID | Requirement (source) | Planned element | Verification | Status |
|----|----------------------|-----------------|--------------|--------|
| V-01 | Y2K "Blue Yellow" art direction; pastel-yellow/cream parchment; baby-blue + navy; chrome/star accents (PDF p1–7) | `ui_theme`/palette tokens (report 9); background art per scene | Art review vs PDF pages | COV |
| V-02 | Arched FIGULEXORA brand lockup, 4:3 key art on splash (PDF p1) | S01 splash scene; Android launcher icon derived from key art | Side-by-side vs p1 | COV |
| V-03 | Home: cove scene, explorer, 3D logo sign, SOLO/GROUP planks, 4-button bottom bar (PDF p2–3) | S02 Home layout (landscape) | Layout sign-off; device screenshot | COV |
| V-04 | Settings rows: Push/Sound/Volume/Hot Style/Font Size/EDT Category Level + 4 difficulty pills (PDF p2) | S03 settings (re-laid landscape) | Manual QA checklist | CONFLICT (difficulty pills meaning; "EDT CATEGORY LEVEL" unexplained → RPT-11 §B) |
| V-05 | Survivor select SOLO/GROUP — 8 named characters (PDF p2) | S04/S05 with 8 character cards | Data-driven roster `characters.json` | CONFLICT (PDF 8 names vs TAGORA_dev 3 roles → RPT-11 §F) |
| V-06 | How to Play: 7 steps + 2 extra cards + Back (PDF p3) | S06 (landscape journal layout) | Manual QA | COV |
| V-07 | MY BADGES: 0/5, five badges w/ earned/locked pills (PDF p3) | S07 + `badges.json` | Data-driven check | CONFLICT (PDF badge names vs TAGORA_dev badges.json → RPT-11 §F) |
| V-08 | MY PROGRESS: adventure bars, answer record table, improvement trends, summary cards, detailed attempts feedback (PDF p3) | S08 landscape; per-category 30-level bars (not 10) | Data-driven from save; manual QA | PART (PDF mock data inconsistent; PDF shows "3 attempts" → CONFLICT RPT-11 §C) |
| V-09 | EXPLORER BAG: 3 sections, 15 items, status pills (PDF p3) | S09 + `items.json` | Data-driven | COV |
| V-10 | Mini-lesson template ×3 figures + final START (PDF p4) | S12–S15, content from `lessons.json` | DOCX cross-check (content match) | COV |
| V-11 | World map island with 6 labelled locations + journey tracker + bottom bar (PDF p5) | S16 + 3D biome scenes (report 8) | Scene review | COV |
| V-12 | Simile mission map: 10 numbered nodes, PROCEED arrow (PDF p5) | S18 + map layout | Node state QA (locked/current/complete) | COV (note p5 duplicated "3" is a mockup defect) |
| V-13 | River Hunt: boat, 10 locked numbered fish, banner (PDF p5) | S20 river scene + fish HUD | Scene review | COV |
| V-14 | Repair mission: blue SUV + 10 numbered parts, YOUR MISSION/REMEMBER panels (PDF p6) | S22 repair yard + parts HUD | Scene review | COV |
| V-15 | Mastery cockpit: 5 locked level cards (1 Sim/2 Met/3 Per/4 Sim/5 Met) (PDF p6) | S24 mastery cards (matches DOCX S10 mapping ✔) | Cross-check done — consistent | COV |
| V-16 | Completion interstitials NEXT/FINISH (PDF p6) | S25/S26 | Flow test | COV |
| V-17 | Landscape 1440×810 reference everywhere (all pages) | viewport/stretch config (report 9/10) | Android device smoke test | COV |
| V-18 | Pages 7 features list incl. "Points and Hearts", "Three Attempts", "Heart Jar" (PDF p7) | — | — | CONFLICT (DOCX revised: no hearts, unlimited retries → RPT-11 §C) |
| V-19 | Page 8 RRL references | documentation appendix | export to final thesis/doc | PART (not planned into app) |

## B. Educational requirements (DOCX)

| ID | Requirement (source) | Planned element | Verification | Status |
|----|----------------------|-----------------|--------------|--------|
| E-01 | LLC code EN5LR-I-1 — figures of speech: simile, metaphor, personification (DOCX all sessions) | Shown on every LEARN screen + docs | Content check | COV |
| E-02 | 10 sessions × (LEARN → EXPLORE → SIMULATE → PLAY) (DOCX §S1–S10) | S27–S33 screens; `sessions.json` driven | session_flow test (adapted) | COV |
| E-03 | Learning objectives A/B/C printed per session (DOCX) | LEARN screen; teacher docs | Content audit vs DOCX | COV |
| E-04 | Story intro "The Plane Crash – Start of the Adventure" + tagline "A Journey Home Through Figures of Speech" (DOCX §S1; PDF p5) | S10/S17 story screens; `story.json` | Text verbatim check | COV |
| E-05 | Map narrative: Jungle Trail → Tagbina River → Repair Site (Personification) (DOCX §S1) | S16 world map labels match DOCX names | manual | COV |
| E-06 | Mini-lesson content: 3 worked examples each figure (DOCX §S1/S4/S7/S9 quick review/S10) | `lessons.json` / `sessions.json` learn blocks | Verbatim diff vs DOCX | COV |
| E-07 | EXPLORE hotspots (S1 bamboo etc.) (DOCX §S1/S4/S7) | S29 hotspot mode | Item/feedback QA | COV |
| E-08 | EXPLORE match boards: S2 Meaning (simile-meaning) · S5 Meaning (metaphor) · S8 Action (personification) (DOCX) | S30 match mode, 3 boards | data-driven QA | COV |
| E-09 | EXPLORE passages scroll + "…or Not?" toggles (S3/S6/S9) (DOCX) | S31 passage mode | data-driven QA | COV |
| E-10 | EXPLORE S10 "Sort the Map Pieces" + clue taps (DOCX §S10) | S32 sort mode | data-driven QA | COV |
| E-11 | SIMULATE: untimed, 5 random from correct pool via level question types, stars 0–5 first-try, never counted in mission progress (DOCX §S1–S10) | S33 + QuestionManager.start_practice | unit + session_flow tests | COV |
| E-12 | PLAY type matrix: S1/S4/S7 MCQ 10 s; S2/S8 typed 30 s; S3/S6/S9 arrange 30 s; S5 mixed; S10 4 arrange (10 s per doc) + L4 MCQ (DOCX) | S34 + question JSON `time_limit` | question schema check | PART (S10 mastery timer discrepancy → GAP/CONFLICT RPT-11 §E) |
| E-13 | 95 questions verbatim with answers + explanations (DOCX) | `data/questions/*.json` | automated answer-key diff vs DOCX extraction | COV (TAGORA_dev has all 95; verbatim diff tool required pre-release) |
| E-14 | Unlimited retries; "Try again!" + hint; no hearts (DOCX, repeated 10×) | S34 + feedback overlay | reliability test (adapted) | COV (conflicts PDF V-18) |
| E-15 | Progress counts: trail/fish/parts update 10→20→30; Mastery is 5/5; not counted from practice (DOCX End-of-Sessions) | ProgressManager (30/5 model) | unit tests | COV |
| E-16 | Endings ×10 interstitials with verbatim text (DOCX) | S35 interstitials (new screen; TAGORA_dev has finale only) | content audit | PART — session-ending handoff **not wired** in TAGORA_dev (known gap) |
| E-17 | Badges: Metaphor at S6 end; Personification at S9 end; (S10 language/mission badges) (DOCX) | Badge award hooks in interstitial flow | award QA | PART — names/icons mismatch (RPT-11 §F) |
| E-18 | "Go to PLAY" CTA and practice disclaimer copy (DOCX S1–S10) | S33 | QA | COV |
| E-19 | Speaker icon repeats narration on every tap; Hint button never reveals answer (DOCX all) | NarrationManager (TTS via DisplayServer) + Hint flow | manual audio QA | COV |
| E-20 | Tagongon place-name "Tagbina" river, "Surigao del Sur" province (DOCX) | All copy strings | text audit | COV |
| E-21 | Group mode (SOLO/GROUP cards, roster, pass-and-play) (PDF p2/p3; DOCX final: returns to Home "Solo and Group") | Mode selection + group roster save | group-mode flow test | PART (TAGORA_dev group gameplay untested) |
| E-22 | Final screen FINISH → Home; badges/progress/bag updated (DOCX §S10) | S26 → S02 | boot_test (adapted) | COV |
| E-23 | Printed competency "Least Learned" + technology/pedagogy innovation framing (DOCX banners) | documentation only | doc review | COV |

## C. Non-functional / delivery requirements

| ID | Requirement | Planned | Verification | Status |
|----|-------------|---------|--------------|--------|
| N-01 | Landscape-only Android app; responsive other landscape ratios; 16:9 reference (user instruction) | report 9/10; viewport 1920×1080; stretch expand | device matrix | COV |
| N-02 | Godot 4.x + GDScript; Blender; GLB/glTF; Git; APK/AAB (user instruction) | report 7 | builds | COV |
| N-03 | No Flutter/Vite/Three.js in main app (user instruction) | not used | audit exclusions | COV |
| N-04 | Android deployment, ARM64 | export preset corrected | APK build + install | COV (preset currently portrait → must change) |
| N-05 | Offline-only; local save; no accounts/cloud (TAGORA_dev decision #8) | save_manager user:// | network audit | COV |
| N-06 | Branding FIGULEXORA; workspace folder unchanged; source docs untouched | build config + reports | inspection | COV |

## D. Conflict register (detailed in report 11)

| Conflict | A (PDF) says | B (DOCX) says | Proposed resolution |
|----------|--------------|---------------|---------------------|
| C-1 | "Points and Hearts… Heart Jar… Three Attempts" (p7 cards V/VIII) | Unlimited retries, no hearts (all 10 sessions) | Follow DOCX (revised). PDF predates revision |
| C-2 | MY PROGRESS "Attempts Used 3/3… you used all 3 attempts" (p3) | Unlimited retries | Follow DOCX |
| C-3 | 10 levels per mission + 5 mastery (mockups); "8/10 levels" progress bars | 30 levels per figure in 3×10-level sessions + 5 mastery = 95 | Follow DOCX; re-theme PDF mockups to 3 sessions × 10 |
| C-4 | 8 survivor characters (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie) | Survivor/role model of 3 (explorer/scientist/medic); name screen exists in TAGORA_dev | Decide: 8 named roster OR 3 role types (RPT-11 §F) |
| C-5 | Badge names (Jungle Trail Explorer, River Routine Explorer, Rookie Helper, Map Master, Journey Home Hero) | Only "Metaphor badge" / "Personification badge" named, unspecified names; TAGORA_dev has 5 badges (Jungle/River/Repair/Language/Master) | Unify 5-badge set (RPT-11 §F) |
| C-6 | "EDT CATEGORY LEVEL", "Hot Style", difficulty pills Safe/Beginner/Intermediate/Mastery (p2) | Undocumented difficulty concept | Decide meaning or drop (RPT-11 §B) |
| C-7 | S10 mastery time "10 seconds" for all items incl. construction | S1–S9: 30 s for arrange | Keep per-question `time_limit` recorded; confirm (RPT-11 §E) |
| C-8 | Mastery PLAY intro "All items are sentence construction… 10 seconds" vs Level 4 = MCQ (DOCX internal) | DOCX internally inconsistent | L4 = MCQ (per DOCX SIMULATE + answer data) (RPT-11 §E) |
| C-9 | Progress totals mock "24/30 challenges" vs 95-level model | DOCX 95 levels | Mock data; follow DOCX data model |
| C-10 | Session endings after each of 10 sessions (DOCX) | TAGORA_dev wires only S10 finale to completion screen | New interstitial screen required (RPT-11 §H) |
