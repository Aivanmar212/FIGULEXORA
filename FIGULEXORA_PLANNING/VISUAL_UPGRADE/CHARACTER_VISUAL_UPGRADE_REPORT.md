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

## Refinement pass 2 — actual status (honest)
- **Polished:** survivor cards remain the authoritative selection UI (`SurvivorCard_<id>`, solo/group logic preserved). No layout-breaking replacement.
- **3D character models (GLB/glTF):** **not created in this pass**. No rigged 3D characters or 3D animations were produced/imported. The project does **not** display final 3D character models from client references.
- **Reason:** quality 3D character creation (model/rig/material/animation) from references requires an art pipeline not completed to production quality here.
- **Remaining:** create original stylized 3D characters based on PDF references (preserve identities Adrian/Ruby/Kai/Aivan/Dimple/Flor/Kate/Marie), Blender→GLB/glTF, consistent materials/accessories, idle/selection animation, Solo/Group presentation; document sources/licenses. Device QA for 8-card grid/touch targets.