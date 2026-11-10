# Character Rig Audit — Phase 3

**Date:** 2026-11-09
**Method:** `tools/rig_probe.gd` (headless instantiate) `C:\Users\aivan\AppData\Local\Temp\opencode\rig_probe.log` + `character_stage_3d.gd` source.

## 1. Models (verified)

All 8 survivors: Node3D root → `CharacterArmature` → `Skeleton3D` + 4–5 `MeshInstance3D` meshes (Body/Head/Legs/Feet + Backpack for Adrian). No `AnimationPlayer`, no `AnimationTree`, **no animation clips** on any model. Formats: `assets/characters/3d/<id>.fbx` (all 8 `.fbx` + `.tscn` wrappers exist; no `.glb/.gltf`).

| ID | Meshes | Skeleton | Clip |
| :--- | :--- | :--- | :--- |
| aivan | Farmer_Body/Feet/Head/Pants | 62 | none |
| adrian | Adventurer_Body/Feet/Head/Legs + Backpack | 62 | none |
| ruby | Casual_Body/Feet/Head/Legs | 62 | none |
| kai | Beach_Body/Feet/Head/Legs | 62 | none |
| dimple | Casual2_Body/Feet/Head/Legs | 62 | none |
| flor | Worker_Body/Feet/Head/Legs | 62 | none |
| kate | Suit_Body/Feet/Head/Legs | 62 | none |
| marie | Punk_Body/Feet/Head/Legs | 62 | none |

## 2. Skeleton (verified — identical 62-bone rig)

`Root, Hips, Abdomen, Torso, Chest, Neck, Head, Head_end, Shoulder.L, UpperArm.L, LowerArm.L, Hand.L, [Index/Middle/Ring/Pinky/Thumb 2–4 + ends].L, Shoulder.R … Thumb3.R_end, UpperLeg.L, LowerLeg.L, Foot.L, Foot.L_end, UpperLeg.R, LowerLeg.R, Foot.R, Foot.R_end`

- **No face/eyelid/blink bones** — blink cannot be bone-driven; nod/tilt is the facial proxy.
- **Full fingers** (Index/Middle/Ring/Pinky/Thumb chains) — usable for wave/point/hold but small; arm + head carry the read.
- **Z-up authored** (~18 mm tall), flat `StandardMaterial3D` colours — `character_stage_3d.gd` already orients, scales to 1.72 m, grounds feet, tunes materials, adds podium + soft shadow + rim light.
- **T-pose bind; no A-pose bones** — arms relaxed via `_world_swing(UP, ±1.15)` (rest-basis conversion, avoids random rotations).

## 3. Existing animation

- `character_stage_3d.gd` `_idle()`: chest breathing (`Chest` X ±0.028), torso sway, hip/abdomen weight shift, neck/head look-around (±0.12 rad), arm sway + elbow bend. Turntable 0.28 rad/s. `character_stage_3d._play_idle()` attempts `AnimationPlayer` "Idle" variants — **no-op today** (verified absent). This is the correct fallback hierarchy: clip if present, else procedural.
- **Splash/Welcome/Home/Lessons (SVG):** static `TextureRect` + container tweens (panel pop, hover/press, float). No rig, no clipping — only scale/rotation safe.
- **Diorama / AdventureMap3D:** camera orbit + rotor + water shader `TIME`; no character motion.

## 4. Integration points (verified in source)

| Surface | Current | Rig available? |
| :--- | :--- | :--- |
| Splash (`SplashHero` gold frame) | `explorer_hero.svg` static | **Yes** — `aivan.fbx` |
| Welcome (`WelcomeHero` gold frame) | SVG static | Yes — survivor or `aivan` |
| Home (`ExplorerArt`) | SVG + float tween | Yes — could add stage (perf: one more viewport) |
| Survivor preview (`SurvivorPreviewViewport` → `CharacterStage`) | 3D rig idle + turntable | **Already live** |
| Lessons (`_explorer` TextureRect, 280×430) | SVG static | Yes — stage viewport port |
| Play/Learn/Explore (dioramas) | camera orbit only | N/A (environments) |

## 5. Capability verdict

**Usable rigs: 8/8. Clips: 0/8. Blinking/face: unsupported. Procedural is the only safe path** — exactly what `character_stage_3d.gd` already does for idle. Phase 3 extends it with a state overlay (see `ANIMATION_SYSTEM_DESIGN.md`); no clip hunting, no `AnimationTree` nodes (nothing to tree to), no random bone rotations (world-swing conversion + small euler deltas ≤1.35 rad).
