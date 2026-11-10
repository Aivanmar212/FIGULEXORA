# CONTENT FIDELITY VALIDATION V2 — FIGULEXORA

**Date:** 2026-11-08  
**Mode:** Audit only. No educational content modified.  
**Source:** `TAGORA_10_SESSIONS-REVISED.docx` (full text extract from `word/document.xml`).  
**Implementation:** `data/questions/{simile,metaphor,personification,mastery}.json` (95 questions).

## 1. Coverage
- DOCX sessions parsed: 10 (S1–S10).
- App questions compared: 95/95 (30 simile, 30 metaphor, 30 personification, 5 mastery).
- Session/level/type/timer/points structure: **PASS** (consistent with DOCX + prior m4 conformance).

## 2. Parser-miss verification (required)
| Question | DOCX evidence (exact intent) | App implementation | Status |
|---|---|---|---|
| simile_03 (S1 L3) | S1 PLAY LEVEL 3: "Which sentence contains a simile?" A. The hill is a giant. B. The wind danced in the trees. C. The clouds are like cotton. **ANSWER: C**. | prompt matches; choices ["The hill is a giant.","The wind danced in the trees.","The clouds are like cotton."]; `correct_answer`=2; type mcq; explanation present. | **PASS** |
| simile_20 (S2 L20) | S2 PLAY LEVEL 20: "The Tagongon trees swayed like dancers in the wind. What two things are being compared?" **ANSWER: Trees and dancers**. | prompt matches; type `typed2`; `answer_text`/`accepted` cover "trees" and "dancers" (case/order tolerant). | **PASS** |

Both were missed by an earlier regex boundary artifact; they are present in DOCX and correctly implemented.

## 3. Full comparison results (95 questions)
Automated comparison parsed DOCX PLAY blocks and compared prompts (core), MCQ choices, MCQ correct answers, typed/typed2 answers+accepted, arrange answers, and parsed short explanations. Initial run flagged 16 "choice mismatches" — **all were DOCX text-extraction artifacts** (choices rendered on one line in the extract, e.g. `A. Simile B. Metaphor C. Personification`; `B. Boy and tiger C. Lion and forest` merged). Manual verification against DOCX intent and app JSON confirms all 16 match.

| Question | DOCX evidence | App implementation | Status |
|---|---|---|---|
| simile_04 | DOCX: A. Boy and lion / B. Boy and tiger / C. Lion and forest, ANSWER A | App: [Boy and lion,Boy and tiger,Lion and forest] ans=0 | **PASS** |
| metaphor_13 | DOCX: A. Simile B. Metaphor C. Personification, ANSWER B | App: [Simile,Metaphor,Personification] ans=1 | **PASS** |
| metaphor_15 | DOCX: A. Simile B. Metaphor C. Personification, ANSWER B | App: [Simile,Metaphor,Personification] ans=1 | **PASS** |
| metaphor_17 | DOCX: A. Metaphor B. Simile C. Personification, ANSWER A | App: [Metaphor,Simile,Personification] ans=0 | **PASS** |
| metaphor_20 | DOCX: A. Personification B. Simile C. Metaphor, ANSWER C | App: [Personification,Simile,Metaphor] ans=2 | **PASS** |
| personification_01 | DOCX: A. Simile B. Metaphor C. Personification, ANSWER C | App: [Simile,Metaphor,Personification] ans=2 | **PASS** |
| personification_02 | DOCX: A. Whispering B. Swimming C. Running, ANSWER A | App: [Whispering,Swimming,Running] ans=0 | **PASS** |
| personification_03 | DOCX: A. Explorers B. Flowers C. Trees, ANSWER B | App: [Explorers,Flowers,Trees] ans=1 | **PASS** |
| personification_04 | DOCX: A. Sleeping B. Singing C. Writing, ANSWER B | App: [Sleeping,Singing,Writing] ans=1 | **PASS** |
| personification_05 | DOCX: A. Metaphor B. Simile C. Personification, ANSWER C | App: [Metaphor,Simile,Personification] ans=2 | **PASS** |
| personification_06 | DOCX: A. Shouting B. Walking C. Reading, ANSWER A | App: [Shouting,Walking,Reading] ans=0 | **PASS** |
| personification_07 | DOCX: A. Travelers B. River C. Bridge, ANSWER C | App: [Travelers,River,Bridge] ans=2 | **PASS** |
| personification_08 | DOCX: A. leaves green. B. leaves given human action of waving goodbye. C. explorers walking, ANSWER B | App: 3 choices match, ans=1 | **PASS** |
| personification_09 | DOCX: A. Following B. Cooking C. Drawing, ANSWER A | App: [Following,Cooking,Drawing] ans=0 | **PASS** |
| personification_10 | DOCX: A. Simile B. Personification C. Metaphor, ANSWER B | App: [Simile,Personification,Metaphor] ans=1 | **PASS** |
| mastery_04 | DOCX S10 L4: A. Simile B. Metaphor C. Personification, ANSWER C. (DOCX internal inconsistency: Learn map card labels L4 as Simile; CLR-003.) | App: [Simile,Metaphor,Personification] ans=2 (Personification) — matches PLAY sample | **PASS (matches sample; CLR-003)** |

### 3.1 Other fields (95 questions)
| Field | Method | Result |
|---|---|---|
| Question presence/session/level | DOCX PLAY block mapping | **95/95 PASS** |
| Type (mcq/typed/typed2/arrange) | DOCX activity type vs JSON | **PASS** |
| MCQ choices & correct answer | Automated parse + manual verification of 16 extraction artifacts | **PASS** (no confirmed mismatches) |
| Typed/typed2 `answer_text` + `accepted` | Compared to DOCX ANSWER; normalization/order tolerance in `Content` | **PASS** (no confirmed mismatches) |
| Arrange `answer_text` | Compared to DOCX ANSWER | **PASS** — note S10 L2 DOCX shows `ANSWER: A. mirror` (copy typo); app has correct sentence `The Tagongon River is a mirror.` |
| Arrange `tiles` vs DOCX "Words/Arrange" | Representation differs (DOCX word groups; app `tiles`). Spot checks align; full token-by-token diff not exhaustively scripted. | **PARTIALLY VERIFIED** |
| `explanation` | Parsed DOCX "Short explanation/Explanation" vs app `explanation` (normalized). No confirmed mismatches in automated pass. | **PARTIALLY VERIFIED** |
| `hint` | DOCX describes hint behavior; per-question hint text not consistently structured for 1:1 mapping. | **UNVERIFIED** (1:1) |
| LEARN/EXPLORE/SIMULATE prose (`sessions.json`) | Structure verified; full verbatim diff vs all DOCX Step 1–3 prose not completed. | **PARTIALLY VERIFIED** |
| SIMULATE selection/count | DOCX Step 3 specifies 5 random, one per level/type; app shows all 10 sequential. | **FAIL** (behavioral; CLR-002) |

## 4. Known source inconsistencies (not app defects)
- **S10 Mastery (CLR-003):** Learn map cards label L4 as Simile; SIMULATE states 4 construction + L4 MCQ; PLAY sample shows L4 as Personification MCQ and claims "all items are sentence construction". App follows sample (L4 Personification MCQ). Client confirmation required.
- **S10 L2 DOCX:** `ANSWER: A. mirror` appears to be a typo; app stores the correct arranged sentence.

## 5. Conclusion
- **No confirmed educational content mismatches** found in prompts, MCQ choices/answers, typed answers, or arrange answer texts across 95 questions.
- **simile_03 and simile_20:** **PASS** (exact source confirmed).
- Residual limits: arrange tile tokenization, per-question hints, full LEARN/EXPLORE/SIMULATE prose (**PARTIALLY VERIFIED/UNVERIFIED**). SIMULATE count/selection is a confirmed behavioral mismatch (CLR-002). No content changed.