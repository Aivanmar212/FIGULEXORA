# FIGULEXORA — Complete Game-Wide UI/UX Transformation
## Phase A — Complete UI/UX Audit (before screenshots) · 19 November 2026

**Reference:** client Y2K "Great Language Adventure" reference (`VISUAL_UPGRADE/world_map_refs/target_reference.png`).
**Method:** static audit of all 30 screen scripts + shared UI toolkit (`scripts/ui/ui_kit.gd`, 2,156 lines) + character system + assets; **32 before-screen captures** in `before/` (all captured on the isolated QA profile; production save untouched).
**Before capture command:** `Godot --path . res://tools/shot_runner.tscn -- --qa-fresh-profile --capture-uxaudit-before`

---

## 1. How the app looks today

| Screen | File | What it is now |
|---|---|---|
| Intro / Splash | `scripts/screens/splash_screen.gd` | Portrait phone canvas, deep-blue gradient + washed-out **3D FBX character**; 3-dot loader; flat "tap to begin". Looks broken — the 3D face renders blank-white and the FBX materials have no light setup. |
| Welcome | `welcome_screen.gd` | Split layout; glass "START ADVENTURE"; 3D hero (also pale) + speech pill; topic tiles. Structure is good; art is flat Y2K gradients, not illustrated. Illustrated-world-map style not carried through. |
| Home | `home_screen.gd` | Blue sky SVG bg + pale 3D hero; SOLO/GROUP white cards; yellow candy CONTINUE; 4 icon-chip dock. Best single screen in the app, but still web-blue and washed-out hero. |
| World Map | `world_map_illustrated.gd` (active) | Illustrated station (this week's work) — the only screen that already matches the reference. Nav chips are 13–14 px, HOME landmark shows template copy `(SUBSCRIBE)`. |
| Survivor (character selection) | `survivor_screen.gd` | White grid of cards; 3D podium preview (pale FBX); portrait SVGs in cards. |
| Name | `name_screen.gd` | Literal web signup form: placeholder, validation, red inline error. |
| How to Play | `how_to_screen.gd` | Numbered wiki article. Invisible white-on-white tagline. |
| Settings | `settings_screen.gd` | iOS-style grouped list; 16 px footer "Settings save automatically…"; THEME toggle is a **dead no-op** (`hot_style` stored, never consumed). |
| Progress | `progress_screen.gd` | Analytics report rows + "ANSWER SCALE" raw spreadsheet. |
| Badges | `badges_screen.gd` | Achievement-card grid storefront. |
| Bag | `bag_screen.gd` | Inventory list rows. |
| Lessons | `lessons_screen.gd` | Paginated e-learning reader (kicker → example → REMEMBER); hidden SVG loaded unnecessarily. |
| Learn | `learn_screen.gd` | **Unreadable** white-on-white "YOUR BRIEFING" sidebar (16px α.55); doc-style sidebar. |
| Explore | `explore_screen.gd` | Mixed candy and raw flat buttons ( inconsistent), worksheet UX. |
| Play (quiz) | `play_screen.gd` | Classroom quiz chrome: "SESSION PROGRESS", tip rail, points ticker; alphabet lettered choices. |
| Session Hub | `session_hub_screen.gd` | 4 checkbox cards with "OPEN BRIEFING" CTAs; dock plank buttons 80 px (< 88 px touch target). |
| Simulate | `simulate_screen.gd` | Practice quiz with rebinding fragility. |
| Session End | `session_end_screen.gd` | Score report card; tile captions 14 px. |
| Mastery | `mastery_screen.gd` | Ops-console "%d / 5 MAP PIECES REPAIRED" chip. |
| Finale | `finale_screen.gd` | Marketing congrats column. |
| Story / Story Intro | `story_screen.gd`, `story_intro_screen.gd` | Cinematic 3D — closest to premium; same pale FBX issue. |

**Total jQuery-like/flat/"web" containers:** 20 distinct offenders (§7). The app is **usable, measurable, but not a premium 2D game**.

---

## 2. Shared systems and what they are worth

**`UIKit` already ships half of a global design system** — `make_game_primary/secondary`, `make_medallion`, `make_game_card`, `make_dialog_*`, `style_glass`, `style_card`, `make_toggle`, `make_game_slider`, `TOUCH_MIN=88`, icon constants, and full fade/press animation helpers. It was built organically over many passes; coverage is inconsistent per screen and visual quality is "candy flat", not "illustrated".

**Spine (missing pieces):** no central nav bar, two Toast implementations, three journey-tracker copies, two scaffold families (`build_page` vs glass HUD), no shared painted backdrop, no painted icon set, no 3D-free character guarantee.

**`FigulexoraScreen`:** full-rect anchor, `add_backdrop()` (aspect-covered), `safe_margins()`, `change_scene` fade, modal layer, toast. Solid base.

---

## 3. Character presentation audit (condensed from codebase audit)

- **3D FBX rigs** (8, Quaternius) are the live hero in Splash/Welcome/Home/Lessons/Story/Story-Intro/Map/Mastery — they render pale/blank under the current lighting, and **their provenance/licence is unrecorded in-repo** (`OPEN_SOURCE_ASSET_LICENSE_REGISTER.md` §6; `PHASE_3/CHARACTER_RIG_AUDIT.md` confirms Quaternius "Ultimate Modular Characters" naming, byte-identical to bundled FBX; no license file in `external_assets/characters/`). Repo has SHA-256 match against external_assets. This is an existing licence blocker for a commercial pilot.
- **2D painted hero exists and is unused:** `assets/art/world_map/ui/explorer_host.png` (540×880 painted chibi; hat+leaves, khaki safari shirt, red scarf, blue backpack, compass, waving; project-authored with PIL). Matches client reference identity.
- **Painter-quality non-animated identity:** `assets/art/characters/explorer_hero.svg` (project-original) + 8 SVG portraits (Aivan…Marie).
- No spritesheets, no Skeleton2D, no character `AnimationPlayer` assets anywhere.

---

## 4. Defect ledger (player-facing impact first)

1. **Active world map ships `(SUBSCRIBE)` template copy on the HOME landmark** — `world_map_illustrated.gd:32`.
2. **Washed-out/blank 3D hero everywhere** — lighting/rig misuse; no fallback; looks broken on first open.
3. **`learn_screen.gd` briefing rail is white-on-white unreadable** (16-22px α0.5–0.75).
4. **`how_to_screen.gd` tagline near-white on white** (`#F4FAFF` on white card).
5. **`settings_screen.gd` "THEME" is a dead toggle** — zero effect; `hot_style` never read.
6. **World-map HUD text 9–14 px** (nav chips, journey labels, plate sub-labels; `#6B3F1E` on green).
7. **Story copy duplicated** in `crash_story_modal.gd:16` / `story_screen.gd:90` (~700 chars) — drift hazard.
8. **8 FBX characters with no licence record** — release blocker.
9. **`make_eyebrow` default `#8FA3C4` ≈ 2.5:1** on white/cream.
10. **Session hub dock buttons 80 px (< TOUCH_MIN)**; duplicate Back/✕ on settings bound to the same handler; invisible `(SUBSCRIBE)`/… sub-captions; `checker_texture()` does a 2 M-call per-pixel loop on first splash; `name_screen` literal web form; `progress_screen` spreadsheet rows; `session_end` 14 px captions.

---

## 5. Transformation blueprint (phases)

- **Phase B — Global 2D design system** (`scripts/ui/game_style.gd` + generated painted assets): illustrated panels (parchment/wood), game buttons with distinct interaction states, painted circular icon set, typography scale, tokens, portrait/landscape rules. Every style leaf used by screens routes through it.
- **Phase C — Main experience**: Splash (M1), Welcome (M2), Home (M3), World Map polish (M4).
- **Phase D — Selection & nav**: Survivor (M5), Name, Mission/Level selection (M6), Settings (M8), badge/progress/bag chrome.
- **Phase E — Gameplay**: Lessons/Learn/Explore/Simulate/Play/SessionHub/SessionEnd/Mastery/Finale (M7), Pause overlay (M9 — currently missing), Results.
- **Phase F — Polish**: transitions, touch feedback, performance, consistency QA.
Each phase gated by screenshots + regression suite before moving on (`tools/nav_flow_test.gd` 49/49, `tools/qa_fresh_flow.gd`, new screen-capture list).

---

## 6. Requirements traceability

| ID | Status today | Target |
|---|---|---|
| U1 no longer resembles a website | FAIL (§1) | Phase C/D/E |
| U2 consistent 2D art direction | PARTIAL (map illustrated; rest flat) | Phase B + all screens |
| U3 high-quality illustrated characters | FAIL (pale FBX) | Phase B/C — 2D illustrated explorer rig |
| U4 all buttons game-style | PASS for candy CTAs, FAIL/PARTIAL elsewhere (raw `Button.new` flat in explore, mission tab styles, map gear/planks) | Phase B |
| U5 button interaction states | PARTIAL (pressed squash exists; no distinct disabled/locked/completed art states) | Phase B |
| U11 world map composition | PASS (approved this week) | preserve |
| U15 settings redesigned | FAIL | Phase D |
| U16 pause menu | MISSING (no pause exists) | Phase E |
| U17 results/rewards | FAIL (score report) | Phase E |
| U20 no regressions | — | gate per phase (suite above) |
| U21 save data preserved | PASS | keep QA-profile discipline |
| U22 Android performance | 60.0 FPS @1920×1080 (this build, GL compatibility) | re-measure each phase |

---

## 7. Website/dashboard element inventory (exhaustive, for removal)

1–20: see §1 table (lessons wizard kicker/example pattern, settings grouped list + footer disclaimer, progress spreadsheets, bag inventory rows, badge store-grid, orphans `world_map_2d`/`world_map_screen.gd` (rollback family)), home points pill ("580 PTS"), settings duplicate back/close, `SESSION PROGRESS` tip rail, mastery ops console, finale marketing column, how-to numbered wiki, raw `Button.new()` rows in explore and mission_map tabs, white-on-white briefing rail, `ANSWER SCALE` stats table.

**Rollback note:** `scripts/screens/world_map_screen.gd` and `world_map_2d_screen.gd` are non-shipping duplicates; keep `world_map_screen.gd` (rollback) but flag for removal once the client signs off; delete `world_map_2d_screen.gd` after sign-off. Both are dead weight in the audit surface.

---

## 8. Sequencing decision

We will **not** rewrite everything blindly. Phase B lands the shared system first, verified with a small high-impact slice (M1/M2/M3 + map fix). D/E/F proceed after client review of that slice. Deliverables accumulate in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/` and follow the M1→M10 mapping in `PHASE_C_*_ref` reports.

### Immediate fixes folded into Phase C
- `(SUBSCRIBE)` template text on HOME plate (remove).
- Unreadable world-map HUD type (13–14 px) → ≥ 16–18 px with solid chips.
