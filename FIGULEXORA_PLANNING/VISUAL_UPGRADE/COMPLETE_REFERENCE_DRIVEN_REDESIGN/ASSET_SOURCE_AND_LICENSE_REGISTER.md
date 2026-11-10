# Asset Source and License Register — Reference-Driven Redesign

**Date:** 2026-11-09
**Policy:** All assets local and usable offline. No external APIs. No unlicensed commercial artwork. No character-identity replacement.

## 1. New assets in this redesign (procedural, no new files)

| Asset | Type | Source / license | Location | Notes |
| :--- | :--- | :--- | :--- | :--- |
| Blue-white checkerboard | Procedural `Image` → `ImageTexture` (1920×1080, 110 px cells) | **Generated at runtime** (`UIKit.checker_texture`). Colors `#6FA8DC` / `#FFFFFF` are design tokens, not sampled from any image. | `scripts/ui/ui_kit.gd` (`_checker_tex` cache) | No PNG/SVG added. Cached once per run. Flat (not warped) by decision. |
| Cream panel + offset shadow | Procedural `StyleBoxFlat` (cream + navy offset) | Design tokens. | `UIKit.style_cream`, `make_cream_panel` | No image. Shadow is a second `PanelContainer`, same radius. |
| Candy buttons, medallions, planks, pills, chips | Procedural `StyleBoxFlat` + `ImageTexture` knob | Design tokens + existing OFL fonts. | `UIKit` factories | No icon files. Glyphs (`‹ ✕ ⚙ ★ ❤ ✦`) are font/emoji, not bundled art. |
| Gold icon frame | Procedural `StyleBoxFlat` (gold 10 px) | Token. | `UIKit.make_icon_frame` | Frames **existing** SVGs; adds no art. |
| Arched → straight brand | **Existing** Baloo 2 wordmark | OFL (see §3). | `ThemeBootstrap` + `UIKit.make_arch_title` | No logo file. Text is `FIGULEXORA` in Baloo 2. |

**No new image/audio/3D files were added in this redesign.** `git status` for `assets/` is clean (only `scripts/`, `tools/`, and planning docs changed).

## 2. Reused approved assets (unchanged files)

| Asset | Path | Use in new system | License / provenance |
| :--- | :--- | :--- | :--- |
| Explorer hero (boy, hat, backpack) | `assets/art/characters/explorer_hero.svg` (400×640) | Splash gold frame (210 px), Welcome gold frame (260 px), Home hero, all briefing/modal art | Project-original storybook SVG (in-repo, pre-existing). Same identity as the reference boy. No replacement. |
| Survivor portraits (8) | `assets/art/characters/{adrian,ruby,kai,aivan,dimple,flor,kate,marie}.svg` | Survivor cards, finale portraits | Project-original (pre-existing). |
| App icon (compass + plank) | `assets/ui/app_icon.svg` (512) | `project.godot` icon only (not framed in-game — explorer hero is the framed icon) | Project-original (pre-existing). |
| Backgrounds | `assets/art/backgrounds/bg_home.svg`, `bg_splash_v2.svg` (now unused by splash — heroes use checkerboard), `bg_map_*_v2.svg`, `bg_mastery_v2.svg`, `bg_ending_v2.svg`, `bg_world_map.svg` | Home/utility (art + light grade), 3D dioramas back the play screens | Project-original (pre-existing). `bg_splash_v2` retained on disk for fallback; splash no longer loads it. |
| 3D models | `assets/characters/3d/*.fbx` (8 rigs), `assets/environments/nature/*.fbx` (trees/rocks/bushes) | Survivor preview (`character_stage_3d`), `Diorama`/`AdventureMap3D` | Pre-existing in-repo. No new models. |
| Audio (SFX + music + ambience) | `assets/audio/sfx/*.wav`, `assets/audio/music/*.wav`, `assets/audio/ambience/*.wav` | Unchanged (candy press/feedback uses existing `click/correct/wrong/...` SFX) | Pre-existing, generated via `tools/audio_gen/` (see `OPEN_SOURCE_ASSET_LICENSE_REGISTER.md`). No new audio. |
| Shaders | `assets/shaders/water_adventure.gdshader` | Unchanged | Pre-existing. |

## 3. Fonts (bundled, OFL)

| Font | Path | License | Use |
| :--- | :--- | :--- | :--- |
| Baloo 2 Variable | `assets/fonts/Baloo2-Variable.ttf` + `Baloo2-OFL.txt` | **SIL Open Font License 1.1** | Display / branding / buttons |
| Nunito Variable | `assets/fonts/Nunito-Variable.ttf` + `Nunito-OFL.txt` | **SIL Open Font License 1.1** | Body / questions / labels |

Loaded by `ThemeBootstrap` (`DISPLAY_PATH` / `BODY_PATH`). No system fonts, no webfonts.

## 4. External / unlicensed material

- **None introduced.** No downloads, no stock, no commercial packs, no screen-capture from the reference image (the screenshot was used as a **design guide** — placement, palette intent, hierarchy — and recreated with nodes/textures per brief §5, never stretched into the game).
- **No external APIs** (`project.godot` autoloads are `SaveService`, `Content`, `ThemeBootstrap`, `AudioManager` — all local; no network layer exists).
- **No character replacement:** explorer + 8 survivors unchanged.

## 5. Future asset options (not required for this delivery)

1. **SVG sticker pack** (star/sparkle/heart/gem) to replace font-glyph stickers (`✦ ★ ✚ ❤`). Would remove device-glyph variance. Any pack must be OFL/CC0 and bundled under `assets/art/stickers/`. The `make_sticker` factory already centralises the call sites.
2. **Gold-frame boy variant** (closer to the reference jungle-sign icon). Would require a new approved illustration of the same explorer identity — needs client sign-off per brief §7 ("do not replace the established character identity without approval"). Current `explorer_hero.svg` is the approved identity.
3. **Warped checkerboard shader** (perspective warp). Would need a `CheckerWarp` shader + tiling texture. Flat checker was chosen for seamless tiling and 540 px legibility.

## 6. Verification

- `assets/` diff in this change: **zero files added/modified** (procedural-only). `FIGULEXORA_PLANNING/VISUAL_UPGRADE/OPEN_SOURCE_ASSET_LICENSE_REGISTER.md` remains the master register; this file is the redesign delta.
- Offline check: Godot import is local (`assets/*.import`); `checker_texture` is runtime-generated (no import needed). The app runs with no network (verified: no `HTTPRequest`/API calls in `scripts/`).
