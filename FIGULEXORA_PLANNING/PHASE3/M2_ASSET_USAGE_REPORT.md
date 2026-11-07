# M2 — ASSET USAGE REPORT

**All shipped assets are original to this project. No external asset was downloaded or embedded this milestone. No client PDF image was reused.**

## 1. Assets created in M2 (original)
| Asset | Path | Type | License |
|-------|------|------|---------|
| Explorer hero illustration | assets/art/characters/explorer_hero.svg | 2D vector (hand-authored) | This project (broad grant in-repo) |
| 8 survivor portraits | assets/art/characters/{adrian,ruby,kai,aivan,dimple,flor,kate,marie}.svg | 2D vector (generator-authored, `tools/audio_gen`-style approach via `gen_portraits.py`) | This project |
| 3D diorama (terrain, palms, plane, rocks, gate, coin, explorer rig) | code-built in `scripts/screens/world_screen.gd` | procedural 3D | This project |
| UI kit styles (parchment, planks, buttons, medallions, progress bars) | `scripts/ui/ui_kit.gd` | code | This project |
| Splash art (from Phase 2, unchanged) | assets/art/backgrounds/bg_splash.svg | 2D vector | This project |
| Home cove art (from Phase 2, unchanged) | assets/art/backgrounds/bg_home.svg | 2D vector | This project |
| App icon (Phase 2 placeholder) | assets/ui/app_icon.svg | 2D vector | This project |
| 10 SFX (click/open/close/select/correct/wrong/unlock/star/transition/complete) | assets/audio/sfx/*.wav | synthesized WAV @22.05 kHz mono (`tools/audio_gen/generate_sfx.py`) | This project — synthesized, no samples |
| Character data (8 survivors) | data/characters.json (roles: Trailblazer, River Ranger, Sky Watcher, Gear Master, Word Wizard, Trail Healer, Signal Whistler, Map Scholar) | data | This project |

## 2. Fonts
None bundled yet — engine default font in use; **flag:** client typography requires licensed OFL faces (Baloo 2 / Nunito proposed). Licensing must be confirmed before M5 ships release art.

## 3. Candidate open-source libraries (evaluated, NOT downloaded — for M6)
| Source | License | Intended use |
|--------|---------|--------------|
| Kenney (Interface Sounds; UI Pack) | CC0 | SFX polish, icon packs |
| Poly Haven | CC0 | HDRI/textures for 3D dioramas |
| ambientCG | CC0 | PBR textures (bark, leaves, water, stone) |
| Freesound | CC0/CC-BY (per asset) | UI SFX, crowd/ambience |
| Godot engine default theme font | engine MIT | debug only |

**Policy enforced:** no CC-BY-SA assets (share-alike contamination) unless explicitly accepted by the owner; every incoming asset will be recorded in PHASE3_ASSET_CREDITS_AND_LICENSES.md before use.

## 4. Known gaps
No music (M6) · no licensed fonts (M5/M6) · no portraits at final art quality (all 8 are flat-style PoC quality — deliberate, M5 replaces) · app icon placeholder (D-23 commissioned art outstanding — user decision) · explorer hero colors ungraded to the client's richer palette.
