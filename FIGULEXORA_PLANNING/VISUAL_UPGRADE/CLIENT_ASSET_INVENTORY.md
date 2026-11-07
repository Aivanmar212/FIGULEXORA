# Client Visual Asset Inventory (from PDF)

**Source:** `D:\FIGURIXORA\Blue Yellow Y2K Project Presentation.pdf` (read-only).  
**Extracted to:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/pdf_images/` (**59 files**, `p{page}_xref{x}_img{n}.{ext}`) by `tools/extract_pdf_visuals.py`.  
**Full-page renders:** `VISUAL_UPGRADE/pdf_pages/page_01–08.png` (2×). Use page renders when an extracted image is ambiguous/cropped.

> These are **client reference assets** for inspection. Do not copy unlicensed/commercial artwork into the shipped app without rights; use them to understand intent, then implement with original or properly licensed assets (record in `PHASE3_ASSET_CREDITS_AND_LICENSES.md`).

## Inventory by page / intended use

| Page | Extracted image(s) | Type (from context/dims) | Intended screen/use | Notes for implementation |
|---:|---|---|---|---|
| 1 | `p01_xref25_img001.jpeg` (2747×1943), `xref30_img002.png`, `xref357_img004.png` (529×486), `xref33_img003.jpeg` (397×448) | Background + panel/brand elements + key art | Splash/brand identity | Checkerboard/Y2K bg, arched FIGULEXORA, explorer-in-jungle key art, cream panel. Recreate with original/composed assets; keep palette/identity. |
| 2 | `p02_xref37_img005.jpeg` bg; `xref41–46` portraits/UI crops; `xref371/671_img011-012.png` | Background, survivor/character portraits, HOME/SETTINGS/SOLO/GROUP UI refs | Logo/Home/Settings/Survivor selection | 8 survivors named Adrian,Ruby,Kai,Aivan,Dimple,Flor,Kate,Marie. Preserve recognizable identities/roles/colors; polish cards/selection. Gear/X/plank UI references. |
| 3 | `p03_xref51_img013.jpeg`; `xref55-59`; `xref387/680_img019-020.png` | How to Play, Badges, Progress, Bag UI refs + art | Supporting/menu screens | 7-step How to Play, 5 badges, progress/bag sections & status pills. Bind to real data; unlimited retries/no hearts. |
| 4 | `p04_xref63_img021.jpeg`; `xref67,68,70,71,73,75` (724×543/544); `xref399/689` | Mini-lesson/story/transition illustrations | Intro + Simile/Metaphor/Personification lessons | Story (Yes/No, START), 3 lesson panels (definition/example/Remember/NEXT), final START. Keep flow and readable lesson cards. |
| 5 | `p05_xref81_img030.jpeg`; `xref87,91` (512×768), `xref88` (768×512), `xref89` (872×650), `xref93` (768×512), `xref94` (410×615), `xref421/698` | **World map, story, jungle mission map, mission-complete, river hunt** (key refs) | Core adventure/map flow | Parchment island map + YOUR JOURNEY; 10-node jungle path (fix PDF duplicate “3”); river with 10 fish targets. **Primary reference for 3D map upgrade** — translate into interactive 3D world, not flat copy. |
| 6 | `p06_xref99_img039.jpeg`; `xref109` (724×543), `xref110/111/112/113/114` (410×615 / 724×543 / 585×457), `xref443/707` | **Repair mission, mastery cockpit, ending/next/finish** refs | Repair, Mastery, Finale | 10 car parts; helicopter cockpit + torn map + 5 cards (S/M/P/S/M); two-stage ending. Preserve part identities, 5 mastery items, ending sequence. |
| 7 | `p07_xref119_img048.jpeg`; `xref124,128-134` (1536×1024, repeated motif) + `xref126/127` | Feature-cause infographic cards | Design intent reference (non-screen content) | Mentions points/hearts/3 attempts — **conflicts with ratified rules**; treat as intent only. |
| 8 | `p08_xref137_img059.jpeg` | RRL page background/element | Research reference only | Not a game screen; no app asset use. |

## High-value references for the visual upgrade
- **Map/world:** `p05_xref87/88/89/91/93/94` (world + jungle + river + story/complete compositions) — destinations, route logic, marker density, YOUR JOURNEY.
- **Characters:** `p02_xref41–46` and survivor grids in page renders — 8 identities/presentation.
- **UI framing:** `p01/p02/p03` wood/parchment/medallion/button treatments.
- **Learning/repair/mastery/finale:** `p04_xref67–75`, `p06_xref109–114`.

## Usage rules
1. Inspect page renders + extracted images together (some refs span/crop).  
2. Do not ship extracted client PDF art as final game assets unless rights are explicitly cleared; prefer **original or properly licensed** recreations guided by these refs.  
3. Log any newly created/imported asset (source, license, attribution, modifications) in `FIGULEXORA_PLANNING/PHASE3/PHASE3_ASSET_CREDITS_AND_LICENSES.md`.  
4. Keep gameplay/content/save behavior unchanged while upgrading visuals.
