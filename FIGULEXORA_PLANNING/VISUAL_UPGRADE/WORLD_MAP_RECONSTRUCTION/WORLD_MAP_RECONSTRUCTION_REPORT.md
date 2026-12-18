# FIGULEXORA — World Map Reference Reconstruction
### Milestone Report — 18 November 2026 · Godot 4.7.2 (GL Compatibility) · QA profile only

**Reference authority:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` (client reference: illustrated tropical map, wooden/parchment HUD, explorer host, four-part bottom bar).
**Outcome:** the World Map now ships an illustrated reconstruction of the reference composition built from generated art and wooden/parchment UI components, while preserving every gameplay contract, save, route and the QA save profile. The previous 3D diorama remains available in `scripts/screens/world_map_screen.gd` as rollback.

---

## 1. What was delivered

### 1.1 Generated background art — `tools/world_map_art_gen.py`
Programmatic 1920×1080 painted scene (`assets/art/world_map/world_map_illustrated.png`, 1.99 MB):

- layered horizon: sun haze, cloud deck, three hazy mountain layers, dark conifer treeline, jungle highlands;
- northeast lagoon / ocean with gradient shelf, island-group shore layers (deep shadow → shallow shelf → wet sand → grass lip), wet-sand beach texture, shoreline foam;
- a winding **spring-fed river** (stamped, not a single ribbon, so it cannot self-intersect), with a mossy rim, narrow wet-mud edge, shallow rim, current line, foam dashes, bank reeds, stones, **boulders and riffles**, and a **spring with a cascade**; plus a tributary joining it and a rope bridge over the crossing;
- dense jungle reconstructed from two layers: lobed canopy clusters with per-cluster colour palettes, uplifted palms, broadleafs with flower variants, banana/s bananas/ferns/bushes, coastal palms, flowering bushes and grass tufts on banks;
- six authored landmark set pieces separated from their pins so they stay visible: crashed **plane**, **jungle camp** (Jingle/simile), **river home** (metaphor), **repair site with truck & tent** (personification), **MASTERY monument** (golden gable on a stone plinth, pennant flags), **house** (home);
- floor detail: glade tufts, wildflowers and pebbles; dappled warm/cool light clipped to the island interior; soft sun rays and vignette.

### 1.2 Generated UI textures — `tools/world_map_ui_gen.py`
`assets/art/world_map/ui/` (≈387 KB total): `wood_plank.png`, `wood_dark.png`, `wood_sign.png`, `parchment.png`, `label_plate.png`, six marker pins (`pin_crash/simile/metaphor/personification/mastery/home`), icons (`gear`, `home`, `compass`, `lock`, `check`, `star`).

### 1.3 New screen implementation — `scripts/screens/world_map_illustrated.gd`
- Full-bleed illustrated backdrop (`STRETCH_KEEP_ASPECT_COVERED`, no letterboxing) + decorative gold/cream frame;
- wood sign with **FIGULEXORA / THE GREAT LANGUAGE ADVENTURE / WORLD MAP**, parchment **Welcome, Explorer!** panel, top-right settings/home buttons, points chip;
- explorer guide (bottom-left, generated vector hero with float animation);
- six illustrated markers with offset landmarks, halo on the current region, animated pins, parchment name plates and status captions (`START / DONE / n / 30 / LOCKED / FINISH`);
- wooden **four-part bottom navigation** with equal-weight expanding buttons — **EXPLORER BAG · MY BADGES · HOW TO PLAY · YOUR JOURNEY** — journey panel with star counter `n / 5`, five step chips (Simile → Metaphor → Personification → Mastery → Home) and an `OPEN PROGRESS ›` action;
- lock-chain toast with marker shake, success pulse on entry, crash-site **story modal over the map** (unchanged behaviour), functional Bag/Badges/HowToPlay/Journey/Home/Settings buttons.

### 1.4 Routing, persistence, navigation (unchanged)
Mission IDs, lock chain, `Marker_*`/`LandmarkCrash`/`BagButton` contracts, `Flow.return_scene = res://scenes/world_map/world_map.tscn`, save/QA-profile behaviour, scoring and the crash-story flow are untouched. `world_map.tscn` now instantiates the illustrated script.

---

## 2. Before → After (1920×1080)

| Before (3D diorama) | After (illustrated reconstruction) |
|---|---|
| ![before](before/01_world_map_before_1920x1080.png) | ![after](after/01_world_map_after_1920x1080.png) |
| Flat low-poly diorama, oversized open ocean, broken navy HUD, overlapping plates, pin circles with no illustration, journey panel overlapping the bar, unreadable labels. | Painted tropical composition, detailed river, visible landmarks, wood/parchment HUD with consistent style, clean four-part bar, legible plates; everything fills the landscape frame. |

After at 1600×900: [02_world_map_after_1600x900.png](after/02_world_map_after_1600x900.png)
After at 2340×1080 (19.5:9, typical Android): [03_world_map_after_2340x1080.png](after/03_world_map_after_2340x1080.png)

---

## 3. Visual acceptance table

| # | Item | Result | Evidence |
|---|---|---|---|
| 1 | Overall composition matches the reference layout (islands, central river, right-hand settlements, home at lower right) | **PASS** | After shots 1920/1600/2340 show the same landmark arrangement as the reference |
| 2 | Lush illustrated tropical islands | **PASS** | Layered canopy with varied palettes, dapple, flowers, palms; see after shots |
| 3 | Prominent winding river | **PASS** | Full-length river from spring cascade to bottom edge, riffles and bridge |
| 4 | Adventure landmarks visible and identifiable | **PASS** | Plane, camp, river home, truck repair site, MASTERY monument, house; each offset from its pin |
| 5 | Wooden/parchment HUD | **PASS** | Generated wood/parchment/plate textures used throughout |
| 6 | Four-part bottom navigation, all functional | **PASS** | Bag/Badges/HowToPlay route to their screens; Journey opens progress; 58/58 contract checks |
| 7 | Journey progress readable | **PASS** | Star counter (`n / 5`), five step chips, `OPEN PROGRESS ›` at all three captures |
| 8 | Map fills landscape, no black bars / letterbox | **PASS** | `canvas_items` + `expand` + aspect-covered backdrop; verified 1920×1080, 1600×900, 2340×1080 |
| 9 | Safe-area (notch) aware top bar and bottom bar | **PARTIAL** | `safe_margins()` drives all interactive HUD; decorative outer frame is full-bleed; **no physical notched device tested** |
| 10 | Text legibility | **PASS** (1920/2340) · **PARTIAL** (1600) | Captions ~9–13 px at 1600 remain legible; plate subtitle small at 1600 (planned polish) |
| 11 | Locked-state clarity (dimmed plates removed; lock badges + toast + dim) | **PASS** | Lock badges, `LOCKED` caption, orange toast with prerequisite text, shake |
| 12 | Explorer host visual | **PARTIAL** | Stylized generated SVG hero; reference shows a detailed painted chibi explorer |
| 13 | Palette/painterly depth vs reference | **PARTIAL** | Improved with per-cluster palettes and dapple; still flatter than the reference painting |
| 14 | Reference fidelity overall | **PASS** (genre) · **PARTIAL** (1:1) | Not a repaint; generated art replaces commissioned illustration |
| 15 | Node/mission contracts preserved | **PASS** | `Marker_*` (TextureButton), `LandmarkCrash`, `BagButton`, mission IDs, lock chain — asserted by harness |
| 16 | Bottom bar touch targets ≥ 48px | **PASS** | 96–100 px tall nav buttons at all captures |

**PASS rate:** 13 PASS · 4 PARTIAL · 0 FAIL.

---

## 4. Gameplay regression

All checks on the **isolated QA profile** (`figulexora_qa_fresh.cfg`); production save untouched.

| Suite | Command | Result |
|---|---|---|
| Crash-story / mission navigation (existing) | `Godot --headless --path . res://tools/nav_flow_test.tscn -- --qa-fresh-profile --nav-flow-test` | **49 / 49 PASS** |
| Illustrated-map contracts, nav, lock chain, routing, journey counters (new) | `Godot --headless --path . res://tools/world_map_illustrated_test.tscn -- --qa-fresh-profile --qa-fresh-reset --qa-worldmap-test` | **58 / 58 PASS** |

Regression evidence included: map loads after intro; no auto-open of the crash modal; Crash Site modal over the map; background interaction blocked; `BACK` closes without marking the story complete; `YES!` routes to SIMILE Mission Map and sets `crash_story_seen` while preserving `intro_seen`; returning player proceeds directly; metaphor/personification/mastery/home lock chain; toast on locked press; `BagButton → BagScreen`, `BadgesButton → BadgesScreen`, `HowToPlayButton → HowToScreen`, `JourneyButton → ProgressScreen`, each with `Flow.return_scene = WORLD_MAP`; `MASTERY → MasteryScreen (session 10)`; `HOME → FinaleScreen`; journey counter `1 / 5 → 5 / 5`.

Note: two nav-harness assertions surfaced and fixed a real defect — the replacement toast inherited the sibling name and was auto-renamed while the old node was pending deletion; the screen now detaches the old toast before adding its replacement. The same harness confirmed the fix.

## 5. Android compatibility

- `export_presets.cfg` — preset `Android`: `screen/orientation="landscape"`, `screen/immersive_mode=true`, all screen sizes supported, `ph.educ.figulexora` / name `FIGULEXORA`, icons already wired.
- `project.godot` — `canvas_items` + `expand`, viewport 1920×1080; GL Compatibility renderer; `rendering_method.mobile = gl_compatibility`.
- HUD uses `FigulexoraScreen.safe_margins()` (Android display safe area vs usable rect, clamped); gear/home/points/logo/welcome/explorer/journey/bottom bar all participate.
- Captured at 1920×1080, 1600×900 and 2340×1080 with zero clipping of interactive content.
- **Device validation is pending** — no physical Android harness in this machine; notch/rounded-corner behaviour is implemented to spec but must be confirmed on hardware before release.

## 6. Performance (Intel UHD-class integrated GPU, windowed, GL Compatibility)

| Resolution | FPS avg | FPS min | Draw calls avg | Objects | Texture memory | Static memory |
|---|---|---|---|---|---|---|
| 1920×1080 | **60.0** | **60** | 204 | 1238 | ≈ 34.3 MB | ≈ 44.0 MB |
| 1600×900 | 59.3 | 55 | 166 | 1238 | ≈ 33.3 MB | ≈ 47.9 MB |

Primitives ≈ 7054. Background art 1.99 MB + UI ≈ 0.39 MB. No runtime stutter; map loads synchronously as a single TextureRect.

## 7. Modified and created files

**Created**
- `scripts/screens/world_map_illustrated.gd` — illustrated screen (active); `.gd.uid`
- `tools/world_map_art_gen.py`, `tools/world_map_ui_gen.py` — asset generators
- `assets/art/world_map/world_map_illustrated.png` — painted backdrop
- `assets/art/world_map/ui/*.png` — 5 wood/parchment/plate textures, 6 pins, 7 icons (+ `.import`)
- `tools/world_map_illustrated_test.gd(.tscn)` — 58-check contract/nav/lock/routing/journey harness
- `tools/world_map_perf.gd(.tscn)` — performance sampler
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` — supplied client reference
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/WORLD_MAP_RECONSTRUCTION/after/{01,02,03}_world_map_after_*.png` — after captures

**Modified**
- `scenes/world_map/world_map.tscn` — points at the illustrated script (rollback: `world_map_screen.gd`, untouched)
- `tools/_cap_worldmap_baseline.gd` — after-capture output + 19.5:9 capture step
- Prior to this milestone, `tools/world_map_art_gen.py` / `world_map_ui_gen.py` were created and iterated; the shipped exports are the final pass.

**Not modified**
- `scripts/screens/world_map_screen.gd` (rollback), all progression/save/content/autoloads, export presets, Android manifest settings, production save data.

## 8. Known limitations / open items

1. Not a 1:1 repaint of the reference. A shipped-quality match needs commissioned painted assets (map, explorer); the generated vector style is a deliberate stand-in that fixes the previous flat 3D look at zero asset-pipeline cost.
2. Physical Android validation pending (notch/cutout/rounded corners, back gesture, thermal); safe-area logic is implemented to spec but unverified on hardware.
3. 1600×900 captions (`HOME`, `LOCKED`, `DONE`) are small; consider a higher DPI-aware caption scale in a follow-up.
4. Reference’s large waterfall is approximated by the spring cascade; the composition could be enriched with a vertical fall in a future art pass.
5. Map PNG (1.99 MB) could move to WebP/lossless `gl_compatibility` preferred settings if build size becomes a constraint; not applicable to function.
6. Godot prints engine-shutdown `ObjectDB/RID` leak warnings in QA harnesses; no in-frame errors occurred (`SCRIPT ERROR`-free captures and tests).
7. Dev harnesses and planning folders (`tools/`, `FIGULEXORA_PLANNING/`) are repository artefacts and are not part of the shipping scene graph.

## 9. Verification artifacts

- `after/01_world_map_after_1920x1080.png` · `after/02_world_map_after_1600x900.png` · `after/03_world_map_after_2340x1080.png`
- `before/01_world_map_before_1920x1080.png` · `before/02_world_map_before_1600x900.png`
- `target_reference.png` (client reference) — `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/`
- QA test logs: `nav_flow_test` 49/49, `world_map_illustrated_test` 58/58 (console), `world_map_perf` (§ 6).

**Signed-off scope:** World Map reconstruction only. Progression, saves, mission routing, scoring, and the Android landscape contract are unchanged and green.
