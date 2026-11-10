# STATE AND SAVE AUDIT — FIGULEXORA System Flow Audit

**Date:** 2026-11-08 | **Files:** `flow.gd`, `progress.gd`, `save_service.gd`, `content.gd`, `game_data.gd`, `project.godot` (autoloads).

---

## 1. Architecture (clean separation, mostly)

| Layer | Persistence | Mutations | Role |
|---|---|---|---|
| `SaveService` (autoload, `user://figulexora.cfg` schema v2) | **Persistent** | Profile/progress/levels/sessions/badges/settings/group | Single source of truth for learner state. Atomic tmp+rename. |
| `Flow` (static `RefCounted`) | Transient (process-lifetime) | Routing | Cross-scene "where am I / where next". Reset on process restart. |
| `Progress` (static) | Derived (read-only) | None | Lock chain, node states, answer buckets over `SaveService+Content`. |
| `Content` (autoload) | Static data | None (read-only) | Questions/sessions/lessons; validates counts at startup (`REQUIRED_COUNTS`). |
| `GameData` (static) | Static catalogs | None | Characters/badges/bag. Bag/badge **statuses** derived from save on each call. |

**[PASS]** Separation is sound; `Content` never writes; `SaveService` owns all writes; `Progress` is pure derivation. No external APIs (per Strict Rule 8, verified — no HTTP/REST in `scripts/`).

---

## 2. Save schema (`save_service.gd`, 602 lines)

| Section | Keys | Notes |
|---|---|---|
| `meta.schema` | `2` | v1→v2 one-time `.bak` copy; never loses profile. |
| `profile` | `name` (default `Explorer`), `survivor` (`aivan`), `mode` (solo/group), `story_complete`, `intro_seen`, `crash_story_seen`, `intro_lesson_page` | `has_profile()` = `name != "Explorer" && name != ""` — **brittle default-name heuristic** (see §4). |
| `progress` | `points/correct/wrong/answered/streak/best_streak/session_hearts` | Solo aggregate; group mirrored in `group.players[]`. `streak` resets on wrong; `best_streak` never decreases. |
| `levels` | `<question_id>: {attempts, wrong, first_try, cleared, stars, best_time}` | Per-question truth for unlocks/clears. `first_try` sticky (`OR`); `stars` monotonic max. |
| `sessions` | `<session_id>: {learn, explore, simulate, practice_stars, ending_seen}` | Stage gates + ending once-only flag. |
| `badges` | `<badge_id>: bool` | Never revoked. Awarded in `_evaluate_badges()` + Finale. |
| `settings` | `sfx_on/music_on`, `sfx_vol/music_vol`, `font_step` (0–2), `hot_style` (default/colored), `rank` (Safe) | `rank` cosmetic only (documented, no gameplay effect). Volumes persisted on slider change; `apply_audio_settings()` to buses. |
| `group` | `players[{name,survivor,points,correct,wrong,answered,earned[]}], active` | Pass-and-play. `earned[]` per-player duplicate guard. `advance_active_player()` rotates on group Play CONTINUE. |

**Write discipline [PASS]:** Every mutation calls `_flush()` (atomic). `flush()` exposed as public barrier. QA isolation: `--qa-fresh-profile` switches to `user://figulexora_qa_fresh.cfg`; `--qa-fresh-reset` only with QA profile (production reset via flag is explicitly blocked). `tools/save_probe.gd` resets testing state — must only be used with isolated QA profile (prior report caution confirmed).

**Settings theme/font [PARTIAL]:** `hot_style` and `font_step` are saved but **no screen reads them** after load except Settings itself. `ThemeBootstrap` applies fixed default font size 24; `UIKit` uses hardcoded sizes. Changing Font Size / Theme persists but has **no visible effect** in this codebase. Client §I requires font/style customization to change experience. **[FAIL]** for effect, **[PASS]** for persistence.

---

## 3. Flow state (`flow.gd`, 59 lines)

| Field | Set by | Read by | Lifecycle |
|---|---|---|---|
| `figure` / `session_index` | Maps, Hub entry, `set_session()` | Learn/Explore/Play/Mastery/SessionEnd | Overwritten on each dispatch; stale-figure risk if a screen is entered without setting it (all screens default to session 1 if empty). |
| `entry_level` | MissionMap node, Mastery card | `PlayScreen._start_index()` | Cleared (`=0`) on Play leave / SessionEnd next. |
| `return_scene` | WorldMap crash, Story YES | **Never read** (screens hardcode destinations) | Dead field. |
| `play_mode` | Home SOLO/GROUP, Survivor START | Survivor (`_is_group`) | Mirrors `SaveService.mode()` — duplicated (see §4). |
| `from_crash_site` / `crash_intro_pending` | `begin_crash_intro()` (WorldMap Crash) | `StoryScreen`, `LessonsScreen` | Consumed/cleared on YES/skip/complete. Path-specific. |
| `story_intro_id` / `story_next_scene` | Survivor, WorldMap markers, SessionEnd bridges | `StoryIntroScreen` | Cleared via `clear_story_route()` before scene change (ghost-screen guard). |
| `session_points_start/correct/hearts_left` | `PlayScreen` entry/finish | `SessionEndScreen` stats | Process-lifetime summary; **lost on process kill mid-session** (acceptable — levels themselves are saved). |

---

## 4. Duplicate and conflicting state — findings

| # | Duplication / Conflict | Severity | Evidence |
|---|---|---|---|
| D1 | **Mode duplicated:** `Flow.play_mode` vs `SaveService.mode()`. Home sets both; Survivor reads both (`mode()=="group" OR Flow.play_mode=="group"`). Drift possible if one set without the other. | Medium | `home_screen._start_mode`, `survivor_screen._ready`. |
| D2 | **Hearts triple-mirrored:** `PlayScreen._hearts` ↔ `SaveService.session_hearts` ↔ `Flow.session_hearts_left`. Game Over deliberately diverges them (Save=3, Flow=0) for SessionEnd display. Confusing but documented. | Low | `play_screen._show_game_over`. |
| D3 | **Intro gates overlapping (3 flags):** `intro_seen` (global intro complete), `crash_story_seen` (crash narrative seen), `intro_lesson_page` (resume page). `StoryIntro.plane_crash` sets both `intro_seen`+`crash_story_seen`; `StoryScreen` sets only `crash_story_seen`; `LessonsScreen` sets only `intro_seen`. Fresh vs returning behavior depends on which path set which flag (see §5). | **High** | `story_intro_screen._apply_story_flags`, `story_screen._on_yes`, `lessons_screen`. |
| D4 | **Completion split:** `stories_complete` (`profile.story_complete`, set by Finale) vs `mission_complete("mastery")` (derived from 5/5 cleared). SessionEnd finale check uses the latter; Finale also sets the former. Both must be true for full completion but are set in different places. | Low | `finale_screen`, `session_end_screen._is_mastery_finale`. |
| D5 | **First-try truth split:** `levels.qid.first_try` (sticky) vs `levels.qid.wrong` counter vs derived `Progress.answer_record()` buckets. `complete_level` computes `clean_first` from both, which is correct, but `answer_record` recomputes `first/second/third` from `attempts` — a third derivation that can disagree if `wrong` and `attempts` ever diverge (timeout increments both today, so aligned). | Low | `save_service.complete_level`, `progress.answer_record`. |
| D6 | **`has_profile()` heuristic:** ANY name equal to the factory default (`"Explorer"`) is treated as "no profile", even if the player intentionally chose it at the Name screen (`MIN_LEN=2` allows "Explorer"). Splash will then re-route to Name instead of Home on every launch. | Medium | `save_service.has_profile()`, `name_screen` (placeholder = "Explorer"). |
| D7 | **`ending_seen` always set:** `PlayScreen._finish_session()` marks `ending_seen` (even if SessionEnd is never viewed); `SessionEnd._ready()` also marks it. `SessionHub.ViewEndingButton` requires `!ending_seen`, so it only appears if a session was completed without going through Play finish (impossible via Hub path, possible via MiniLesson→Play→finish which also marks). In practice the button is **effectively unreachable** in normal play. | Medium | `play_screen._finish_session`, `session_end_screen._ready`, `session_hub_screen`. |
| D8 | **`story_complete` set too early:** `FinaleScreen._show_stage(0)` sets it on first render, before the learner reads stage 1. If the app is killed on the finale screen, the story is already "complete". No gameplay harm (finale is terminal) but semantics are premature. | Low | `finale_screen._show_stage`. |

**No lost-progress bug found [PASS]:** `complete_level`/`mark_wrong`/`mark_timeout`/`mark_learned/explored/simulated`/`set_identity`/`set_setting` all flush immediately. Process kill mid-PLAY loses only the in-session `Flow` summary (points-start/correct/hearts), never cleared levels. `Worktree`/`session_move` tools are harness-level and do not touch player saves.

---

## 5. Fresh-player vs returning-player behavior

| Path | Fresh (no save) | Returning (has profile + progress) | Verdict |
|---|---|---|---|
| Splash | → Name (solo identity, OK → Home) | → Home directly | **[PASS]** except D6 ("Explorer" name re-prompts). |
| Home CONTINUE | Not shown (no intro, no profile) | `intro_seen` → WorldMap; else `intro_lesson_page>0` → Lessons | **[PASS]** (resumes mid-intro). |
| World Map entry | If `!intro_seen` → defers to Lessons (gate) | Full map | **[PASS]** |
| Survivor → StoryIntro (`plane_crash`) | **Sets `intro_seen`** → WorldMap (skips Lessons) | Same (re-shows `plane_crash` text every Survivor START, even for returning players) | **[FAIL]** — Fresh path skips the 6-page intro; returning players get repeated crash text on every survivor re-pick. |
| Crash Site landmark | `story.tscn` → YES → MissionMap (simile) | `crash_story_seen` → direct MissionMap (no repeat) | **[PASS]** |
| SessionEnd → next session | Per-figure bridges / WorldMap | Same; `ending_seen` suppresses duplicate interstitial (but see D7) | **[PARTIAL]** |

**Unexpected repeated character selection [PARTIAL]:** Survivor is shown on **every** Home SOLO/GROUP press, even for returning players who already have a survivor. There is no "skip selection if already set" shortcut; CONTINUE is the only bypass. This matches the client HOME→SOLO/GROUP→survivor flow but can feel repetitive. Naming: solo returning players keep their name (Survivor preserves `player_name()`); group placeholders repeat without renaming (see Nav Matrix group FAIL).

**Mission unlocking [PASS]:** Verified `Progress.region_unlocked` chain + `session_unlocked` + `node_state`. No incorrect unlocking found (Simile open, Metaphor gated on 30 simile clears, etc.). `SaveService.level_unlocked` is used only by Mastery; Mission Map uses the stricter `node_state`.

---

## 6. Save/load inconsistencies — **[PASS]** (no corruption risk found)

- Atomic writes + schema migration backup: no corruption path.
- `Content` load errors are `push_warning` only; missing question files would yield empty lists and `mission_complete=false` (safe default: nothing unlocks).
- Group `earned[]` survives `set_group_players` (preserved verbatim). `active` clamped on read (`active_player_index`).
- `next_level()` returns `total` when all cleared (not `total+1`) — callers must handle "complete" via `mission_complete` (they do). Minor, not a bug.
- `figure_total` / `Progress.total` both derive from `Content` — consistent.

---

## 7. State Audit Findings Summary

- **[PASS]** Separation of concerns, atomic persistence, QA isolation, unlock chain, no API calls, no save corruption.
- **[PARTIAL]** Mode/hearts/intro/completion duplication (D1–D4), "Explorer" heuristic (D6), `ending_seen` reachability (D7), Settings without effect.
- **[FAIL]** Intro-flag divergence causes fresh-path intro skip; Settings theme/font have no runtime effect.
- **[UNVERIFIED]** Multi-device/cloud save (not implemented — local only); Android backup rules/sandbox behavior.
