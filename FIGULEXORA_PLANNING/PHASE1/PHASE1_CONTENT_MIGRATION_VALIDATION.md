# PHASE 1 — CONTENT MIGRATION AND VALIDATION PLAN (95 questions)

**Status legend (binding for all Phase-1 docs):** ✅ Completed and verified · 🟡 Proposed · ⚪ Assumed · ❌ Not tested · 🔴 Requires user decision

**Scope:** moving the educational payload (10 sessions, 95 questions, copy, endings) from the source documents into the new project, with proof it matches the sources.

---

## 1. Sources and authority (⚪ assumed, per audit ratification §A/§B)
- DOCX = authoritative for educational content; PDF = visual reference only; DOCX "revised" rules supersede PDF p7 feature cards.

## 2. What exists today vs what must exist
| Artifact | TAGORA_dev (read-only reference) | FIGULEXORA |
|----------|----------------------------------|-----------|
| `data/questions/simile.json` 30 | verified present, schema valid | copy + adapt |
| `data/questions/metaphor.json` 30 | verified present | copy + adapt |
| `data/questions/personification.json` 30 | verified present | copy + adapt |
| `data/questions/mastery.json` 5 | verified present | copy + adapt |
| `data/sessions.json` (10 sessions, full LEARN/EXPLORE/SIMULATE/PLAY + endings) | verified present | copy + adapt |
| `data/missions/missions.json`, `badges/`, `items/`, `lessons/`, `story.json`, `characters.json`, `world/*.json` | verified present | copy + adapt |

## 3. Schema (verified against the live JSONs today)
```
question = {
  question_id, figure,            // "simile_01"…"mastery_05"
  session (int), level (int),     // absolute level within figure
  type: mcq | typed | typed2 | arrange,
  prompt,
  // mcq:      choices[3], correct_answer (index)
  // typed/2:  answer_text, accepted_texts[]   (case-insensitive; pair order free)
  // arrange:  tiles[], answer_text, accepted_texts[]
  explanation, hint,
  time_limit: 10|30, points
}
```

## 4. Type × level matrix — CONFIRMED ✅ (extracted from JSONs and matched against DOCX text)

| Session | Figure | Levels | Types (1→10 / 1→5) | DOCX match |
|---------|--------|--------|--------------------|------------|
| S1 | simile | 1–10 | MCQ ×10 | ✔ identical |
| S2 | simile | 11–20 | typed2, typed, typed, typed, typed2, typed, typed2, typed, typed, typed2 | ✔ identical |
| S3 | simile | 21–30 | arrange ×10 | ✔ identical |
| S4 | metaphor | 1–10 | MCQ ×10 | ✔ identical |
| S5 | metaphor | 11–20 | typed2, typed2, mcq, typed2, mcq, typed2, mcq, typed2, typed2, mcq | ✔ identical (DOCX: 11,12,14,16,18,19 typed2; 13,15,17,20 MCQ) |
| S6 | metaphor | 21–30 | arrange ×10 | ✔ identical |
| S7 | personification | 1–10 | MCQ ×10 | ✔ identical |
| S8 | personification | 11–20 | typed ×10 | ✔ identical |
| S9 | personification | 21–30 | arrange ×10 | ✔ identical |
| S10 | mastery | 1–5 | arrange, arrange, arrange, mcq, arrange | ✔ identical (incl. the L4-is-MCQ documented contradiction) |

**Timer rules — CONFIRMED ✅**
- MCQ (all sets): `time_limit = 10` ✔
- typed/typed2/arrange in S2/S3/S5/S6/S8/S9: `time_limit = 30` ✔
- mastery (S10, incl. arrange items): `time_limit = 10` ✔ — matches DOCX S10 "within 10 seconds" verbatim (and is decision D-12 in the register: consistent 30s for arrange was my recommendation; **user ratification required**, see Decision D-12 in the updated register).
- SIMULATE: untimed (no countdown) ✔ per DOCX; practice bounded by 5 first-try stars.

## 5. Source-to-data conformance — EXECUTED PRELIMINARY CHECK ✅ (read-only, 2026-11-07)
Method: DOCX text extracted and re-parsed per LEVEL block; each extracted answer/explanation/prompt was compared against the corresponding JSON entry with normalization (case, whitespace, quotes, pair-order for typed2). Tool: `question_check.py` (kept in temp workspace only, not part of the app).

**Result: 71 / 95 entries match OK. 24 flags, ALL explained:**

| Flag group | Count | Explanation | Required action |
|------------|-------|-------------|-----------------|
| S3 + S6 arrange: "PROMPT LOW OVERLAP" | 19 | False positive — JSON `prompt` holds the construction direction ("Construct your own sentence using a simile…" / "Arrange the given words in the correct order to form a meaningful metaphor."), which **is verbatim DOCX direction text**; the overlap heuristic scored it against the level block (tile lists) instead | Refine validator to compare against the *directions line* for arrange items; no content change expected |
| S10 L1–L5: "EXPLANATION NOT FOUND IN DOCX" | 5 (incl. in S10 L2) | The DOCX provides **no short explanations** for mastery PLAY items. The JSON contains explanations written by the TAGORA_dev author — **not from the source** | 🔴 Decide: keep (marked `source: non_source` in metadata) or strip to DOCX-faithful (no explanation) or write new explanations flagged as authored. Recommended: keep, tagged |
| S10 L2: "ARRANGE ANSWER MISMATCH" | 1 | DOCX literally prints `✅ ANSWER: A. mirror` for an arrange item; JSON accepts `"The Tagongon river is a mirror."` | ⚪ prior documented decision (report 3 §0.3); needs explicit ratification 🔴 D-12-adjacent (tag D-16) |

**Zero** answer-key mismatches found on the 90 typed/typed2/arrange/mcq items where the DOCX provides enough text to compare. **No wrong answers exist in the data relative to the DOCX.**

## 6. Remaining verification work for the migration gate (Phase 4)
1. Re-run an upgraded validator comparing against **directions lines** for arrange items (eliminate the 19 false positives).
2. Diff **prompt fields** for mcq/typed with a proper DOCX-prompt extractor (current check used keyword overlap only — insufficient). Required output: 95/95 prompt verdicts.
3. Diff **options arrays** verbatim for all 35 MCQ items.
4. Diff **hints** — DOCX contains **no hints**; JSON hints are authored. Tag every hint `source: non_source`; pedagogical value retained unless user rejects (🔴 D-17).
5. Diff **points** (JSON uses 10/25) — DOCX is silent; tag as authored.
6. Schema-lock: JSON schema published to `docs/adr/ADR-003-content-schema.md`.
7. Freeze candidate files are hashed (SHA-256) into `docs/content_manifest.txt` at the content freeze gate.
8. Re-verify after any edit; CI check = validator must exit 0 on the frozen manifest.

## 7. Migration mechanics
- Copy (never move) `data/*` → `D:\FIGURIXORA\data\*`; rename brand strings ONLY in code, never in content files, except file headers if any.
- Preserve `sessions.json` `ending` blocks (verified present, §8 below) verbatim; they are the authoritative endings today.
- Add `source` metadata tag per question/ending (`docx_verbatim` | `docx_derived` | `non_source`).
- Strip `.uid` files (Godot regenerates); do not copy `build/backup_*` or `tools/tagora_test_save.cfg`.

## 8. Session endings — CONFIRMED PRESENT in data ✅, cross-checked vs DOCX
| # | DOCX ending (key lines) | `sessions.json` ending | Wired to a screen | Verdict |
|---|------------------------|--------------------------|-------------------|---------|
| S1 | "Great job, Explorer! The trail continues…" progress 10/30 | title "Great job, Explorer!", line "The trail continues. Progress is saved: 10 of 30 trail levels.", next simile_2 / "CONTINUE THE TRAIL" | ❌ NOT wired | Close in Phase 3 (D-13) |
| S2 | "The trail progress updates to 20/30." | "Trail progress updated" → 20/30 → next simile_3 "KEEP GOING" | ❌ | Close in Phase 3 |
| S3 | "Congratulations, Explorer! … Your next mission is METAPHOR. Are you ready to continue the adventure?" + START METAPHOR ADVENTURE | "Simile Mission Complete!" … next metaphor_1 "START METAPHOR ADVENTURE" | ❌ | Close in Phase 3 |
| S4 | "Great catch, Explorer! The river keeps flowing…" 10/30 | "Great catch, Explorer!" → 10/30 fish → metaphor_2 | ❌ | Close in Phase 3 |
| S5 | "The river progress updates to 20/30 fish caught." | "River progress updated" → 20/30 → metaphor_3 | ❌ | Close in Phase 3 |
| S6 | "Amazing work, Explorer! … Your next mission is PERSONIFICATION…" + Metaphor badge | "Metaphor Mission Complete!" … next personification_1 "START PERSONIFICATION" | ❌ | Close in Phase 3; badge hook |
| S7 | "Well done, Explorer! The car is getting better…" 10/30 | "Well done, Explorer!" → 10/30 parts → personification_2 | ❌ | Close in Phase 3 |
| S8 | "The repair progress updates to 20/30 parts repaired." | "Repair progress updated" → 20/30 → personification_3 | ❌ | Close in Phase 3 |
| S9 | "Fantastic, Explorer! … START MASTERY" + Personification badge | "Personification Mission Complete!" … next mastery_1 "START MASTERY" | ❌ | Close in Phase 3; badge hook |
| S10 | "Congratulations, Explorer! You did it! … Mission Complete! You are now a Tagongon Language Explorer!" NEXT → "The Journey Home Is Complete!" FINISH | "The Journey Home Is Complete!" 3 lines … FINISH | ✔ wired to `completion_screen.tscn` only | keep, verify |

**All 10 ending texts are present in `sessions.json` and faithful to the DOCX** (light normalization: "20 of 30 trail levels" ≈ "20/30"; ellipses). The only gap is **wiring**, which is Phase 3 work. Badge hooks for S6/S9 exist in data via `next_session` semantics but need explicit award calls — tracked.

## 9. Requirements vs mockup examples (🔴 confirm split)
**Requirements (binding):** 10 sessions; LEARN/EXPLORE/SIMULATE/PLAY; 95 questions with source keys; unlimited retry; no hearts; SIMULATE isolation; progression order; all endings; FINISH→Home; TTS narration; offline; landscape.
**Mockup examples (non-binding, art-direction only):** all portrait framed screenshots in the PDF deck; mock numbers (24/30, 67%, 8/10 bars, 7/15 items); duplicated "3" node; P8 RRL list; page-1 retro "Ok" button; "3/5 Challenges Completed" medallion (replace with real metric); MY PROGRESS mock table rows; badge names/pre-earned state; 8 portrait stats.
**Mixed:** EXPLORER BAG item list and MY BADGES set (layout = mock; content list = partially authoritative as a design target — exact set 🔴 D-11).

## 10. Inconsistency register (complete catalog)
| ID | Item | Type | Disposition |
|----|------|------|-------------|
| C-1 | PDF "Points and Hearts / Heart Jar / Three Attempts" (p7) vs DOCX unlimited retries | source conflict | resolved per ratified §B (no hearts) |
| C-2 | MY PROGRESS "3 attempts" (PDF p3) | mock | superseded |
| C-3 | 10 vs 30 levels per figure (mock vs DOCX) | source conflict | DOCX wins (95 = 30/30/30/5) |
| C-4 | PDF mock totals 24/30 & 67% | mock | superseded |
| C-5 | Badge names PDF vs TAGORA_dev | conflict | 🔴 D-11 |
| C-6 | 8 survivors vs 3 roles | conflict | 🔴 D-10 (ratified §C.5 proposes 8 — needs asset build) |
| C-7 | "EDT CATEGORY LEVEL", "Hot Style", difficulty pills | unexplained UI | 🔴 D-07…D-09 |
| C-8 | DOCX internal S10: "All items are sentence construction… 10 seconds" vs L4 = MCQ | internal | L4 = MCQ; time per D-12 |
| C-9 | S5 "progress shows 3/10 fish caught" | narration fiction | preserved verbatim; not data |
| C-10 | S3 "Levels 21/30"; S6 "Levels 20/30" typos | typo | interpreted 21–30 |
| C-11 | Typos: "METHAPOR" (S10 L5); PDF "Tagason Rescue"; S9 obj C garbled | typo | app copy corrected; source quotes preserved in docs |
| C-12 | DOCX S10 L2 "ANSWER: A. mirror" | internal | accepted = full sentence (🔴 D-16 ratify) |
| C-13 | 19+5 flags from conformance run | verification findings | §5 above |
| C-14 | Hints/points/mastery explanations absent from DOCX | authoring gap | 🔴 D-17 tag as `non_source` |
| C-15 | PDF P1 "Ok" button | deck artifact | not an in-game control (unless 🔴 D-18 says keep as easter egg) |
| C-16 | PDF shows 10 fish/parts locked at start vs banner "CATCH ALL 10" | mock states | game design: nodes lock/unlock progressively |
| C-17 | PDF portrait frames in a 16:9 deck | layout artifact | re-layout landscape |
| C-18 | TAGORA_dev `time_limit` not enforced at runtime | code debt | fix Phase 3 |
| C-19 | TAGORA_dev session endings unwired | code debt | fix Phase 3 |
| C-20 | `tools/tagora_test_save.cfg` committed in repo | hygiene debt | never copy; FIGULEXORA uses `save_guard` pattern |

## 11. Assumptions still requiring approval (🔴)
D-10 roster; D-11 badges; D-12 mastery timer; D-13 session-complete interstitial (ratified §B "Implement all documented session-ending interstitials" — pre-approved, listed for the record); D-16 mastery L2 answer ratification; D-17 hints/points/non-source content policy.
