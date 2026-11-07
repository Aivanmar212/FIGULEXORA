# PHASE 1 — ASSET PIPELINE SPECIFICATION

**Rule (from approved direction §A):** Blender → GLB/glTF for 3D; Krita/SVG for 2D; original or properly licensed artwork only; the PDF is a *reference*, never a source to crop from.

---

## 1. Pipeline overview
```
Blender (.blend) ──export──> assets/art/3d/*.glb ──Godot import──> scenes/world/*.tscn
Krita (.kra)     ──export──> assets/art/backgrounds/*.png (premultiplied)
SVG (Inkscape/   ──direct──> assets/art/ui/*.svg  (icons, nine-patches, glyphs)
 from assets)
Fonts (OFL)      ──────────> assets/fonts/*.ttf   (check licenses!)
Audio (sourced/  ──encode──> assets/audio/{sfx,music}/*.ogg (44.1 kHz mono SFX)
 created)
Krita (.kra)     ──────────> assets/art/characters/*.png  (transparent, ≥512²)
                            assets/art/badges/*.png · assets/art/items/*.png
Manifest         ──────────> docs/art-provenance/PROVENANCE.md (per-file origin+license)
```

## 2. Folder → purpose (skeleton already created in workspace, empty)
| Folder | Contents | Format |
|--------|----------|--------|
| `assets/art/characters/` | 8 survivors + explorer rig textures | PNG α |
| `assets/art/backgrounds/` | Full-bleed landscape scenes (home cove, jungle, river, repair yard, cockpit, endings) | PNG (painted) |
| `assets/art/ui/` | Panels (parchment/wood nine-patch), buttons, frames, logo lockups | SVG + PNG |
| `assets/art/badges/` | 5 badge emblems | PNG α |
| `assets/art/items/` | 15 Explorer-Bag items | PNG α |
| `assets/art/effects/` | Star bursts, sparkles, water droplets (optional) | PNG α / sprite sheets |
| `assets/audio/sfx/` | click, correct, wrong, unlock, star, page, splash | OGG |
| `assets/audio/music/` | (optional) one loop ≤ 2 MB | OGG |
| `assets/fonts/` | body + display fonts (OFL/custom-licensed) | TTF/OTF |

## 3. Style frame order (each is a user gate)
1. **Splash + Home** (splash art, logo lockup, cove backdrop) — gate P5-A
2. **Jungle Simile scene + world map parchment** — gate P5-B
3. **River + Repair + Mastery cockpit** — gate P5-C
4. **UI kit complete** (panels, buttons, pills, bars, all icons) — gate P5-D
5. **Badges + items + celebration** — gate P5-E

## 4. Technical budgets (enforced at import)
| Asset class | Budget |
|-------------|--------|
| GLB per biome | ≤ 60 k triangles |
| Texture max | 2048² (1024² preferred); ASTC 6×6 when Vulkan confirmed |
| Character portrait | 512² α PNG (or 1024² for splash) |
| Background | 1920×1080 or 2560×1440 painted PNG ≤ 2 MB each |
| UI SVG | viewBox-normalized; ≤ 40 KB each |
| SFX | ≤ 100 KB each; OGG q4 |
| Total art+audio payload | ≤ 25 MB (excluding 3D meshes) |

## 5. GLB export checklist (Blender → Godot)
- Apply transforms; +Y up; -Z forward (Godot is +Y up, -Z forward) ✔ default glTF
- Bake lightmaps for static props (or use hemisphere+dir light in-engine; no realtime GI)
- Materials: glTF metallic-roughness only; no Blender-only node hacks
- Name meshes/nodes consistently (`Prop_Barrel_01`, `Gate_01`) — Godot keeps names
- One `.blend` per biome + shared `kit.blend`; keep textures external to GLB when reused

## 6. Provenance & licensing (mandatory file)
`docs/art-provenance/PROVENANCE.md` table: `file | type | origin (original/AI-assisted/licensed/CC0) | license | author | date | notes`.
- AI-generated references are allowed **as references only** — shipped art must be created/validated by a human pipeline with recorded provenance. 🔴 R-01 ratification required (AI-assistance policy + any stock assets).
- No copyrighted characters, logos or game assets from any existing title.
- Fonts: OFL or commissioned (record license URL + author).

## 7. Naming conventions
`lower_snake_case` files; `ui_`, `icon_`, `bg_`, `char_`, `badge_`, `item_` prefixes; Godot `.import` files stay untracked (`assets/.godot/` excluded); SVG originals are source of truth — never edit exported PNGs in place.

## 8. Godot import settings (policy)
- SVG: `svg/scale = 2.0` for crisp 2× at 1920×1080; `compress/mode = lossless`
- PNG art: lossless; mipmaps ON for 3D textures, OFF for UI
- GLB: `lightmap_texel_size = 0.05`; `light_baking` on static meshes
- Audio: OGG → loop off except music; `force_8_bit` OFF

## 9. What exists vs what is new (today)
| Item | Status |
|------|--------|
| Folder skeleton | ✅ created (empty) |
| Placeholder SVG art (104 files, 358 KB) | ❌ must NOT ship; usable only in Phases 1–4 dev builds |
| Y2K style frames | ❌ not started — Phase 5 |
| Provenance file | ❌ created in Phase 5 kickoff (template now, rows later) |
| Icon art (adaptive) | 🔴 D-23 |
| Audio | ⚪ placeholder beeps exist (generate_sfx outputs) — not licensed-clean for release; Phase 5 replaces |
