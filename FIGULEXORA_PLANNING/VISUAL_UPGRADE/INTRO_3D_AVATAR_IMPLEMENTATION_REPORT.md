# FIGULEXORA — Intro / 3D Avatar Implementation Report

**Phase:** B (intro + avatar) of the post-pilot visual upgrade.
**Date:** 2026-11-09 · **Engine:** Godot 4.7.2 · **Orientation:** landscape (unchanged).

---

## 1. Result

The opening screen now presents a **real, skeletal 3D explorer** standing on a lit podium inside the adventure backdrop. The character-selection screen reuses the same stage, so a 3D preview is visible the moment the screen opens and updates on every tap. The 2D portrait remains only as an honest fallback if a rig asset is missing.

Evidence (regenerated this phase):

- `screenshots/ui_modernization/01_splash_modern.png`
- `screenshots/ui_modernization/05_character_selection.png`

## 2. Files changed

| File | Change |
|---|---|
| `scripts/ui/character_stage_3d.gd` | Rewritten. Up-axis detection, auto-fit, grounded placement, podium + ring, contact shadow, 3-point lighting, filmic environment, procedural skeletal idle, relaxed rest pose, 2D fallback retained. |
| `scripts/screens/splash_screen.gd` | Hosts the stage in a `SplashHero` SubViewportContainer (560×440, viewport 640×522, transparent background). Spacing rebalanced so the loading bar no longer collides with the podium. |
| `scripts/screens/survivor_screen.gd` | Preview now always uses the shared stage (the legacy `Survivor3D` scene assumed Y-up GLB and rendered nothing). A default survivor is configured on entry. |
| `scenes/splash/splash.tscn` | Unchanged (still the host scene). |

No gameplay script, save schema, question data, navigation path or screen transition was modified.

## 3. How the avatar is presented

### 3.1 Orientation and scale
- The imported FBX is detected as Z-up (`size.z > size.y * 1.2`) and rotated −90° around X.
- Height is normalised to `TARGET_HEIGHT = 1.72` m so every survivor sits at the same eye line regardless of export units.
- The model is centred on X/Z and its lowest vertex is placed on the podium top, so no character floats or sinks.

### 3.2 Staging
- White cylinder podium with a FIGULEXORA accent ring (emissive, low energy).
- Contact-shadow disc under the feet for grounding.
- Camera at (0, 1.18, 3.15), FOV 33 — head-to-toe with headroom for the logo above.
- Turntable rotation 0.28 rad/s; the camera also drifts ±6 mm vertically for parallax.

### 3.3 Lighting and materials
- Key, fill and rim lights plus a filmic `WorldEnvironment`; ambient tuned so the untextured FBX materials keep their authored colours.
- `_tune_meshes` lifts roughness to 0.72 and adds a 0.35 rim so armour/edges catch light on a phone screen.
- Shadows are intentionally disabled on the avatar in the SubViewport (mobile cost); the painted contact shadow supplies grounding.

### 3.4 Idle animation (skeletal, procedural)
The rig ships without animation clips, so the stage drives bones directly every frame through `_pose()`:

| Bone | Motion |
|---|---|
| `Chest`, `Torso` | breathing (scale of rotation around X, ~0.35 s cycle) |
| `Hips`, `Abdomen` | slow weight shift |
| `Neck`, `Head` | gentle look drift |
| `UpperArm.L/R`, `LowerArm.L/R` | small counter-sway, phase-offset per side |

**Rest pose fix:** the T-pose was visually wrong for a hero shot. A world-axis swing is converted into each bone's local space (`_world_swing`) and applied as a rest offset before the idle: `UpperArm.L` +1.15 rad, `UpperArm.R` −1.15 rad around world Y, with a small elbow bend. The correct axes were found empirically with a temporary render probe (four candidate poses per side, removed after use) because the left/right bone frames are not mirrored the way a naive implementation assumes.

## 4. Splash composition

- Lockup → tagline → 3D hero → progress bar → CONTINUE, top to bottom, with one spacer above the hero and one below it.
- The hero container is 560×440 so the podium sits above the progress bar instead of behind it.
- Routing is untouched: CONTINUE still runs `_go_next()` with the same welcome/home logic.

## 5. Character selection

- The preview viewport is filled on entry with the first survivor and updates on tap.
- Survivor cards, START gating, naming flow and save writes are unchanged.

## 6. Known limitations

1. **No authored animation clips.** Idle is code-driven skeletal animation. Walking/running/interaction clips are not part of the shipped asset set; the stage exposes named bones so clips can be layered later without rework.
2. **FBX provenance is still undocumented** — see `OPEN_SOURCE_ASSET_LICENSE_REGISTER.md`. The assets are used, not redistributed.
3. The splash avatar is one instance; no LOD is needed at this cost, but no runtime FPS measurement exists on a physical Android device (none available in this environment).
4. The 2D portrait fallback is still reachable if a rig file is removed; it is deliberately preserved as an honest degrade path.

## 7. Verification

- All 512 existing checks pass after the change: flow 34, m3 146, m4 163, nav_flow 49, nav_stab 120.
- Screenshots regenerated and inspected at 960×540 capture resolution (1920×1080 canvas).
- No APK export performed, per instruction.
