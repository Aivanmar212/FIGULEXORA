# Character 3D Production Pipeline (FIGULEXORA)

## Status
**No final client-matched 3D character GLBs were produced in this pass.** A reusable pipeline spec and in-game 3D presentation integration were implemented (see below). Final assets require Blender/modeling/rigging from client PDF references.

## Survivors (8, identities preserved)
| ID | Name | Expected GLB | Notes |
|---|---|---|---|
| adrian | Adrian | `res://assets/characters/3d/adrian.glb` | Preserve client reference identity |
| ruby | Ruby | `res://assets/characters/3d/ruby.glb` | |
| kai | Kai | `res://assets/characters/3d/kai.glb` | |
| aivan | Aivan | `res://assets/characters/3d/aivan.glb` | |
| dimple | Dimple | `res://assets/characters/3d/dimple.glb` | |
| flor | Flor | `res://assets/characters/3d/flor.glb` | |
| kate | Kate | `res://assets/characters/3d/kate.glb` | |
| marie | Marie | `res://assets/characters/3d/marie.glb` | |

## Blender → Godot (GLB/glTF) spec
- **Format:** `.glb` (binary glTF 2.0), Y-up in Godot conventions verified on import.
- **Scale:** consistent real-world-ish stylized scale; character fits ~1.6–1.8m reference; pivot at feet center.
- **Topology:** mobile-optimized (target low–mid poly per character; document actuals). Single skinned mesh preferred where practical; separate accessories allowed if batched sensibly.
- **Materials:** PBR/simple Principled materials; texture sizes appropriate for Android (prefer 512–1024 atlases where possible); avoid excessive material slots.
- **Animations (names):** `Idle` (loop, required), `Selected` or `Wave` (optional). Keep clips short/clean.
- **Art direction:** original stylized 3D matching client PDF references (recognizable identity, clothing/accessories, proportions). **Do not use random unrelated models.**
- **Licensing:** only original or properly licensed source assets; record in `PHASE3_ASSET_CREDITS_AND_LICENSES.md`.

## Godot import/integration
- Place GLBs in `assets/characters/3d/`.
- Runtime integration: `scripts/ui/character_stage_3d.gd` checks `ResourceLoader.exists("res://assets/characters/3d/%s.glb" % id)` and instances the `PackedScene` when present; plays `Idle` if an `AnimationPlayer` with that clip exists.
- **Fallback (current, when GLB missing):** procedural 3D podium/stage + lit rotating portrait-card proxy (uses existing portrait texture). This is a 3D in-game presentation, **not** a final rigged character model.
- Integrated into `scripts/screens/survivor_screen.gd` spotlight (updates on selection). Solo/group selection logic and `SurvivorCard_*` contracts preserved.

## QA checklist per model
- [ ] Identity matches client reference
- [ ] Scale/pivot/materials correct in Godot
- [ ] `Idle` loops cleanly
- [ ] Android import/size acceptable
- [ ] Credits/licenses recorded
- [ ] Selection spotlight and name flows work in Solo/Group