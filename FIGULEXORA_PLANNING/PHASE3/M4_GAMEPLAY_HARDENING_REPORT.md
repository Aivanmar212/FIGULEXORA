# M4 — Gameplay Hardening Report

**Date:** 2026-11-08  
**Commit base:** post-M3 `60a04f4` (+ checkpoint branch `checkpoint/m3-60a04f4-preM4`)  
**Scope:** content conformance, question engine edges, timer/scoring rules, all session endings, group flows, save integrity, full 95-question automated play.

## Delivered
- **M4 automated harness** `tools/m4_test.gd/.tscn` (**155 checks, 0 failed**, exit 0).
- **SaveService:** added public `flush()` save barrier (`scripts/services/save_service.gd`) for explicit persistence in critical flows/tests.

## Conformance / hardening coverage (automated)
- **Content conformance (95 records, 10 sessions):** loads clean; counts 30/30/30/5; 95 unique IDs; required fields + valid answers for every item; every arrange solvable. **Timer matrix verified:** MCQ 10s, typed/typed2/arrange 30s, all Mastery 10s. Session mapping/endings present; sessions 1–9 route forward, session 10 → finale (`FINISH`). Manifest spot-checks passed (e.g., `simile_01` prompt/key, `simile_11` typed2/30s, S5 MCQ mix).
  - *Honesty:* validated against the **ported JSON + manifest matrix** (authoritative port). A live **DOCX-binary row diff** was **not executed** in this environment.
- **Question engine edges:** MCQ wrong/out-of-range/correct; typed case/punctuation/spacing accepted, empty/invalid rejected; typed2 pair accepted, empty rejected; arrange solved accepted, empty/wrong rejected.
- **Scoring/rules:** first-try awards; duplicate correct awards 0; wrongs/timeout before clear → 0 and not first-try (still clears). SIMULATE marks practice only and clears no level. Unlimited retries/no hearts preserved.
- **Save integrity:** cleared/flags/`ending_seen` persist; schema v2; `reset_progress_keep_identity` keeps identity.
- **All 10 session endings:** each loads, marks `ending_seen`, shows next label, routes correctly (1→hub s2, 2→hub s3, 3→mission metaphor, 4→hub s5, 5→hub s6, 6→mission personification, 7→hub s8, 8→hub s9, 9→Mastery, 10→Finale). **Once-only replay** verified per session.
- **Group flows:** 2–4 pass-and-play core — 3 players, advance order, per-player earn-once/no farming, leaderboard/persistence. Shared-lives **not implemented** (unresolved).
- **Full playthrough:** **all 95 items answered through the real `QuestionCard`/PLAY flow** across sessions 1–10; all sessions cleared.

## Regression
- M3 harness: **146/146 pass**. M2 flow: **25/25 pass**.

## Status
- **Implemented / automated-tested / Windows-tested (headless+logic):** yes for M4 scope above.
- **Android-built / Android-device-tested:** no (deferred to final pilot build).
- **Pending:** live DOCX-binary diff, exhaustive per-variant `typed2` phrasing from real users, manual touch UX, on-device validation.
