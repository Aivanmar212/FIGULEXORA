# FIGULEXORA — Content Audit & Injection Template

**Generated from:** `data/sessions.json`, `data/questions/*.json` (current workspace state)  
**Purpose:** Verify the 10-session structure and provide a copy-paste template for injecting client content from `TAGORA_10_SESSIONS-REVISED.docx`.

> Note: the `.docx` is not machine-readable here; this report audits the **current JSON structure** and defines the exact schema to fill from the client document.

## Task 16 — Audit Summary

### 10 sessions (`data/sessions.json`)
All 10 sessions present. Every session has a `learn` (tutorial) block and an `ending` block. Question counts loaded from question files match session ranges (10 per mission session; 5 for mastery).

| # | Session ID | Figure | Title | Levels | `play_levels` | Questions loaded | `learn` | `ending` |
|---:|---|---|---|---:|---:|---:|:---:|:---:|
| 1 | `simile_1` | SIMILE | The Jungle Trail | 1–10 | 10 | **10** | yes | yes |
| 2 | `simile_2` | SIMILE | Shared Qualities | 11–20 | 10 | **10** | yes | yes |
| 3 | `simile_3` | SIMILE | Analyze and Construct | 21–30 | 10 | **10** | yes | yes |
| 4 | `metaphor_1` | METAPHOR | River Hunt | 1–10 | 10 | **10** | yes | yes |
| 5 | `metaphor_2` | METAPHOR | Shared Qualities | 11–20 | 10 | **10** | yes | yes |
| 6 | `metaphor_3` | METAPHOR | Analyze and Construct | 21–30 | 10 | **10** | yes | yes |
| 7 | `personification_1` | PERSONIFICATION | Repair Mission | 1–10 | 10 | **10** | yes | yes |
| 8 | `personification_2` | PERSONIFICATION | What It Really Means | 11–20 | 10 | **10** | yes | yes |
| 9 | `personification_3` | PERSONIFICATION | Analyze and Construct | 21–30 | 10 | **10** | yes | yes |
| 10 | `mastery_1` | MASTERY | The Torn Map | 1–5 | 5 | **5** | yes | yes |

**Narrative beats present (current data):** Plane crash / start-of-adventure in `simile_1.learn`; car repair setup in `metaphor_3.ending` and `personification_1.learn`; torn/damaged map in `personification_3.ending` and `mastery_1.learn`. Client story-bridge intros are also implemented in code/content helpers (`plane_crash`, `car_breakdown`, `map_damaged`, `final_congrats`) — verify these match the `.docx` text when injecting.

### Question files (`data/questions/`)
Totals and per-session distribution match the expected structure (**95 questions**: 30 Simile + 30 Metaphor + 30 Personification + 5 Mastery).

| File | `figure` | Total | By session |
|---|---|---:|---|
| `simile.json` | `simile` | 30 | `{1: 10, 2: 10, 3: 10}` |
| `metaphor.json` | `metaphor` | 30 | `{4: 10, 5: 10, 6: 10}` |
| `personification.json` | `personification` | 30 | `{7: 10, 8: 10, 9: 10}` |
| `mastery.json` | `mastery` | 5 | `{10: 5}` |

**Structure check:** Each question includes `question_id, figure, session, level, type, prompt, explanation, hint, time_limit, points` plus type-specific fields (see schema below). IDs/levels/sessions are consistent with their files.

**Types observed (current):** sessions 1/4/7 are mostly `mcq`; sessions 2/5 include `typed/typed2/mcq` mix (per current data); sessions 3/6/9 are `arrange`; mastery mixes `arrange` and `mcq`. **Confirm the exact type per level against the `.docx` before replacing.**

## Task 17 — Content Injection Template (engine-compatible schema)

Edit questions in-place in `data/questions/{simile,metaphor,personification,mastery}.json` (keep `{"figure":"...","questions":[...]}` wrapper). Keep `question_id` stable where possible (saves/progress key off IDs) unless you intentionally reset progress behavior.

### Session map (where to place questions)
| Session | Figure | File | Session # | Levels | Target count |
|---|---|---|---:|---:|---:|
| `simile_1` The Jungle Trail | simile | `simile.json` | 1 | 1–10 | 10 |
| `simile_2` Shared Qualities | simile | `simile.json` | 2 | 11–20 | 10 |
| `simile_3` Analyze and Construct | simile | `simile.json` | 3 | 21–30 | 10 |
| `metaphor_1` River Hunt | metaphor | `metaphor.json` | 4 | 1–10 | 10 |
| `metaphor_2` Shared Qualities | metaphor | `metaphor.json` | 5 | 11–20 | 10 |
| `metaphor_3` Analyze and Construct | metaphor | `metaphor.json` | 6 | 21–30 | 10 |
| `personification_1` Repair Mission | personification | `personification.json` | 7 | 1–10 | 10 |
| `personification_2` What It Really Means | personification | `personification.json` | 8 | 11–20 | 10 |
| `personification_3` Analyze and Construct | personification | `personification.json` | 9 | 21–30 | 10 |
| `mastery_1` The Torn Map | mastery | `mastery.json` | 10 | 1–5 | 5 |

### Question object templates (actual engine schema)

#### `mcq` (multiple choice)
```json
{
  "question_id": "simile_01",
  "figure": "simile",
  "session": 1,
  "level": 1,
  "type": "mcq",
  "prompt": "[INSERT QUESTION/PROMPT FROM DOCX]",
  "choices": ["[CHOICE A]", "[CHOICE B]", "[CHOICE C]", "[CHOICE D]"],
  "correct_answer": 0,
  "explanation": "[INSERT EXPLANATION/FEEDBACK]",
  "hint": "[INSERT HINT]",
  "time_limit": 10,
  "points": 10
}
```
- `correct_answer` is the **0-based index** into `choices` (0=A, 1=B, 2=C, 3=D). Use 3 or 4 choices to match the docx.

#### `typed` (single short answer)
```json
{
  "question_id": "simile_12",
  "figure": "simile",
  "session": 2,
  "level": 12,
  "type": "typed",
  "prompt": "[INSERT PROMPT]",
  "accepted": ["[accepted answer]", "[optional variant]"],
  "answer_text": "[Display answer]",
  "explanation": "[INSERT EXPLANATION]",
  "hint": "[INSERT HINT]",
  "time_limit": 30,
  "points": 15
}
```

#### `typed2` (two things, e.g., “what two things are compared?”)
```json
{
  "question_id": "simile_11",
  "figure": "simile",
  "session": 2,
  "level": 11,
  "type": "typed2",
  "prompt": "[INSERT PROMPT]",
  "accepted": [["[thing 1]", "[thing 2]"], ["[variant 1]", "[variant 2]"]],
  "answer_text": "[Thing 1 and Thing 2]",
  "explanation": "[INSERT EXPLANATION]",
  "hint": "[INSERT HINT]",
  "time_limit": 30,
  "points": 15
}
```
- `accepted` is an **array of accepted pairs** (each pair is `[a,b]`); include reasonable variants/synonyms.

#### `arrange` (arrange tiles into a sentence)
```json
{
  "question_id": "simile_21",
  "figure": "simile",
  "session": 3,
  "level": 21,
  "type": "arrange",
  "prompt": "[INSERT PROMPT, e.g. Arrange the words...]",
  "tiles": ["[tile 1]", "[tile 2]", "[tile 3]", "[tile 4]"],
  "answer_text": "[Correct sentence.]",
  "accepted_texts": ["[correct sentence normalized/lowercase form]"],
  "explanation": "[INSERT EXPLANATION]",
  "hint": "[INSERT HINT]",
  "time_limit": 30,
  "points": 20
}
```

### Per-session copy-paste scaffold (replace placeholders with `.docx` content)
Use the matching `question_id` prefix and `session/level/figure` values from the table above. **Keep 10 items for sessions 1–9 and 5 for session 10** unless the client docx explicitly specifies otherwise (then update `sessions.json` `play_levels/level_end` and any engine assumptions/tests).

<details>
<summary><strong>Session 1 — simile_1 (10 questions, levels 1–10, simile.json)</strong></summary>

```json
[
  {"question_id":"simile_01","figure":"simile","session":1,"level":1,"type":"mcq","prompt":"[Q1]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_02","figure":"simile","session":1,"level":2,"type":"mcq","prompt":"[Q2]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_03","figure":"simile","session":1,"level":3,"type":"mcq","prompt":"[Q3]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_04","figure":"simile","session":1,"level":4,"type":"mcq","prompt":"[Q4]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_05","figure":"simile","session":1,"level":5,"type":"mcq","prompt":"[Q5]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_06","figure":"simile","session":1,"level":6,"type":"mcq","prompt":"[Q6]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_07","figure":"simile","session":1,"level":7,"type":"mcq","prompt":"[Q7]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_08","figure":"simile","session":1,"level":8,"type":"mcq","prompt":"[Q8]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_09","figure":"simile","session":1,"level":9,"type":"mcq","prompt":"[Q9]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10},
  {"question_id":"simile_10","figure":"simile","session":1,"level":10,"type":"mcq","prompt":"[Q10]","choices":["A","B","C","D"],"correct_answer":0,"explanation":"[exp]","hint":"[hint]","time_limit":10,"points":10}
]
```
</details>

<details>
<summary><strong>Sessions 2–3 (simile_2/3, simile.json) — adapt `type` to docx (typed/typed2/arrange/mcq)</strong></summary>

`simile_2`: ids `simile_11`–`simile_20`, session 2, levels 11–20. `simile_3`: ids `simile_21`–`simile_30`, session 3, levels 21–30. Use the schema block matching each question’s type.
</details>

<details>
<summary><strong>Sessions 4–6 (metaphor_1–3, metaphor.json)</strong></summary>

Ids `metaphor_01`–`metaphor_30`, sessions 4–6, levels 1–10/11–20/21–30 respectively (10 each). `figure:"metaphor"`.
</details>

<details>
<summary><strong>Sessions 7–9 (personification_1–3, personification.json)</strong></summary>

Ids `personification_01`–`personification_30`, sessions 7–9, levels 1–10/11–20/21–30 respectively (10 each). `figure:"personification"`.
</details>

<details>
<summary><strong>Session 10 — mastery_1 (5 questions, levels 1–5, mastery.json)</strong></summary>

```json
[
  {"question_id":"mastery_01","figure":"mastery","session":10,"level":1,"type":"[mcq|arrange|typed]","prompt":"[Q1]","explanation":"[exp]","hint":"[hint]","time_limit":10,"points":25},
  {"question_id":"mastery_02","figure":"mastery","session":10,"level":2,"type":"[type]","prompt":"[Q2]","explanation":"[exp]","hint":"[hint]","time_limit":10,"points":25},
  {"question_id":"mastery_03","figure":"mastery","session":10,"level":3,"type":"[type]","prompt":"[Q3]","explanation":"[exp]","hint":"[hint]","time_limit":10,"points":25},
  {"question_id":"mastery_04","figure":"mastery","session":10,"level":4,"type":"[type]","prompt":"[Q4]","explanation":"[exp]","hint":"[hint]","time_limit":10,"points":25},
  {"question_id":"mastery_05","figure":"mastery","session":10,"level":5,"type":"[type]","prompt":"[Q5]","explanation":"[exp]","hint":"[hint]","time_limit":10,"points":25}
]
```
Add `choices/correct_answer`, or `accepted/answer_text` (+ `accepted` pair-shape for `typed2`), or `tiles/accepted_texts` per the chosen `type`.
</details>

## Also update when injecting (if docx differs)
- `data/sessions.json`: `learn` (title/intro/lesson/examples/reminder), `explore` activities, `ending` lines/next labels, `competency`, `title`, `environment/accent/background` as needed to match client text.
- Story bridge copy used by the app: verify `scripts/data/content.gd` / `Content.story_intro(...)` strings and any story JSON/assets align with plane crash, car breakdown/repair, map damaged/torn, final congrats beats.
- After injection: run `tools/flow_test.tscn`, `tools/m3_test.tscn`, `tools/m4_test.tscn` and spot-check `Content`/play rendering; question-ID changes may affect saved progress.

*Audit generated 2026-04-15 against `D:\FIGURIXORA`.*
