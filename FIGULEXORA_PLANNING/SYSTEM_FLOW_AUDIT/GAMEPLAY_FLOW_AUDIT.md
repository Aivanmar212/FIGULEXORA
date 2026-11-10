# GAMEPLAY FLOW AUDIT — FIGULEXORA System Flow Audit

**Date:** 2026-11-08 | **Scope:** LEARN → EXPLORE → SIMULATE → PLAY → SESSION RESULTS verification, question assignment, answer evaluation, scoring, hearts/timer, unlocks, badges, persistence.

**Data baseline (verified by JSON parse):** 10 sessions, 95 questions (30/30/30/5), types `mcq/typed/typed2/arrange`, points {10,15,20,25}, `time_limit` {10,30} (mastery forced 10s).

| File | Total | Types | Per-session |
|---|---|---|---|
| `simile.json` | 30 | mcq 10, arrange 10, typed 6, typed2 4 | S1=10, S2=10, S3=10 |
| `metaphor.json` | 30 | mcq 14, arrange 10, typed2 6 | S4=10, S5=10, S6=10 |
| `personification.json` | 30 | mcq 10, typed 10, arrange 10 | S7=10, S8=10, S9=10 |
| `mastery.json` | 5 | arrange 4, mcq 1 | S10=5 |
| **Total** | **95** | | points 10/15/20 (mastery 25); time 10 (mcq/mastery) / 30 (typed/typed2/arrange) |

Session bands: S1–3 (simile, levels 1–30), S4–6 (metaphor), S7–9 (personification), S10 (mastery, levels 1–5). Explore modes: `hotspot` (S1), `match` (S2), `passage` (S3), `hotspot_classify` (S4), `match` (S5), `passage` (S6), `hotspot_personification` (S7), `match` (S8), `passage` (S9), `sort` (S10, 6 items).

---

## 1. Approved sequence vs actual

| Step | Approved | Actual implementation (Hub path) | Actual (WorldMap fast path) | Verdict |
|---|---|---|---|---|
| LEARN | Session briefing + lesson + examples; gate | `LearnScreen` paginated from `sessions.json learn`; last page `mark_learned(sid)`; Back → Hub | **Skipped**: `MiniLessonScreen` force-marks `learned` (single generic card from first session's learn) | **[FAIL]** for fast path — gate bypassed. |
| EXPLORE | Interactive activity; gate | `ExploreScreen` 6 modes; all items done → `mark_explored(sid)`; Back → Hub | **Skipped**: `MiniLessonScreen` force-marks `explored` | **[FAIL]** fast path. |
| SIMULATE | Untimed practice; optional | `SimulateScreen` no timer/points/progress; finish → `mark_simulated(sid)`; optional in Hub | **Skipped** entirely | **[PARTIAL]** — optional by design in Hub, but fast path removes the practice opportunity. |
| PLAY | Timed challenges; first-try points | `PlayScreen` 10 questions/session; gate `learned AND explored` (Hub + direct-entry redirect) | `PlayScreen` entered **after force-marks**; mastery exempt | **[PARTIAL]** — Play itself is correct; entry contract differs by route. |
| SESSION RESULTS | Congratulations + stats + next mission | `SessionEndScreen` stats + bridges (see §6) | Same `SessionEndScreen` | **[PARTIAL]** — Ending copy missing; metaphor bridge missing. |

**Core finding [FAIL]:** The app implements **two PLAY entries with opposite gating**. The Hub path is the approved sequence. The WorldMap → StoryIntro → MiniLesson → Play path deliberately satisfies the gate by force-marking (`mini_lesson_screen.gd` `_start_gameplay()`) without the learner ever seeing the session-specific LEARN/EXPLORE content. `CLIENT_FLOW_COMPARISON.md` (prior) already flagged "Expanded", but the gate bypass is a functional divergence, not just expansion.

---

## 2. Correct content per session — **[PASS]** with caveats

- **Session assignment:** `Content.session_questions(sess)` filters by `figure` + `session==number`, sorts by `level`. Counts match `sessions.json` (`play_levels` 10/5). Verified by JSON parse: S1–9 =10 each, S10=5.
- **Learn content:** `LearnScreen._build_pages()` renders `intro[]` + `lesson` + `examples[]` + `reminder` verbatim from `sessions.json`. All 10 sessions have `learn` and `ending` blocks (per `CONTENT_AUDIT.md`).
- **Explore content:** All 10 sessions have `explore` payload; 6 modes fully implemented in `ExploreScreen` (hotspot, hotspot_classify, hotspot_personification, match, passage, sort). Completion marks explored.
- **Story bridges:** `Content.story_intro()` provides 8 payloads (`plane_crash`, `car_breakdown`, `map_damaged`, `simile_intro`, `metaphor_intro`, `personification_intro`, `mastery_intro`, `final_congrats`). Bridge copy is data-driven.
- **Caveat [PARTIAL]:** `sessions.json` **ending blocks** (`title`/`lines`/`next_label`) are never rendered by `SessionEndScreen` (see §6). Learned content exists but is not surfaced at completion.
- **Caveat [PARTIAL]:** `Content.figure_lesson()` (used by MiniLesson fast path) takes **only the first session's** `learn.lesson/example/reminder` per figure. Sessions 2/5/8 (Shared Qualities) and 3/6/9 (Analyze and Construct) lessons are never shown in the fast path.

---

## 3. Answer evaluation — **[PASS]**

Implemented in `Content` + `QuestionCard` (card never saves):

| Type | Check | Normalization | Retry reset |
|---|---|---|---|
| `mcq` | `check_mcq`: `index == correct_answer` (0-based) | N/A | Re-enable buttons, clear styles |
| `typed` | `check_typed`: normalized equality against `accepted[]` or `answer_text` | `normalize()`: lower, curly→straight, dash handling, punctuation stripping, multi-token folding | Clear field, editable, refocus |
| `typed2` | Order-insensitive token containment for any `accepted` pair variant; fallback `answer_text` equality | Same + sliding-window token match | Same |
| `arrange` | `check_arrange`: normalized join of `_ordered` tiles == `accepted_texts[]` or `answer_text` | Same | `_rebuild_bank()` restores `display_tiles()` (seeded Fisher–Yates, guarantees ≠ stored order) |

**[PASS]** Empty typed answer is rejected without consuming an attempt (stays in field). `arrange` requires all tiles placed before CHECK. Duplicate tile text uses `_ordered.has(text)` + index removal — sufficient for current data but fragile if two identical tiles existed (would need index-based tracking).

---

## 4. Feedback, attempts, retry — **[PASS]** (client §VI–VIII)

Client features (Image 7): encouraging feedback, hints, Try Again, Three Attempts. Implementation in `PlayScreen`:

- **Feedback:** Correct → "Correct! +N ★" (or "Correct again!" if replay) + `explanation`. Wrong → encouraging text + `hint` + `Attempts left: X / 3` + (on final attempt) correct answer + explanation. Timeout → same wrong path. Group replay → "already cleared, no extra points" note.
- **Attempts:** `MAX_ATTEMPTS=3` per question. `_question_attempts` increments on wrong/timeout. `TRY AGAIN` resets timer to full `time_limit` + `card.reset_for_retry()`. After 3rd wrong, `CONTINUE` advances (never dead-ends).
- **Hints:** Per-question `hint` shown in feedback; Simulate has separate HINT button.
- **Hearts:** `START_HEARTS=3`, session-scoped. Each wrong/timeout decrements; HUD `HeartsChip` updates immediately; `SaveService.set_session_hearts()` persists. Game Over at 0 → feedback "Game Over ... progress is saved!" → `CONTINUE` → `session_end`.
- **Verdict [PASS]** for rules; **[PARTIAL]** for hearts UX (see §5).

---

## 5. Score, hearts, timer — **[PARTIAL]**

### Timer
- `Content.time_limit(q)`: mastery → 10.0s always; else `q.time_limit` (10/30). `TimerRing` drains; `_process` stops on feedback/finished; timeout → `mark_timeout()`.
- **Client expectation (Image 7):** no timer spec shown; pilot guide states MCQ 10s / typed/typed2/arrange 30s / Mastery 10s. Data matches. **[PASS]**

### Points (detailed)
`SaveService.complete_level(q, first_try, elapsed)`:
- `clean_first = first_try AND wrong==0` (and for solo, `!was_cleared`).
- Award `q.points` (10/15/20/25) **only if** `clean_first` and (solo: `!was_cleared`; group: `qid ∉ player.earned[]`).
- Stars: `max(stars, 5 if clean_first else 3)`.
- `record_answer(true, award)` updates solo progress or group player counters.
- Replays of cleared questions correctly award 0.
- **Group farming guard:** each named player earns a question at most once via persistent `earned[]`. Progress itself is shared (clearing once unlocks for all). Matches pilot-guide claim. **[PASS]**

**Potential double-count note:** `complete_level` calls `record_answer(true, ...)` even for group non-award replays, which increments group `answered/correct` without points. This is consistent (activity vs reward counted separately) but means `correct` totals include replays. Badge `badge_rookie` (15 correct) uses `total_correct()` (solo + group), so replay-correct farming **does** count toward the badge. Flag as **[PARTIAL]** (design choice vs exploit).

### Hearts
- Reset to 3 on **every** Play entry (`_ready`: `_hearts=3`, `set_session_hearts(3)`, `Flow.session_hearts_left=3`).
- Persisted on each wrong (`set_session_hearts`), snapshotted on leave/finish (`Flow.session_hearts_left`).
- Game Over resets hearts to 3 (`set_session_hearts(3)`) but sets `Flow.session_hearts_left=0` for the SessionEnd display (which shows 0 hearts left).
- **Client (Image 7 §V):** "Points and Hearts", "Heart Jar to show progress", "Unlocking Categories". Implementation has HUD hearts + points but **no Heart Jar visual** and no per-category unlocking beyond the mission chain. Hearts are **per-session-run**, not a persistent jar across sessions. **[PARTIAL]** — visual/structural gap vs reference; mechanic itself is consistent.

---

## 6. Session completion, unlocks, badges

| Rule | Implementation | Verdict |
|---|---|---|
| Session complete | `session_complete(sess)` = all `session_questions` `is_cleared`. Drives `ending_seen`, `ViewEndingButton`, `session_unlocked` next band, mission progress. | **[PASS]** |
| Mission/region unlock | `Progress.region_unlocked`: simile always; metaphor requires simile 30/30; personification requires metaphor 30/30; mastery requires personification 30/30; home requires mastery 5/5. | **[PASS]** — matches client "Unlocking Categories". |
| Level unlock (mission map) | `node_state`: cleared/next/locked sequential per figure. | **[PASS]** |
| Badge awarding | `_evaluate_badges()` on every `complete_level`: `badge_jungle` (simile 30), `badge_river` (metaphor 30), `badge_rookie` (`correct>=15` OR `total_correct>=15`, redundant), `badge_mapmaster` (30+30+30), `badge_homehero` (mastery 5). Plus Finale FINISH `award_badge(homehero)` (idempotent). Badges never revoked. | **[PASS]** — 5 badges match `GameData.badges()` catalog. Note: `badge_rookie` duplicate check is harmless redundancy. |
| Save persistence | `PlayScreen._finish_session()`: `mark_ending_seen(sid)` → `session_end`. `SessionEnd` also `mark_ending_seen`. All `complete_level`/`mark_wrong`/`mark_timeout` flush immediately. | **[PASS]** for data; **[PARTIAL]** for `ending_seen` semantics (see State audit — always marked, so `ViewEndingButton` condition is weak). |

### SessionEnd gaps — **[FAIL]**
`SessionEndScreen` renders **only**: heading ("Amazing work, Explorer!" / "Session Complete!"), 4 stat rows (points earned = `active_points - Flow.session_points_start`, hearts left, correct, total), NEXT/FINISH button. It **never renders** `sessions.json ending.title/lines/next_label` (the client congratulations copy visible in Images 5–6: "Congratulations! You completed first mission...", "Amazing work... PERSONIFICATION", "Fantastic... map is torn!", "You did it!"). Story bridges (`car_breakdown`/`map_damaged`/`final_congrats`) partially compensate, but **Metaphor completion has no bridge at all** (falls through to plain WorldMap). The learner never sees the milestone narrative from the landing data.

---

## 7. Gameplay Findings Summary

- **[PASS]** Content assignment, answer checking, feedback/hints, 3-attempt retry, first-try scoring, no replay farming, timers.
- **[PARTIAL]** Hearts (session-scoped, not jar), rookie-badge replay counting, ending copy unused.
- **[FAIL]** Fast-path gate bypass; missing metaphor bridge; missing session-ending narrative.
- **[UNVERIFIED]** Question-level correctness vs DOCX binary (counts/types verified, text fidelity not diffed in this audit; `CONTENT_AUDIT.md` notes DOCX not machine-diffed). Playthrough of all 95 through Play is claimed 155/155 in prior test reports but **not re-executed** here.
