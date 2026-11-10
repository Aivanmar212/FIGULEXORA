# SCREEN INVENTORY — FIGULEXORA System Flow Audit

**Project:** FIGULEXORA — The Great Language Adventure
**Workspace:** `D:\FIGURIXORA` | **Engine:** Godot 4.7 (Mobile renderer)
**Date:** 2026-11-08 | **Mode:** READ-ONLY (no project files modified)
**Main scene:** `res://scenes/splash/splash.tscn` (`project.godot`)

---

## 1. Autoloads and State Services (always resident)

| Autoload / Service | Script | Role |
|---|---|---|
| `SaveService` | `scripts/services/save_service.gd` | Persistent state: `user://figulexora.cfg` (schema v2). Sections: `meta`, `profile`, `progress`, `levels`, `sessions`, `badges`, `settings`, `group`. Atomic `tmp+rename` writes. QA profile via `--qa-fresh-profile` → `user://figulexora_qa_fresh.cfg`. |
| `Content` | `scripts/data/content.gd` | Read-only database. Loads 95 questions + 10 sessions from `data/`. Answer checks (`check_mcq/typed/arrange`), lesson payloads, story bridges, timer/points helpers. Never writes. |
| `ThemeBootstrap` | `scripts/ui/theme_bootstrap.gd` | Applies Baloo 2 / Nunito theme + default font size 24 to root. |
| `AudioManager` | `scripts/services/audio_manager.gd` | SFX (10 WAVs) + music (`menu/adventure/mastery`) + ambience (`jungle/river`). Buses `Music/SFX` created at runtime. Context via `play_context()`. |
| `Flow` (static, not autoload) | `scripts/data/flow.gd` | Transient cross-scene routing: `figure`, `session_index`, `entry_level`, `return_scene`, `play_mode`, `from_crash_site`, `crash_intro_pending`, `story_intro_id`, `story_next_scene`, `session_points_start/correct/hearts_left`. |
| `Progress` (static) | `scripts/data/progress.gd` | Derived lock chain: `CHAPTERS=[simile,metaphor,personification,mastery]`, `region_unlocked`, `session_unlocked`, `node_state`. Read-only over `SaveService+Content`. |
| `GameData` (static) | `scripts/data/game_data.gd` | Characters from `data/characters.json` (8), badges (5), bag items (11, derived statuses). |
| Base class | `scripts/ui/figulexora_screen.gd` | `FigulexoraScreen extends Control`. `add_backdrop()`, `add_scrim()`, `safe_margins()`, `change_scene()` (0.14s fade + `play_transition()`), `place_at()`, `show_toast()`. All 2D screens extend it. |
| Shared UI | `scripts/ui/ui_kit.gd` (`UIKit`), `scripts/ui/question_card.gd`, `scripts/ui/timer_ring.gd` | Palette + widgets. `QuestionCard` emits `answered(correct)`, never saves. `TimerRing` draws circular countdown (red <3s). |

**Finding — No global navigation stack.** Every transition is `FigulexoraScreen.change_scene(path)` → `get_tree().change_scene_to_file(path)` with a hardcoded destination. There is no Android Back handling, no back-stack, no `return_scene` enforcement (fields exist in `Flow` but most screens hardcode targets). Back buttons are per-screen hardcoded → **FAIL** for consistent back navigation (see `BUTTON_AND_NAVIGATION_MATRIX.md`).

**Finding — Scene/script mismatch:** 25 `.tscn` ↔ 25 `.gd` 1:1, but `scenes/world/world.tscn` (`world_screen.gd`, 3D PoC crash-site) is **orphaned** — no caller routes to it. `scenes/character/survivor_3d.tscn` (`survivor_3d.gd`) is a sub-scene instantiated by Survivor preview, not a full screen.

---

## 2. Complete Screen Inventory (25 scenes)

| # | Scene (`.tscn`) | Script | Base | Purpose |
|---|---|---|---|---|
| 1 | `scenes/splash/splash.tscn` | `splash_screen.gd` (`SplashScreen`) | FigulexoraScreen | Logo + OK. Entry point (`run/main_scene`). |
| 2 | `scenes/home/home.tscn` | `home_screen.gd` (`HomeScreen`) | FigulexoraScreen | SOLO / GROUP / CONTINUE + utility bar (How to Play, Badges, Progress, Bag) + Settings gear. |
| 3 | `scenes/survivor/survivor.tscn` | `survivor_screen.gd` (`SurvivorScreen`) | FigulexoraScreen | 8 survivor cards + 3D preview podium + START. Solo=1 pick, Group=2–4. |
| 4 | `scenes/name/name.tscn` | `name_screen.gd` (`NameScreen`) | FigulexoraScreen | Solo identity (single name) + Group sequential naming. |
| 5 | `scenes/story/story.tscn` | `story_screen.gd` (`StoryScreen`) | FigulexoraScreen | Verbatim plane-crash story + YES! → mission_map (if from crash site) else world_map. |
| 6 | `scenes/story/story_intro.tscn` | `story_intro_screen.gd` (`StoryIntroScreen`) | FigulexoraScreen | Generic bridge driven by `Flow.story_intro_id` (`plane_crash`, `car_breakdown`, `map_damaged`, `*_intro`, `final_congrats`) via `Content.story_intro()`. |
| 7 | `scenes/lessons/lessons.tscn` | `lessons_screen.gd` (`LessonsScreen`) | FigulexoraScreen | Global 6-page Mini Lesson Introduction (PDF p4 alignment). NEXT + SKIP confirm modal. |
| 8 | `scenes/learn/mini_lesson.tscn` | `mini_lesson_screen.gd` (`MiniLessonScreen`) | FigulexoraScreen | Per-figure single-card lesson from `Content.figure_lesson()`. NEXT → Play/Mastery. |
| 9 | `scenes/learn/learn.tscn` | `learn_screen.gd` (`LearnScreen`) | FigulexoraScreen | Per-session LEARN briefing (paginated `learn` from `sessions.json`). |
| 10 | `scenes/explore/explore.tscn` | `explore_screen.gd` (`ExploreScreen`) | FigulexoraScreen | Per-session EXPLORE (6 modes). |
| 11 | `scenes/simulate/simulate.tscn` | `simulate_screen.gd` (`SimulateScreen`) | FigulexoraScreen | Untimed practice (no points/progress). |
| 12 | `scenes/play/play.tscn` | `play_screen.gd` (`PlayScreen`) | FigulexoraScreen | Timed PLAY (10 session questions). |
| 13 | `scenes/session_end/session_end.tscn` | `session_end_screen.gd` (`SessionEndScreen`) | FigulexoraScreen | Session stats + NEXT/FINISH + story bridges. |
| 14 | `scenes/world_map/world_map.tscn` | `world_map_screen.gd` (`WorldMapScreen`) | FigulexoraScreen | World Map: 6 landmarks over 3D diorama (`adventure_map_3d.gd`). |
| 15 | `scenes/mission_map/mission_map.tscn` | `mission_map_screen.gd` (`MissionMapScreen`) | FigulexoraScreen | 3 bands × 10 nodes per figure. Band tabs + Node discs. |
| 16 | `scenes/session_hub/session_hub.tscn` | `session_hub_screen.gd` (`SessionHubScreen`) | FigulexoraScreen | LEARN / EXPLORE / SIMULATE / PLAY stage cards. |
| 17 | `scenes/mastery/mastery.tscn` | `mastery_screen.gd` (`MasteryScreen`) | FigulexoraScreen | Mastery cockpit: 5 map-piece cards. |
| 18 | `scenes/finale/finale.tscn` | `finale_screen.gd` (`FinaleScreen`) | FigulexoraScreen | Two-stage finale (NEXT → FINISH → Home). |
| 19 | `scenes/badges/badges.tscn` | `badges_screen.gd` (`BadgesScreen`) | FigulexoraScreen | 5 badges grid. |
| 20 | `scenes/progress/progress.tscn` | `progress_screen.gd` (`ProgressScreen`) | FigulexoraScreen | Overall % + per-figure breakdown + badge list. |
| 21 | `scenes/bag/bag.tscn` | `bag_screen.gd` (`BagScreen`) | FigulexoraScreen | 11 Explorer Bag items grouped (3 groups). |
| 22 | `scenes/settings/settings.tscn` | `settings_screen.gd` (`SettingsScreen`) | FigulexoraScreen | Sound / Volume / Theme / Font Size / Category Levels. |
| 23 | `scenes/how_to/how_to.tscn` | `how_to_screen.gd` (`HowToScreen`) | FigulexoraScreen | 6 steps from `Content.how_to_steps()`. |
| 24 | `scenes/world/world.tscn` | `world_screen.gd` (`WorldScreen`) | Node3D | **Orphaned 3D PoC** (crash-site diorama + orbit camera + CONTINUE TO THE MAP). No inbound route found. |
| 25 | `scenes/character/survivor_3d.tscn` | `survivor_3d.gd` | Node3D | Sub-scene for Survivor preview podium. Not a standalone screen. |

**Background/diorama helpers (not screens):** `scripts/world/diorama.gd` (Learn/Explore/Simulate/Play 3D backgrounds), `scripts/world/adventure_map_3d.gd` (WorldMap 3D), `scripts/ui/character_stage_3d.gd`, `scripts/characters/survivor_3d.gd`.

---

## 3. Buttons, Modals, Transitions per Screen

| Screen | Interactive elements (node names where contracted) | Modals / Overlays | Transition |
|---|---|---|---|
| Splash | `OkButton` + whole-screen `_gui_input` tap (mouse/touch/Enter) → `_go_next()` | Fade only | CONDITIONAL: `has_profile()` → `home`, else `name` |
| Home | `SettingsButton`, `SoloButton`, `GroupButton`, `ContinueButton` (conditional `intro_seen`/`intro_lesson_page>0`/`has_profile`), `HowToButton`, `BadgesButton`, `ProgressButton`, `BagButton` | Fade only | SURVIVOR (solo/group) / LESSONS or WORLD_MAP (continue) / utility scenes |
| Survivor | `BackButton` (→Home), `SurvivorCard_<id>` ×8 (gui_input tap), `StartButton` (disabled until valid selection) | 3D preview `SubViewport` | `story_intro` (plane_crash → world_map) |
| Name | `OkButton` (solo), `NEXT`/`START THE ADVENTURE` (group, unnamed) | Warning label (inline, not modal) | Solo → Home; Group → WorldMap or Lessons |
| Story (plane crash) | `YesButton` | None | Crash-site YES → `mission_map` (simile), else → `world_map` |
| Story Intro | `StoryNextButton` | None | `Flow.story_next_scene` (clears route) |
| Lessons | `NextButton`, `SkipButton`, `SkipConfirmLayer` modal (`SkipCancelButton`, `SkipConfirmButton`), `PageIndicator`, `Dot0–5` | Skip confirm | Completion/Skip → WorldMap (or MissionMap if `crash_intro_pending`) |
| Mini Lesson | `BackButton`, `NextButton` | None | Play or Mastery |
| Learn | `BackButton`, `PrevButton`, `NextButton`/`GOT IT!` | None (paginated) | Home hub (session_hub) |
| Explore | `BackButton`, `HintButton` (toast), `Item_<id>`, `CheckHotspot`, mode-specific chips/buttons, `FinishExploreButton` + `ExploreComplete` modal, `ExpressionPanel` overlay (passage) | Complete modal + expression analysis overlay | Session hub (after marking explored) |
| Simulate | `BackButton`, `HintButton`, `SkipButton`, `SimulateFeedback` overlay (`TRY AGAIN`/`NEXT`/`FINISH PRACTICE`/`STAY HERE`) | Feedback parchment | Session hub |
| Play | `BackButton`, `CloseButton`, `QuestionCard` (`Choice0–n`, `TypedAnswer`, `SubmitTyped`, `WordBank/AnswerTray`, `CheckArrange`), `FeedbackPanel` (`FeedbackButton`, LEAVE), `PassOverlay` (group) | Feedback + Pass overlay | SessionEnd; Leave → WorldMap |
| Session End | `NextButton`/`FinishButton` | None | Story bridges → Home/WorldMap |
| World Map | `HomeButton`, `SettingsButton`, `BagButton`, `BadgesButton`, `HowToPlayButton` (toast only), `ProgressButton`, `LandmarkCrash` + `Marker_simile/metaphor/personification/mastery/home` | Toast (lock/hint) | Story, StoryIntro, MissionMap, Finale, utility scenes |
| Mission Map | `BackButton`, `Band1–3`, `Node1–10`, `WorldMapButton`, `OpenHubButton` | Toast (locked) | WorldMap / SessionHub |
| Session Hub | `BackButton` (→MissionMap), `WorldMapButton` (→WorldMap), `Stage_learn/explore/simulate/play`, `ProgressButton`, `BagButton`, `BadgesButton`, `ViewEndingButton` (conditional) | Toast (PLAY locked) | Learn/Explore/Simulate/Play, Progress/Bag/Badges, SessionEnd |
| Mastery | `WorldMapButton` (close), `BriefingButton`, `SortButton`, `MasteryCard1–5` + `OpenPiece1–5`, `FinaleButton` (if 5/5) | Toast (locked) | Learn/Explore/Play/Finale |
| Finale | `HomeButton`, `FinaleButton` (`NEXT`/`FINISH`) | None (2-stage in-place) | Home |
| Badges / Progress / Bag / HowTo / Settings | `BackButton` (all → Home; Settings also `CloseButton` → Home), Settings rows + `CategoryLevelsButton` + `CategoryLevelsPanel` modal + `CLOSE` | Category Levels overlay | Home |

All `change_scene()` calls play `AudioManager.play_transition()` + 0.14s fade. No scene transition otherwise differs. **Global Back / Android gesture handling: not implemented (UNVERIFIED for Android OS-level back — no code for `OS.has_feature`/virtual back).**

---

## 4. Inventory Findings

- **[PASS]** 25 scenes/scripts inventoried; 1:1 mapping verified from `.tscn` `ext_resource` headers. All expected screens (25 stages) have a scene.
- **[FAIL] Orphaned world PoC:** `scenes/world/world.tscn` has no inbound caller; duplicates WorldMap/Crash Site purpose. Dead code path → confusion for future maintenance.
- **[PASS] Contracts preserved:** Test-facing node names (`Marker_*`, `LandmarkCrash`, `SoloButton`, `GroupButton`, `StartButton`, `NextButton`, `FeedbackButton`, `Node*`, `Band*`, `Stage_*`, `MasteryCard*`) exist in scripts → headless harnesses in `tools/` can drive them.
- **[PARTIAL] Modal coverage:** Only Lessons skip, Explore complete/expression, Play feedback/pass, Simulate feedback, Settings category levels are true modals. All other confirmations (e.g., Exit from Home, back from Play) are direct scene swaps with no guard.
- **[UNVERIFIED]** `.tscn` static child nodes beyond root scripts (most UI is script-generated in `_ready`). This audit relies on script construction, not `.tscn` layout diffing. Visual order/anchors cannot be confirmed without running the engine.
