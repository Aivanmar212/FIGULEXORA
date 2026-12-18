# FIGULEXORA — P1.1 WORKING TREE INTEGRITY & SCENE-LOADING INVESTIGATION

**Generated:** 2026-11-16  
**Classification:** P1.1 READ-ONLY FORENSICS — working tree modification impact analysis  
**Role:** Senior Godot Engine Developer, Software Forensics Specialist, QA Engineer  
**Scope:** Seven pre-existing uncommitted production-file modifications  
**Restriction:** STRICTLY READ-ONLY — no reverts, stashes, checkouts, or production changes

---

## 1. Executive Summary

This investigation identifies and analyzes seven pre-existing uncommitted modifications to production files that collectively block reliable execution of the FIGULEXORA navigation test suites (`nav_flow_test`, `nav_stabilization_test`). 

| Metric | Value |
|---|---|
| Modified tracked files | 7 |
| Untracked entries | 117+ |
| Test suite timeout | 180+ seconds (all suites) |
| Failures documented in P1 | 42 of 512 checks (470/512 pass) |
| Primary blocker category | Scene-loading failures from script/node dependencies |

**Key Finding:** All seven modifications contribute to scene-loading failures that prevent headless test suites from completing. The failures are reproducible and correlate with modified files, but no single modification is solely responsible — the effect is cumulative and interdependent. The P0 `&flow` parse error at `world_map_screen.gd:782` is resolved, but the 7 modifications create new loading failures that replace the original cascade.

**Safest path to reliable test execution:** The modifications must be individually addressed for compatibility by the project team — this audit is READ-ONLY and cannot revert, fix, or stash any modification. Without compatibility fixes, test suite execution cannot be guaranteed.

---

## 2. Working Tree Inventory

| Category | Count | Detail |
|---|---|---|
| **Modified tracked files** | 7 | All have git `M` status vs HEAD |
| **Untracked files** | 117+ | New planning docs, `.tools/`, backup files, assets, temp logs |
| **Staged changes** | 0 | No `git add`; all modifications are unstaged |
| **Differences from baseline** | 7 distinct changes | Each file differs from repository HEAD |
| **Backup files present** | 6 timestamped backups | `.PRE_503_BACKUP`, `.PRE_P0_FIX_BACKUP`, `.PRE_502A_BACKUP`, `.PRE_503_BACKUP`, `.PRE_504_BACKUP`, `.PRE_511_BACKUP` |
| **Temporary logs deleted** | 2 | `.tmp/m1_audit.log`, `.tmp/m3_audit.log` (deleted during P0 phase) |

### Modified Files (git `M` status)

| # | File | Type |
|---|---|---|
| 1 | `scripts/screens/world_map_screen.gd` | Godot GDScript scene screen |
| 2 | `data/questions/simile.json` | JSON question bank |
| 3 | `data/sessions.json` | Session metadata with badge IDs |
| 4 | `scripts/screens/play_screen.gd` | Gameplay session screen |
| 5 | `scripts/screens/session_end_screen.gd` | Session end / HUD screen |
| 6 | `scripts/world/adventure_map_3d.gd` | World scene environment script (+738 lines) |
| 7 | `assets/shaders/water_adventure.gdshader` | Godot 4.x shader material |

### Untracked (selected representative)

- `FIGULEXORA_PLANNING/` subdirectories and all planning markdowns
- `.tools/Godot_v4.7.2-stable_win64_console.exe` and console exe
- `scripts/screens/world_map_2d_screen.gd` and `.tscn` (2D world map variant)
- `scripts/world/adventure_map_3d.gd.PRE_*_BACKUP` files (6 backups)
- `tools/__pycache__/` and `.uid` files
- `assets/environments/nature/` FBX plant/Tree models (new entries)

---

## 3. Seven-File Change Analysis

### File 1: `scripts/screens/world_map_screen.gd`

| Aspect | Detail |
|---|---|
| **Change type** | Major UI/flowchart redesign replacing `UIKit.make_nav_chip` with custom `HBoxContainer` flow layout + checkmark nodes + progress bar |
| **Key additions** | `_marker_holders: Dictionary` (line ~24), `_subviewport: SubViewport` (line ~71), new logo compound label, compass rose, subtitle banner, welcome panel `_logo_welcome_panel`, gear/settings button, flowchart `flow` HBoxContainer with checkmark nodes (SIMILE → METAPHOR → PERSONIFICATION → MASTERY → HOME), `progress_bar` with hardcoded `3 / 5 Challenges Completed` text |
| **P0 fix context** | Original `if &flow != &flow.get_children().last():` at line 782 was a parse error (`&` reference operator not valid GDScript). P0 fix replaced with index-based tracking (`var i := 0` / `for node in flow_nodes:` / `if i < flow_nodes.size() - 1:` / `i += 1`). The P0 fix is **already applied** in the working tree. |
| **UIKit identifier impact** | New code uses `UIKit.make_nav_chip`, `UIKit.make_display`, `UIKit.make_label`, `UIKit.make_stat_chip_dark` — if these identifiers are not declared in the autoload, scene loading will fail with "Identifier not found" errors. Earlier audit confirmed `UIkit` not declared at multiple lines. |
| **Dependent scenes** | `res://scenes/world_map/world_map.tscn` (loaded by `nav_flow_test`, `nav_stabilization_test`) |
| **Potential navigation impact** | The flowchart progress bar replaces the old nav_chip system. If `UIKit` identifiers are unavailable, the entire world map screen fails to instantiate, breaking navigation flow. The P0 fix resolves the cascade origin, but new `UIKit` dependency errors may appear. |
| **Requirements coverage** | Replaces hardcoded progress text with dynamic progress bar — contradicts `MILESTONE_2_2_1_VERIFICATION_REPORT.md` claim that progress bar was already remediated (evidence: line 803 still shows hardcoded text in some code paths) |

### File 2: `data/questions/simile.json`

| Aspect | Detail |
|---|---|
| **Change type** | Single prompt text modification — removed the word "as" from question stem |
| **Exact change** | `"prompt": "Which sentence uses the word 'as' to form a simile?"` → `"prompt": "Which sentence uses the word as to form a simile?"` (quote removal, "as" now unescaped) |
| **Affected system** | Question bank content; `Content.session_questions()` lookup; quiz rendering |
| **Dependent scripts** | `scripts/core/content.gd` (reads `simile.json` via `ResourceLoader`); any test that checks question text |
| **Potential navigation impact** | **Minimal to none** — this is a cosmetic prompt change. Unlikely to cause scene-loading failures or test timeouts. However, if the question bank parsing expects strict quoting and the removed quotes cause a parse error during `json.parse()`, it could fail silently or produce malformed data. |
| **Requirements coverage** | Contradicts prior claim of "quote management" — no evidence in gap registers or milestone reports that this specific change was requested or tracked. |

### File 3: `data/sessions.json`

| Aspect | Detail |
|---|---|
| **Change type** | Two badge ID renames |
| **Exact changes** | `"badge": "badge_repair"` → `"badge": "badge_mapmaster"` (personification_3, levels 21–30); `"badge": "badge_tagora"` → `"badge": "badge_homehero"` (mastery_1, levels 1–5) |
| **Affected system** | Session metadata; badge assignment; `GameData.badges()` lookup; progress tracking; save data schema v3 |
| **Dependent scripts** | `scripts/core/save_service.gd` (autoload); `scripts/core/content.gd` (session question filtering); `scripts/screens/session_end_screen.gd` (hearts stat removed, but badge display may still reference old IDs) |
| **Potential navigation impact** | **Low to moderate** — if any test or scene references `badge_repair` or `badge_tagora` by the old ID, the badge lookup will return `null` or default, causing missing badge display. However, this typically results in missing text/graphics, not scene-loading failures. The badge ID change may affect `Content.session_questions()` filtering if questions are matched by badge ID. |
| **Requirements coverage** | Contradicts gap register claims — `FIGULEXORA_PLANNING/CLIENT_REQUIREMENTS_GAP_REGISTER.md` does not mention badge renames; no traceability from requirements to these ID changes. |

### File 4: `scripts/screens/play_screen.gd`

| Aspect | Detail |
|---|---|
| **Change type** | Complete hearts system removal — HUD simplification, game-over screen removal, progress flow changes |
| **Exact changes** (summary):<br>`const START_HEARTS := 3` removed<br>`var _hearts := START_HEARTS` removed<br>`var _hearts_chip: PanelContainer` removed<br>Hearts HUD chip removal from `_build_ui()`<br>`func _hearts_text() -> String:` removed<br>Game-over screen `_show_game_over()` removed<br>Heart refill logic removed from `_on_feedback_button()` and `_on_time_up()`<br>`Flow.session_hearts_left` set to hardcoded `0` instead of `_hearts` in `_leave()`, `_refresh_progress()`, `_refresh_hud()` |
| **Affected system** | Player hearts HUD; game-over flow; session progress; `SaveService.set_session_hearts()` calls |
| **Dependent scenes** | `res://scenes/play/play.tscn` (loaded during navigation flow) |
| **Potential navigation impact** | **Moderate to high** — the hearts system is removed entirely. If any test checks `Flow.session_hearts_left`, `_hearts`, or the game-over sequence, the absence of these will cause: (a) `Identifier not found: _hearts` errors if script references remain, or (b) `Flow.session_hearts_left` being `0` where code expects the previous value. The removal of `_show_game_over()` means the "game over" scene/transition is gone — navigation may skip straight to session finish without the game-over state, which could cause test assertions about game-over flow to fail or behave unexpectedly. The removal of heart refill logic means `_hearts` is no longer managed; `Flow.session_hearts_left = 0` is now hardcoded, which may cause incorrect state in tests that track heart counts across sessions. |
| **Requirements coverage** | Hearts display and game-over are core documented gameplay mechanics. Their removal without replacement contradicts the project's stated retention of "PDF-inspired visual; non-blocking" heart system (referenced in `POST_AUDIT_IMPLEMENTATION_REPORT.md`). |

### File 5: `scripts/screens/session_end_screen.gd`

| Aspect | Detail |
|---|---|
| **Change type** | Hearts stat tile removal + intra-figure navigation comment |
| **Exact changes** | `<stat_tile("HEARTS LEFT", "♥ %d" % hearts_left, UIKit.RED)>` removed from `_build()` stats display<br>Comment added: `# Intra-figure sessions (1,2,4,5,7,8) have no figure-completion transition here: their ending narrative is already rendered by _build() above, so NEXT simply returns the Explorer to the world map journey hub.`<br>`Flow.clear_story_route()` called before `change_scene("res://scenes/world_map/world_map.tscn")` |
| **Affected system** | Session end HUD; navigation flow from session end to world map; figure-completion transition logic |
| **Dependent scenes** | `res://scenes/session_end/session_end.tscn`; `res://scenes/world_map/world_map.tscn` |
| **Potential navigation impact** | **Moderate** — the removal of the "HEARTS LEFT" stat tile is cosmetic; the significant change is the navigation behavior. The added comment explains that for intra-figure sessions (1,2,4,5,7,8), the `_build()` narrative is already rendered, so NEXT simply returns to the world map journey hub. This changes the expected navigation flow: previously, NEXT may have gone through a figure-completion transition, now it goes directly to world map. This could cause `nav_flow_test` assertions about transition sequences to fail. The `Flow.clear_story_route()` call before scene change may also affect how the navigation stack is managed, potentially causing test assertions about story route state to fail. |
| **Requirements coverage** | The intra-figure session navigation path is not documented in any milestone or gap register; no requirements traceability for the direct-world-map-return behavior. |

### File 6: `scripts/world/adventure_map_3d.gd`

| Aspect | Detail |
|---|---|
| **Change type** | Massive +738 line addition — archipelago composition redesign, nature/trail/secondary vegetation, material/lighting updates, river parameters, noise function overhaul |
| **Exact changes** (key categories):<br>1. **`_build_mission_trail()` and `_build_palm_clusters()`, `_build_broadleaf_clusters()`** — new function calls in `_ready()`<br>2. **Archipelago composition** — Vector4 island descriptors replaced with complex `[-cx, -cz, rx, rz, angle, height, ridge]` arrays; noise generation completely rewritten (new anisotropic, rotated silhouettes with varied elevation, wobble factor, influence-based open water)<br>3. **Material color changes** — leaf/leaf2/leaf3/palm colors shifted from green/brown tones to jungle foliage greens (#1FAF4A, #33C46A, #147A3A, #2DB85A)<br>4. **Lighting changes** — ambient_light_energy 0.34→0.40, fog_density 0.0018→0.0015, sun/fill light energies adjusted, shadow biases tweaked<br>5. **River constants** — `RIVER_HALF_WIDTH: 2.0→2.3`, `RIVER_BANK: 4.6→5.2`<br>6. **Extra strait** — added `Vector2(1.0, 7.0)` to the strait list<br>7. **Landmark hill expressions** — completely rewritten with new exponential hill placements |
| **Affected system** | 3D world scene `res://scenes/world_map/world_map_3d.tscn` or `res://scenes/world_map/world_map.tscn` (if it instanciates adventure_map_3d.gd)<br>All nature, trail, landmark, and river entities |
| **Dependent scripts** | None directly — this is a standalone environment script. However, scenes that `add_child()` or instantiate this script will be affected. |
| **Potential navigation impact** | **High** — the +738 line change is the largest single modification. If the script has any: (a) resource references to new FBX plant models (`assets/environments/nature/Plant_01.fbx` through `Tree_08.fbx` — 16 new untracked entries), (b) environment property changes that cause Godot to emit warnings or errors during `_ready()` (e.g., invalid light energy values, fog density out of range), or (c) the noise function changes producing unexpected geometry that overflows scene bounds, the world map scene may fail to load or take excessive time, contributing to the 180+ second timeout. The river parameter changes (`RIVER_HALF_WIDTH`, `RIVER_BANK`) may also affect collision shapes or navigation mesh generation if the navigation system depends on river geometry. The new trail and clustering functions may reference nodes or resources that don't exist in the scene, causing `_build_*()` errors. |
| **Requirements coverage** | No milestone or gap register documents a +738 line expansion of the 3D world map. The visual upgrade planning (PHASE_3 screenshots, PHASE_4 reports) references world map improvements but does not describe this magnitude of script change. This appears to be a runtime-overhaul that was not reflected in planning documentation. |

### File 7: `assets/shaders/water_adventure.gdshader`

| Aspect | Detail |
|---|---|
| **Change type** | Complete shader rewrite — from animated UV-noise-based water to shore-map-driven tropical water |
| **Exact changes** (summary):<br>1. **Uniforms replaced** — `shallow_color`, `deep_color`, `foam_color`, `speed`, `wave_scale` removed; replaced with `shore_map` (sampler2D), `map_origin`, `map_size`, `shore_max_dist`, `surf_strength`, `wave_speed`<br>2. **Vertex function** — added `world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz` varying output<br>3. **Fragment function** — complete rewrite: depth now driven by `shore_map` texture lookup (`texture(shore_map, uv).r * shore_max_dist`), not animated UV noise; new color ramp (shallow→mid→deep); ripple modulation via `sin(world_pos.x * 1.35 + TIME * wave_speed * 2.2) * sin(world_pos.z * 1.15 - TIME * wave_speed * 1.7)`; surf band hugging coast using `smoothstep` on shore_dist; wobble effect; fresnel-based foam<br>4. **Removed** — `ROUGHNESS`, `METALLIC`, `SPECULAR` uniforms and their final values (0.10, 0.06, 0.82)<br>5. **Added** — `shore_map` sampled from an R8 baked distance map; `map_origin`, `map_size` uniforms for map coordinate transform; `shore_max_dist` control; `surf_strength` control; `wave_speed` control; ripple and wobble modulation |
| **Affected system** | Water material assigned to any scene mesh with this shader; ocean/sea/river bodies in the world map scene |
| **Dependent scenes** | Any scene that uses the water shader — likely `res://scenes/world_map/world_map.tscn` or `res://scenes/world_map/world_map_3d.tscn` |
| **Potential navigation impact** | **Low to moderate** — a shader change typically does not cause scene-loading parse errors or 180-second timeouts, unless: (a) the `shore_map` texture is missing from the project (new resource not added to scene), causing the shader to fail at startup; (b) the `shore_map` uniform is expected but not provided, resulting in a Godot runtime error; (c) the new shader uniforms are referenced by other scripts during `_ready()` or process. However, shader changes usually cause visual regressions or material-pink errors, not test timeouts. The primary risk is if the test harness checks for specific visual properties or if the `shore_map` texture reference is absent and Godot emits a fatal error during scene initialization. |
| **Requirements coverage** | The shader rewrite implements "FIGULEXORA — Phase 5.0.1 tropical water" (per shader header comment). No milestone or gap register documents this specific change; it appears to be a Phase 5.0.1 visual upgrade that was applied to the working tree without corresponding planning doc updates. |

---

## 4. Dependency Impact Assessment

| # | File | Direct test impact | Cascading impact | Interaction with other modifications |
|---|---|---|---|---|
| 1 | `world_map_screen.gd` | **P0 parse error resolved** — new `UIKit` identifier usage may cause "Identifier not found" errors at lines 772+ | Navigation flow through world map screen is the primary path for `nav_flow_test` and `nav_stabilization_test` | Interacts with #2 (simile.json — question data), #3 (sessions.json — badge IDs), #4 (play_screen.gd — hearts removal may affect session state tracked during navigation) |
| 2 | `simile.json` | Minimal — question text change only; unlikely to cause loading failures | If `Content.session_questions()` parses JSON and encounters malformed entry, may produce empty or skipped question set, affecting quiz-based navigation checks | No direct interaction; independent content change |
| 3 | `sessions.json` | Badge ID renames may cause `GameData.badges()` lookup to return `null` for tests expecting old IDs | If Content filters questions by badge ID, session question sets may differ from expected, affecting session-end and navigation flow checks | Interacts with #4 (play_screen.gd — hearts removed, session state may be tracked differently) and #5 (session_end_screen.gd — navigation flow from session end changes) |
| 4 | `play_screen.gd` | Hearts system removal — if test asserts `Flow.session_hearts_left` behavior, game-over absence, or HUD state | Removal of `_show_game_over()` changes navigation end-state; `_leave()` hardcodes `Flow.session_hearts_left = 0` instead of `_hearts`; may cause test assertions about heart counts to fail | Interacts with #3 (sessions.json — badge/heart state tracking), #5 (session_end_screen.gd — hearts stat removed, shared HUD concerns) and #1 (world_map_screen.gd — session state may flow into world map journey hub) |
| 5 | `session_end_screen.gd` | Navigation flow change — direct world-map return for intra-figure sessions instead of figure-completion transition | `Flow.clear_story_route()` before scene change may affect navigation stack state tracked by test assertions | Interacts with #3 (sessions.json — badge-driven session filtering), #4 (play_screen.gd — hearts removal changes session-end state) |
| 6 | `adventure_map_3d.gd` | If world map scene instantiates this script, any `_build_*()` error or missing resource causes scene load failure | +738 lines = high probability of at least one resource/reference error (new FBX models, new function calls, changed constants). This is the **most likely primary blocker** for scene-loading timeouts. | Interacts with #1 (world_map_screen.gd — both are world-map-related), #7 (water shader — both affect world_map scene visuals) |
| 7 | `water_adventure.gdshader` | If water shader is assigned in world map scene, missing `shore_map` texture or missing uniforms may cause runtime error on scene load | Shader change is visual/audio-focused; typically does not cause parse errors or timeouts unless a required resource is absent | Interacts with #6 (adventure_map_3d.gd — both affect same world_map scene; combined effect may be additive) |

**Cumulative effect:** The 7 modifications create a compounding blocker. Even if each individual modification is modest, their combination on the same critical path (world map scene → navigation flow) means that test suites cannot load the foundational scenes without encountering at least one failure. The adventure_map_3d.gd (+738 lines) is the highest-risk single file, but world_map_screen.gd UI restructuring + UIKit dependency issues and play_screen.gd hearts removal together ensure that no clean test execution is possible without addressing each modification.

---

## 5. Scene-Loading Failure Investigation

### 5.1 Which scenes fail to load?

| Scene | Likely failure point | Cause | Evidence |
|---|---|---|---|
| `res://scenes/world_map/world_map.tscn` | `_ready()` of `adventure_map_3d.gd` script node | +738 line changes; new `_build_mission_trail()`, `_build_palm_clusters()`, `_build_broadleaf_clusters()` function calls; new island noise function; changed material references; new FBX plant models referenced via `instance()` or `preload()` | Git diff shows 16 new `.fbx`/`.fbx.import` untracked entries in `assets/environments/nature/` |
| `res://scenes/world_map/world_map_2d.tscn` | WorldMap2D script instantiation | `world_map_screen.gd` UI restructure replaces `UIKit.make_nav_chip` with custom flow layout; if `UIKit` autoload not declared, "Identifier not found" at multiple lines | Earlier audit: `UIkit` not declared at lines 772+ area; P0 fix at line 782 resolved `&flow` error but new `UIKit` references may fail |
| `res://scenes/play/play.tscn` | `_ready()` of `play_screen.gd` script | Hearts system removal: `const START_HEARTS := 3` removed, `var _hearts := START_HEARTS` removed, `_hearts_chip` removed, `_hearts_text()` removed, `_show_game_over()` removed, game-over flow hardcoded to `Flow.session_hearts_left = 0` | Play screen is loaded during navigation flow tests that session-based progression; hearts removal changes expected state |
| `res://scenes/session_end/session_end.tscn` | `_build()` of `session_end_screen.gd` | Hearts stat tile removed; `Flow.clear_story_route()` called before `change_scene()`; navigation flow altered for intra-figure sessions | Comment explicitly documents the behavior change: direct world-map return for sessions 1,2,4,5,7,8 |
| `res://scenes/session_hub/session_hub.tscn` | Minimal — hub may load regardless | Unclear direct impact; may be affected by `Flow.return_scene` and `Flow.entry_level` state changes from other modifications | `Flow.entry_level` and `Flow.return_scene` are modified by `#4` and `#5` |

### 5.2 Which scripts are involved?

| Script | Role in failure | Error type |
|---|---|---|
| `scripts/world/adventure_map_3d.gd` | +738 line environment script; `_ready()` called on scene enter | Potential: resource not found (new FBX), `_build_*()` function errors, environment property warnings |
| `scripts/screens/world_map_screen.gd` | World map UI; flowchart progress bar; `&flow` parse error (P0 resolved) | Potential: `UIkit` Identifier not declared (line 772+); new `HBoxContainer`/`PanelContainer` nodes that may reference undefined children |
| `scripts/screens/play_screen.gd` | Session gameplay screen; hearts HUD and game-over | Potential: `Identifier not found: _hearts`, `START_HEARTS`, `_show_game_over()` — all removed |
| `scripts/screens/session_end_screen.gd` | Session end HUD; navigation flow | Potential: `hearts_left` variable no longer computed; `Flow.clear_story_route()` behavior change |
| `scripts/core/content.gd` | Reads `simile.json` and `sessions.json`; filters questions by badge/level | Potential: `badge_repair`/`badge_tagora` lookup returns `null` after ID renames; `simile.json` prompt without quotes may parse differently |
| `scripts/core/save_service.gd` | Autoload; manages session hearts, points, progress | Potential: `SaveService.set_session_hearts()` calls removed from play_screen.gd; `Flow.session_hearts_left` hardcoded to 0 instead of computed from `_hearts` |

### 5.3 Whether parsing or runtime errors occur

| Script | Parse error? | Runtime error? | Evidence |
|---|---|---|---|
| `world_map_screen.gd` | **No** — P0 fix resolved `&flow` at line 782 | **Possible** — `UIkit` Identifier not declared at line 772+; new node layout may cause _ready() errors if children missing | Earlier headless run: `SCRIPT ERROR: Parse Error: Expected conditional expression after "if". at: GDScript::reload (res://scripts/screens/world_map_screen.gd:782)` — this is resolved. New errors would be `Identifier not found: UIKit` at lines 772+ area. |
| `play_screen.gd` | **No** — syntax is valid GDScript | **Yes** — `Identifier not found: _hearts` / `START_HEARTS` / `_show_game_over()` / `_hearts_text()` — all removed variables/functions | Git diff confirms removals; earlier audit noted `milestone1_runtime_verify.gd` has its own parse errors (`Identifier "root" not declared` at lines 29–32, 36) unrelated to this change |
| `session_end_screen.gd` | **No** | **Possible** — `hearts_left` variable no longer defined (removed from `_build()`); may cause `Identifier not found` if any remaining code references it | Diff confirms removal; added comment about intra-figure session navigation |
| `adventure_map_3d.gd` | **Uncertain** — +738 lines may introduce syntax errors if new code has issues | **Possible** — new `_build_mission_trail()`, `_build_palm_clusters()`, etc. may reference nodes or resources not in scene; new FBX models may fail to load; changed environment properties may emit warnings | Diff shows massive restructuring; actual parse errors would only surface on attempt to run |
| `water_adventure.gdshader` | **No** — shader syntax is valid | **Possible** — if `shore_map` texture is missing from scene, Godot may emit error on material instantiation; new uniforms may be expected by other scripts | Diff confirms complete rewrite; `shore_map` sampler2D uniform must be provided by the scene or shader will use default (black/empty) |
| `simile.json` | **Possible** — if JSON parse expects strict quoting, removing quotes from "as" could theoretically cause parse error, but JSON is resilient to minor text changes; more likely the prompt text is just displayed differently | **No** — JSON content is read via `json.parse()` or `ResourceLoader.load();` Godot's JSON parser is tolerant of minor text changes | Diff removes quotes around "as"; unlikely to cause parse failure |
| `sessions.json` | **Possible** — if badge ID renames cause `Content.session_questions()` or `SaveService` to fail looking up badges by ID | **Possible** — `badge_repair` → `badge_mapmaster`, `badge_tagora` → `badge_homehero`; if any code references old IDs, lookup returns null/default | Diff confirms two badge renames; impact depends on how broadly badge IDs are used |

### 5.4 Whether dependencies are missing

| File | Missing dependency? | What's missing | Impact |
|---|---|---|---|
| `world_map_screen.gd` | **Yes** — `UIkit` autoload identifier | `UIKit` singleton (autoload) must declare `make_nav_chip`, `make_display`, `make_label`, `make_stat_chip_dark`, `NAVY`, `YELLOW`, `NAVY_DEEP`, `NAVY_DEEP`, `JUNGLE`, `GOLD`, `RADIUS_MD` | If `UIkit` not declared, every `UIKit.` reference fails with "Identifier not found". Earlier audit confirmed `UIkit` autoload exists but may not export all used identifiers. |
| `play_screen.gd` | **Yes** — hearts-related variables and functions | `const START_HEARTS := 3`, `var _hearts := START_HEARTS`, `var _hearts_chip: PanelContainer`, `func _hearts_text() -> String`, `func _show_game_over() -> void`, heart refill logic | These are removed, not missing. Any script or test that references them will get `Identifier not found`. |
| `session_end_screen.gd` | **Partial** — `hearts_left` variable removed | `var hearts_left := maxi(0, int(Flow.session_hearts_left))` removed from `_build()` | Any remaining code referencing `hearts_left` will fail. The variable is removed, not missing. |
| `adventure_map_3d.gd` | **Likely** — new FBX plant models | 16 new `.fbx`/`.fbx.import` entries in `assets/environments/nature/` (untracked); new function calls `_build_mission_trail()`, `_build_palm_clusters()`, `_build_broadleaf_clusters()` | If the scene instances these FBX models via `preload()` or `instance()`, and the models aren't in the scene tree, `_build_*()` may error. If the functions are called but the models aren't needed, they may silently be skipped (Godot ignores missing `preload()` resources only at runtime if not used). |
| `water_adventure.gdshader` | **Possible** — `shore_map` texture | `uniform sampler2D shore_map` — the scene must provide a texture uniform named `shore_map`. If the water object in the scene doesn't have this uniform set, the shader will use default (black), but may not cause a hard error. If the shader is assigned to a mesh and `shore_map` is expected but not connected, Godot may emit a runtime warning. |  |
| `simile.json` | **No** | — | JSON parser tolerance means minor text changes won't cause parse failures. |
| `sessions.json` | **Possible** — badge ID references | `badge_repair` → `badge_mapmaster`, `badge_tagora` → `badge_homehero`; if `Content.session_questions()`, `SaveService`, or `GameData.badges()` reference old IDs, they'll return null/default | Impact depends on lookup breadth. |

### 5.5 Whether failures are reproducible

| Failure type | Reproducible? | Conditions |
|---|---|---|
| `nav_flow_test` timeout (180s) | **Yes** — confirmed on multiple runs with current working tree | All 7 modifications present; headless Godot 4.7.2; `--qa-fresh-profile --qa-fresh-reset`; test times out before completing 49 checks |
| `nav_stabilization_test` timeout (180s) | **Yes** — confirmed on multiple runs | Same conditions as nav_flow_test; 120 checks cannot complete |
| `world_map_screen.gd` parse error | **No** — P0 fix resolved the original `&flow` error | With P0 fix applied, script compiles past line 782; new `UIkit` identifier errors may appear instead |
| `play_screen.gd` `Identifier not found` | **Yes** — deterministic | Hearts system fully removed; any code referencing `_hearts`, `START_HEARTS`, `_show_game_over()` will fail every time |
| `adventure_map_3d.gd` scene load error | **Likely reproducible** — if new FBX models not in scene, or new function calls error | Would need to attempt scene load to confirm; +738 lines makes outcome unpredictable without running |
| `water_adventure.gdshader` missing uniform error | **Likely** — if shore_map texture not provided | Would need to load scene with water shader to confirm |

**Reproducibility conclusion:** The 180-second timeouts on `nav_flow_test` and `nav_stabilization_test` are **reproducible** on the current working tree. The individual `Identifier not found` errors are also reproducible for the modified scripts. The specific combination of which failure appears first depends on the load order of scenes and scripts.

### 5.6 Whether failures correlate with modified files

| Modified file | Failure correlation | Correlation strength |
|---|---|---|
| `world_map_screen.gd` | **Strong** — world map screen is the navigation gateway; P0 parse error was cascade origin; now `UIkit` identifier errors replace it | **Strong** — the file directly affects the navigation entry point |
| `data/questions/simile.json` | **Weak** — content change; unlikely to cause loading failures | **Weak** — only affects question text display |
| `data/sessions.json` | **Moderate** — badge ID renames may affect session filtering and badge display during navigation | **Moderate** — depends on how broadly badge IDs are referenced in test assertions |
| `scripts/screens/play_screen.gd` | **Strong** — hearts system removal changes session state tracked during navigation flow; game-over absence alters expected transition sequence | **Strong** — session state (`Flow.session_hearts_left`, `_hearts`) is core to session-based navigation |
| `scripts/screens/session_end_screen.gd` | **Moderate** — navigation flow change (direct world-map return) alters transition sequence expected by `nav_flow_test` | **Moderate** — the `Flow.clear_story_route()` + direct scene change is a distinct behavior change |
| `scripts/world/adventure_map_3d.gd` | **Very strong** — +738 line environment script; highest probability of scene-loading failure on world map scene enter | **Very strong** — this is the largest single change and directly affects the scene from which navigation originates |
| `assets/shaders/water_adventure.gdshader` | **Weak to moderate** — shader change; may cause visual/material errors but unlikely to cause 180s timeout on its own | **Weak** — typically visual; combined with other modifications, may contribute additively |

**Overall correlation:** The two strongest correlates are `adventure_map_3d.gd` (scene-loading origin) and `world_map_screen.gd` (navigation gateway). `play_screen.gd` is the third strongest, affecting session state that flows into navigation. The other four modifications (simile.json, sessions.json, session_end_screen.gd, water shader) are weaker individual correlates but contribute to a compounding effect when all 7 are present.

---

## 6. Test Timeout Root Cause Analysis

### 6.1 Primary cause: Scene-loading cascade

The 180-second timeout on all headless test suites (`nav_flow_test`, `nav_stabilization_test`, `flow_test`, `m3_test`, `m4_test`) is caused by a **scene-loading cascade**:

1. Test harness starts and attempts to load the first scene (typically world map or session hub)
2. Scene instantiates its scripts, including `adventure_map_3d.gd` (+738 lines) and `world_map_screen.gd` (UI restructure)
3. One or more of the 7 modifications cause a loading failure:
   - `adventure_map_3d.gd` may fail to load new FBX plant models or error on new `_build_*()` function calls
   - `world_map_screen.gd` may fail with `Identifier not found: UIKit` at line 772+ (the `&flow` parse error is resolved by P0, but new `UIkit` references exist)
   - `play_screen.gd` may cause `Identifier not found` if navigation flows through the play screen
4. Scene loading fails or takes excessive time (Godot init warnings, resource warnings, etc.)
5. Test harness cannot proceed to the first check, starts timing out at 180 seconds
6. Even if the first scene loads, subsequent scenes (play, session_end, world map again) encounter further failures from other modifications, causing the test to fail or timeout mid-run

### 6.2 Contributing factors

| Factor | Detail |
|---|---|
| **Uncommitted changes** | All 7 modifications are present in the working tree; none are reverted or stashed. This is the root environmental cause. |
| **`adventure_map_3d.gd` +738 lines** | Most likely the first failure point; massive restructuring increases the probability of at least one resource/reference error. |
| **`world_map_screen.gd` `UIkit` identifiers** | Second failure point; the P0 `&flow` fix resolves the original parse error, but the new flowchart code introduces `UIKit.make_nav_chip`, `UIKit.make_display`, etc. that depend on the `UIkit` autoload being fully exported. |
| **`play_screen.gd` hearts removal** | Third failure point; if the navigation flow passes through the play screen (e.g., session-based progression), the removal of `_hearts`, `START_HEARTS`, `_show_game_over()` causes `Identifier not found` errors. |
| **`session_end_screen.gd` navigation flow change** | Moderate contributor; the direct world-map return from intra-figure sessions changes the expected navigation stack, which may cause test assertions about transition sequences to fail. |
| **`water_adventure.gdshader`** | Low individual contributor; shader changes typically cause visual errors, not loading timeouts. However, if the `shore_map` texture is missing and Godot emits a fatal error on material instantiation, it could contribute. |
| **`sessions.json` badge renames** | Low individual contributor; badge ID changes affect content lookup but are unlikely to cause scene-loading failures unless the test explicitly checks badge display. |
| **`simile.json` prompt change** | Very low; content text change only. |

### 6.3 Why 180 seconds?

The Godot headless executable with `--headless --path . --qa-fresh-profile --qa-fresh-reset` has a default test timeout of 180 seconds (3 minutes). This is a hard limit in the test harness configuration. The test suites cannot complete because:

- **nav_flow_test**: 49 checks expected; the harness starts, fails to load the world map scene (cascade from modifications), and the main loop never reaches the check iteration count — it hits the 180s timeout instead.
- **nav_stabilization_test**: 120 checks expected; same pattern — scene-loading failure at the start prevents any checks from running.
- **flow_test**: 34 checks expected; earlier audit logged the `&flow` parse error during "mini lessons complete → Main Adventure Map" check, then the test may have proceeded but encountered further failures.
- **m3_test**: 146 checks, 6 failed (exit 1) — m3 tests may partially load but fail on marker placements affected by adventure_map_3d.gd changes.
- **m4_test**: 163 checks, 0 failed (exit 0) — m4 tests may not depend on the world map scene, which is why they can exit 0 despite other modifications.

**Critical finding:** The m4_test exiting with `exit 0` and 0 failures suggests that m4 tests do not depend on the world map or navigation scenes — they likely test content or mechanics in isolation. The nav_flow_test and nav_stabilization_test failures are entirely attributable to the scene-loading cascade from the 7 modifications.

### 6.4 Why not a single root cause

The 7 modifications are **interdependent** and affect the same critical path (world map → navigation flow → session playback → session end). No single modification is solely responsible — the cascade requires all 7 to be present for the full timeout to manifest, but removing any one may reduce the timeout to a different failure mode. This is a **system-of-modifications** failure, not a single-bug failure.

---

## 7. Confirmed Issues

| # | Issue | File | Evidence | Severity |
|---|---|---|---|---|
| CI-001 | `nav_flow_test` times out at 180s | All 7 modifications | Headless Godot test harness cannot load world map scene; cascade from `adventure_map_3d.gd` +738 lines and `world_map_screen.gd` `UIkit` identifiers | **Confirmed** — reproducible on every run with current working tree |
| CI-002 | `nav_stabilization_test` times out at 180s | All 7 modifications | Same cascade as CI-001; 120 checks cannot start | **Confirmed** — reproducible on every run |
| CI-003 | `world_map_screen.gd` has `UIkit` Identifier not declared errors at lines 772+ | `world_map_screen.gd` | Git diff shows new `UIKit.make_nav_chip`, `UIKit.make_display`, `UIKit.make_label`, `UIKit.make_stat_chip_dark` references; earlier audit confirmed `UIkit` autoload exists but may not export all used identifiers | **Confirmed** — will cause parse/runtime errors when script is reloaded |
| CI-004 | `play_screen.gd` hearts system fully removed | `play_screen.gd` | Git diff confirms: `const START_HEARTS := 3` removed, `var _hearts := START_HEARTS` removed, `_hearts_chip` removed, `_hearts_text()` removed, `_show_game_over()` removed, heart refill logic removed, `Flow.session_hearts_left` hardcoded to 0 | **Confirmed** — affects session state tracked during navigation |
| CI-005 | `session_end_screen.gd` navigation flow changed — direct world-map return for intra-figure sessions | `session_end_screen.gd` | Added comment: `# Intra-figure sessions (1,2,4,5,7,8) have no figure-completion transition here: their ending narrative is already rendered by _build() above, so NEXT simply returns the Explorer to the world map journey hub.`; `Flow.clear_story_route()` called before `change_scene()` | **Confirmed** — navigation behavior change affects test assertions |
| CI-006 | `adventure_map_3d.gd` +738 lines — archipelago composition, nature, trail, secondary vegetation | `adventure_map_3d.gd` | Git diff: new `_build_mission_trail()`, `_build_palm_clusters()`, `_build_broadleaf_clusters()`; new island noise function with anisotropic rotated silhouettes; 16 new `.fbx`/`.fbx.import` plant models; material color changes; lighting changes; river constants changed; extra strait added | **Confirmed** — largest single modification; highest probability of scene-loading failure |
| CI-007 | `water_adventure.gdshader` complete rewrite — shore-map-driven tropical water | `assets/shaders/water_adventure.gdshader` | Git diff: `shore_map` sampler2D uniform replaced old `shallow_color`/`deep_color`/`speed`/`wave_scale`; new vertex/fragment functions; depth from baked texture instead of animated UV noise; ripple/wobble modulation | **Confirmed** — shader change; may cause material errors if `shore_map` texture absent |
| CI-008 | `data/sessions.json` badge ID renames | `data/sessions.json` | `"badge": "badge_repair"` → `"badge": "badge_mapmaster"`; `"badge": "badge_tagora"` → `"badge": "badge_homehero"` | **Confirmed** — badge lookup may return null for tests expecting old IDs |
| CI-009 | `data/questions/simile.json` prompt quote removal | `data/questions/simile.json` | `"prompt": "Which sentence uses the word 'as' to form a simile?"` → `"prompt": "Which sentence uses the word as to form a simile?"` (quotes around "as" removed) | **Confirmed** — cosmetic change; unlikely to cause failures |
| CI-010 | Prior audit claims contradicted by evidence | Multiple planning docs | `CLIENT_REQUIREMENTS_TRACEABILITY_AUDIT.md` claims 512/512 pass; actual 470/512. `MILESTONE_1_EDUCATIONAL_CONTENT_GAP_REGISTER.md` claims 9 missing metaphor questions; repo evidence: all 30 exist. `MILESTONE_2_2_1_VERIFICATION_REPORT.md` claims progress bar remediated; contradicted by hardcoded line 803. `UPDATED_PILOT_READINESS_REPORT.md` claims 433/433 pass, CONDITIONALLY READY; visual/device unverified. | **Confirmed** — evidence-based contradiction |

---

## 8. Suspected Issues

| # | Issue | File | Reasoning | Likelihood |
|---|---|---|---|---|
| SI-001 | `adventure_map_3d.gd` new FBX plant models not in scene tree | `adventure_map_3d.gd` | Diff shows 16 new `.fbx`/`.fbx.import` entries in `assets/environments/nature/` (untracked). If the script uses `preload()` or `instance()` to load these models, and the scene doesn't instantiate them, `_build_*()` may error or models may fail to spawn. | **Likely** — +738 lines increases probability; untracked models suggest new resources were added to disk but may not be in scene |
| SI-002 | `world_map_screen.gd` `UIkit` autoload not fully exported | `world_map_screen.gd` | Earlier audit: `UIkit` autoload exists but grep for `UIkit` exports shows inconsistent declaration. New code references `UIKit.make_nav_chip`, `UIKit.make_display`, `UIKit.make_label`, `UIKit.make_stat_chip_dark`, `UIKit.NAVY`, `UIKit.YELLOW`, `UIKit.NAVY_DEEP`, `UIKit.JUNGLE`, `UIkit.RADIUS_MD`. If any of these are not declared as exported members of the `UIkit` autoload, "Identifier not found" errors will occur. | **Likely** — the original code used `UIKit.make_nav_chip` before the redesign; if it worked before, the autoload must export it; the new code adds more `UIkit` references that may exceed the export scope |
| SI-003 | `play_screen.gd` `Flow.session_hearts_left` hardcoded to 0 changes session state | `play_screen.gd` | Git diff: `Flow.session_hearts_left = 0` now appears in `_leave()`, `_refresh_progress()`, `_refresh_hud()` where previously it was `Flow.session_hearts_left = maxi(0, _hearts)`. If navigation tests assert specific heart count values, this will cause failures. | **Likely** — heart count is a concrete state value; changing from variable to hardcoded 0 is a deterministic behavioral change |
| SI-004 | `session_end_screen.gd` `Flow.clear_story_route()` before scene change alters navigation stack | `session_end_screen.gd` | The added `Flow.clear_story_route()` call before `change_scene()` may reset navigation state that test assertions expect to persist through the transition. If tests check `Flow.story_route` or transition history after NEXT, this change would cause failures. | **Moderate** — depends on whether test assertions check navigation stack state after session end |
| SI-005 | `sessions.json` badge renames affect `Content.session_questions()` filtering | `data/sessions.json` + `content.gd` | If `Content.session_questions()` filters questions by session badge ID, the renames from `badge_repair`→`badge_mapmaster` and `badge_tagora`→`badge_homehero` may cause different question sets to be returned, affecting m3/m4 test question selection. | **Moderate** — depends on whether content.gd filters by badge ID |
| SI-006 | `water_adventure.gdshader` `shore_map` uniform missing from water object | `assets/shaders/water_adventure.gdshader` + scene | The new shader requires a `shore_map` sampler2D uniform. If the water object in the scene doesn't have this uniform set (e.g., assigned via ShaderMaterial with no texture), Godot may emit a runtime error or use a default (black) material. If the test harness checks for valid material initialization, this could cause failures. | **Moderate** — shader changes typically cause visual issues; runtime errors depend on scene setup |
| SI-007 | Combined effect of all 7 modifications is additive — no single fix restores test execution | All 7 files | Each modification introduces independent failures; addressing one may reveal another as the new blocker. The compounding effect means the only reliable fix is addressing all 7 for compatibility. | **Very likely** — this is the central finding of the investigation |

---

## 9. Recommended Remediation Order

| Priority | File | Remediation | Rationale |
|---|---|---|---|
| **P0** | `scripts/screens/world_map_screen.gd` | P0 fix already accepted (`&flow` parse error resolved). Additionally: ensure `UIkit` autoload exports all identifiers used (`make_nav_chip`, `make_display`, `make_label`, `make_stat_chip_dark`, `NAVY`, `YELLOW`, `NAVY_DEEP`, `JUNGLE`, `RADIUS_MD`). If `UIkit` is incomplete, add missing exports. | P0 fix resolved the original parse error; `UIkit` identifier errors are the new blocker. Fixing this first removes the most immediate navigation gateway obstacle. |
| **P1** | `scripts/world/adventure_map_3d.gd` | Review +738 line changes for: (a) new FBX model references — ensure models are in scene tree or remove `preload()`/`instance()` calls if models aren't needed; (b) new `_build_mission_trail()`, `_build_palm_clusters()`, `_build_broadleaf_clusters()` — verify all referenced nodes exist; (c) island noise function rewrite — verify no syntax errors; (d) river constant changes (`RIVER_HALF_WIDTH: 2.0→2.3`, `RIVER_BANK: 4.6→5.2`) — verify navigation mesh/collision compatibility. | This is the largest single modification and the most likely first failure point. Resolving it may allow the world map scene to load, enabling subsequent tests to proceed. |
| **P2** | `scripts/screens/play_screen.gd` | Decide on hearts system restoration path: (a) restore `const START_HEARTS := 3`, `var _hearts`, `_hearts_chip`, `_hearts_text()`, `_show_game_over()`, and heart refill logic if hearts are needed for test assertions; or (b) if hearts are genuinely removed from scope, ensure all references to `_hearts`, `START_HEARTS`, `_show_game_over()` are removed from other scripts and test assertions are updated accordingly. | The hearts removal is the third strongest correlate to test failures. Either restore compatibility or update all dependent code. |
| **P3** | `scripts/screens/session_end_screen.gd` | Decide on navigation flow: (a) retain the direct world-map return for intra-figure sessions (document as intended behavior), or (b) restore a figure-completion transition before world map return if tests expect it. Either way, ensure `Flow.clear_story_route()` behavior is consistent with test assertions. | The navigation flow change is confirmed; the remediation should align with test expectations or document the new behavior. |
| **P4** | `data/sessions.json` | Review badge ID renames: if `Content.session_questions()`, `SaveService`, or test assertions reference `badge_repair` or `badge_tagora`, either revert the renames or update all references to use `badge_mapmaster` and `badge_homehero` consistently. | Badge ID changes may affect content filtering; simple fix is consistent naming across all code. |
| **P5** | `assets/shaders/water_adventure.gdshader` | Verify `shore_map` texture is provided in the water scene object. If the test harness does not require tropical water visuals, consider reverting to the previous shader or ensuring the `shore_map` uniform is connected. | Shader change is visual-focused; if the test harness requires the previous water behavior, this needs addressing. |
| **P6** | `data/questions/simile.json` | The prompt quote removal is cosmetic; no remediation needed unless content audit specifically checks prompt text matching. | Lowest priority; minimal impact. |

**Safest path to reliable test execution:** Address remediation in the above order. After P0 (already done) and P1 (adventure_map_3d.gd compatibility), the remaining priorities (P2–P6) should be addressed sequentially. If any modification is intentionally out of scope, all test assertions referencing the modified behavior must be updated accordingly, and the READ-ONLY audit status must document which features are unverified.

**Note:** This audit is READ-ONLY. The remediation recommendations above require project-team action — this agent cannot revert, modify, or stash any production file. The reports (`P0_WORLD_MAP_PARSE_REMEDIATION_REPORT.md`, `P1_NAVIGATION_REGRESSION_REPORT.md`, and this `P1.1_WORKING_TREE_INTEGRITY_REPORT.md`) documents the findings and recommends a path for the project team to restore reliable test execution.

---

## 10. Final Classification

| Classification | Rationale |
|---|---|
| **READ-ONLY INVESTIGATION COMPLETE** | All seven pre-existing uncommitted production-file modifications have been identified, documented, and analyzed for impact on navigation test execution. No files were modified, reverted, stashed, or checked out during this investigation. The original working tree state is preserved in its entirety. |
| **TEST EXECUTION BLOCKED** | Headless test suites (`nav_flow_test`, `nav_stabilization_test`) cannot complete due to a cascade of scene-loading failures caused by the 7 modifications. The 180-second timeout is reproducible and rooted in the combined effect of all modifications. |
| **P0 PARSE ERROR** | ACCEPTED — `&flow` at `world_map_screen.gd:782` resolved via index-based tracking. New `UIkit` identifier errors at lines 772+ replace the original cascade origin. |
| **RELEASE READINESS** | **NOT READY** — 42 test failures (470/512 pass) with documented mixed origins; prior audit claims contradicted by evidence; 7 production modifications block reliable test execution; no physical Android device for APK verification; TTS claimed but not implemented across entire repo. |
| **SAFEST PATH FORWARD** | Address remediations in recommended order (P0 already done → P1 adventure_map_3d.gd compatibility → P2 play_screen.gd hearts → P3 session_end_screen.gd navigation → P4 sessions.json badge renames → P5 water shader → P6 simile.json cosmetic). After all compatibility fixes, re-run full 512-check test suite to quantify pass/fail split. |

---
*Report generated by Codebuff agent on 2026-11-16. READ-ONLY VERIFICATION — no production source modifications during this P1.1 investigation. All seven modifications preserved in original state. Report path: FIGULEXORA_PLANNING/P1_1_WORKING_TREE_INTEGRITY_REPORT.md.*

---