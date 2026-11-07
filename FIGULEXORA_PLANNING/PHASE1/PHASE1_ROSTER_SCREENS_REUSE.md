# PHASE 1 — ROSTER, SCREEN REDESIGNS AND REUSE INVENTORY

Answers audit §D (D-01…D-05): eight-character roster support, portrait-specific screens, reusable component dependency inventory, obsolete files not to copy.

**Method:** direct inspection of `D:\TAGORA_dev` source (read-only) + file inventory scan. Nothing was modified.

---

## 1. Eight-character roster — CAN the existing architecture support it? ✅ YES
The survivor pipeline is fully data-driven:
```
GameData.characters()  →  data/characters.json  →  survivor_screen._build() renders one card per entry
save: SaveManager.set_survivor(id)  ·  name_screen shows GameData.character(selected_id)
```
`survivor_screen.gd` has **no hard-coded roster** — it iterates `GameData.characters()`, lays out in a single horizontal row with `SIZE_EXPAND_FILL`, portrait `TextureRect` (`EXPAND_IGNORE_SIZE`, keep-aspect) with per-entry `portrait` path, `color` accent, `role` and `description`.

**Work to ship the 8 PDF survivors:**
1. Add 5 entries to `characters.json` (or all 8, replacing the 3 roles — decision D-10). Proposed ids: `adrian, ruby, kai, aivan, dimple, flor, kate, marie`; name/color/role/description fields; Filipino names exactly as PDF prints them.
2. Produce **8 portrait illustrations** (512×512+ transparent PNG, consistent style) + **8 full-body** variants only if survivor/name screens demand them (current screens use portraits only; the `full` field is optional).
3. Group mode (`mode_screen → S_SURVIVOR {flow:"group"}`) uses the same screen; the roster is identical — no code change needed. Group bookkeeping stores *names* (`set_group_players(names: Array)`), so the PDF's multi-kid "GROUP" fantasy works as pass-and-play with names; if a true multi-avatar roster is wanted (pick 2–4 survivors per team), that is **new scope** 🔴 D-19.
4. Validation: screen fits 8 cards at 1920×1080 — arithmetic ✔ (8 × ~200 px cards + gaps ≈ 1680 px + margins fits; TAGORA_dev already centers a dynamic row).

**Caveat:** portrait art does not exist yet for any of the 8; TAGORA_dev ships 3 role portraits (explorer/scientist/medic SVG placeholders). Art production is Phase 5.

## 2. Screen-by-screen portrait→landscape redesign work

**Global facts (verified):** viewport 1080×1920; `canvas_items`+`expand`; all 7 backdrop SVGs are 1080×1920 portrait; every screen is code-built (anchors full-rect) but composed as vertical columns for portrait with tall minimum sizes (e.g., survivor card min-height 540 px; mode card 460 px).
**Consequence: every screen needs a Phase-2/5 landscape pass; none can ship as-is.** Effort classes:

| Class | Screens | Work needed |
|-------|---------|-------------|
| A — Full re-compose (information-dense) | progress (S08), bag (S09), how_to (S06), badges (S07), session hub (S27) | Two-column/zone layouts per report 9; scroll areas; no portrait stacks; font reflow |
| B — Re-flow horizontal | survivor SOLO/GROUP (S04/S05), mode (S03-equivalent), home (S02), settings (S03), story/YES (S10/S17), mini-lessons (S12–S15) | Split portrait-column compositions into left-art/right-content or center triptych landscape zones; re-center START/CTA; re-anchor bottom bars |
| C — Adapt spacing | learn/explore/practice/mission HUDs (S28–S34), completion/reward/name | Keep code layout; change margins, banner width, timer ring position, safe-area rules; verify 16:9/21:9 |
| D — Native landscape, art-led | world/map/3D screens (S16, S18, S20, S22, S24), endings (S25/S26), interstitials (S35) | New backdrops; 3D camera framing already landscape-friendly |
| E — Re-vector assets | ALL 7 backdrop SVGs (1080×1920 → 1920×1080 landscape art), icons | Phase 5 art work; nothing to "port" |

**Estimated redesign surface:** 21 screen scripts touched; 7 backdrops re-authored; ~40 icon/element tweaks; plus HUD timer ring. No screen logic beyond layout may change semantics without approval.

## 3. Reusable component dependency inventory (copy-vs-rebuild matrix)

Source sizes measured 2026-11-07. "Reuse" = copy to FIGULEXORA with rename/adaptation; "Rebuild" = new.

### 3.1 Autoload managers — REUSE ✅
| Component | File | Size | Reuse notes |
|-----------|------|------|-------------|
| SaveManager | scripts/managers/save_manager.gd | (large; ≥500 lines with migration) | rename save file → `figulexora.cfg`; keep v2 schema + backup-then-migrate |
| ProgressManager | scripts/managers/progress_manager.gd | — | unchanged semantics (30/30/30/5) |
| QuestionManager | scripts/managers/question_manager.gd | — | keep contract; add timer-honesty hooks |
| AudioManager | scripts/managers/audio_manager.gd | — | unchanged |
| NarrationManager | scripts/managers/narration_manager.gd | — | unchanged; device QA needed |
| GameManager | scripts/managers/game_manager.gd | — | add `open_session_complete()` route |
| WorldDirector | scripts/world/world_director.gd | — | unchanged |
**Dependency closure:** GameManager ← ProgressManager, SaveManager; QuestionManager ← GameData, ProgressManager; WorldDirector ← ProgressManager, MapLayout, biomes. (Verified by reading autoload registration in `project.godot`.)

### 3.2 UI framework — REUSE ✅ (with renames)
| Component | Role | Reuse |
|-----------|------|-------|
| tagora_screen.gd → `figulexora_screen.gd` | base Control, banner/backdrop/scrim/margin helpers | rename + extend (safe-area, landscape helpers) |
| ui_theme.gd / palette.gd | fonts, colors, variations | extend tokens (report PHASE1-09) |
| wood_button.gd, answer_button.gd, top_bar.gd, quiz_panel.gd, segment_tabs.gd, progress_row.gd, badge_card.gd, item_card.gd, mission_node.gd, settings_row.gd | shared components | reuse; verify anchor/scale under landscape |
| main_bootstrap.gd | boot splash/main scene root | reuse |

### 3.3 Data layer — REUSE ✅ (copy, tag `source`)
`game_data.gd`, all `data/*.json` per PHASE1-02 §7 — verified present (95 questions; 10 sessions incl. endings; missions; badges; items; lessons; story; characters (needs 8); world/*.json).

### 3.4 World / 3D — REUSE ✅ (highest-value carry-over)
`world_director`, `camera_rig`, `terrain_builder/field/skin`, `water_builder`, `flora_mesh`, `prop_builder`, `scatter_builder`, `world_atmosphere`, `world_textures`, `biome/{biome,jungle_biome,river_biome,repair_biome,summit_biome}.gd`, `map/{adventure_map,map_layout,map_camera,map_road,trail_gate,trail_water,level_marker,map_backdrop}.gd`, `player/{explorer_rig,player_character,world_input_overlay}.gd`.
**Risk:** all backdrop SVGs portrait (rebuild); 3D content adapts to landscape camera naturally but needs framing pass.

### 3.5 Tools / tests — SELECTIVE reuse
| Reusable | Obsolete / DO NOT copy |
|----------|------------------------|
| `tools/compile_check_scene.{gd,tscn}`, `reliability_test.*`, `boot_test.*`, `session_flow_test.*`, `save_guard.gd` | `tools/flow_test.*` (old 4-mission/40-MCQ model — stale), `tools/check_scripts.gd` (superseded by compile_check_scene), `tools/compile_check.gd` (non-scene variant that falsely reports autoload identifiers missing — do not use), `tools/board_probe.gd`, `noise_probe.gd`, `terrain_probe.gd`, `trail_probe.gd`, `ground_profile.*`, `world_preview.*`, `map_shot.*`, `world_shot.ps1`, `check.ps1`, `trail_check.ps1`, `make_scenes.ps1`, `run_test.ps1`, `check_palette.py`, `adventure_map_test.*`, `map_test.*`, `smoke_3d.*` — exploratory probes, not regression suites |
| — | `tools/generate_placeholder_art.py`, `generate_sfx.py` (placeholder generators — not for production assets), `tools/tagora_test_save.cfg` (**contains a real-ish test profile — NEVER copy; FIGULEXORA tests use isolated temp saves via save_guard**) |
| `tools/compile_check.gd.uid` etc. | all `.uid` files (regenerate) |
| — | **entire `build/` directory** (backup snapshots of previous migration passes — historical only), boot_run*.log, godot_editor*.log, reliability_run*.log, session_flow_run*.log, compile_check*.log, godot_final.log, main_headless*.log, map.png + map.png.import (source screenshot, superseded by art phase) |

### 3.6 Assets — REBUILD (placeholders only)
All 104 asset files (357,698 bytes) are large-quality placeholders: 7 portrait backdrops, 12 character SVGs (3 roles), 38 icons, 16 items, 10 badge art, 12 audio, 2 ui. **None meets the Phase-5 Y2K art bar.** Reuse only as stubs during Phases 1–4; replace by Phase 5 gate.

## 4. Answers to audit §D checklist
| Item | Answer | Where |
|------|--------|-------|
| 8-character roster feasibility | ✅ Feasible; data-driven; needs 8 portraits + 5 JSON entries | §1 |
| Portrait-specific screens + landscape work | ✅ Catalogued: all 21 screens (classes A–E) + 7 backdrops + HUD | §2 |
| Reusable dependency inventory | ✅ §3.1–§3.6 | §3 |
| Obsolete tests/scripts not to copy | ✅ §3.5 explicit exclude list | §3.5 |
| Exact session timer rules vs DOCX | ✅ Verified in PHASE1-02 §4 | — |
| All content inconsistencies | ✅ Catalog of 20 (C-1…C-20) in PHASE1-02 §10 | — |
| 95 questions source-to-data plan | ✅ Executed preliminary check: 71 OK, 24 flags all explained; full gate plan defined | PHASE1-02 §5–6 |
| 10 session-ending messages confirmed | ✅ All 10 present + verbatim compared; wiring gap confirmed | PHASE1-02 §8 |
| Requirements vs mockups separated | ✅ PHASE1-02 §9 | — |
