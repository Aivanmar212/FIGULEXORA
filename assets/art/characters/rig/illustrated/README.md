# FIGULEXORA — Illustrated Adventurer Cast (production art)

Eight original, full-body illustrated adventurers, one consistent flat
storybook style — dark leather outline, warm flat fills, soft cloth-fold
shading — matching the world map, HUD and parchment menu art direction.
Not anime, not pixel-art, not a 3D puppet, not a recolor set: each
survivor has a unique build, hairstyle, outfit, pose and gear.

| File | Survivor | Role | Silhouette notes |
| --- | --- | --- | --- |
| adrian_full.png | Adrian | Trailblazer | Leather cuirass, green scarf, headband, backpack + machete |
| ruby_full.png | Ruby | River Ranger | Red ranger jerkin, side braid, quiver + bow, hip stance |
| kai_full.png | Kai | Sky Watcher | Storm-blue hooded cloak, binoculars on strap |
| aivan_full.png | Aivan | Gear Master | Stocky, spiky hair, forehead goggles, tool belt, wrench raised |
| dimple_full.png | Dimple | Word Wizard | Violet robe, gold trim, glasses, bun, tome held in both hands |
| flor_full.png | Flor | Trail Healer | Sage tunic + apron, low ponytail, herb satchel, staff |
| kate_full.png | Kate | Trail Scout | Mustard short cape, orange scarf, whistle, spyglass |
| marie_full.png | Marie | Cartographer | Teal long coat, auburn ponytail, scroll case, field map |

`*_blink.png` variants close the eyes (used by the shared illustrated
host for the blink cycle; everything else is pixel-identical).

## Provenance & license

All files in this folder are **original artwork created for FIGULEXORA**
(see `tools/adventurer_art_gen.py`, sources under
`assets/art/characters/adventurers/*.svg`). The game is published by the
project owner; no third-party assets, pack licenses or attribution
obligations apply. These replace the previously integrated FreeGameSprites
anime full-body set (removed 2026-11-19 per client art direction).

Canvas: 560×1000 viewBox, exported at 2× (1120×2000) PNG with alpha.
Regenerate after editing the generator with:

    python tools/adventurer_art_gen.py
    godot --headless --path . -s res://tools/svg_to_png.gd
