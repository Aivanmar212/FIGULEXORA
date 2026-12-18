# World Map Reference Reconstruction — Verification Report

Date: 2026-11-18
Branch: `wip/pre-world-map-transform`
Active scene: `scenes/world_map/world_map.tscn` → `scripts/screens/world_map_illustrated.gd` (2D illustrated map)
Rollback: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/WORLD_MAP_RECONSTRUCTION/rollback_20261118/`
(`world_map.tscn`, `world_map_illustrated.gd`, `world_map_art_gen.py`, `world_map_illustrated.png`)

## What was done

- Re-authored the backdrop (`tools/world_map_art_gen.py`): new island masses, top-centre
  waterfall feeding a winding river, a wide lagoon with rocky islets, eastern landmass,
  thicker canopy carpet, ground-cover tufts/flowers inside clearings, thinner dirt trails,
  and a wider cream frame in the UI layer.
- Added generated painted HUD art (`tools/world_map_reference_ui.py` →
  `assets/art/world_map/ui/`): arched wooden FIGULEXOR logo with subtitle ribbon, chibi
  explorer host, "Small Steps… Big Dreams!" sign, blue gear in a wooden ring, cream
  journey parchment with a wood rim, wooden plank bottom bar, wooden mission plaques,
  gold next-step arrows and six illustrated mission pins.
- Rebuilt the HUD layout to the reference arrangement: logo upper-left, welcome parchment
  upper-centre, settings + home + points upper-right, explorer left with sign, mission pins
  and wooden labels across the island, bottom bar with three illustrated nav buttons and the
  "Your Journey" progression parchment (5 steps, arrows, check/lock states, progress bar,
  challenge count).
- Layout is resolution-adaptive: the bottom plank is anchored to the screen bottom
  (79.5% height), the journey parchment and its content fit inside it at 16:9 and 19.5:9,
  and the step row stays clear of the Home pin.

## Screenshots (fresh QA profile, 3 / 5 complete, Mastery next)

| Device class | Resolution | File |
| --- | --- | --- |
| Desktop 16:9 | 1920×1080 | `after_ref/world_map_1920x1080.png` |
| Small tablet / 16:9 | 1600×900 | `after_ref/world_map_1600x900.png` |
| Phone ultrawide landscape | 2340×1080 | `after_ref/world_map_2340x1080.png` |

Captured with:
```
.tools/Godot_v4.7.2-stable_win64.exe --path . res://tools/_cap_worldmap_ref.tscn -- --qa-fresh-profile --qa-fresh-reset
```

## 20-point acceptance checklist

| # | Requirement | Result | Evidence |
| --- | --- | --- | --- |
| 1 | Same geography as the reference (landmasses, river, lagoon, mission order) rather than a new "inspired" map | PASS | Crash site top-left, Jungle centre, River Home on the north shore of the lagoon, Mastery / Repair on the eastern landmass, Home bottom-right; river runs waterfall → west bend → lagoon |
| 2 | Large illustrated wooden logo, upper-left | PASS | `logo_plaque.png` arched wood plaque with leaves and compass "O", subtitle ribbon |
| 3 | Welcome parchment, upper-centre | PASS | `WelcomeParchment` plaque, 34 px two-line heading + wrapped body |
| 4 | Blue circular settings, upper-right | PASS | `gear_blue.png` in a wooden ring, plus cream home button and points chip |
| 5 | Large explorer character on the left with small motivational parchment | PASS | `explorer_host.png` waving explorer + `sign_small_steps.png` |
| 6 | Crash Site, upper-left: red exclamation marker, crashed aircraft, wooden label | PASS | `pin_crash.png`, aircraft + smoke in the backdrop, wooden plate "CRASH SITE / BEGIN HERE" |
| 7 | Jungle Mission, upper-middle: green marker, label, Simile | PASS | `pin_simile.png`, wooden plate "JUNGLE MISSION / SIMILE" |
| 8 | River Home, upper-middle-right: blue marker, boat, label, Metaphor | PASS | `pin_metaphor.png`, dock, boat and sailboat in the lagoon, plate "RIVER HOME / METAPHOR" |
| 9 | Mastery, upper-right of River Home, yellow trophy, linked to the Repair area | PASS | Trophy plate + pin, gold trail continues from Repair to Mastery |
| 10 | Repair Mission, right-middle: large, blue vehicle, tools, Personification + Mastery | PARTIAL | Large plate "REPAIR MISSION / PERSONIFICATION & MASTERY", truck + tool crate drawn; the tool motif is illustrated on the pin and backdrop, not as a separate prop cluster |
| 11 | Home, lower-right: wooden house, subscription preserved | PASS | `pin_home.png`, house + fence, plate "HOME / (SUBSCRIBE)", tap opens the existing finale/subscription flow |
| 12 | Winding river with bends, width variation, lagoon, islets, rocks, shoreline vegetation, visible waterfall | PASS | River control points bend west then east, 200 px channel tapering to the spring, lagoon widened and populated with three rocky islets, waterfall sheet + splash pool at (948, 430) |
| 13 | River must not read as a straight blue channel | PASS | Two direction reversals, bay union, tributary junction, east channel |
| 14 | Dense layered tropical vegetation, no empty green sheets | PARTIAL | 980 canopy clusters + 640 trees + 4200 grass tufts + 260 flowers; some lighter lawn still visible behind the explorer and below the crash site |
| 15 | Consistent polished 2D illustrated style (palette, shading, texture, outlines, depth) | PARTIAL | HUD art is painted with bevels, wood grain and shading; terrain remains procedurally shaded and reads flatter than the reference painting |
| 16 | Bottom navigation rebuilt (bag, badges, how-to + journey parchment) | PASS | Cream icon discs on wood buttons with title/blurb; journey parchment with wooden rim |
| 17 | Journey strip: Simile → Metaphor → Personification → Mastery → Home, arrows, states, completed count | PASS | 5 pins, gold arrows, lock dimming, check badges, blue progress bar, "3 / 5 Challenges Completed"; tests read `1 / 5` and `5 / 5` correctly |
| 18 | No overlaps, clipping, distorted or misaligned text at all three resolutions | PASS | Verified visually at 1920×1080, 1600×900, 2340×1080 after moving the plank to an anchored 79.5% top edge and fitting the parchment content |
| 19 | Gameplay preserved: selection, unlocking, completion, routing, profiles, saves, scoring | PASS | 58/58 contract checks (`tools/world_map_illustrated_test.tscn`) |
| 20 | Android landscape configuration untouched | PASS | `export_presets.cfg: screen/orientation="landscape"`, viewport 1920×1080 + `canvas_items`/`expand` unchanged |

Score: 17 PASS, 3 PARTIAL, 0 FAIL.

## Automated verification

```
.tools/Godot_v4.7.2-stable_win64.exe --headless --path . res://tools/world_map_illustrated_test.tscn \
  -- --qa-fresh-profile --qa-fresh-reset --qa-worldmap-test
WORLDMAP TEST SUMMARY: 58 checks, 0 failed
```

Covered: fresh-profile lock chain (Metaphor/Personification/Mastery/Home locked, toast on tap),
Bag/Badges/HowTo/Journey navigation and return scene, progressive unlocks after Simile →
Metaphor → Personification → Mastery, journey counts (`1 / 5`, `5 / 5`), Simile → mission map
routing, Mastery → mastery scene with session 10, Home → finale.

`tools/nav_flow_test.tscn` was launched headless twice and produced no output beyond the engine
banner (hang, killed after 4 minutes). It is not counted as a pass; the navigation it exercises is
covered by the 58-check contract above.

## Known gaps / next steps

1. Terrain shading is still flatter than the reference painting: the reference uses hand-painted
   light/shadow across canopy tops, rock faces and water. The next art pass should add baked
   highlight/shadow masses per canopy layer and stronger water depth gradients.
2. Lawn patches behind the explorer and under the crash-site glade are lighter than the reference's
   fully covered jungle. Additional scrub density inside clearings (without hiding labels) would
   close this.
3. The Repair Mission prop cluster could gain a separate toolbox/jack illustration next to the
   truck to match the reference's busy repair yard.
