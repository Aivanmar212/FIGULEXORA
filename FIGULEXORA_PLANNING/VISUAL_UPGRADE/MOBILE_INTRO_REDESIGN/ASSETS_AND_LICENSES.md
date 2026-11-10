# Asset & License Register — MOBILE_INTRO_REDESIGN

**Statement:** No third-party or external assets were downloaded or integrated in this phase.
No new plugins, no GDExtension libraries, no network fetches, no URL-based resources.
All new artwork is original SVG drawn specifically for FIGULEXORA (project-owned).

| # | Asset | Type | Origin | Author | License | Attribution required |
|---|---|---|---|---|---|---|
| 1 | `assets/art/backgrounds/bg_intro_splash.svg` | SVG artwork, 1080×1920 | Original (this project, 2026-11-09) | FIGULEXORA team | Project-owned | No |
| 2 | `assets/art/backgrounds/bg_intro_welcome.svg` | SVG artwork, 1080×1920 | Original (this project, 2026-11-09) | FIGULEXORA team | Project-owned | No |
| 3 | `assets/art/ui/logo_compass.svg` | SVG badge, 256×256 | Original (this project, 2026-11-09) | FIGULEXORA team | Project-owned | No |
| 4 | `assets/fonts/Baloo2-Variable.ttf` | Font (bundled earlier) | Bundled in project (earlier phase) | Ek Type / et al. | **SIL Open Font License 1.1** | No (license text included in repo: `assets/fonts/`) |
| 5 | `assets/fonts/Nunito-Variable.ttf` | Font (bundled earlier) | Bundled in project (earlier phase) | Vernon Adams / et al. | **SIL Open Font License 1.1** | No (license text included in repo: `assets/fonts/`) |
| 6 | `assets/characters/3d/*.fbx` (8 rigs) | 3D characters | Bundled in project (prior phase) | Project team | Project-owned | No |
| 7 | Pedestal/podium meshes & procedural materials | 3D (generated at runtime by `character_stage_3d.gd`) | Original (this project) | Project team | Project-owned | No |

## Verification notes
- SVG files contain no `<image>` references, no external `xlink:href`, and no fonts — they render identically on every platform.
- No `NOTICE`/`LICENSE` additions are required because nothing was added under an external license.
- The pre-existing `ui_kit.checker_texture` (blue-white checkerboard) was **not** used by the redesigned intro; it remains untouched for any legacy consumers.
- Project export preset `export_presets.cfg` is unchanged by this phase (Android, landscape, arm64-v8a, `screen/orientation="landscape"`).
