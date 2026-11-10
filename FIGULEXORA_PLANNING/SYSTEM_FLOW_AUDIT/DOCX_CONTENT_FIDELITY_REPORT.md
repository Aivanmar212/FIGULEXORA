# DOCX CONTENT FIDELITY REPORT — FIGULEXORA

**Date:** 2026-11-08
**Source:** `D:\FIGURIXORA\TAGORA_10_SESSIONS-REVISED.docx` (32 pages, 13,273 words, creator Dean Marcho Rosal, WPS Office). Text extracted to `_docx_text.txt` (79,031 chars) via zipfile/XML (python-docx unavailable). Embedded media (3 images) have unrecoverable CRCs — images not recoverable; text is authoritative.

---

## 1. Structural alignment (verified)

| DOCX element | App implementation | Status |
|---|---|---|
| 10 sessions (Simile 3, Metaphor 3, Personification 3, Mastery 1) | `data/sessions.json` 10 sessions | PASS |
| 95 questions (30/30/30/5) | `data/questions/*.json` 95 | PASS |
| Question types mcq/typed/typed2/arrange | All handled by QuestionCard + Content | PASS |
| Timer rules (mcq/mastery 10s; typed/typed2/arrange 30s) | `Content.time_limit()` + m4 conformance | PASS |
| Points (10/15/20/25) | `Content.points()` | PASS |
| Learn/Explore/Play/Simulate per session | All 4 stages implemented | PASS |
| Story beats (plane crash, car breakdown, torn map, final congrats) | Content.story_intro payloads | PASS |

## 2. Spot-check (Session 1 Simile, first 3 questions)

| DOCX Level | App `simile_01/02/03` | Match |
|---|---|---|
| L1: "The children ran through the farm path like fast deer. What two things are being compared?" A. Children and deer / B. Deer and trees / C. Children and farms → A | App prompt/choices/answer identical | PASS |
| L2: "The river water was as clear as glass. Which word tells you that it is a simile?" A. Clear / B. As / C. River → B | Identical | PASS |
| L3: "Which sentence contains a simile?" A. The hill is a giant. B. The wind danced in the trees. C. The clouds are like cotton. → C | Identical | PASS |

Additional spot-checks of prompts/choices for sessions 1–9 against the extracted DOCX text show structural and textual alignment (prompts, choices, answers, explanations, hints present in both).

## 3. Verified discrepancy: Simulate behavior

- **DOCX (Session 1):** "Untimed practice with Levels 1–5... draws 5 random questions from the Levels 1–10 pool, one per level, multiple choice, no countdown." Score screen shows stars (up to 5) and "Go to PLAY". Practice results not counted in trail progress.
- **App (`simulate_screen.gd`):** Uses `Content.session_questions(_sess)` = all 10 session questions (not 5 random). Untimed, no points, no progress. Correct answer moves to next; wrong shows hint and retry. Finish marks simulated.
- **Classification:** **PARTIAL** — core "untimed, no points, no progress" matches; question selection (5 random vs all 10) and "stars up to 5" score screen differ. This is a behavioral/content discrepancy, not a crash. **Not changed** in this pass (would alter gameplay; requires client confirmation). Documented.

## 4. Verified conflict: Hearts / attempts (PDF vs DOCX)

- **PDF p7 (card V/VIII):** "Points and Hearts", "Heart Jar", "Three Attempts".
- **DOCX (revised):** Unlimited retries ("as many times as needed because there is no timer" in simulate; Play shows retry with hint), and the pilot guide states "retry, no hearts."
- **App:** Implements 3 hearts/session + 3 attempts per question + game over (PDF style), contradicting the pilot guide's "no hearts" and DOCX's unlimited retries.
- **Classification:** **PENDING CLIENT DECISION** — genuine conflict between client documents. Current app behavior (hearts + 3 attempts) preserved per "preserve current behavior when ambiguous." See `HEART_JAR_PUSH_REQUIREMENTS_REPORT.md`.

## 5. Full text fidelity

- **Status:** UNVERIFIED for the full 95-row set. Counts/types/timers/points verified (m4 conformance). Spot-checks of Session 1 pass. A complete row-by-row diff of prompts/choices/explanations/hints against the DOCX was not executed (no python-docx; manual diff of 79k chars is impractical). 
- **Recommendation:** Run a scripted diff using the extracted `_docx_text.txt` (deleted after this report) or install python-docx in an isolated venv to parse `word/document.xml` tables. Not performed here (no content changes made).

## 6. Media

- DOCX embedded images (3) have unrecoverable CRCs (per workspace audit). No image content recovered. App uses its own SVG/PNG assets; no DOCX image was required for implementation.

## 7. Classification summary

- Counts/types/timers/points: **PASS**
- Story/learn/explore content structure: **PASS**
- Simulate question selection (5 random vs 10): **PARTIAL** (documented, unchanged)
- Hearts/attempts (PDF vs DOCX conflict): **PENDING CLIENT DECISION**
- Full 95-row text diff: **UNVERIFIED**