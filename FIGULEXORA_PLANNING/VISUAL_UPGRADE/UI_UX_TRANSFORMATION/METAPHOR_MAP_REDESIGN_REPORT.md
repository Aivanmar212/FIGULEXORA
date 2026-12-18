# FIGULEXORA — METAPHOR MISSION Map Redesign · Implementation Report

20 November 2026

The METAPHOR (RIVER HUNT) Mission map was redesigned into a colorful, illustrated fantasy adventure map of the winding Tagbina River that carries the ten metaphor levels, while preserving the full existing level contract and navigation.

## 1. Summary

| Item | Before | After |
|---|---|---|
| Presentation | Dark glass discs on a flat green digital river map | Hand-drawn parchment fantasy map — distant mountains, misty clouds, broken stone arch ruins, crystal-cave entrances, schools of fish, compass rose, riverside blossoms, river stones, a coral reef cluster |
| Path | Old river snake with nodes | A winding river meandering through the center of the map; Level nodes sit **on** the river (pixel-verified 10/10) |
| START | None | "START" sign at the river mouth (upper left) |
| END | Old river mouth | "PROCEED TO PERSONIFICATION" sign after Level 10 at the river's end |
| Markers | Plain discs | Storybook medallions (cleared / current / locked) on the path, progress states preserved |
| Palette | Flat greens/cyans | Amber parchment, red-coral flowers, teal waters, stone browns, gold accents |

## 2. Art (original, project-authored — no third-party assets)

- `assets/art/backgrounds/bg_map_metaphor_storybook.svg` — 1920×1080 parchment fantasy map: distant mountains, misty clouds, broken stone arch ruins, two round crystal-cave entrances with glassy ice screens, a patrol line of small stools, schools of fish sweeping the river, compass rose at the upper right, trees and blossoms on the riverbanks, the river meandering through the center of the map, river stones and a small coral reef cluster.
- Generator: `tools/river_map_art_gen.py`. `NODE_POINTS` is duplicated in the generator and **must stay in sync** with `MissionMapScreen.NODE_LAYOUT["river"]` (nodes moved along the river in the same change as `scripts/screens/mission_map_screen.gd`).
- Preview: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/river_map_preview.png` (full-window pixel verification: river pixels present, cave entrances present, compass ring present).

## 3. Screen changes (`scripts/screens/mission_map_screen.gd`)

- Backdrop selection: `env == "river"` → `RIVER_BG` storybook art; `env == "jungle"` unchanged.
- Title board: "METAPHOR MISSION" + "METAPHOR · Tagbina River", gold-bordered wood board with cream letters.
- Band tabs + info ribbon + footer preserved as before.
- Storybook markers reused for the metaphor map (`Node1…Node10` contract): cleared = green medallion + gold star, current = gold medallion + pulsing glow, locked = pale parchment + lock (still tappable for the guidance toast).
- New river signs: `StartSign` ("START", upper-left river mouth) and `ProceedSign` ("PROCEED TO PERSONIFICATION", lower right at the river's end).
- `_on_proceed` now reads "PERSONIFICATION" next-region text for metaphor.

## 4. Evidence (`after/`)

| Capture | State |
|---|---|
| `16_river_map_fresh_1920x1080.png` | Fresh save: Level 1 current/glowing, Levels 2–10 locked, START + PROCEED TO PERSONIFICATION |
| `16_river_map_mid_1920x1080.png` | 4 cleared (stars), Level 5 current/glowing, 6–10 locked |
| `16_river_map_done_1920x1080.png` | 10 / 10 cleared with stars, Band 2 unlocked |
| `16_river_map_fresh_1600x900.png` | Responsive, markers on the river, no clipped UI |
| `16_river_map_fresh_1280x720.png` | Smallest supported capture, signs intact |

Capture harness: `tools/jungle_map_capture.gd` (`--state=fresh|mid|done --figure=metaphor --res=...`), run with `--qa-fresh-profile` so the production save is untouched.

## 5. Verification

- `tools/probe_maps.gd` — **2 / 2**: metaphor map has ten storybook nodes + START + PROCEED TO PERSONIFICATION; repair map unchanged (ten plain discs, no storybook art).
- `tools/m3_test.gd` — **189 / 189**: all ten `Node1…Node10` exist on the metaphor map; all ten cleared locations tapped in turn — each opens its Session Hub on its own level.
- `flow_test` **35 / 35**, `world_map_illustrated_test` **61 / 61**, `nav_flow_test` **47 / 47**, `nav_stabilization_test` **124 / 124**, `qa_fresh_flow` **84 / 84**, `milestone1_runtime_verify` **70 / 70**, `--import` clean.
- Pixel-level sanity checks on the fresh river capture: ten nodes sit on the winding river (10/10), cave entrances, fish, compass and START sign all present.

## 6. Limitations

- Evidence is an ordered screenshot set (this environment cannot record video); physical Android landscape validation is still pending.
