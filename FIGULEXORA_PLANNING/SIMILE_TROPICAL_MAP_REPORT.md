# Simile Tropical Jungle Map — Implementation & Validation Report

Date: 2026-12-15 · Branch context: `wip/pre-world-map-transform` (working tree, uncommitted)

## Summary

The Simile (Jungle Mission) map was replaced with a tropical-island presentation
matching the reference: turquoise ocean, green jungle island with river,
waterfall, wooden bridge, hut, palms and rocks; a wooden title sign reading
"JUNGLE MISSION" over a large green "SIMILE"; a wooden START sign; ten numbered
wooden-coin level markers on a winding trail; a compass rose; and a wooden
"PROCEED TO OCEAN PART" destination sign.

Only the Simile presentation layer changed. Level logic, band tabs, node
press handling (`_on_node`, `_on_band`, `_on_proceed`, `_open_current_hub`),
SaveService/Progress, questions and sessions data are untouched. Metaphor
(river) and Personification (repair) maps keep their existing presentation;
the river map was regression-captured to confirm no visual change.

## What changed

- `scripts/screens/mission_map_screen.gd` — added a `_jungle_storybook` branch
  mirroring the existing river storybook pattern:
  - Tropical backdrop (`bg_map_simile_tropical.svg`) for env `jungle`.
  - Spiral `NODE_LAYOUT["jungle"]` (see coordinates below).
  - Wooden title sign: small white "JUNGLE MISSION" over big green "SIMILE"
    (`#3FA34D`, the figure colour, white outline) for Simile only.
  - `_build_jungle_signs()`: compass rose (`icon_compass.png`, top-right),
    wooden START sign (toast only, no navigation), wooden
    "PROCEED TO / OCEAN PART" sign with blue arrow tint, wired to the existing
    `_on_proceed` (blocked with toast until the band is complete, then advances
    band / returns via existing behaviour).
  - `_build_trail_dots()`: white/brown dots along START → nodes → PROCEED,
    drawn under the SVG trail for a stitched-path look.
  - Markers generalised: `_make_marker(number, state, kind)` with
    `_make_river_marker` kept as a wrapper, so river textures/behaviour are
    byte-identical. Jungle markers use new `jungle_marker_*` PNGs (next =
    amber coin + glow pulse, cleared = green + star, locked = muted + lock).
    Locked markers stay enabled so the existing locked toast fires.
  - Header/tabs/info/footer styling routes through `_is_storybook()`
    (river OR jungle); river-only paths (backdrop, signs, textures) unchanged.
- New art (generated, reproducible):
  - `assets/art/backgrounds/bg_map_simile_tropical.svg`  (39.3 KB, 1920×1080,
    plain shapes/gradients only — Godot/ThorVG-safe, no filters, no `<text>`)
    via `tools/generate_simile_tropical_bg.py`.
  - `assets/art/world_map/ui/jungle_marker_{next,cleared,locked,open,glow}.png`
    (~4.4 KB each, 256px RGBA) via `tools/generate_jungle_markers.py`.
  - Both regenerated assets import cleanly headless (`--import`, no errors);
    project ETC2/ASTC VRAM compression applies on mobile export.
- New tools: `tools/simile_tropical_capture.{gd,tscn}`,
  `tools/simile_tropical_test.{gd,tscn}`.
- Backup of the pre-change screen:
  `FIGULEXORA_PLANNING/SIMILE_TROPICAL_MAP/mission_map_screen.gd.PRE_TROPICAL_BACKUP`.

### Trail coordinates (fractions of 1920×1080, code + SVG kept in sync)

| Point | x | y |
|---|---|---|
| START sign | 0.070 | 0.820 |
| 1 | 0.160 | 0.790 |
| 2 | 0.240 | 0.700 |
| 3 | 0.305 | 0.580 |
| 4 | 0.400 | 0.485 |
| 5 | 0.530 | 0.420 |
| 6 | 0.630 | 0.500 |
| 7 | 0.665 | 0.630 |
| 8 | 0.585 | 0.760 |
| 9 | 0.685 | 0.815 |
| 10 | 0.775 | 0.765 |
| PROCEED sign | 0.905 | 0.828 |

The reference shows a duplicated "3" near the bottom; this was resolved into a
clean 1–10 spiral (west side up, top crossing, east side down, finish
lower-middle before the destination sign), matching the reference's overall
flow. Node 4 was nudged down (0.440 → 0.485) after the first capture showed it
touching the band-tabs/info pill; nodes 9/10/END were nudged clear of the
footer bar and each other.

## Validation (project run windowed, Godot 4.7.2 console exe)

All runs used `--qa-fresh-profile`, which isolates saves to
`user://figulexora_qa_fresh.cfg` — the production save is never touched.

1. **Project runs** — mission map opened windowed (`simile_tropical_capture`)
   with no script errors in fresh/mid/done states. ✔
2. **All ten markers tested** — `tools/simile_tropical_test.gd` asserts
   Node1–Node10 present; Node1 (cleared) shows star, Node5 (next) shows glow,
   Node6 (locked) shows lock; locked press = toast only (Flow unchanged);
   cleared/next presses set `Flow.entry_level` correctly (1 and 5). ✔
3. **Unlocking & navigation** — Band3 disabled until unlocked; START = toast
   only; PROCEED before band completion = toast, band unchanged; PROCEED after
   completing band 1 advances to band 2 and rebuilds nodes. ✔
4. **Saved progress intact** — cleared counts preserved across navigation and
   band refresh (4 → 10 checked in-test); 30 Simile questions confirmed.
   Production save untouched (QA profile). ✔
5. **Android landscape resolutions** — captured at 1920×1080, 1600×900 and
   1280×720 (16:9 set).   Layout holds; markers/signs are fraction-anchored. No
   physical Android device, 16:10 and 21:9 crops not captured — see
   Limitations. ✔ (within tested set)
6. **Screenshots** — below, each viewed in-session after capture. ✔

### Test result

```
RESULT: 40 passed, 0 failed
```
(`tools/simile_tropical_test.gd`, windowed, `--qa-fresh-profile`)

### Screenshot evidence — `FIGULEXORA_PLANNING/SIMILE_TROPICAL_MAP/`

- `simile_tropical_jungle_fresh_1920x1080.png` — fresh: Node1 glowing/next,
  2–10 locked with padlocks, START + PROCEED signs, compass, island/river.
- `simile_tropical_jungle_mid_1920x1080.png` — mid: 1–4 green/cleared with
  stars, 5 amber/next, 6–10 locked; "4 / 30 CLEARED".
- `simile_tropical_jungle_done_1920x1080.png` — done: all green/starred,
  "10 / 30 CLEARED", Band 2 tab now unlocked/active-styled.
- `simile_tropical_jungle_fresh_1600x900.png` — same layout, smaller window.
- `simile_tropical_jungle_fresh_1280x720.png` — same layout, smallest tested.
- `simile_tropical_metaphor_fresh_1920x1080.png` — river regression: Metaphor
  map unchanged after the shared-code generalisation.

### Commands run

```
.tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
.tools/Godot_v4.7.2-stable_win64_console.exe --path . res://tools/simile_tropical_capture.tscn -- --qa-fresh-profile --state=fresh --res=1920x1080
... --state=mid / --state=done / --res=1600x900 / --res=1280x720 / --figure=metaphor
.tools/Godot_v4.7.2-stable_win64_console.exe --path . res://tools/simile_tropical_test.tscn -- --qa-fresh-profile
```

## Issues found & fixed during validation

- Header build: an early edit broke the `_build_top` bar wrap
  (`bar.add_child(top_row)` dropped); caught by code read before first capture
  and restored.
- Node 4 overlapped the band tabs/info pill → nudged to y 0.485 (code + SVG).
- Node 9/10 and PROCEED sign cleared the footer bar and each other.
- "SIMILE" title rendered pale/white at small sizes → solid figure-green with
  a thicker white outline.
- Test-harness toast assertions were timing-sensitive (each toast replaces
  the previous "Toast" node); assertions are now text-based. Product behaviour
  was correct throughout ("PROCEED incomplete" toast copy is the pre-existing
  `_on_proceed` text, reused unchanged).

## Limitations / honest notes

- No physical Android device testing: evidence is windowed desktop captures at
  three 16:9 sizes under the project's `canvas_items`/`expand` stretch.
  16:10 and 21:9 crops were not captured; fraction-anchored controls should
  hold, but the SVG island edges will crop like the existing jungle_v2 art.
- The compass is the existing small `icon_compass.png`, simpler than the
  reference's ornate rose; the full-width wooden header bar replaces the
  reference's left title plaque. Band tabs and footer were retained because
  they carry preserved mechanics (band switching, hub/world navigation).
- "Done" capture node-dump reported 19/20 (BandInfo momentarily absent during
  the capture tool's band-press rebuild); the screenshot shows the info pill
  present, and the test script asserts BandInfo present (PASS) — a harness
  timing artifact, not a product defect.
- On the final band, PROCEED keeps the pre-existing behaviour (toast +
  return to world map); the sign label is identical on every band.
- `git status` shows pre-existing uncommitted diffs in `data/characters.json`,
  `data/questions/simile.json`, `data/sessions.json` and
  `scripts/services/save_service.gd` (schema-v5 migration work). Those were
  **not** made by this task and were left untouched; this task changed only
  `scripts/screens/mission_map_screen.gd` plus the new assets/tools/planning
  files listed above.
- No commit was made (not requested).

## Files

Changed: `scripts/screens/mission_map_screen.gd`
New art: `assets/art/backgrounds/bg_map_simile_tropical.svg(+.import)`,
`assets/art/world_map/ui/jungle_marker_*.png(+.import)` (5 files)
New tools: `tools/generate_simile_tropical_bg.py`, `tools/generate_jungle_markers.py`,
`tools/simile_tropical_capture.{gd,tscn}`, `tools/simile_tropical_test.{gd,tscn}`
Evidence: `FIGULEXORA_PLANNING/SIMILE_TROPICAL_MAP/` (6 screenshots + pre-change backup),
this report at `FIGULEXORA_PLANNING/SIMILE_TROPICAL_MAP_REPORT.md`.
