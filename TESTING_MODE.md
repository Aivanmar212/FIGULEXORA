# FIGULEXORA — Testing Mode (owner exploration build)

A safe, separate testing profile that unlocks **everything** for inspection:
all missions (Simile, Metaphor, Personification/Repair, Mastery), all 95 levels,
the Home/Finale destination, all badges, and every menu. Normal player
progression and the production save (`figulexora.cfg`) are **never touched** —
testing happens only in the isolated QA save (`figulexora_qa_fresh.cfg`).

## How to launch

### Presentation build (recommended for presenting)
Double-click **`build/presentation/FIGULEXORA_PRESENTATION.exe`** (Windows)
or install **`build/presentation/FIGULEXORA_PRESENTATION.apk`** (Android,
package `ph.educ.figulexora.presentation`). No arguments or setup needed:
the compiled-in `presentation_build` feature boots into the unlocked QA
profile (chip on the World Map reads **"PRESENTATION MODE — ALL
UNLOCKED"**). Verified by zero-argument launch: fresh QA save recreated
with Tester identity, 95/95 levels cleared, 1475 points, all badges
and session gates. Pressing **Play (F5/F6) in the editor** also activates
the same centralized unlock automatically (detected via editor launch
signals; CLI test runs and production exports are unaffected).

### Easiest: the testing build (no arguments needed)
Double-click **`build/testing/FIGULEXORA_TESTING_MODE.exe`** (Windows) or
install `build/testing/FIGULEXORA_TESTING_MODE.apk` (Android, separate
package `ph.educ.figulexora.testing`). These exports carry the compiled-in
`testing_build` feature: they boot straight into the isolated QA profile
with the full-unlock seed applied — no CLI arguments, editor settings, or
launcher scene required. The World Map profile panel shows the gold
**TEST MODE — ALL UNLOCKED** chip while active.

### From the project / editor
From the project folder `D:\FIGURIXORA`, using the bundled Godot 4.7.2.
The full-unlock seed runs automatically at boot whenever both QA flags are
present — **any entry point works** (normal game Splash, editor Play with
these launch arguments, or the launcher scene):

```powershell
# Option A — normal game entry (Splash -> ... -> World Map, all unlocked):
.\.tools\Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA -- --qa-fresh-profile --qa-unlock-all

# Option B — testing-mode launcher panel (status + buttons):
.\.tools\Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA res://tools/test_mode_start.tscn -- --qa-fresh-profile --qa-unlock-all
```

Add `--qa-fresh-reset` before `--qa-unlock-all` for a completely fresh test
profile (identity "Tester"); without it, your previous test-profile progress
is kept and topped up to full unlock. In the editor, put the same arguments
in the run arguments field (user args) before pressing Play.

### Option D — editor Play (F5/F6) unlocks automatically
Launching the game from the Godot editor (Play button / F5 / F6, the
"(DEBUG)" window — including the embedded game window) activates testing
unlock **automatically** via one centralized check,
`SaveService.is_testing_unlock_active()`, consulted by every access gate
(world-map landmarks, region/session/node unlocks, level unlocks, hub
Play readiness, Play-screen gate). Activation paths: QA args, testing /
presentation build features, the persisted Settings toggle, editor-launch
signals (`--remote-debug` / embedded `--editor`), a bare main-scene editor
run, or the project marker file **`testing_mode.enabled`** (present in
this repo: honored only in editor-launched runs of game scenes; inert in
exports, where the "editor" feature is absent, and in CLI test suites,
which pass `res://tools/*.tscn` scenes). Set env
`FIGULEXORA_TEST_UNLOCK=0` to force it off for a run; delete
`testing_mode.enabled` to disable the marker path. In editor testing mode
your real production profile stays active (read-only bypass: gates open,
progress records truthful, Journey shows real counts) and the World Map
profile panel shows the TEST MODE chip.

### Option C — in-game Settings toggle (works in EVERY build, no arguments)
Open **Settings** (gear) → **TESTING MODE** section → turn on
**"TESTING MODE — UNLOCK ALL"**, then **restart the game**. From the next
launch the game boots into the unlocked QA test profile automatically
(verified across separate launches: toggle ON → next boot QA unlock-all
95/95 cleared → toggle OFF in Settings → next boot production profile
restored). Your real progress is preserved in the separate production save
and returns when the toggle is off. This is the reliable path for editor
Play (F5) and for any already-installed build that contains this toggle.

## What you will see

- A **"FIGULEXORA — TESTING MODE"** launcher panel showing live status:
  levels cleared, badges earned, points.
- Buttons:
  - **ENTER WORLD MAP — ALL UNLOCKED** — straight to the fully open World Map.
  - **START AT SPLASH (FULL FLOW)** — replay the normal entry flow
    (Splash → Welcome → Home → Continue → World Map) with everything open.
  - **RESET TEST PROFILE & RESEED** — wipe and re-seed the test profile.
- In-game indicator: the World Map profile panel (top-left) shows a gold
  **"TEST MODE — ALL UNLOCKED"** chip whenever the QA profile is active.
- QA-only profile-panel shortcuts **LESSONS** and **CRASH STORY** reopen the
  Mini Lesson intro and the Crash Site story on demand (the seeded state
  otherwise jumps past them), so every flow stays inspectable.

## What is unlocked in test mode

- All 95 levels cleared via the game's real `SaveService.complete_level()`
  (points awarded by the game itself: 1475 pts on a fresh seed), so every
  mission-map node, session hub, Learn/Explore/Simulate/Play stage, the
  Mastery cockpit (incl. Finale), and the Home/Finale marker is openable and
  replayable. Journey tracker shows 5/5.
- All 5 catalog badges awarded (Jungle Trail Explorer, River Routine
  Explorer, Rookie Helper, Map Master, Journey Home Hero) — see My Badges.
- All sessions have LEARN + EXPLORE gates passed, so Play opens directly.

## Safety guarantees

- The boot seed (`SaveService.seed_qa_unlock_all()`) is a **no-op unless the
  QA profile is active** (`--qa-fresh-profile`): with normal launch arguments
  nothing is seeded and production locks/progression behave exactly as
  before (verified by automated negative test: production name/points/
  cleared-count unchanged after calling the seed directly).
- Launching the launcher **without** `--qa-fresh-profile` is likewise inert:
  it warns and disables its buttons.
- No production progression code was changed: level gates, map lock chain,
  and unlock conditions work exactly as before for normal players.
- To return to normal play, simply launch the game the usual way
  (no QA arguments) — your real save is intact.

## Verification performed

- Editor-debug gate probe (production profile, unlock via env flag —
  same centralized check editor Play uses): all regions/levels unlocked at
  the gate level, TEST MODE chip visible, every marker pressed and opened
  (Crash/Jungle/River/Repair → mission maps, Mastery → Mastery screen),
  Metaphor Node10 → hub → Play opens `metaphor_10` despite missing
  LEARN/EXPLORE marks, production progress unchanged (10 cleared / 80 pts
  before and after). Negative CLI run: unlock inactive, locks intact.
  Screenshots: `testmode_editordebug_worldmap.png`,
  `testmode_editordebug_hub.png`.
- Whole-game checklist probe (QA unlock, visible run): boot seed 95/95;
  every World Map destination pressed and opened (Crash/Jungle/River/Repair
  → mission maps, Mastery → Mastery screen, Home → Finale); **LESSONS**
  shortcut → Mini Lesson → Skip returns to map; **CRASH STORY** shortcut →
  Story Intro → Back returns to map; mission-map Node10 → hub → Play;
  hub Stage_learn/explore/simulate/play each open their screens;
  Bag/Badges/How-to-Play/Journey/Settings buttons open theirs; solo
  survivor+naming flow and full group roster flow both reach the World Map.
  Screenshot: `testmode_wholegame_map_1920.png`.
- **Exported testing build launched with zero arguments** (previous QA save
  moved aside first): the exe recreated the QA save from scratch — Tester
  identity, intro/Crash Site seen, 1475 points, **95 cleared level entries,
  all 5 badges, all 10 session gates** — proving the compiled-in
  `testing_build` feature boots into full unlock by itself. Screenshot of
  the testing-build World Map: `testbuild_worldmap_unlocked.png` (all pins
  open with green checks, TEST MODE chip). Rebuild the testing exe anytime
  with: `Godot --headless --path . --export-release "Windows Testing Build" build/testing/FIGULEXORA_TESTING_MODE.exe`
  (Android: `"Android Testing Build"` preset → `build/testing/FIGULEXORA_TESTING_MODE.apk`,
  signed with a throwaway debug keystore generated for testing at
  `%LOCALAPPDATA%\FIGULEXORA_TESTING\debug.keystore`; the APK exports and
  signs successfully — it was not install-tested on a physical device here).
- Boot-entry probe (fresh QA reset, **normal Splash entry, no launcher**):
  boot seed clears 95/95; Splash → Welcome → Home → Continue → World Map
  with TEST MODE chip, Journey 5/5, Home = FINISH; every marker pressed and
  opens its gameplay (Crash/Jungle/River/Repair → mission maps, Mastery →
  Mastery screen, Home → Finale); mission-map Node3 → hub (level 3) → Play
  with the correct question. Screenshots:
  `testmode_bootunlock_worldmap.png`, `testmode_bootunlock_missionmap.png`.
- QA-mode probe: seeding asserts (95/95 cleared, all missions complete,
  5/5 badges, points > 0), Enter → World Map (journey 5/5, TEST MODE chip,
  Home = FINISH), Badges screen, Mastery marker, Home marker → Finale.
- Negative probe (no QA args): warning shown, buttons disabled, production
  save untouched.
- Regression: `world_map_illustrated_test` 61/61; `all_levels_test` 95/95
  levels (172 checks) — see `tools/all_levels_test.gd`.
- Evidence screenshots: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_gui_qa/testmode_launcher.png`
  and `testmode_worldmap.png`.
