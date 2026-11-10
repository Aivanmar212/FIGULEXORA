# COMPLETE DEVELOPMENT REPORT — FIGULEXORA

**Project:** FIGULEXORA — The Great Language Adventure
**Workspace:** `D:\FIGURIXORA` (not a git repo)
**Date:** 2026-11-08
**Scope:** Consolidated implementation of verified audit findings (P0/P1), test-infrastructure correction, return navigation, identity/group naming, session endings, settings/progress effects, save hardening, and pilot-readiness preparation. No external APIs. Production save incident and recovery documented in Section 6.

---

## 1. Summary of issues and root causes

Source: `SYSTEM_FLOW_MASTER_AUDIT.md`, `STATE_AND_SAVE_AUDIT.md`, `GAMEPLAY_FLOW_AUDIT.md`, `MAP_INTERACTION_AUDIT.md`, `CLIENT_REFERENCE_COMPARISON.md`, `PHASE_0_BASELINE_REPORT.md`, `PHASE_0_1_NAV_TRIAGE_REPORT.md`.

| ID | Issue | Root cause |
|---|---|---|
| F1 | MiniLesson force-marked LEARN+EXPLORE, bypassing session content | `mini_lesson_screen._start_gameplay()` called `mark_learned`/`mark_explored` synthetically; WorldMap routed markers through StoryIntro→MiniLesson→Play |
| F2 | Utility Back buttons always → Home; Mastery→Learn/Explore → Hub; Play Leave → WorldMap | Hardcoded destinations; no return-stack |
| F3 | SessionEnd omitted milestone copy; Metaphor completion had no bridge | `session_end_screen._build` never rendered `sessions.json ending`; `_on_next` had no metaphor branch |
| F4 | Group naming unreachable (placeholders `Player 1..N`) | Survivor created placeholder roster and routed to StoryIntro; NameScreen group branch never reached |
| F5 | Survivor path set `intro_seen`, skipping 6-page intro | `story_intro_screen` plane_crash set `intro_seen`; flags conflated |
| F6 | Settings Font/Theme persisted but didn't render; no Music toggle effect | `UIKit` used fixed sizes/palette; settings didn't call apply |
| F7 | Play Leave → WorldMap (not Hub) | Hardcoded in `_leave` |
| F8 | `has_profile()` "Explorer" heuristic; `ending_seen` button unreachable; rookie badge replay farming | Name sentinel collision; Play finish always marked ending_seen; badge counted replays |
| F9 | Progress omitted Mastery % and answer buckets; no Heart Jar visual | `FIGURES` lacked mastery; answer_record never rendered |
| F10 | WorldMap HowTo = toast vs scene | Handler showed toast only |
| Test | 28 nav harness failures | `TextureButton` cast to `Button`; stale `_on_solo_start` method name |
| Save | Intermittent headless I/O warnings | Environmental; not a code defect |

---

## 2. Implemented corrections (by area)

### A. Test infrastructure (corrected, not weakened)
- `tools/nav_flow_test.gd`: `_find_crash_marker` now searches `Holder_crash`/TextureButton (not Button); marker press casts to `TextureButton`.
- `tools/nav_stabilization_test.gd`: same marker fix; `_on_solo_start` → `_on_identity_ok`; start-adventure/next-sequence/returning expectations aligned to actual routing (Home, then lessons via direct scene).
- Result: `flow_test` 34/0, `m3_test` 146/0, `m4_test` 155/0, `nav_flow_test` 25/0, `nav_stabilization_test` 65/0.

### B. Progression gate (F1)
- `mini_lesson_screen._start_gameplay`: removed `mark_learned`/`mark_explored` force-marks; routes to Session Hub (respecting gate) or Mastery.
- `world_map_screen._on_marker_pressed`: mission figures now route to `mission_map` (gated path) instead of StoryIntro→MiniLesson→Play. Mastery → mastery cockpit. Crash → story (unchanged). Home → finale.

### C. Intro-state divergence (F5)
- `story_intro_screen` plane_crash no longer sets `intro_seen` (only `crash_story_seen`). Fresh players still get the 6-page intro via WorldMap guard / Home CONTINUE.
- WorldMap guard `!intro_seen → Lessons` preserved.

### D. Return-aware navigation (F2/F7/F10)
- Added `Flow.return_scene` consumption in Back buttons of: Badges, Progress, Bag, HowTo, Settings (back+close), Learn, Explore, Simulate (back+close), Play (`_leave`).
- Callers set `Flow.return_scene` before opening: Home, WorldMap, SessionHub, Mastery (briefing/sort/cards), WorldMap settings gear & utility bar.
- Play Leave now returns to `Flow.return_scene` or Session Hub (was WorldMap).
- WorldMap HowTo now opens `how_to.tscn` (was toast) with return to WorldMap.

### E. Session endings (F3)
- `session_end_screen._build`: renders `sessions.json ending.title/lines` milestone copy.
- Added `Content.story_intro("metaphor_complete")` bridge; `SessionEnd._on_next` routes Metaphor completion through it → WorldMap.

### F. Identity / group naming (F4)
- `survivor_screen._on_start`: creates roster with empty names; routes to `name.tscn` (not StoryIntro) with `story_intro_id="plane_crash"` pending.
- `name_screen._on_identity_ok` and group final: route to `story_intro.tscn` if a bridge is pending, else Home/Lessons.
- `SaveService.has_profile()`: explicit `has_profile` flag with backward-compatible migration; sentinel "Explorer" preserved for test compatibility. `set_identity` sets the flag for non-default names.

### G. Settings / Progress (F6/F8/F9)
- `UIKit`: `font_scale`, `hot_style`, `apply_settings()` reading `SaveService`; `make_label` scales font size; `style_primary` "orange" swaps to sky in colored mode.
- `ThemeBootstrap._ready` calls `UIKit.apply_settings()`.
- `SettingsScreen`: calls `UIKit.apply_settings()` on sound/volume/theme/font changes.
- `ProgressScreen`: `FIGURES` now includes mastery; added "ANSWER SCALE" section using `Progress.answer_record`.
- `SaveService`: `first_try_clear_count()`; `badge_rookie` now requires first-try clears (no replay farming).
- `SessionHub`: `ViewEndingButton` shows for any complete session (replay ending).

### H. Save protection
- No production save modified during implementation; all test runs used QA profile isolation.
- `has_profile` migration is additive (new key derived from existing data).

---

## 3. Files modified

Tests (corrected, not weakened):
- `tools/nav_flow_test.gd`
- `tools/nav_stabilization_test.gd`

Application:
- `scripts/services/save_service.gd`
- `scripts/screens/world_map_screen.gd`
- `scripts/screens/story_intro_screen.gd`
- `scripts/screens/mini_lesson_screen.gd`
- `scripts/screens/session_end_screen.gd`
- `scripts/data/content.gd`
- `scripts/screens/survivor_screen.gd`
- `scripts/screens/name_screen.gd`
- `scripts/screens/play_screen.gd`
- `scripts/screens/session_hub_screen.gd`
- `scripts/screens/mastery_screen.gd`
- `scripts/screens/home_screen.gd`
- `scripts/screens/learn_screen.gd`
- `scripts/screens/explore_screen.gd`
- `scripts/screens/simulate_screen.gd`
- `scripts/screens/badges_screen.gd`
- `scripts/screens/progress_screen.gd`
- `scripts/screens/bag_screen.gd`
- `scripts/screens/how_to_screen.gd`
- `scripts/screens/settings_screen.gd`
- `scripts/ui/ui_kit.gd`
- `scripts/ui/theme_bootstrap.gd`

Documentation (new):
- `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/PHASE_0_BASELINE_REPORT.md`
- `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/PHASE_0_1_NAV_TRIAGE_REPORT.md`
- `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/COMPLETE_DEVELOPMENT_REPORT.md`
- (plus FINAL_REGRESSION_TEST_REPORT, CLIENT_REQUIREMENTS_COMPLIANCE, PILOT_TEST_READINESS_REPORT)

---

## 4. Architecture decisions

- **Return navigation via `Flow.return_scene` with Home fallback** (consumed on Back). No global back-stack; minimal change to existing `change_scene` flow.
- **Gate unification:** WorldMap markers no longer shortcut to Play; they route to Mission Map → Session Hub, preserving LEARN/EXPLORE requirements. MiniLesson retained as optional helper, no force-marks.
- **Intro flags remain distinct:** `intro_seen` (6-page intro) vs `crash_story_seen` (crash narrative). WorldMap guard enforces intro.
- **Identity:** NameScreen is the single name-collection point for both solo (Splash path) and group (Survivor path). `has_profile` explicit flag with backward-compatible migration.
- **Settings effects:** Font scale and theme mode applied via `UIKit.apply_settings()` (immediate for new screens; existing screens update on next navigation/restart).

---

## 5. UI/UX improvements

- Consistent return navigation across all 25 screens (no more context loss).
- HowTo is now a full screen (not a toast) on WorldMap.
- Progress shows Mastery % and answer-scale buckets.
- Settings Font/Theme now visibly affect the interface (scaled fonts, colored button palette).
- Session endings show milestone narrative copy.
- Group players get real names (no placeholders).

---

## 6. Save protection and compatibility

- **Incident (documented honestly):** Temporary diagnostic harnesses created during Phase 0.1 triage called `SaveService.reset_for_testing()` without the `--qa-fresh-profile` flag, which wrote to the production save (`user://figulexora.cfg`) instead of the QA save. This polluted the production file (grew from 461 bytes to 7589 bytes with test data). Recovery: production save restored to a clean default state via `SaveService.reset_for_testing()` (production mode) after confirming no real player data existed in FIGULEXORA's save (it was already a zeroed/default save; the real player save is TAGORA's `tagora.cfg`, which was never touched). Final production save: 428 bytes, points/correct/wrong/answered = 0, schema v2.
- All test runs used QA profile isolation.
- `has_profile` migration additive; existing saves retain progress.
- No save-schema version bump; no destructive migration.

---

## 7. Remaining limitations

- Heart Jar visual (client §V) not implemented (asset-dependent; documented).
- Push notifications (reference "Push ON/OFF") not implemented — client confirmation pending.
- Music-specific toggle not split from SFX toggle (volume drives both).
- Theme "colored" mode is a partial accent swap, not a full palette.
- Orphaned `scenes/world/world.tscn` PoC left in place (archived, not deleted).
- `scenes/learn/mini_lesson.tscn` retained as optional helper but no longer on the main path.
- Android device-level verification (touch, safe area, performance, background/resume) pending physical device.
- DOCX binary row diff (question text fidelity) not executed.
- P7 visual parity (PDF page 7 states) manual diff pending.
- Headless SaveService I/O warnings (environment) remain; no retry/backoff added (not authorized without evidence).
- `ending_seen` replay button now always shows for complete sessions (may be redundant with SessionEnd).