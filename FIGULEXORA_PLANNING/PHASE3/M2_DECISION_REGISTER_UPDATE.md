# M2 — DECISION REGISTER UPDATE (supersedes older entries; appends are dated)

**2026-11-08 — M2 acceptance decisions** (verbatim from owner):

| ID | Topic | Decision | Current implementation & notes |
|----|-------|----------|-------------------------------|
| D-07 | EDT CATEGORY LEVEL | **KEEP** (in PDF) | Settings row retained as "EDT CATEGORY LEVEL / VIEW" → per-category level viewer (honest 0/30 until Phase-4 ledgers). Never relabel "Educational Content" without explicit owner copy |
| D-08 | HOT STYLE | **KEEP** (in PDF) | Settings row DEFAULT/COLORED retained; persists; real category-accented theming lands with M5 art pass |
| D-09 | Difficulty pills | Retain only if PDF-supported; else remove | The PDF shows four pills (Safe/Beginner/Intermediate/Mastery) on the Settings screen — retained as one consolidated **ADVENTURER RANK** row (cycles the same four values) with on-screen caption: **"A title only — never changes questions, timers or retries."** No difficulty mechanics exist anywhere |
| D-10 | Survivor roster | confirmed 8 | Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie — data-driven; original portraits; group pass-and-play 2–4 |
| D-19 | Group mode | **CONFIRMED**: 2–4 players, local sequential pass-and-play, individual names + individual scores, persistent group session | Implemented (sequential name entry; roster `{name, survivor, points, correct, wrong, answered}`; active turn index; pass-and-play turn chip on world HUD; individual points via `SaveService.record_answer` group branch) |
| D-19b | Group "shared lives" | **UNRESOLVED — do not implement** | Ratified content rules ban hearts; client group docs mention shared lives; owner has not resolved. Current behavior: no lives, unlimited retries for every player, individual scores. Nothing shared was built; flipping to shared-lives would need explicit sign-off + DOCX-residency review |
| D-21 | Mission presentation | **CONFIRMED** | 3D Jungle + 3D River + 3D Repair; 2D Mastery cockpit (M3 scope) |
| D-22 | Mastery_05 tiles | **NORMALIZATION APPROVED WITH CONDITIONS** | Not applied yet. When applied (M4 freeze): presenation/tile scatter may be fixed for correct interaction; educational answer unchanged; original data, transformation, reason and validation logged in the content manifest (PHASE3_CONTENT_MANIFEST.md §Known anomalies + a freeze-time audit note) |

## Ratified content parameters still in force (no change)
MCQ 10 s · typed/typed2/arrange 30 s · Mastery all five 10 s (S10-specific, owner-approved) · unlimited retries · no hearts · SIMULATE untimed & isolated · first-try scoring (3/2/1 star quality in-practice contexts) · answers/keys immutable without owner sign-off · non_source content stays tagged & separated.

## Traceability
RISKS_AND_UNRESOLVED_DECISIONS.md remains the master register (D-01…D-26). Entries above refine but do not remove any prior record — per the append-only rule.
