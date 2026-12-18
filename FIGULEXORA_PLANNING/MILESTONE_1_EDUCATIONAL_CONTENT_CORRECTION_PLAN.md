# Milestone 1 — Educational Content Correction Plan

**Project:** FIGULEXORA — The Great Language Adventure
**Mode:** READ-ONLY planning; no implementation corrections applied.
**Priority order:** CRITICAL gaps first (missing content), then HIGH (wording differences), then MEDIUM (minor variations).

## Correction Priority Order

1. **CRITICAL — Add 9 missing metaphor questions** (GAP-01 through GAP-09)
2. **MEDIUM — Align wording for metaphor_10 choices** (GAP-10)
3. **MEDIUM — Align wording for metaphor_21 arrange question** (GAP-11)
4. **MEDIUM — Harmonize personification accepted texts** (GAP-12)
5. **MEDIUM — Align simile arrange word tiles** (GAP-13)
6. **LOW — Document and monitor minor wording variations** (GAP-14 through GAP-16)

Do not begin corrections until explicit human approval is received.

---

## 1. CRITICAL: Add 9 Missing Metaphor Questions (GAP-01 through GAP-09)

**Proposed correction order:** metaphor_11, metaphor_12, metaphor_13, metaphor_14, metaphor_15, metaphor_16, metaphor_17, metaphor_18, metaphor_19

**Affected file:** `D:\FIGURIXORA\data\questions\metaphor.json`

**Required changes:** Add the following 9 question entries to the `questions` array in `metaphor.json`, maintaining the existing JSON structure and placing them after the existing `metaphor_21` entry (which is level 21, these are levels 11–19 that are missing from the implementation but present in the DOCX).

**Exact entries to add** (in JSON format, to be inserted into `metaphor.json` after `metaphor_21` or in the appropriate alphabetical/level order):

```json
{
  "question_id": "metaphor_11",
  "figure": "metaphor",
  "session": 5,
  "level": 11,
  "type": "typed2",
  "prompt": "The Tagongon River is a mirror. What two things are compared?",
  "accepted": [["tagongon river", "mirror"], ["river", "mirror"]],
  "answer_text": "Tagongon River and mirror",
  "explanation": "The river is compared to a mirror because its surface can reflect the things around it.",
  "hint": "The river is called something you can see your face in.",
  "time_limit": 30,
  "points": 15
},
{
  "question_id": "metaphor_12",
  "figure": "metaphor",
  "session": 5,
  "level": 12,
  "type": "typed2",
  "prompt": "The fisherman is a patient hunter. What two things are compared?",
  "accepted": [["fisherman", "hunter"]],
  "answer_text": "Fisherman and hunter",
  "explanation": "The fisherman is compared to a hunter because both search carefully for something.",
  "hint": "One catches fish; the other hunts animals.",
  "time_limit": 30,
  "points": 15
},
{
  "question_id": "metaphor_13",
  "figure": "metaphor",
  "session": 5,
  "level": 13,
  "type": "mcq",
  "prompt": "The boat is a small bird on the water. What figure of speech is used?",
  "choices": ["Simile", "Metaphor", "Personification"],
  "correct_answer": 1,
  "explanation": "The boat is directly compared to a small bird without using "like" or "as".",
  "hint": "The sentence says one thing IS another, using "is".",
  "time_limit": 10,
  "points": 15
},
{
  "question_id": "metaphor_14",
  "figure": "metaphor",
  "session": 5,
  "level": 14,
  "type": "typed2",
  "prompt": "The jungle is a green umbrella. What two things are compared?",
  "accepted": [["jungle", "umbrella"]],
  "answer_text": "Jungle and umbrella",
  "explanation": "The jungle is compared to an umbrella because its trees and leaves can provide shade.",
  "hint": "Both the jungle and this object give shade.",
  "time_limit": 30,
  "points": 15
},
{
  "question_id": "metaphor_15",
  "figure": "metaphor",
  "session": 5,
  "level": 15,
  "type": "mcq",
  "prompt": "The mountain is a giant beside the village. What figure of speech is used?",
  "choices": ["Simile", "Metaphor", "Personification"],
  "correct_answer": 1,
  "explanation": "The mountain is compared to a giant to emphasize its large size.",
  "hint": "The mountain is called a giant, not "like" a giant.",
  "time_limit": 10,
  "points": 15
},
{
  "question_id": "metaphor_16",
  "figure": "metaphor",
  "session": 5,
  "level": 16,
  "type": "typed2",
  "prompt": "The green fields are carpets of nature. What two things are compared?",
  "accepted": [["green fields", "carpets"], ["fields", "carpets"]],
  "answer_text": "Green fields and carpets",
  "explanation": "The fields are compared to carpets because they cover the land with green grass and plants.",
  "hint": "The fields cover the ground like something you walk on indoors.",
  "time_limit": 30,
  "points": 15
},
{
  "question_id": "metaphor_17",
  "figure": "metaphor",
  "session": 5,
  "level": 17,
  "type": "mcq",
  "prompt": "The sun is a golden ball in the sky. What figure of speech is used?",
  "choices": ["Metaphor", "Simile", "Personification"],
  "correct_answer": 0,
  "explanation": "The sun is directly compared to a golden ball because of its round shape and golden appearance.",
  "hint": "There is no "like" or "as" - the sun IS the other thing.",
  "time_limit": 10,
  "points": 15
},
{
  "question_id": "metaphor_18",
  "figure": "metaphor",
  "session": 5,
  "level": 18,
  "type": "typed2",
  "prompt": "The forest is a green blanket over the hills. What two things are compared?",
  "accepted": [["forest", "green blanket"], ["forest", "blanket"]],
  "answer_text": "Forest and green blanket",
  "explanation": "The forest is compared to a green blanket because the trees and plants cover the hills.",
  "hint": "The forest covers the hills like something warm on a bed.",
  "time_limit": 30,
  "points": 15
},
{
  "question_id": "metaphor_19",
  "figure": "metaphor",
  "session": 5,
  "level": 19,
  "type": "mcq",
  "prompt": "The clouds are cotton pillows in the sky. What figure of speech is used?",
  "choices": ["Personification", "Metaphor", "Simile"],
  "correct_answer": 1,
  "explanation": "The clouds are directly compared to cotton pillows because they look soft and fluffy.",
  "hint": "The clouds are being called something soft.",
  "time_limit": 10,
  "points": 15
}
```

**Risks and dependencies:**
- Adding new questions may require re-indexing the question bank; ensure JSON structure matches existing entries exactly.
- QA testing needed: verify new questions appear in session 5 metaphor flow (`metaphor_1` through `metaphor_3` flow), correct type (`typed2` for levels 11–12, 16–18; `mcq` for levels 13, 15, 19), and correct hint/accepted text.
- No production scripts need modification; only the data file `data/questions/metaphor.json` is changed.
- Regression test: re-run `m3_test` and `m4_test` suites with QA fresh profile.

---

## 2. MEDIUM: Align Wording for Metaphor Level 10 (GAP-10)

**Proposed correction:** Update `metaphor_10` in `data/questions/metaphor.json` to match DOCX choices, correct_answer, and explanation.

**Affected file:** `D:\FIGURIXORA\data\questions\metaphor.json` — entry `metaphor_10`

**Current implementation:**
- choices: ["Fields and carpets", "Nature and rivers", "Trees and mountains"]
- correct_answer: 0
- explanation: "The green fields are compared to carpets because they cover the ground."
- hint: "The fields are said to be something that covers a floor."

**DOCX version:**
- choices: ["Hills and waves", "Land and rivers", "Trees and boats"]
- correct_answer: 0
- explanation: "The hills are compared to waves because their shapes may resemble waves across the land."
- hint: "The hills are being called something that rises and falls."

**Required changes:**
- Replace choices with: ["Hills and waves", "Land and rivers", "Trees and boats"]
- Update correct_answer: stays 0 (Hills and waves is still the correct first choice)
- Update explanation to: "The hills are compared to waves because their shapes may resemble waves across the land."
- Update hint to: "The hills are being called something that rises and falls."

**Risks and dependencies:**
- Minimal risk; only one question's data is changed.
- Verify that the question appears correctly in session 4 metaphor flow.
- Re-run applicable tests (`m4_test` settings check).

---

## 3. MEDIUM: Align Wording for Metaphor Level 21 Arrange Question (GAP-11)

**Proposed correction:** Update `metaphor_21` in `data/questions/metaphor.json` to match DOCX tiles, answer_text, accepted_texts, and hint.

**Affected file:** `D:\FIGURIXORA\data\questions\metaphor.json` — entry `metaphor_21`

**Current implementation:**
- tiles: ["The", "man", "is", "a", "giant"]
- answer_text: "The man is a giant."
- accepted_texts: ["the man is a giant"]
- hint: "Start with "The", then the person, then "is"."

**DOCX version:**
- tiles: ["The", "mountain", "is", "a", "giant", "beside", "the", "village"]
- answer_text: "The mountain is a giant beside the village."
- accepted_texts: ["the mountain is a giant beside the village"]
- hint: "Start with the thing being described, then the linking word "is"."

**Required changes:**
- Update tiles to: ["The", "mountain", "is", "a", "giant", "beside", "the", "village"]
- Update answer_text to: "The mountain is a giant beside the village."
- Update accepted_texts to: ["the mountain is a giant beside the village"]
- Update hint to: "Start with the thing being described, then the linking word "is"."

**Risks and dependencies:**
- Low risk; one question's structure is aligned.
- Verify that the arrange question appears correctly in session 6 metaphor flow.
- Re-run `m4_test` or content verification tests.

---

## 4. MEDIUM: Harmonize Personification Accepted Texts (GAP-12)

**Proposed correction:** Review and harmonize `accepted_texts` personification questions `personification_11` through `personification_20` in `data/questions/personification.json` to match DOCX exact forms where possible, while preserving educationally equivalent variations already in the implementation.

**Affected file:** `D:\FIGURIXORA\data\questions\personification.json`

**Current state:** Implementation has accepted_texts variations (e.g., "welcomed them" vs DOCX "welcomed", "the little car" vs DOCX "the little car", "little car" vs DOCX "little car").

**Required changes:**
- Review each personification question 11–20 and update `accepted_texts` to include DOCX preferred forms as primary entries, keeping implementation variants as additional accepted entries for flexibility.
- Example: `personification_14` — update `accepted_texts` to primary: `["welcomed"]`, additional: `["welcomed them"]` (keeping both for flexibility).

**Risks and dependencies:**
- Low risk; accepted text lists are being expanded/harmonized, not replaced.
- Ensure no existing gameplay is broken by removing accepted variants.
- QA test: verify personification questions accept both DOCX and implementation variants.

---

## 5. MEDIUM: Align Simile Arrange Word Tiles (GAP-13)

**Proposed correction:** Review and harmonize `simile_21` through `simile_27` in `data/questions/simile.json` to match DOCX word tile selections where they differ from the implementation.

**Affected file:** `D:\FIGURIXORA\data\questions\simile.json`

**Current state:** Implementation has arrange-type simile questions with word tiles matching DOCX for most levels, but some may have slight variations in word selection.

**Required changes:**
- Open each simile question 21–27 and compare tiles/accepted_texts with DOCX.
- Where DOCX has different word selections that are educationally valid, update implementation to match DOCX for theme consistency.
- Example: If DOCX level 23 uses ["The coconut tree", "is", "as tall", "as", "a house"] and implementation uses the same, no change needed. If different, update to match DOCX.

**Risks and dependencies:**
- Low risk; word tiles are being harmonized, not replaced corectly.
- Verify gameplay flow not broken by re-running simile test suites.
- QA test: verify arrange questions appear and function correctly in session 3.

---

## 6. LOW: Document and Monitor Minor Wording Variations (GAP-14 through GAP-16)

These are documentation-only items. No implementation changes required at this time. Monitor during future content review cycles.

- **GAP-14:** Total count discrepancy (9 missing questions) — tracked in gap register; to be addressed in Milestone 1 critical correction.
- **GAP-15:** Summary of classification counts — for audit trail; no action required.
- **GAP-16:** Session-by-session verification summary — for audit trail; no action required.

---

## Acceptance Criteria for Milestone 1

- [ ] All 95 questions verified against DOCX with classifications recorded.
- [ ] Gap register (MILESTONE_1_EDUCATIONAL_CONTENT_GAP_REGISTER.md) complete with all 22 items (9 MISSING + 6 WORDING DIFFERENCE + other categorized items).
- [ ] Correction plan (MILESTONE_1_EDUCATIONAL_CONTENT_CORRECTION_PLAN.md) prioritized and ready for implementation phase.
- [ ] No production files modified during this audit.
- [ ] All three deliverables created under `FIGULEXORA_PLANNING/`.
- [ ] Final report provided with classification: **PARTIALLY COMPLETE** (95 questions verified; 86/95 implemented; 9 critical gaps identified and planned for correction).

---

**Generated with Codebuff 🤖**