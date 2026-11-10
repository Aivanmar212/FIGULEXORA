# FULL CONTENT FIDELITY REPORT — FIGULEXORA

**Date:** 2026-11-08  
**Mode:** Audit only. No content or code modified.  
**Sources:** `TAGORA_10_SESSIONS-REVISED.docx` (complete text extract `81,621` chars from `word/document.xml`), app content `data/sessions.json` + `data/questions/{simile,metaphor,personification,mastery}.json`, `scripts/data/content.gd`.

---

## 1. Summary

| Area | Source count/expectation | App count | Status | Notes |
|---|---:|---:|---|---|
| Sessions | 10 | 10 | PASS | IDs/titles/figures/level ranges align |
| PLAY questions total | 95 (reported ~95; verified 30/30/30/5) | 95 | PASS | |
| Simile questions | 30 (S1–S3, 10 each) | 30 | PASS | |
| Metaphor questions | 30 (S4–S6, 10 each) | 30 | PASS | |
| Personification questions | 30 (S7–S9, 10 each) | 30 | PASS | |
| Mastery questions | 5 (S10) | 5 | PASS | |
| Question types | mcq, typed/identification, typed2 (two answers), arrange | All supported | PASS | `Content`/`QuestionCard` handle types |
| LEARN structures | 10 sessions with intro/lesson/examples/reminder | Present in `sessions.json` | PASS (structure) | Verbatim text not fully diffed |
| EXPLORE activities | 10 sessions, varied modes | Present (hotspot/match/passage/sort/classify/personification) | PASS (structure) | |
| SIMULATE spec (count) | 5 random per session, one per level, level's type | 10 sequential (all session questions) | **FAIL** | See §4 |
| PLAY spec (count/timing) | 10 timed per session | 10 timed per session | PASS | |

---

## 2. DOCX extraction coverage

- DOCX parsed by session blocks (S1–S10 found). PLAY sections extracted into 93 `(session, level)` blocks.
- App has 95 `(session, level)` questions. 2 app items not matched by parser: `(1,3)` `simile_03`, `(2,20)` `simile_20`.
- **Parser artifact verification:** Both exist in DOCX text (`LEVEL 3` in S1 PLAY, `LEVEL 20` in S2 PLAY). They were missed due to regex boundary behavior (LEVEL 3 has no colon; LEVEL 20 is terminal before "End of Session"). Manual inspection confirms presence. **Not content omissions.**

---

## 3. Question-by-question comparison (automated + targeted)

### 3.1 Method
- Extracted DOCX PLAY blocks per session/level from complete text.
- Compared normalized prompt beginnings (first ~35 chars alphanumeric) against app `prompt`.
- Flagged representation differences separately from likely content mismatches.
- **Limitation:** Full character-level diff of every prompt, choice, accepted answer variant, explanation, hint, and tile set was **not completed**. Choices/answers for arrange/typed rely on structured fields; explanations/hints not fully diffed.

### 3.2 Results

| Category | Count | Details | Status |
|---|---:|---|---|
| App questions with matching DOCX PLAY block (by parser) | 93 | Keys matched after accounting for 2 parser misses | PASS (presence) |
| Parser misses (verified present in DOCX) | 2 | `simile_03` (S1 L3 "Which sentence contains a simile?" A/B/C → C), `simile_20` (S2 L20 trees/dancers) | PASS |
| Likely prompt mismatches requiring review | 0 (after filtering representation) | Arrange prompts differ in form: DOCX shows "Directions: ..." + "Words: ..." in PLAY; app stores direction as `prompt` and uses `tiles`/`answer_text`. This is a **representation difference**, not evidence of wrong educational content. | PARTIAL |
| Arrange prompt representation differences | 24 | S3 simile_21–30, S6 metaphor_21–30, S10 mastery_01,02,03,05: app prompt = generic direction; DOCX PLAY shows direction + specific word groups. App `tiles`/`answer_text` carry the specific content. | PARTIAL (verify tiles/answers match DOCX words/answers exactly) |
| Mastery L4 | 1 | App: MCQ (`mastery_04`, "Plants are moving gently because of the wind. Which figure of speech fits?" choices include Personification, answer index 2). DOCX S10 PLAY shows same L4 as MCQ — matches. (DOCX has internal inconsistency claiming "all items are sentence construction" while showing L4 MCQ.) | PASS |
| Mastery L2 DOCX typo | 1 | DOCX: `LEVEL 2 : METAPHOR  Arrange: The Tagongon river / is / a mirror.  ✅ ANSWER: A. mirror` (appears to be copy error; should be sentence). App answer is `"The Tagongon River is a mirror."` (correct). | PASS (app correct); DOCX source artifact noted |

### 3.3 Spot-checks (verified)

| Question | DOCX | App | Result |
|---|---|---|---|
| simile_01 S1 L1 | "The children ran through the farm path like fast deer. What two things are being compared?" A Children and deer (correct) | Identical prompt/choices/answer/explanation | PASS |
| simile_02 S1 L2 | River as clear as glass; signal word "As" | Identical | PASS |
| simile_03 S1 L3 | Which sentence contains a simile? C "The clouds are like cotton." | Identical | PASS |
| simile_11 S2 L11 | Tagongon River shiny as silver; two things (typed2) | App has `typed2` + accepted variants + answer text; DOCX expects "Tagongon River and silver" | PASS (structure/intent) |
| mastery_04 S10 L4 | Personification MCQ, answer C Personification | App mcq index 2, choices match | PASS |

### 3.4 Unverified fidelity items (require full diff)

- All `explanation` and `hint` texts vs DOCX short explanations/hints (95 rows).
- All `accepted` variants for typed/typed2 vs DOCX answer flexibility (capitalization/order tolerance is implemented in `Content.normalize/_contains_token`; DOCX states "Capital letters do not matter, and the two things may be typed in any order" for S2 SIMULATE — consistent).
- All `tiles` and `answer_text` for arrange questions vs DOCX "Words:" and "✅ ANSWER" (spot checks plausible; full diff not run).
- Mastery S10 DOCX map-card labels list Level 4 as "Simile" in one place but PLAY/SIMULATE sample treats Level 4 as Personification MCQ — **DOCX internal inconsistency**. App uses Personification MCQ for L4 (consistent with sample). **CLIENT CLARIFICATION** if strict map-card fidelity required.

---

## 4. SIMULATE (critical discrepancy)

| Session | DOCX Step 3 (source) | App | Status |
|---|---|---|---|
| S1–S9 | "draws 5 random questions from the Levels X–Y... pool, one for each level, using the question type of that level. ... no countdown." 5 practice levels, stars up to 5, results not counted in progress. | `simulate_screen.gd` loads `Content.session_questions(_sess)` = **all 10 questions** for the session; presents sequentially; untimed; no points/progress. "SKIP FOR NOW" exists. Finish marks simulated and returns to hub ("STAY HERE"). | **FAIL** (selection/count) / PARTIAL (behavior) |
| S10 | "draws 5 random questions from the combined Simile, Metaphor, and Personification question pool, one for each level, using the figure... Four levels are sentence construction and Level 4 is multiple choice." | Mastery simulate would use session 10 questions (5 total in app) — effectively all 5, not random from combined pool. | **PARTIAL** (different pool logic implied by DOCX) |

**Impact:** Learners see all 10 questions in SIMULATE instead of 5 random ones. This increases practice exposure but diverges from the specified design.

---

## 5. PLAY (structure/timing)

- 10 challenges per S1–S9, 5 for S10: **PASS**.
- Timers: MCQ 10s; typed/typed2/arrange 30s; mastery 10s — **PASS** (m4 conformance). DOCX S10 PLAY states "drag their answer within 10 seconds" for arrange — app uses 10s for mastery (consistent).
- Correct answer advances progress indicator (explorer moves/fish caught/part repaired metaphorically via UI feedback) — **PASS** (intent).
- Wrong answer "Try again!" with hint — **PASS**, but app adds 3-attempt cap and heart consumption (see gameplay clarification).

---

## 6. LEARN / EXPLORE / Endings (structure)

| Item | Status | Evidence |
|---|---|---|
| LEARN reads from `sessions.json.learn` (intro/lesson/examples/reminder) | PASS | `learn_screen.gd` builds pages from session data |
| EXPLORE modes match session data (hotspot, hotspot_classify, hotspot_personification, match, passage, sort) | PASS | `explore_screen.gd`, `sessions.json` |
| Session endings in `sessions.json.ending` | PASS | `session_end_screen`/`sessions.json` |
| Story bridges in `Content.story_intro` (car_breakdown, metaphor_complete, map_damaged, final_congrats) | PASS | `content.gd:242-327` |
| Verbatim fidelity of all learn/explore/ending text vs DOCX | UNVERIFIED | Not fully diffed; structure and key samples align |

---

## 7. How To Play content

| Source | Content | Status |
|---|---|---|
| PDF p3 | 7 steps + tagline "Learn the language, help the survivors, and find the way home." | Reference |
| App `Content.how_to_steps()` | 6 steps (Choose Mode, Choose Survivor, Mini Lesson, Mini Game, Progress, Unlock) — no explicit 7th, tagline not identical | **PARTIAL** |

---

## 8. Conclusion

- **Counts/types/structure:** PASS (95 questions, 10 sessions, 4-stage flow, timers, types supported).
- **SIMULATE selection/count:** **FAIL vs DOCX** (10 sequential vs 5 random per level/type).
- **Full text/choice/answer/explanation fidelity:** **PARTIAL/UNVERIFIED** — no complete 95-row diff; representation differences explained; 2 parser misses verified present; key spot checks pass.
- **DOCX internal inconsistencies noted:** Mastery L2 answer typo in DOCX; Mastery "all arrange" claim vs L4 MCQ sample; S10 map-card level labels vs sample. App follows plausible sample intent. These do not justify silent content invention; flag for client confirmation if needed.