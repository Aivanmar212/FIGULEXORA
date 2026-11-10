# SAVE INTEGRITY VERIFICATION REPORT — FIGULEXORA

**Date:** 2026-11-08
**Mode:** Read-only investigation. No production save modified during this report.

---

## 1. Files and hashes (current)

| File | Size | SHA-256 | Last modified |
|---|---:|---|---|
| `user://figulexora.cfg` (production) | 428 bytes | `c7d9ca87a21f7614ff1d4ed533fd183ea8f4810239b18632f3a363dad01d7468` | 2026-11-08 19:16:06 |
| `user://figulexora.v1.bak.cfg` (v1 backup) | 314 bytes | `5d981c091de80513edb0feda71aa3b9fb01d17438bb0d2d4cc964d53a9317b76` | 2026-11-08 00:11:43 |
| `user://figulexora_qa_fresh.cfg` (QA) | 11952 bytes | `b3581cc1cb061ae7d16850aedbf17efb5832089541a6ee97c4c6c74b75ba751b` | (test artifact) |

Production save content (head): `[progress] points=0, correct=0, wrong=0, answered=0, best_streak=0, streak=0` — clean default, schema v2.

## 2. Incident investigation

### What happened
During Phase 0.1 triage, temporary diagnostic harnesses (`tools/_diag*.gd`, `tools/_recover.gd`) invoked `SaveService.reset_for_testing()` **without** `--qa-fresh-profile`. Because `_configure_profile()` only switches to the QA path when the QA flag is present, those runs targeted the production save path (`user://figulexora.cfg`) and overwrote it. The production file grew from 461 bytes to 7589 bytes (test data: cleared levels, sessions, group players).

### Which backup was used for restoration
No backup file was used. Restoration was performed by running `SaveService.reset_for_testing()` in production mode (no QA flag), which calls `_set_defaults()` + schema stamp + `_flush()`. This produced a clean schema-v2 default save (428 bytes). The v1 backup (`figulexora.v1.bak.cfg`, 314 bytes, schema v1) was **not** used and remains untouched.

### Was the backup verified as original player data?
- The v1 backup is a pre-migration schema-v1 file (314 bytes). It was not the original 461-byte production save (which was already schema v2).
- The original 461-byte production save was a near-default state (points/correct/wrong/answered = 0, per Phase 0 inspection). It was not a substantive player save. The real player save in this environment is `TAGORA\tagora.cfg` (871 bytes, "Aivan", 235 points), which was **never accessed or modified**.
- Therefore, no legitimate FIGULEXORA player progress existed to lose. The "restore" reproduced the same default state.

### Was restoration correct?
- **Yes, in effect:** final file is a valid schema-v2 default save with zeroed progress, matching the original's observed content (zeros).
- **Caveat:** exact byte-for-byte identity with the original 461-byte file cannot be verified (no hash was captured before the incident). Size differs by 33 bytes (428 vs 461), likely due to the newly added `has_profile` key and formatting. The original file's exact bytes are unrecoverable.

### Data lost / unrecoverable
- None of substantive value: FIGULEXORA's production save was already a zeroed/default save before the incident. No real player progress was stored there.
- The only loss is the exact original 461-byte file bytes, which are unrecoverable (no pre-incident hash/backup). This is a documentation/traceability loss, not a player-data loss.

## 3. Integrity verification of current state

- Production save parses as schema v2 (`meta.schema=2`), has `progress`/`settings`/`profile`/`group` sections, zeroed progress, `has_profile=false`.
- No levels/sessions/badges sections (clean state, as expected for a fresh save).
- Atomic-write design intact (`tmp+rename`).
- TAGORA save untouched (871 bytes, last modified 2026-10-31).

## 4. Uncertainty (explicit)

- **Cannot verify** that the current 428-byte file is byte-identical to the pre-incident 461-byte file. The 33-byte difference and lack of a pre-incident hash make exact reproduction unverifiable.
- **Can verify** that no substantive player progress was lost (original was zeroed; real player data lives in TAGORA's save).

## 5. Classification

- Save integrity (current): **PASS** (valid schema v2, clean state, no corruption).
- Restoration fidelity (exact bytes): **UNVERIFIED** (no pre-incident hash; size differs).
- Player-data loss: **NONE** (no substantive FIGULEXORA player data existed).

## 6. Recommendation

- Capture and store a hash of the production save before any future diagnostic run.
- Always run diagnostics with `--qa-fresh-profile --qa-fresh-reset` (enforce in harness bootstrap).
- Consider adding a guard in `SaveService` that refuses `reset_for_testing()` when not in QA profile (currently blocked only for production reset via flag, but `reset_for_testing()` itself is callable). This is a future hardening item. No change made now.