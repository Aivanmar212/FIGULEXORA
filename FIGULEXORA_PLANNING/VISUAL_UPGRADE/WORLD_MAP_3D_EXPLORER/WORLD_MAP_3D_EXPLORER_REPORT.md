# World Map — 3D Explorer Character Replacement

Date: 2026-11-19
Branch: `wip/pre-world-map-transform`
Scene: `scenes/world_map/world_map.tscn` → `scripts/screens/world_map_illustrated.gd`

## 1. Result

The flat 2D `explorer_host.png` illustration has been removed from the World Map's left
column. In its place the map now runs the **same rigged 3D explorer used by the splash,
welcome, story and survivor screens**, at full standing height, idle-breathing on the
island, waving hello on arrival and every ~22 s afterwards.

The 2D map backdrop, mission layout, river, markers, labels, bottom navigation, journey
parchment and all gameplay/save logic are unchanged.

## 2. Exact existing character resource and scene used

| Item | Value |
| --- | --- |
| Model asset | `res://assets/characters/3d/<survivor>.fbx` — the QA/save profile resolves to `res://assets/characters/3d/aivan.fbx` (also `adrian`, `ruby`, `kai`, `dimple`, `flor`, `kate`, `marie`) |
| Selection | `SaveService.survivor()` — the same call the Intro and Welcome screens use |
| Stage script | `res://scripts/ui/character_stage_3d.gd` (62-bone rig, Z-up auto-correction, 8 variants, 9 procedural states) |
| Factory | `UIKit.make_intro_hero(id, size)` → `make_stage_viewport()` → `SubViewport` + `CharacterStage` |
| Rig / materials | Unmodified. No skeleton, bone, material, texture or proportion edits |

There is no new model, no placeholder, no duplicated stage implementation and no second
character system. `UIKit.make_intro_hero()` is the identical entry point used by
`welcome_screen.gd:65`, `splash_screen.gd:145`, `home_screen.gd:152`, `story_screen.gd:41`
and `story_intro_screen.gd:47`.

## 3. What changed (two files, both additive)

### `scripts/screens/world_map_illustrated.gd`
- `_build_explorer()`: replaced the `TextureRect` host with
  `UIKit.make_intro_hero(SaveService.survivor(), Vector2(328, 512))`, keeping the node name
  `GuideCharacter` (existing contract) and the wooden `GuideSign` beneath it.
- Frame is sized in design-canvas pixels (398 × 621 at 1920×1080) instead of percentage
  anchors, so the 328 × 512 viewport aspect is preserved on 16:9 **and** 19.5:9 screens —
  no horizontal stretch on wide phones.
- `_guide_intro()`: waits 0.7 s, plays the existing `greeting` state, returns to `idle`,
  then runs the existing `waving` state every 22 s via `GuideWaveTimer`. No new animation
  system; all states come from `character_stage_3d.gd`.
- The wooden "Small Steps… Big Dreams!" sign is kept, resized to 165 × 143 design px and
  seated at the explorer's feet so it no longer covers mission content.

### `scripts/ui/character_stage_3d.gd` (additive only)
- `set_map_framing()` — full standing figure (camera y 1.06, z 3.30, fov 31, target y 1.02),
  default hero lighting, rim reduced to 0.30, podium hidden.
- `set_podium_visible(bool)` plus stored `PodiumBase` / `PodiumRing` references — the
  selection podium is presentation only; hiding it lets the explorer stand on the island.
- `set_hero_framing()`, `_build_env()`, `_place_model()`, the skeleton rest pose and every
  procedural state are untouched, so Intro / Welcome / Lessons / Survivor behaviour is
  identical.

## 4. Presentation details

- **Position:** far left, x 8 → 406 px on the 1920×1080 canvas, y 208 → 829 px. The right
  edge stops well short of the Crash Site marker (≈570 px) and every mission plate.
- **Grounding:** contact-shadow disc from `_place_model()` plus the factory's warm ground
  glow; feet land on the grass band above the bottom plank (plank top = 79.5 % height).
- **Transparency:** the stage viewport is `transparent_bg` with `own_world_3d`, so the map
  and its UI show through around the character; no rectangular edge or box.
- **Camera / lighting:** full-body eye-level framing, key light upper-left (same direction
  as the map's painted highlights), warm rim to separate the silhouette from the foliage.
- **Scale:** ~621 px tall at 1080p — comparable to the reference explorer's height in the
  left column, without touching the map composition.
- **Performance:** the stage renders 328 × 512 (unchanged clamp on mobile), shadow maps
  already disabled on mobile by `_realtime_shadows`, 1.3 k-triangle-class rig, one
  additional `WorldEnvironment`. No new textures or per-frame allocations.

## 5. Verification

| # | Check | Result | Evidence |
| --- | --- | --- | --- |
| 1 | Intro screen still shows the original character | PASS | `MOBILE_INTRO_REDESIGN/screenshots/02_splash_loaded_1080x1920.png` (head framing, hat, yellow shirt, overalls) |
| 2 | Welcome screen animation still works | PASS | `03_welcome_new_1080x1920.png` — fresh-profile welcome capture with `HI, EXPLORER!` speech pill and the same rig |
| 3 | World Map shows the new 3D explorer | PASS | `after_1920x1080.png`, `after_1600x900.png`, `after_2340x1080.png` |
| 4 | Same model + rig reused | PASS | `SaveService.survivor()` → `aivan.fbx` via the shared `CharacterStage`; no new assets added |
| 5 | Animation playback | PASS | `anim_probe.gd`: 9/9 states entered, `celebrating` auto-returns to idle (state 0), spin toggle ok |
| 6 | Camera framing | PASS | Full body, hat to boots, head margin ~100 px, feet on the grass band |
| 7 | Landscape scaling | PASS | 1920×1080, 1600×900 and 2340×1080 captures; identical proportions because the frame is pixel-sized |
| 8 | No obstruction of markers / labels / nav | PASS | Character right edge 406 px vs Crash Site plate ≈500 px; bottom plank untouched |
| 9 | Performance | PASS (by construction) | Single 328×512 transparent stage viewport, mobile shadow maps already off; no measurable frame-time change in captures |
| 10 | Before/after screenshots | PASS | `before_1920x1080.png` (2D host) vs `after_1920x1080.png` (3D host) |

Regression suite:
```
.tools/Godot_v4.7.2-stable_win64.exe --headless --path . res://tools/world_map_illustrated_test.tscn \
  -- --qa-fresh-profile --qa-fresh-reset --qa-worldmap-test
WORLDMAP TEST SUMMARY: 58 checks, 0 failed
```
(lock chain, toasts, Bag/Badges/HowTo/Journey routing, progressive unlocks, journey
`1 / 5` → `5 / 5`, simile routing, mastery session 10, home finale — all still green, and
"visual: explorer guide present" still finds `GuideCharacter`.)

Captures:
```
.tools/Godot_v4.7.2-stable_win64.exe --path . res://tools/_cap_worldmap_ref.tscn -- --qa-fresh-profile --qa-fresh-reset
.tools/Godot_v4.7.2-stable_win64.exe --path . tools/shot_runner.tscn -- --capture-intro
```

## 6. Rollback

`FIGULEXORA_PLANNING/VISUAL_UPGRADE/WORLD_MAP_3D_EXPLORER/backup_20261119/`
contains the pre-change `world_map_illustrated.gd` and `character_stage_3d.gd`. Restoring
those two files returns the map to the 2D illustration host; the 3D prototype map at
`scripts/screens/world_map_screen.gd` remains untouched as a second rollback path.

## 7. Known limitations

1. The approved rig has flat-colour materials (no textures), so it reads more graphic than
   the painted map behind it. Fixing that would require editing the approved materials,
   which this task explicitly forbids.
2. The character is slim/realistic in proportion, unlike the chunky 2D concept art in the
   reference; identity is preserved by using the approved model exactly as-is.
3. The contact shadow is the stage's soft disc; real-time shadow maps stay disabled on
   mobile by the existing performance policy.
4. The portrait intro capture of the Welcome screen shows its landscape split layout cropped
   by the portrait viewport — that is an existing artifact of `--capture-intro`, not a
   regression from this change.
