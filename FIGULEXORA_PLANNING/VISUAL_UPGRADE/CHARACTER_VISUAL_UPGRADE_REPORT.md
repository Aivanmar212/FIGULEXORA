# Character Visual Upgrade Report

## Client identity preserved
All **8 survivors remain exactly** (names/IDs/selection logic preserved): **Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie**. No characters were replaced with unrelated designs.

## Implemented
- **Survivor selection screen** (`scripts/screens/survivor_screen.gd`)
  - Modernized character cards: improved spacing, rounded corners, stronger selected/unselected states, shadow treatment, portrait frame, display-font names, wrapped roles.
  - Preserved interaction contract: card node names `SurvivorCard_<id>` (flow test checks all 8 exist), tap/touch selection, solo pick-one, group pick 2–4, roster/name flow, START gating, and navigation to name scene.
  - Uses existing original SVG portraits in `assets/art/characters/` (Adrian/Ruby/Kai/Aivan/Dimple/Flor/Kate/Marie) — no new character media imported.

## Group/Home presentation
- Group mode identity/roster behavior unchanged (`SaveService` group players/active turn). Home/group chips continue to display real saved data.

## Asset/licensing
- No new character art files added in this pass; existing character SVGs remain original project assets (see `PHASE3_ASSET_CREDITS_AND_LICENSES.md`). If custom enhanced portraits/3D avatars are added later, they must be original or properly licensed and credited.

## Final visual production pass — actual status (honest)
- **Integrated 3D character presentation (in-game):** `scripts/ui/character_stage_3d.gd` + `CharacterSpotlight` in `scripts/screens/survivor_screen.gd`. Loads `res://assets/characters/3d/<id>.glb` when present (plays `Idle` if available); otherwise renders a **3D fallback proxy** (lit podium + rotating portrait card) — appears in game, **not** a final rigged client character model.
- **Pipeline:** `CHARACTER_3D_PRODUCTION_PIPELINE.md` documents Blender→GLB/glTF specs for Adrian/Ruby/Kai/Aivan/Dimple/Flor/Kate/Marie.
- **3D character models (GLB/glTF):** **not produced in this pass**. No client-matched rigged 3D characters/animations imported. **Do not claim final 3D models exist.**
- **Contracts preserved:** `SurvivorCard_<id>` (8), solo/group 2–4, START/name/routing logic; flow/M3/M4 pass.