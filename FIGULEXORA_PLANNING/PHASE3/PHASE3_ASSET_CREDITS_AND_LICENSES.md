# PHASE 3 — ASSET CREDITS AND LICENSES (living document)

**Policy:** original or properly licensed only; no client screenshot reuse; no ripped commercial assets; every shipped file has an entry here before release sign-off. **Current shipped assets: all ORIGINAL (this project, 2026-11).** No third-party asset has been downloaded or embedded yet. This document will grow as assets are sourced.

## 1. Current assets (all original, temp-quality, Phase 5 will replace/upgrade)
| File | Type | Origin | License | Where used | Mod |
|------|------|--------|---------|-----------|-----|
| assets/ui/app_icon.svg | icon art | original, this project | MIT-with-project (see repo) | app icon (placeholder) | full |
| assets/art/backgrounds/bg_splash.svg | 2D background | original | same | splash | full |
| assets/art/backgrounds/bg_home.svg | 2D background | original | same | home | full |
| 3D diorama (terrain, palms, rocks, plane, gate) | procedural 3D | original, in-code | same | world scene | full |
| PoC UI kit (ui_kit.gd, parchment/button styles) | code+shape style | original | same | all screens | full |
| TimerRing, fonts = Godot default | component/system font | Godot 4.7.2 MIT | MIT (engine) | all | n/a |
| FIGULEXORA_RELEASES/*.apk | build | this project | n/a | distribution | n/a |

## 2. Font plan (needs download — license check before use)
| Candidate | Source | License | Use |
|-----------|--------|---------|-----|
| Baloo 2 ExtraBold | Google Fonts / GitHub | OFL | sign headers |
| Nunito ExtraBold | Google Fonts | OFL | body |
| (Brand arch face: commissioned or OFL display serif) | TBD | TBD | splash/logo |

## 3. Open-source asset candidate shortlist (NOTHING DOWNLOADED — evaluation only)
| Source | Typical license | Use case |
|--------|-----------------|----------|
| Kenney.nl | CC0 | props (crates, rocks), UI icon packs ("UI Pack" 1.0+), audio ("Interface Sounds" CC0), particles |
| Poly Haven | CC0 | HDRI sky, wood/rock textures (2K/1K) for 3D dioramas |
| ambientCG | CC0 | PBR textures (bark, leaves, stone, water) |
| OpenGameArt.org | varies per asset (CC0/CC-BY/CC-BY-SA) | replace_react danimated water, misc props — each asset's license checked individually |
| Freesound.org | CC0/CC-BY | click/ding/swoosh SFX; attribution file required for CC-BY |
| Blender Cloud | CC-BY/CC-BY-SA (some CC0) | rigged character bases — only if fully license-compatible and attribution recorded |
| Godot community | varies (MIT commonly) | addons — must be MIT/compatible for inclusion |

**Verification rule:** before any asset is imported into `assets/`, its license page is snapshotted (URL + date) into this file; CC-BY-SA assets are rejected for this project (share-alike contamination); unclear licenses are rejected; AI-generated assets allowed only as internal reference, never shipped without provenance note and human final pass (D-26 workspace policy).

## 4. Attribution block (ships in docs/ and in an in-game "Credits" panel, Phase 6)
Exact text will be assembled at Phase 6 once assets stabilize. Template entries already exist above.

## 5. Known issues
- Current icon is placeholder; D-23 ratified original icon art required for release.
- No audio assets yet (Phase 6); current build has zero sound — a documented gap, not a feature.
- TAGORA_dev SVGs were NOT reused (correct); Phase 5 may commission fresh art in their *style direction* instead.
