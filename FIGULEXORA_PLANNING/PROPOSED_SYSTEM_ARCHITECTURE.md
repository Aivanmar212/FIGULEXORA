# PROPOSED SYSTEM ARCHITECTURE — FIGULEXORA (Godot 4.x)

**Status: proposal — no code is to be written until the audit is approved.**
Architecture reuses the proven TAGORA_dev design where it satisfies FIGULEXORA requirements, and replaces what cannot (landscape re-layout, session-ending interstitials, Y2K art direction, branding).

---

## 1. High-level view

```
+-------------------------------------------------------------+
|                      FIGULEXORA (Android)                    |
|  Godot 4.7 · GDScript · Mobile renderer · landscape 16:9     |
|                                                             |
|  +------------------+   +-------------------------------+   |
|  | 2D UI LAYER      |   | 3D WORLD LAYER                |   |
|  | CanvasLayer HUD  |<->| WorldDirector (SubViewport)   |   |
|  | Screens (tscn)   |   | terrain · biomes · map nodes  |   |
|  +------------------+   +-------------------------------+   |
|            \                     /                          |
|             v                   v                           |
|  +------------------+   +------------------+  +----------+  |
|  | DATA LAYER       |   | MANAGER LAYER    |  | PLATFORM |  |
|  | JSON content     |   | Autoload singletons| | Android |  |
|  | data/*.json      |   | Save/Progress/...  | | TTS/save|  |
|  +------------------+   +------------------+  +----------+  |
+-------------------------------------------------------------+
```

---

## 2. Project layout (new project inside FIGURIXORA workspace — created only after approval)

```
FIGURIXORA/                       (unchanged folder name)
  project.godot                   FIGULEXORA — landscape, Mobile renderer
  export_presets.cfg              Android landscape preset
  assets/                         art (PNG/SVG), audio, fonts
  data/                           game-data JSON (below)
  scenes/                         .tscn per screen (report 4)
  scripts/                        GDScript (autoload, ui, world, data)
  shaders/                        water/atmosphere tweaks
  tools/                          headless test harnesses (adapted)
  docs/                           asset credits, export notes
  FIGULEXORA_PLANNING/            this audit (kept; not shipped in APK)
  Blue Yellow… Presentation.pdf   (untouched)
  TAGORA_10_SESSIONS-REVISED.docx (untouched)
```

**Copy-not-move**: content JSON + scripts selected for reuse are *copied* from `D:\TAGORA_dev` with attribution headers intact and adapted (strings/branding), never moved; `D:\TAGORA_dev` remains the untouched historical record.

---

## 3. Data-driven content layer (`data/`)

| File | Content | Source |
|------|---------|--------|
| `sessions.json` | 10 session definitions: id, number, figure, title, competency, environment, background, accent, level_start/end, play_levels, learn{title, intro, lesson, examples[], reminder}, explore{mode + mode-specific items/pairs/passage/classify}, simulate{…}, play{directions}, ending{title, lines[], next_session, next_label} | existing; **verify all 10 endings wired** (report 11 §H) |
| `questions/{simile,metaphor,personification,mastery}.json` | 95 PLAY items: `{id, figure, level, type: mcq|typed|typed2|arrange, prompt, options[], answer, answers[], explanation, hint, time_limit}` | existing; **must be diffed verbatim against the DOCX extraction** before release |
| `missions/missions.json` | figure→session mapping, 30/30/30/5 | existing |
| `story.json` | intro beats; endings text | existing + copy from DOCX |
| `lessons/lessons.json` | 3 mini-lesson bodies + mastery quick review | existing + DOCX §S10 |
| `badges/badges.json` | 5 badges (names/icons — **decision RPT-11 §F**) | existing, names pending |
| `items/items.json` | 15 Explorer-Bag items w/ status pipeline | existing |
| `characters.json` | survivor roster (**decision RPT-11 §F** — 8 PDF names vs 3 TAGORA roles) | revise |
| `world/{adventure_map,biomes}.json` | map layout, biome tuning | existing |

All content editable without code changes; teachers can localize copy (PDF feature card I: "Editable — modify the content").

---

## 4. Script / module architecture (adapted from TAGORA_dev)

### 4.1 Autoload singletons (keep names; they are battle-tested)
| Singleton | Responsibility | Notes |
|-----------|----------------|-------|
| `SaveManager` | `user://figulexora.cfg` ConfigFile; schema v2; migration + backup; group roster; test isolation | rename save file; same migration logic |
| `ProgressManager` | per-figure completion 0–30, mastery 0–5, stars; next_session pointer | unchanged semantics |
| `QuestionManager` | PLAY/PRACTICE modes; `submit(question, payload) -> {correct, first_try, explanation, hint, correct_text, points}`; level authorisation; practice-star isolation; `advance_play()` | unchanged contract |
| `AudioManager` | SFX + BGM channels | existing assets or re-recorded |
| `NarrationManager` | offline TTS via `DisplayServer.tts_*`; voice picker (English → Filipino/Tagalog → any) | device-dependent quality |
| `GameManager` | `SCREENS` registry + routing API (`open_session`, `open_activity`, `start_play_session`, `to_map/home/…`); MODE_SOLO/MODE_GROUP | add `session_complete` route (§5.3) |
| `WorldDirector` | 3D world lifecycle; `show_world()`, `suspend_world()`, `reclaim_camera()` — renders behind 2D screens | unchanged |

### 4.2 UI layer (`scripts/ui/`)
Base `tagora_screen.gd` → becomes `figulexora_screen.gd` (signal contract kept). Shared components: `wood_button`, `answer_button`, `ui_theme`, `palette`, `top_bar`, `quiz_panel` (MCQ/typed/typed2/arrange inputs + retry-safe rebuild), `progress_row`, `segment_tabs`, `badge_card`, `item_card`, `mission_node`, `settings_row`.

**Landscape re-layout requirement:** every screen's anchor layout is re-authored for 1920×1080 with safe-area margins; `canvas_items` + `expand` stretch; no absolute portrait coordinates may survive.

### 4.3 World layer (`scripts/world/`) — reuse as-is (3D, landscape-native)
`terrain_builder` + `terrain_field` + `terrain_skin` (runtime terrain), `water_builder`, `flora_mesh`, `prop_builder`, `scatter_builder`, `world_atmosphere`, `biome/*` (jungle/river/repair/summit), `map/*` (`adventure_map`, `map_layout`, `level_marker`, `map_camera`, `map_road`, `trail_gate`), `player/*` (`explorer_rig`, `player_character`, `world_input_overlay`), `camera_rig`.

### 4.4 Test harnesses (`tools/`) — adapt, never weaken
`compile_check_scene` (autoload-aware compile), `reliability_test` (27 checks), `boot_test` (79 checks: fresh install, returning profile, authorisation, save migration), `session_flow_test` (33 checks: hub→LEARN→EXPLORE→SIMULATE→PLAY→COMPLETE→HOME), plus **new** `session_ending_test` covering the previously unwired endings (§5.3) and `landscape_smoke_test` (viewport/orientation asserts).

---

## 5. Key design decisions (pending approval)

### 5.1 Orientation
`viewport 1920×1080`, aspect `expand`, handheld orientation = landscape, Android preset `screen/orientation="landscape"`. All screens designed at 16:9 then validated at 18.5:9, 20:9, 21:9, 4:3-tablet landscape (report 9 §7).

### 5.2 Save compatibility with TAGORA_dev saves
No automatic import of `user://tagora.cfg`. FIGULEXORA writes `user://figulexora.cfg`; migration could offer an "import TAGORA progress" option — **default: no import**, new namespace; user decision (report 11 §A).

### 5.3 Session-ending interstitials (known gap)
New thin scene `session_complete.tscn` driven by `sessions.json.ending{title, lines[], next_label}`; GameManager gains `open_session_complete(session_id)`; FINISH/NEXT wired per ending (all 10); Session 3/6/9 endings hand off to next mission; S10 → completion screen. Closes TAGORA_dev "REMAINING ERRORS / GAPS #1".

### 5.4 Timer honesty
Add `time_limit` countdown enforcement to mission/practice screens (10 s MCQ & mastery, 30 s typed/arrange) with audible tick; expired timer = wrong answer flow ("Try again!"), no progress loss, unlimited retries preserved.

### 5.5 Group mode
Keep pass-and-play roster (`set_group_players`) + group routing; gameplay parity test required before release; PDF implies identical screens with "GROUP" header.

### 5.6 Branding & identifiers
`config/name="FIGULEXORA"`, subtitle "The Great Language Adventure", description updated; icon from PDF key art; APK package id decision (report 11 §A); no "TAGORA" strings may ship in the APK.

### 5.7 Privacy/offline
No analytics, ads, network calls, or accounts. `user://` only. Parental-gate not required offline; app meets typical store "designed for families" constraints offline.

---

## 6. Component dependency map

```
screens/*.tscn ──> scripts/ui/*.gd ──> managers/* (autoload) ──> data/*.json
      │                    │                      ▲
      │                    └── ui_theme/palette ──┘
      ▼
world/*.gd (3D) ──> world/*.json · assets/*.glb|png
      ▲
main.tscn ──> main_bootstrap.gd ──> WorldDirector.show_world()
```

## 7. Concurrency & state
- Single-threaded game logic; 3D render on main loop; no async resource hazards expected.
- Save writes: atomic via backup-then-write (existing `_backup_before_migration` pattern).

## 8. Repository & build
- New Git repo inside the new project folder; branch `main`; PR-style checkpoint tags `phase-0..8`.
- CI (optional, local): run the 5 headless harnesses on each phase tag.
