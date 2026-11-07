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

## Follow-ups
- Optional: create higher-fidelity original 2D portraits or lightweight 3D character busts based on client PDF references (with rights/attribution documented).
- Device QA: verify 8-card grid readability/touch targets across Android landscape sizes/safe areas.