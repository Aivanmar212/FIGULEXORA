# FIGULEXORA — Global Game Reset Fix Report

## Root cause

The old Settings button labelled **RESET** called `SaveService.reset_settings()`,
which by design only restores audio/display/text preferences and explicitly
keeps the profile, points and all progress ("Your profile, points and progress
are not affected"). There was **no player-facing global game reset at all** —
`reset_progress_keep_identity()` and `reset_for_testing()` existed only for
tests/dev tools. So a player pressing RESET and expecting a fresh game kept
every cleared level, badge, session and unlock.

All player progression lives in ONE store: the ConfigFile written by
`SaveService` (`user://figulexora.cfg`, sections `profile`, `progress`,
`levels`, `sessions`, `badges`, `group`, `transitions`, `settings`, `meta`).
No other `user://` save files exist in the codebase. Map unlocking, badges,
stars, sessions and question completion are all DERIVED from those sections,
so wiping the cfg to defaults resets every system consistently — nothing
else needs clearing, and no content (questions, art, config) is touched.

## Files modified (this fix only)

| File | Change |
|---|---|
| `scripts/services/save_service.gd` | Added `reset_entire_game()` + `is_fresh()` (appended block; existing default/migration logic untouched) |
| `scripts/data/flow.gd` | Added `Flow.reset_transient()` — resets all transient navigation statics |
| `scripts/screens/settings_screen.gd` | New **RESET GAME** row + **RESET ENTIRE GAME?** confirmation dialog (CANCEL / RESET GAME, exact spec copy) |
| `tools/reset_game_test.gd` / `.tscn` | New focused runtime test (QA profile) |
| `tools/reset_game_capture.gd` / `.tscn` | New before/after screenshot tool (QA profile) |
| `FIGULEXORA_PLANNING/GLOBAL_RESET/` | Screenshots |

Pre-existing uncommitted work (schema-v5 save migration comments in
`save_service.gd`, `data/*.json` diffs, earlier screenshot PNGs, Simile
tropical map task files) was **not** touched, reverted or committed.
Nothing was committed.

## Implementation

- `SaveService.reset_entire_game()` — the one centralized reset: builds a
  brand-new `ConfigFile`, applies `_set_defaults()` (profile `Explorer`/
  `aivan`/`solo`, flags false, progress zeroed, hearts 3, settings defaults
  incl. rank `Safe`, group empty), sets schema, and flushes atomically
  (tmp + rename). Levels/sessions/badges/transitions sections simply never
  get recreated — identical to a fresh install's first-run file.
- Settings include the rank/progress-adjacent preferences because a fresh
  install has no prior preferences; this is documented, and the separate
  settings-only RESET button is unchanged.
- Confirm handler (Settings dialog): `reset_entire_game()` →
  `Flow.reset_transient()` → re-apply audio/window/UI settings → route
  through `change_scene("res://scenes/splash/splash.tscn")` (the app entry
  point) so the player lands on the fresh welcome screen exactly as after
  install. No in-process screen retains pre-reset state.
- CANCEL closes the dialog and changes nothing (no save writes).

## Testing (all runs used `--qa-fresh-profile`; production save untouched)

Command:
`Godot_v4.7.2-stable_win64_console.exe --path . res://tools/reset_game_test.tscn -- --qa-fresh-profile`

Seeded state asserted first: Simile 2 cleared, Metaphor/Personification/
Mastery progress, points, `badge_rookie`, session learn/explore/simulate +
4 practice stars + ending seen, group player, transition ack, non-default
rank/muted/intro page, identity `Tester`/`kate`/`group` — all present.

| Scenario | Result |
|---|---|
| Seed progress across all systems | PASS |
| Open RESET GAME dialog (real Settings button) | PASS — spec copy, CANCEL + RESET GAME buttons |
| **CANCEL** preserves everything (all 12 seeded assertions re-checked) | PASS |
| **RESET GAME** confirm: Simile/Metaphor/Personification/Mastery cleared counts → 0 | PASS |
| Progress counters/streak/hearts/points → defaults | PASS |
| Badges removed (`badge_rookie`, `badge_jungle` false) | PASS |
| Sessions: learn/explore/simulate/ending cleared, practice stars 0 | PASS |
| Profile: no profile, Explorer/aivan/solo, all story flags false | PASS |
| Group players + transition acks cleared | PASS |
| Rank back to `Safe`, muted back to default | PASS |
| `SaveService.is_fresh()` true; content intact (30/30/30 questions) | PASS |
| Flow transient navigation reset | PASS |
| **Restart** (new process, `--reset-verify`, no QA reset flag): all 25 fresh assertions | PASS — `RESULT: 25 passed, 0 failed` |
| On-disk QA cfg verified: only default sections, no levels/sessions/badges | PASS |
| Seed+cancel+confirm run total | **`RESULT: 55 passed, 0 failed`** |

## Screenshots (`FIGULEXORA_PLANNING/GLOBAL_RESET/`, 1920×1080, viewed after capture)

- `01_before_seeded_welcome.png` — returning player: **CONTINUE ADVENTURE**
  visible, selected survivor Kate.
- `02_reset_dialog.png` — **RESET ENTIRE GAME?** dialog with the exact spec
  message and CANCEL / RESET GAME buttons over Settings.
- `03_after_reset_fresh_welcome.png` — fresh install state: **START
  ADVENTURE** only (no CONTINUE), default survivor Aivan.

(`*_prev.png` are downscaled inspection copies.)

## Remaining issues / limitations

- Evidence is windowed desktop Godot runs on the isolated QA profile; no
  physical Android device test was performed (export preset untouched).
- The reset is verified to survive a full process restart against
  `user://figulexora_qa_fresh.cfg`, and the on-disk file was inspected.
  Production `figulexora.cfg` was never written during testing.
- A settings-only RESET button intentionally remains for preferences; the
  global wipe lives only behind RESET GAME's confirmation.
- No commit was made; the working tree also contains earlier unrelated
  uncommitted changes (see above) that were left exactly as found.
