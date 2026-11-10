# BUTTON AND NAVIGATION MATRIX — FIGULEXORA System Flow Audit

**Date:** 2026-11-08 | **Method:** Read-only tracing of every `*.pressed.connect(...)` in `scripts/screens/` + `Flow`/`SaveService` side-effects. No execution.

**Notation:** `Guard` = precondition checked before routing. `Save effect` = `SaveService`/`Flow` mutation. `Target` = `change_scene()` destination.

---

## 1. Global navigation mechanics

| Mechanism | Implementation | Classification |
|---|---|---|
| Scene change | `FigulexoraScreen.change_scene(path)` → fade 0.14s → `get_tree().change_scene_to_file(path)`. All screens use it except `WorldScreen` (direct `change_scene_to_file`). | **[PASS]** consistent |
| Back stack | None. `Flow.return_scene` exists but is set/ignored inconsistently; every Back button hardcodes a destination. | **[FAIL]** — no return-aware routing; Settings/Badges/Progress/Bag/HowTo always → Home even when entered from WorldMap/SessionHub. |
| Android OS back | No code for hardware/gesture back. | **[UNVERIFIED]** — requires device test. |

---

## 2. Matrix by Screen

### Splash (`splash_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `OkButton` + screen tap (`_gui_input`: mouse/touch/Enter) | None | `play_select()`; no save mutation | `home` if `has_profile()` else `name` | **[PASS]** |

### Home (`home_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `SettingsButton` (gear) | None | `play_click()` | `settings` | **[PASS]** (but Settings Back → Home loses WorldMap context — see Settings) |
| `SoloButton` | None | `Flow.play_mode="solo"`; `SaveService.set_identity(name, survivor, "solo")`; `clear_group()` | `survivor` | **[PASS]** |
| `GroupButton` | None | `Flow.play_mode="group"`; `set_identity(..., "group")`; group NOT cleared | `survivor` | **[PASS]** |
| `ContinueButton` (conditional) | Shown if `intro_seen` OR `intro_lesson_page>0` OR (`!intro_seen` AND `has_profile`) | `play_select()`; no mutation | `world_map` if `intro_seen`, else `lessons` if page>0/has_profile, else `world_map` | **[PARTIAL]** — `else → world_map` is dead for `!has_profile` (WorldMap bounces to Lessons anyway); logic is confusing but resolves. |
| `HowToButton` / `BadgesButton` / `ProgressButton` / `BagButton` | None | `play_click()` | `how_to` / `badges` / `progress` / `bag` | **[PASS]** |

### Survivor (`survivor_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `BackButton` | None | `play_close()` | `home` | **[PASS]** |
| `SurvivorCard_<id>` ×8 | None (toggles) | Solo: single-select. Group: multi-select ≤4. Updates 3D preview. | Stays (selection) | **[PASS]** |
| `StartButton` | Disabled until solo=1 / group≥2 | Solo: `set_identity(name, picked, "solo")`, `clear_group()`. Group: `set_group_players([{Player N, survivor}...])`, `set_identity(Player 1, first, "group")`. Both: `Flow.story_intro_id="plane_crash"`, `story_next_scene=world_map` | `story_intro` | **[FAIL]** — Group roster names are placeholders `Player 1..N`; real naming UI (`NameScreen` group branch) is **never reached** from this path (see Name). Solo naming was already done at Splash→Name. |

### Name (`name_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `OkButton` (solo) | Text ≥2 chars | `set_identity(clean, survivor, mode)` (preserves survivor/mode) | `home` | **[PASS]** |
| Group `NEXT` / `START THE ADVENTURE` | Text ≥2 chars; per-player step | `set_group_players(roster)` per step; final: `set_identity(Player1...)`; routes by `intro_seen` | Next player (rebuild) / `world_map` or `lessons` | **[FAIL]** — Reachability: only entered from Splash when `mode=="group"` AND roster non-empty. Splash never sets group mode before Name, so this branch is **effectively orphaned** in the shipped flow. |

### Story / Story Intro
| Screen / Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `StoryScreen.YesButton` | `Flow.from_crash_site` or `crash_intro_pending`? | If yes: clears flags, `set_crash_story_seen(true)`, `figure=simile`, `set_session(1)`. Else: no save mutation. | `mission_map` (crash path) else `world_map` | **[PARTIAL]** — Two parallel "plane crash" implementations (`Story` vs `StoryIntro`) with different `intro_seen` side-effects (see State audit). |
| `StoryIntroScreen.StoryNextButton` | `Flow.story_next_scene` valid? | `set_crash_story_seen(true)` + `set_intro_seen(true)` (only if `!intro_seen`) for `plane_crash`; `Flow.clear_story_route()` | `Flow.story_next_scene` (fallback `world_map`) | **[PARTIAL]** — `plane_crash` here marks `intro_seen`, **bypassing the 6-page Lessons intro** that the Crash Site path preserves. |

### Lessons (`lessons_screen.gd`) — Global intro
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `NextButton` | Page <5 | Persist `intro_lesson_page` (if `!intro_seen`) | Next page (in-place) | **[PASS]** |
| `NextButton` (final START) | Page 5 | `set_intro_seen(true)`, `intro_lesson_page=0`, `figure=simile`, `session=1` | `mission_map` if `crash_intro_pending` else `world_map` | **[PASS]** |
| `SkipButton` → `SkipConfirmButton` | Confirm modal | `set_intro_seen(true)`, page 0, clears crash intro | `world_map` | **[PASS]** |
| `SkipCancelButton` | — | Closes modal | Stays | **[PASS]** |

### Mini Lesson (`mini_lesson_screen.gd`) — Per-figure
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `BackButton` | None | — | `world_map` (hardcoded; ignores return context) | **[PARTIAL]** |
| `NextButton` | None | `set_session(next_session_for_figure)`; **force-marks `learned+explored`** (non-mastery) to satisfy Play gate | `play` (or `mastery` if mastery) | **[FAIL]** — Bypasses Session Hub's LEARN→EXPLORE→SIMULATE gate (see Gameplay audit). |

### Learn / Explore / Simulate (Session Hub children)
| Screen / Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `LearnScreen.NextButton` (`GOT IT!` last) | Last page | `mark_learned(sid)` | `session_hub` | **[PASS]** |
| `ExploreScreen.FinishExploreButton` | All items done | `mark_explored(sid)` | `session_hub` | **[PASS]** |
| `SimulateScreen` finish (STAY HERE) | All questions answered correct once | `mark_simulated(sid)` | `session_hub` | **[PASS]** (label "STAY HERE" is misleading) |

### World Map (`world_map_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `HomeButton` | None | `clear_crash_intro()` | `home` | **[PASS]** |
| `SettingsButton` | None | — | `settings` (Back → Home, context lost) | **[PARTIAL]** |
| `BagButton` / `BadgesButton` / `ProgressButton` | None | — | `bag` / `badges` / `progress` (Back → Home) | **[PARTIAL]** |
| `HowToPlayButton` | None | Shows toast only (no scene change) | Stays (toast) | **[FAIL]** vs Home behavior — same button, different behavior per screen. |
| `LandmarkCrash` | Always open | If `crash_story_seen`: `figure=simile`, `set_session(1)` → `mission_map`. Else `begin_crash_intro()` → `story` | `mission_map` / `story` | **[PASS]** |
| `Marker_simile/metaphor/personification/mastery` | `mission_complete(prev)` chain | `figure=id`; `story_intro_id=id+"_intro"`, `story_next_scene=mini_lesson` → `story_intro` | `story_intro` | **[PARTIAL]** — Extra `*_intro` bridge + MiniLesson force-gate bypass (see above). |
| `Marker_home` | `mission_complete(mastery)` | — | `finale` (else toast "Complete Mastery first!") | **[PASS]** |

### Mission Map (`mission_map_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `BackButton` / `WorldMapButton` | None | — | `world_map` | **[PASS]** |
| `Band1–3` | `Progress.session_unlocked(sess)` | Switch band | Stays (refresh nodes) | **[PASS]** |
| `Node1–10` | `node_state != "locked"` (cleared/next) | `set_session(q.session)`, `entry_level=q.level` | `session_hub` | **[PASS]** |
| `OpenHubButton` | — | `set_session(band.number)`, `entry_level=0` | `session_hub` | **[PASS]** |

### Session Hub (`session_hub_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `BackButton` | None | — | `mission_map` | **[PASS]** |
| `WorldMapButton` (✕) | None | — | `world_map` | **[PASS]** |
| `Stage_learn` / `Stage_explore` / `Stage_simulate` | None | — | `learn` / `explore` / `simulate` | **[PASS]** |
| `Stage_play` | `learned AND explored` (`_play_ready()`) | Toast + block if locked | `play` (if ready) | **[PASS]** (gate itself is correct here) |
| `ProgressButton` / `BagButton` / `BadgesButton` | None | — | `progress` / `bag` / `badges` (Back → Home, not Hub) | **[FAIL]** — broken return path (see Back-stack FAIL). |
| `ViewEndingButton` | `session_complete` AND `!ending_seen` | — | `session_end` | **[PARTIAL]** — Logically reachable but SessionEnd already marked seen at Play finish (see State audit); button may rarely show. |

### Mastery (`mastery_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `WorldMapButton` (✕) | None | — | `world_map` | **[PASS]** |
| `BriefingButton` / `SortButton` | None | `set_session(10)` | `learn` / `explore` (these return to SessionHub, not Mastery — **broken return**) | **[FAIL]** — Learn/Explore Back goes to SessionHub even for session 10. |
| `OpenPiece1–5` | `level_unlocked(mastery, level)` | `set_session(10)`, `entry_level=level` | `play` | **[PASS]** (Mastery exempt from gate) |
| `FinaleButton` (5/5) | `cleared("mastery")==5` | — | `finale` | **[PASS]** (third finale entry path) |

### Play (`play_screen.gd`)
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `BackButton` / `CloseButton` / Feedback LEAVE | Entry gate: if non-mastery and `!learned||!explored` → redirect | `entry_level=0`, hearts/correct snapshotted to `Flow` | `world_map` on leave (not SessionHub) | **[FAIL]** — Leave skips Hub; direct-entry guard redirects to Hub, but Leave goes to WorldMap (asymmetric). |
| `FeedbackButton` (TRY AGAIN / CONTINUE / FINISH) | Attempts/hearts logic | `complete_level()` / `mark_wrong()` / `mark_timeout()` (see Gameplay) | Next question or `session_end` | **[PASS]** |

### Session End / Finale
| Button | Guard | Action / Save effect | Target | Verdict |
|---|---|---|---|---|
| `SessionEnd.NextButton` (or `FinishButton` mastery) | `mission_complete(figure)`? | Story bridges: mastery→`final_congrats`→Home; simile→`car_breakdown`→WorldMap; personification→`map_damaged`→WorldMap; else WorldMap | See bridges | **[PARTIAL]** — Metaphor completion has **no bridge** (falls to WorldMap without the car-breakdown text that `sessions.json` defines). Ending `title/lines` never displayed. |
| `Finale.HomeButton` | None | — | `home` | **[PASS]** |
| `Finale.FinaleButton` Stage 1 NEXT → Stage 2 FINISH | — | Stage1 show sets `story_complete=true`; FINISH sets `story_complete=true` + `award_badge(homehero)` | Stage2 (in-place) / `home` | **[PASS]** (double badge award is idempotent) |

### Utility screens (Badges/Progress/Bag/HowTo/Settings)
| Button | Action | Target | Verdict |
|---|---|---|---|
| `BackButton` (all five) | `play_close()` | **Always `home`** | **[FAIL]** — Correct only if entered from Home; wrong if entered from WorldMap/SessionHub/Mastery. |
| Settings `CloseButton` | Same as Back | `home` | **[FAIL]** same. |
| Settings `CategoryLevelsButton` | Opens modal | Stays (overlay) | **[PASS]** |
| Settings toggles/sliders/theme/font | `set_setting()` + `apply_audio_settings()` (immediate persist) | Stay | **[PASS]** |

---

## 3. Navigation Findings Summary

- **[FAIL] Broken return paths (High):** 5 utility screens + Mastery↔Learn/Explore. Any non-Home entry loses context.
- **[FAIL] Parallel entry to PLAY:** Session Hub (gated) vs MiniLesson (force-sets gate) vs direct `play.tscn` (gate redirects to Hub) vs Play Leave→WorldMap. Two contradictory contracts in one app.
- **[FAIL] Group naming orphaned:** Survivor placeholders never replaced.
- **[FAIL] HowTo inconsistency:** Home→scene, WorldMap→toast.
- **[PARTIAL] Crash Site dual paths:** Story vs StoryIntro `plane_crash` differ on `intro_seen`.
- **[PASS]** Map markers, band tabs, node discs, stage cards, mastery cards all have verified `pressed.connect` handlers (no dead clickable markers) — detailed in `MAP_INTERACTION_AUDIT.md`.
