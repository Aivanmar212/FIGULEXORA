# CLIENT CLARIFICATION REGISTER — FIGULEXORA

**Date:** 2026-11-08  
**Purpose:** Record **genuine** ambiguities/conflicts in client sources or between sources and required implementation decisions. Only items that cannot be resolved from available evidence alone. No guesses.

---

## CLR-001 — Hearts / Heart Jar / Attempts / Lives

| Field | Detail |
|---|---|
| **ID** | CLR-001 |
| **Topic** | PLAY retry/life mechanics |
| **Conflicting references** | **PDF p2/p3/p7:** Settings/Progress/feature cards reference "3 attempts" and "Points and Hearts"/"Heart Jar"/"Try Again/Three Attempts". **DOCX (revised, S1–S10):** SIMULATE states "wrong answer: 'Try again!' appears with a hint, and learners may try again as many times as needed because there is no timer." PLAY states "Wrong = 'Try again!' with a hint" (no explicit cap, no hearts). **Prior pilot note:** "retry, no hearts" (reported in planning docs). |
| **Current app behavior** | 3 hearts per session (HUD), 3 attempts per question, 3rd wrong reveals answer and consumes a heart, game over at 0 hearts continues flow. |
| **Why clarification is needed** | PDF and DOCX imply different mechanics. Changing to unlimited retries removes challenge/heart system; keeping hearts contradicts "no hearts" guidance and DOCX's lack of explicit cap. |
| **Options (for client decision)** | (A) Keep current: 3 attempts/question + 3 hearts/session (PDF-aligned). (B) DOCX-aligned PLAY: unlimited retries with hints, no hearts/Heart Jar. (C) Hybrid (specify). Also decide if Heart Jar visual is required under (A). |
| **Impact** | Gameplay rules, HUD, feedback, progression, visual assets, tests. |

## CLR-002 — SIMULATE question selection/count

| Field | Detail |
|---|---|
| **ID** | CLR-002 |
| **Topic** | SIMULATE practice pool |
| **Source reference** | DOCX Step 3, every session (S1–S10): e.g., S1 "The app draws 5 random questions from the Levels 1–10 simile question pool, one for each level, using the question type of that level. All items are multiple choice, and there is no countdown." S10 draws 5 from combined pool with specified figure/type mix. |
| **Current app behavior** | `simulate_screen.gd` uses `Content.session_questions(_sess)` = all 10 session questions, sequential. |
| **Why clarification is needed** | DOCX explicitly specifies 5 random/one-per-level selection. App behavior differs (more practice, but not as specified). |
| **Options** | (A) Implement DOCX: 5 random, one per level band/type as specified. (B) Keep all 10 (confirm as approved deviation). (C) Configurable. |
| **Impact** | Simulate UX, fairness of "stars up to 5" mapping, data selection logic. |

## CLR-003 — Mastery level composition / DOCX internal inconsistencies

| Field | Detail |
|---|---|
| **ID** | CLR-003 |
| **Topic** | Mastery (S10) PLAY items |
| **Source references** | DOCX S10 Learn: 5 locked map-piece cards labeled "Level 1 – Simile, Level 2 – Metaphor, Level 3 – Personification, Level 4 – Simile, and Level 5 – Metaphor". S10 SIMULATE: "Four levels are sentence construction and Level 4 is multiple choice." S10 PLAY text: "All items are sentence construction..." but sample shows **Level 4 as Personification MCQ** and Level 5 as Metaphor. PLAY Level 2 sample shows `ANSWER: A. mirror` (likely typo). |
| **Current app behavior** | 5 questions: L1 arrange (simile), L2 arrange (metaphor), L3 arrange (personification), L4 MCQ (personification), L5 arrange (metaphor). |
| **Why clarification is needed** | DOCX contradicts itself (map-card labels vs sample vs "all sentence construction"). App follows the sample/plausible intent. |
| **Requested decision** | Confirm authoritative mastery composition: (1) L4 figure/type (Simile vs Personification; MCQ vs arrange), (2) whether all 5 are arrange in PLAY, (3) correct L2 answer text (sentence). |

## CLR-004 — Push ON/OFF (Settings)

| Field | Detail |
|---|---|
| **ID** | CLR-004 |
| **Topic** | Push notifications toggle |
| **Source references** | **PDF p2:** Settings mockup includes "Push ON/OFF". **DOCX:** No mention of push notifications. |
| **Current app behavior** | No Push toggle; no notification/OS push implementation. |
| **Why clarification is needed** | PDF mockups may show aspirational UI not in scope. Implementing push requires platform permissions/plugins and is not an "educational content" feature. |
| **Options** | (A) Not required (mockup-only). (B) Required — specify behavior (local reminders? remote push? opt-in text). Note: external APIs/plugins constrained by project rules. |

## CLR-005 — Visual direction (Blue/Yellow Y2K vs current theme)

| Field | Detail |
|---|---|
| **ID** | CLR-005 |
| **Topic** | Authoritative UI visual identity |
| **Source references** | **PDF:** Blue/white checkerboard, Y2K chrome/pink accents, arched navy FIGULEXORA lockup, parchment/wood within that identity, specific compositions per screen. **App:** Parchment/wood/navy/sky/jungle/orange/gold, Baloo2/Nunito, modernized component styling; no Y2K checkerboard/chrome framing system. |
| **Current app behavior** | Consistent parchment/wood theme across screens; functional and readable. |
| **Why clarification is needed** | "Client documents are the source of truth" for required UI/UX; full PDF visual parity would be a major redesign/asset effort. Need to confirm whether PDF is strict visual spec or directional reference. |
| **Options** | (A) PDF is strict visual reference — plan phased visual parity. (B) Current theme is accepted with targeted fixes. (C) Hybrid: keep layout/flow, adopt key PDF colors/assets where specified. |

## CLR-006 — Source document filename variants

| Field | Detail |
|---|---|
| **ID** | CLR-006 |
| **Topic** | Exact client file versions |
| **Requested** | `TAGORA_10_SESSIONS-REVISED(4).docx`, `Blue Yellow Y2K Project Presentation(1).pdf` |
| **Found in workspace** | `TAGORA_10_SESSIONS-REVISED.docx`, `Blue Yellow Y2K Project Presentation.pdf` (no `(4)`/`(1)` suffix) |
| **Why clarification is needed** | If `(4)`/`(1)` are newer revisions with different content, this audit may be against an older revision. |
| **Action** | Confirm that the non-suffixed files in `D:\FIGURIXORA\` are the authoritative client versions. |

## CLR-007 — How to Play step count/copy

| Field | Detail |
|---|---|
| **ID** | CLR-007 |
| **Topic** | How to Play content |
| **Source reference** | PDF p3: "7 steps + tagline 'Learn the language, help the survivors, and find the way home.'" |
| **Current app behavior** | `Content.how_to_steps()` returns 6 steps; tagline not identical. |
| **Why clarification is needed** | Minor content/structure difference; easy to fix once authoritative text/steps confirmed. |
| **Requested decision** | Provide exact 7 steps and tagline if PDF p3 is authoritative. |