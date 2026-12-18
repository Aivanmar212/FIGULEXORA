# FIGULEXORA — Phase 5.0.1 Report: Water and Seabed Foundation Repair

**Branch:** `wip/pre-world-map-transform`
**HEAD:** `24253d26cd32039a1d2c9d6904f17632951925ae` (unchanged — no commits made)
**Engine:** Godot 4.7.2 stable (`ed1daf0bf`), renderer `gl_compatibility`
**Date:** 2026-11-11
**Scope:** water / seabed / shoreline only. No mission, marker, bridge, vegetation, landmark, camera, or save changes.

---

## 1. Initial problems (from Gate 0)

| # | Problem |
|---|---|
| 1 | Ocean read as flat pale mint; no depth, no surf; a yellow-green band at the waterline. |
| 2 | A `90 × 1.4 × 80` box with the **`grass_b`** material sat under the translucent surface. |
| 3 | Sand covered only **1.4–2.9%** of frame (client reference measures ~8.7%). |
| 4 | Shader "depth" was `sin()` noise on UV — unrelated to actual water depth. |

## 2. Root-cause findings (verified)

1. **Green seabed.** `_build_terrain_mesh()` ended with
   `_box(Vector3(90, 1.4, 80), "grass_b", ...)` whose top face sits at y = −0.75, directly beneath a 0.72–0.88 alpha surface. Every water-colour change since Phase 4.2 was blended over a lawn.
2. **No usable geometric depth.** The heightfield's open-water floor bottoms out at only **−0.85** while the surface is at **−0.08** — a water column of at most **0.77 units**. Height-based depth could never produce a navy basin, which is why the shader had fallen back to UV noise.
3. **Mint waterline.** Terrain vertex colour applied `#A8D8C0` (pale mint) below y = 0.12, tinting the whole shoreline green before the beach band was reached.
4. **Beach band too narrow.** Sand began only below y = 0.42 with a 0.55 ramp, on a terrain whose beach shelf is flattened around y ≈ 0.08.

**Fix direction:** replace noise with a **baked coastline distance field** — a stable, grounded depth input derived from the real heightfield, independent of mesh height range.

## 3. Exact implementation changes

### 3.1 `assets/shaders/water_adventure.gdshader` (rewritten)

- New `shore_map` sampler (R8) plus `map_origin`, `map_size`, `shore_max_dist`, `surf_strength`, `wave_speed` uniforms.
- `varying vec3 world_pos` computed in `vertex()` via `MODEL_MATRIX`, so the depth lookup uses world XZ.
- Three-stop ramp: `shallow_color` turquoise → `mid_color` tropical blue → `deep_color` navy, driven by `smoothstep` over **metres from the coastline**.
- Animated sines retained but demoted to ±4.5% colour modulation — never the depth source.
- Shoreline surf: band `1.0 - smoothstep(0.10, 1.05, shore_dist)`, gated by `smoothstep(0.0, 0.22, shore_dist)` so surf fades out exactly at the land edge, broken up by a two-axis `wobble`, capped at 0.42 mix, with slow (`TIME * 0.41–0.55`) animation to avoid flicker.
- Fresnel foam reduced from 0.18 to 0.045; alpha raised to 0.90–0.97 so the seabed cannot tint the surface.
- `surf_strength = 0.0` is passed for the river ribbon (see 3.3).

### 3.2 `scripts/world/adventure_map_3d.gd`

| Change | Detail |
|---|---|
| New material | `_mat_s("seabed", Color("#0B2E47"), 1.0)` |
| Seabed box | `"grass_b"` → `"seabed"` |
| Wet-sand shallows | `#A8D8C0` @ 0.35 below y 0.12 → `#CBB98A` @ 0.55 below y 0.16 |
| Beach band | threshold 0.42 → **0.74**, ramp 0.55 → 0.60, colour `#F2E1B4` @ 0.95 |
| Submerged terrain | new: below y = −0.02, blend toward `#0C3149` (up to 0.9) |
| Shoreline field | new constants `SHORE_MAP_ORIGIN/SIZE/STEP/MAX_DIST`, `var _shore_map`, `_apply_shore_map()`, `_build_shore_distance_map()` |
| `_build_water()` | builds the shoreline map, applies uniforms, surf 1.0; fallback `StandardMaterial3D` recoloured to deep blue |
| `_build_river_channel()` | same shoreline uniforms with `surf_strength = 0.0` |

**Shoreline map:** 181 × 161 grid at 0.5 m spacing over the 90 × 80 ocean plane; land mask from `_height_at(x, z) > -0.06`; two-sweep chamfer distance transform (orthogonal 0.5, diagonal 0.7071); encoded to R8 as `distance / 16 m`. Built once at startup (~29k height samples), then sampled per-pixel in the shader. No external assets, no texture files, no APIs.

### 3.3 River

The river ribbon shares the shader; it now samples true distance-to-shore (shallow → turquoise) with surf disabled, so it reads as a lighter inland waterway against the deeper sea instead of being invisible. River geometry and path untouched.

## 4. Files modified

| File | Change |
|---|---|
| `assets/shaders/water_adventure.gdshader` | Rewritten (depth ramp + surf) |
| `scripts/world/adventure_map_3d.gd` | Seabed material, terrain colours, shoreline map, water/river material params |

Tooling added (new files, no production effect): `tools/_cap501.gd`, `tools/_cap501.tscn`.

## 5. Backups

`FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_5_0_1_BACKUP/`
- `adventure_map_3d.gd.bak` — 61,748 B
- `water_adventure.gdshader.bak` — 1,281 B

All earlier `PHASE_4_*_BACKUP` directories and screenshots remain untouched.

## 6. Screenshot inventory

**Pass 1 (first implementation, over-bright surf):**
`PHASE_5_0_1_SCREENSHOTS/{01..07}*.png` — 1920×1080 (portrait 1080×1920), 7 files, `err=0`.

**Pass 2 (tuned — the accepted result):**
`PHASE_5_0_1_SCREENSHOTS/pass2/`
| File | Size |
|---|---|
| `01_full_world_map_overview.png` | 1920×1080 |
| `02_main_island_and_shoreline.png` | 1920×1080 |
| `03_secondary_islands.png` | 1920×1080 |
| `04_ocean_depth_and_shoreline.png` | 1920×1080 |
| `05_river_and_bridges.png` | 1920×1080 |
| `06_mission_markers_and_landmarks.png` | 1920×1080 |
| `07_portrait_composition.png` | 1080×1920 |
| `previews/*.png` (7) | downscaled inspection copies |

Pass 1 was **not** overwritten; both passes are retained for comparison.

## 7. Before / after visual comparison

Same camera positions, same renderer. Percentages are 160 × 160 downsampled pixel classifications — a coarse instrument, used only for direction of change.

| View | Sand % (base → pass2) | "Pale mint" % | Mean RGB |
|---|---|---|---|
| 01 Overview | 1.4 → **2.3** | 8.4 → 10.3 | (97.5,181.5,162.8) → (89.9,168.9,161.3) |
| 02 Main island | 2.1 → **3.8** | 7.7 → 11.3 | (99.2,174.4,151.2) → (98.2,171.0,153.2) |
| 03 Secondary | 1.8 → **2.6** | 12.2 → 10.8 | (104.1,185.3,163.0) → (86.8,172.6,162.6) |
| 04 Ocean/shore | 2.4 → **3.3** | 7.1 → 9.2 | (91.5,177.3,161.7) → (85.9,160.8,157.2) |
| 05 River/bridges | 2.9 → **5.0** | 7.4 → 12.3 | (100.8,174.2,151.6) → (104.2,174.2,153.8) |
| 06 Markers | 1.5 → **2.5** | 9.9 → 9.7 | (102.3,179.9,162.0) → (89.5,168.8,160.7) |
| 07 Portrait | 2.3 → **2.7** | 16.9 → **8.1** | (115.2,190.1,148.0) → (100.6,189.4,148.9) |

**Direct visual inspection of all 7 pass-2 captures (images were viewed, not inferred):**

- **Water ✅** Yellow-green/mint surface gone. Clear shallow turquoise at the coasts → mid blue → deep navy in open water (`03`, `04` show a distinct navy basin). The surface is no longer a single flat field.
- **Seabed ✅** No green land tone shows through; submerged terrain now darkens toward deep water instead of reading as lawn.
- **Surf ✅ (with reservation)** A soft pale edge hugs the coast and follows real silhouettes; it is not a uniform outline and it fades at the land edge. Pass 1 was visibly over-bright, so it was reduced (band 1.55 → 1.05 m, cap 0.78 → 0.42, fresnel 0.10 → 0.045). It is improved but still broad in `02`/`07`.
- **Beach ✅ (partial)** Yellow sand strips are now visible along several coasts (`02`, `04`, `05`) where the baseline showed none. Coverage rose 60–75% relatively, but **still misses the ≥6% target** (best 5.0%).

**Requirement D target met?** No. Measured, not assumed: 2.3–5.0% against a 6% target.

## 8. Regression results (executed, final code)

Run twice — after pass-1 edits and again after the pass-2 tuning, both against the final working tree.

| Suite | Checks | Failed | Exit code |
|---|---|---|---|
| `flow_test` | 34 | 0 | 0 |
| `m3_test` | 146 | 0 | 0 |
| `m4_test` | 163 | 0 | 0 |
| `nav_flow_test` | 49 | 0 | 0 |
| `nav_stabilization_test` | 120 | 0 | 0 |
| **Total** | **512** | **0** | all 0 |

Matches the reported baseline (512/0). No test was modified or skipped.

## 9. Remaining defects (not in this scope)

| # | Defect | Owner phase |
|---|---|---|
| 1 | Sand coverage 2.3–5.0%, below the 6% target | needs a follow-up beach pass |
| 2 | Surf still broad/soft in the main-island and portrait views | tune with 5.0.1 follow-up |
| 3 | External vegetation 2.5–6.0 units vs 0.82-unit buildings; canopies occlude landmarks | 5.0.2 |
| 4 | Mission markers still float off their landmarks (`UI_POS` vs 3D world) | 5.0.3 |
| 5 | Bridges over-scaled/floating with no landfall | later |
| 6 | Flat green plates from `_build_distant_depth()` at frame edges | later |
| 7 | River still lacks bank separation at overview zoom | later |
| 8 | No Android device profiling; shoreline map adds ~29k height samples at load (startup cost unmeasured on device) | 5.5 |

## 10. Honest visual acceptance status

**CONDITIONAL.** Visual inspection *was* performed directly on all captures, and the two primary goals (kill the green seabed; give water a real depth ramp) are objectively achieved and measurable. Two sub-requirements are only partially met: beach coverage remains below the stated 6% target, and the surf band is still broader than ideal in close views. No claim is made that this matches the client reference overall — vegetation, markers, bridges, and camera composition remain outstanding.

## 11. Final status

- **IMPLEMENTATION:** Complete (Phase 5.0.1 scope)
- **REGRESSION:** Pass (512 checks, 0 failures, exit 0 ×5)
- **VISUAL ACCEPTANCE:** Conditional
- **DOCUMENTATION:** Complete

No Phase 5.0.2 work was started. No commit, branch change, reset, clean, or save modification was performed.
