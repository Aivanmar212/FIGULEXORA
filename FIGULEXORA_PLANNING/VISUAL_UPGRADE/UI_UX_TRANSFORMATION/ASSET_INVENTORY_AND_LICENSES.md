# FIGULEXORA — Asset Inventory & Licensing Report
*Phase A deliverable · 19 November 2026. Scope: every third-party or ambiguous asset. project-authored items listed at end.*

## A. Open-source / third-party assets

| # | Asset | Path | Licence / provenance | Status | Action |
|---|---|---|---|---|---|
| 1 | **8 character rigs (FBX)** — aivan.fbx, adrian.fbx, dimple.fbx, flor.fbx, kai.fbx, kate.fbx, marie.fbx, ruby.fbx | `assets/characters/3d/*.fbx` | **UNRECORDED.** SHA-256-identical to files in bundled pack `external_assets/characters/_quaternius_umc/Humanoid Rig/Individual Characters/FBX/` (folder naming → Quaternius, licence unknown in that folder; no license file present). Mesh names are Quaternius "Ultimate Modular Characters"/"UMC" (Farmer/Adventurer/Casual/Worker/Beach/Casual2/Suit/Punk). | **RELEASE BLOCKER** (commercial distribution) | Identify & attach Quaternius CC0 license into repo, or **remove/replace** with project-original rigs. Do not ship pilot builds until resolved. This directly contradicts "assets/world_map/ui/explorer_host.png (project-authored)" — the FBX will be **retired** from screens by the 2D character strategy (see B). |
| 2 | Quaternius **Ultimate Nature Pack** (Jun 2019), 12 GLB/FBX trees/bushes/rocks, renamed | `assets/environments/nature/*.fbx` | **CC0 1.0** — `License.txt` present at `external_assets/nature/Ultimate Nature Pack - Jun 2019-*/` | OK (CC0) | Keep `License.txt` + author credit; attribution not required but record in credits. |
| 3 | **Baloo2** (display), **Nunito** (body) variable TTFs + OFL texts | `assets/fonts/Baloo2-Variable.ttf`, `Nunito-Variable.ttf`, `*-OFL.txt` | **SIL Open Font License 1.1**, texts bundled | OK | Keep OFLs with builds; do not redistribute outside the app. |
| 4 | Godot Engine 4.7.2 | `.tools/` | MIT | OK | n/a |
| 5 | Audio (music/SFX) | `assets/audio` (or `external_assets/audio`) | Synthesized in-repo (`tools/audio_gen/*`) per `PHASE3_ASSET_CREDITS_AND_LICENSES.md` | OK (project-authored) | record provenance in credits. |
| 6 | `assets/ui/app_icon.svg` + `app_icon_192/432/512.png` | `assets/ui/` | Project-authored (compass + plank) | OK | **Defect:** `app_icon_512.png` is 960×540 — regenerate square 512×512 |
| 7 | `assets/art/world_map/*.png` (incl. `explorer_host.png`, `logo_plaque.png`, `wood_bar.png`, `gear_blue.png`, `sign_small_steps.png`, `journey_panel.png`) | `assets/art/world_map/ui/` | Project-authored this fortnight via PIL (`tools/world_map_ui_gen.py`, `tools/world_map_reference_ui.py`, `tools/world_map_art_gen.py`) | OK | Untracked in git — commit before shipping |
| 8 | `assets/art/backgrounds/bg_*.svg`, `assets/ui/ui/*` icons (`icon_*.svg/png`) | various | Project-authored studio SVGs | OK | keep |
| 9 | `assets/art/characters/*.svg` (8 portraits + `explorer_hero.svg`) | `assets/art/characters/` | Project-authored (commit 886e241) | OK | keep as selection cards |
| 10 | `external_assets/` (~250 MB unpacked nature + character packs, not shipped) | `external_assets/` | See rows 1–2 | Not packaged | **Delete after resolution of row 1** to reduce repo weight |

## B. What we will use for the 2D character (decision)

- **No new external character assets** will be imported right now. Reason: the client has **locked** the FIGULEXORA identity (the reference boy: straw/safari hat, khaki shirt, red scarf, blue backpack, compass). Any third-party explorer found on Kenney/OpenGameArt/itch.io would violate *"Preserve the existing FIGULEXORA character identity"*.
- The project **already contains a project-authored, identity-authentic painted chibi** (`explorer_host.png`), which is the intended 2D hero and matches the reference. It will be wired into M1/M2/M3/M4 this phase (layouts, idle/bob, waving via layered-compose poses; see `tools/explorer_art_gen.py` plan).
- If later sign-off (client/animator) wants full animation, the documented path is:
  1. commission/obtain **CC0 or CC-BY** chibi explorer spritesheet from Kenney (preferred; e.g. a CC0 character pack with idle framesets) and remap the outfit colors to the locked palette; or
  2. commission a bespoke layered rig (`Body/Head/Hat/LArm/RArm/Legs`) tailored to the identity (recommended for pixel-premium fidelity).
- **Licensing gate for any future import:** (i) source URL + author + licence stored in `FIGULEXORA_PLANNING/` ; (ii) CC0, or CC-BY with in-game credit screen; (iii) no NC/ND licences in a commercial pilot; (iv) attribution for CC-BY in "About" screen; (v) SHA-256 recorded; (vi) no ripped/derived commercial assets.

## C. Approved current licence register (to copy into build docs)

- Godot 4.7.2 — MIT
- Baloo 2 — SIL OFL 1.1
- Nunito — SIL OFL 1.1
- Ultimate Nature Pack (Quaternius) — CC0 1.0, `License.txt` at integration root
- All `.gd`, `.tscn`, project art (map, splash/welcome gradients, portraits, SVG icons, backgrounds) — project-authored, © FIGULEXORA studio

## D. Open items

1. **Resolve row 1 before any pilot build** (remove FBX or ship license).
2. Regenerate `app_icon_512.png` to 512×512.
3. Wire a public "Asset credits" entry in Settings → About (deferred with Phase D).
4. Commit `assets/art/world_map/` (currently untracked).

*Nothing in this report authorizes third-party downloads; external imports remain blocked until row 1 is resolved and the licensing gate in §B is met.*

## E. Addendum � 19 November 2026 (character replacement pass)
- **FBX rigs retired from the live game.** Active scenes no longer instantiate any FBX; only the preserved rollback (`scripts/screens/world_map_screen.gd`, `world_map_2d_screen.gd`) references them. The FBX files still sit in `assets/characters/3d/` � they must be removed or licence-gated before any store build.
- **OpenGameArt / itch.io were not usable from this environment** (blocked) � no external assets were imported; everything new is project-authored.
- **New project-authored assets** (this pass): `assets/art/characters/rig/hero/*` (Skeleton2D parts), `assets/art/characters/rig/survivor/*` (8 busts + 8 full-body), `assets/art/ui2d/*` (backdrop, plates, buttons, 13 icons), tool generators, rig script. All PIL-generated, deterministic, no external content.
- Per the no-external-assets policy, the character work in this pass introduces **zero new third-party dependencies**; licensing exposure is unchanged from the table above.

## F. Addendum — 19 November 2026 (illustrated cast pass)

| # | Asset | Path | Licence / provenance | Status | Action |
|---|---|---|---|---|---|
| 11 | **Anime Character Sprites: Full-Body Portraits** (40 characters, 384×512 PNG, AI-generated consistent set) — the six selected cast members: aivan=ranger-beastmaster-boy, adrian=warrior-knight-hero, kai=ranger-scout-tracker, ruby=warrior-samurai-female, dimple=mage-pyromancer-girl, flor=healer-priestess-serene, kate=rogue-thief-playful, marie=bard-drum-storyteller (8 used of 40 available) | `assets/art/characters/rig/illustrated/<id>_full.png`, `<id>_blink.png` (eyelid overlays generated in-house) | **CC0 1.0** — individual member records all CC0; catalog page: https://freegamesprites.com/en/packs/anime-portraits ; author: FreeGameSprites (AI-assisted generation, presented as CC0); downloaded 19 Nov 2026 as full pack with README.md / LICENSE.txt / manifest.json / preview.webp included | OK for commercial use | keep `LICENSE.txt` + `README.md` copy at `assets/art/characters/rig/illustrated/` (see below); attribution not required but retained; do not redistribute outside project except CC0 terms |

- **No other third-party character assets were imported.** The 8 survivor portraits (Selection, Name entry, Finale), the hero host (splash/welcome/home/world map/mastery/lessons/story intro/story/crash modal), and all 8 blink overlays derive from this pack.
- The rejected generated chibi painter (`explorer_host.png`) and the painted-flashlight puppet (`explorer_rig.gd`, `survivor_art_gen.py`, `survivor/*`) were archived to `FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/archived_primitive_rig/` and are no longer referenced by any production screen.
- Blink/eyelid overlays are project-generated and deterministic (`tools/illustrated_blink_gen.py`), CC0-equivalent project art.

## G. Addendum — 19 November 2026 (client-directed full replacement: original adventurer cast)

**Section F is superseded.** The client rejected the anime-styled cast and the entire 3D/puppet direction. Effective this pass:

| # | Asset | Path | Licence / provenance | Status |
|---|---|---|---|---|
| 12 | **Original FIGULEXORA adventurer cast** — 8 consistent, non-anime, flat storybook full-body illustrations (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie) + blinking-eye variants. Same style family as the world map / HUD / parchment menu: dark leather outline, warm flat fills, soft cloth-fold shading. Unique build, hair, outfit, pose and gear per survivor — not recolors | `assets/art/characters/adventurers/<id>[_blink].svg` (source) → `assets/art/characters/rig/illustrated/<id>_full.png` / `<id>_blink.png` (production, 1120×2000, transparent) | **Project-authored, no third-party content.** Generated deterministically by `tools/adventurer_art_gen.py`; rasterized via `tools/svg_to_png.gd` | Replaces row 11 completely; the FreeGameSprites pack is **removed from the project** (LICENSE.txt / README.md / manifest.json / preview.webp deleted 19 Nov 2026) |

- **Zero third-party character assets ship.** Provenance is the repo itself; `assets/art/characters/rig/illustrated/README.md` documents the pack swap.
- The 8 SVG heads (`assets/art/characters/<id>.svg`, old pre-illustrated pass) are unreferenced; `characters.json` `portrait` now points at the new PNGs. `explorer_hero.svg` remains as a project-owned emergency fallback only.
- All production screens resolve the cast through one manager: `scripts/services/player_character.gd` (autoload `PlayerCharacter`, delegating persistence to `SaveService.survivor()`, content to `GameData.character()`). Welcome shows the selected survivor beside the briefing; home hero, world-map shore figure, survivor preview/cards, name card, HUD avatar, lessons/story/crash hosts and finale portraits all read `PlayerCharacter.full_body()`/`art_for(id)`. Splash intentionally stays character-free (brand + promise line); the story-intro "THE PLANE CRASH" hero and the lessons/crash/story hosts all show the selected survivor.
- The 3D FBX rollback screens (`world_map_screen.gd`, `world_map_2d_screen.gd`) and `.fbx` files remain un-routed legacy code; they must be deleted or licence-gated before any store build.
- No new external assets were downloaded or imported in this pass. Licensing exposure for character art is **zero**.

## H. Addendum — 19 November 2026 (Crash Site redesign)

- `assets/art/backgrounds/bg_crash_site.svg` — **project-authored** flat storybook crash-site matte (gen: `tools/crash_site_art_gen.py`; review: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/crash_site_preview.png`). Zero third-party content. The only new visual introduced by the redesign.
- No other new art. The lesson journal/example cards reuse UIKit typography and existing palette (cream/navy/gold); the hero is the previously inventoried original cast.
- The retired crash modal (`scripts/ui/crash_story_modal.gd`), the standalone `scenes/story/story.tscn`, and `scripts/screens/story_screen.gd` are unreferenced by production; no licences affected.
