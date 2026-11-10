# VISUAL VALIDATION PREPARATION CHECKLIST — FIGULEXORA

**Date:** 2026-11-08  
**Mode:** Audit preparation only. No UI changes.  
**Raster limitation (explicit):** The audit agent **cannot visually inspect raster images** (PNG/JPG). Therefore this checklist **does not mark visual parity PASS**. It identifies what screenshots/captures are needed for a proper human or visual-review comparison against the 8 rendered PDF pages.

## PDF references (available)
Rendered pages in `D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\pdf_pages\`:
- `page_01.png` — Splash/brand (FIGULEXORA Y2K, key art, Ok/tap)
- `page_02.png` — LOGO, HOME, SETTINGS, SOLO, GROUP (8 survivors)
- `page_03.png` — HOME, HOW TO PLAY, MY BADGES, MY PROGRESS, EXPLORER BAG
- `page_04.png` — MINI LESSON flow (Simile/Metaphor/Personification + transitions)
- `page_05.png` — World map, Crash Site story, Jungle Mission SIMILE map, Simile complete, River Hunt METAPHOR
- `page_06.png` — Repair Mission PERSONIFICATION, Mastery cockpit/torn map, Ending two-stage
- `page_07.png` — Feature cards (Points and Hearts, Try Again/Three Attempts, etc.) — **conflict reference for CLR-001**
- `page_08.png` — RRL (not a game screen)

## Screenshot/capture checklist (actual app)

Capture in **landscape** at a consistent resolution (e.g., 1920×1080 or device native). Use a clean save/profile for “fresh” states and a populated QA profile for “progress” states where needed. Label files clearly.

| Area | PDF ref | Required app capture(s) | State | Compare for | Status |
|---|---|---|---|---|---|
| **Logo / Splash** | p1, p2 panel 1 | `app_splash.png`, `app_logo_brand.png` (if separate) | Cold start | Brand lockup, colors, key art, CTA, Y2K/checkerboard elements | ☐ |
| **Home** | p2 panel 2, p3 | `app_home_fresh.png`, `app_home_returning.png` | Fresh + returning | Background, explorer, SOLO/GROUP buttons, bottom bar (How to Play/My Badges/My Progress/Explorer Bag), gear, close/exit | ☐ |
| **Settings** | p2 panel 3 | `app_settings.png`, `app_settings_category_levels.png` (if opened) | Default + changed | Sound, Volume, Theme/Hot Style, Font Size, Category Level; note **Push ON/OFF absent** (CLR-004) | ☐ |
| **Solo selection** | p2 panel 4 | `app_solo_survivor.png`, `app_solo_survivor_selected.png` | Solo flow | Header, 8 survivors (Adrian,Ruby,Kai,Aivan,Dimple,Flor,Kate,Marie), portraits/names, START | ☐ |
| **Group selection** | p2 panel 5 | `app_group_survivor.png`, `app_group_2selected.png`, `app_group_4selected.png` | Group flow | Multi-select (2–4), START enabled/disabled states, same roster | ☐ |
| **Name entry** | implied | `app_name_solo.png`, `app_name_group_p1.png` | After survivor | Identity collection, validation, group sequential naming | ☐ |
| **How to Play** | p3 | `app_how_to_play.png` (full/top/bottom if scroll) | Any | **7 steps + tagline (PDF)** vs **6 steps (app)**; icons/layout; back nav (CLR-007) | ☐ |
| **My Badges** | p3 | `app_badges_empty.png`, `app_badges_some_earned.png` | Empty + populated | 5 badges, names, Earned/Locked states, 0/5 or progress | ☐ |
| **My Progress** | p3 | `app_progress_empty.png`, `app_progress_populated.png` | Empty + populated | Adventure bars (Simile/Metaphor/Personification/Mastery), answer record, summary; **do not expect PDF 3-attempts if CLR-001 resolves differently** | ☐ |
| **Explorer Bag** | p3 | `app_explorer_bag.png` | Empty + populated | Sections/items, collected counts, Collected/Next/Locked states (PDF mock 7/15) | ☐ |
| **Mini Lesson / Intro** | p4 | `app_intro_p1.png`–`app_intro_p6.png` (or all pages) | Fresh intro | 6 pages, NEXT/START/SKIP, definitions/examples/remember, card/character layout | ☐ |
| **Main Game / World Map** | p5 panel 1 | `app_world_map_fresh.png`, `app_world_map_mid.png`, `app_world_map_mastery_unlocked.png` | Locked/progress states | 6 landmarks (Crash Site→Home), YOUR JOURNEY, bottom bar, locked/current/complete states, 3D/visual quality | ☐ |
| **Crash story** | p5 panel 2 | `app_crash_story.png` | Crash site flow | Narrative text, YES/continue, composition | ☐ |
| **Jungle Mission (SIMILE) map** | p5 panel 3 | `app_mission_simile.png` | Simile unlocked | 10 numbered nodes/discs, path, title, locked/open states | ☐ |
| **Session Hub / LEARN/EXPLORE/SIMULATE/PLAY** | p4–p6 context | `app_session_hub.png`, `app_learn.png`, `app_explore.png`, `app_simulate.png`, `app_play.png` | In session | 4 stages, gating indicators, question UI readability | ☐ |
| **Simile completion** | p5 panel 4 | `app_simile_complete.png` | After simile mission | Completion copy/CTA, next mission handoff | ☐ |
| **River Hunt (METAPHOR) map** | p5 panel 5 | `app_mission_metaphor.png` | Metaphor unlocked | 10 markers/fish/nodes, river theme | ☐ |
| **Metaphor completion** | p5/p6 | `app_metaphor_complete.png` | After metaphor | Bridge to personification/repair | ☐ |
| **Repair Mission (PERSONIFICATION) / destination** | p6 panel 1 | `app_mission_personification.png`, `app_repair_context.png` (if applicable) | Personification unlocked | 10 parts/nodes, repair identity, mission rules | ☐ |
| **Mastery** | p6 | `app_mastery.png`, `app_mastery_complete.png` | Mastery unlocked/complete | 5 levels/map pieces, cockpit/torn-map context, ending trigger | ☐ |
| **Ending / Finale** | p6 | `app_ending_1.png`, `app_ending_2.png`, `app_return_home.png` | Mastery complete | Two-stage ending, FINISH, return to Home | ☐ |
| **Character/Avatar presentation** | p2, p4, p5 | Included in survivor/intro/map captures | Relevant screens | 8 recognizable survivors, guide/explorer consistency | ☐ |

## Comparison procedure (human/visual review)
1. Place PDF page and matching app capture side-by-side.
2. Check: composition, colors, typography, buttons/labels, icons, spacing, navigation placement, map landmarks/numbered markers, character art, readability.
3. Record: `Match / Partial / Mismatch / N/A` with notes and screenshot filenames.
4. **Do not mark PASS** without actual visual comparison.
5. Feed confirmed mismatches into the implementation backlog **after** CLR-005 (visual direction) is decided.

## Existing evidence (not a substitute for parity review)
- Prior captures exist under `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/navigation_stabilization/` (12 PNGs) — useful for regression/navigation reference, but not a complete client-visual parity set.
- PDF visual audits: `VISUAL_UPGRADE/PDF_VISUAL_REFERENCE_AUDIT.md`, `CLIENT_UI_UX_COMPARISON_PACKAGE.md`.