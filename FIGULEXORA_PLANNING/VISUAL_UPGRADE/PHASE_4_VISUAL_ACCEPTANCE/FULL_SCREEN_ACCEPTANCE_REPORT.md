# Full Screen Acceptance Report — Phase 4

**Date:** 2026-11-09
**Evidence:** `screenshots/01–26` (fresh `--capture-phase4` renders, 960×540 override, Godot 4.7.2 Vulkan).
**Rule:** Audit only. No redesign in this phase (one harness change + zero gameplay edits — see `REGRESSION_TEST_REPORT.md`).

## 1. Screens inspected (26/26)

| # | Screenshot | Verdict | Key observation |
| :--- | :--- | :--- | :--- |
| 01 | `01_splash_reference.png` | ✅ | Checkerboard + cream + offset; `FIGULEXORA` + gold rule; 3D explorer in gold frame on podium; tagline navy; 3 figure chips; pulsing `OK! →`. No clip. |
| 02 | `02_welcome_new.png` | ✅ | Hero backdrop + cream panel, 3D wave figure, gold divider, body, chips, yellow `START` (68 px). |
| 03 | `03_welcome_returning.png` | ✅ | As 02 plus blue `CONTINUE` above yellow `START` — both fully visible. |
| 04 | `04_home.png` | ✅ | Day art + SVG explorer breathing on glow (no float), 38 px header, SOLO/GROUP cards + chips, yellow `CONTINUE`, cream dock (4 planks). All 8 contract names present. |
| 05/06 | `05_survivor_solo.png`, `06_survivor_group.png` | ✅ | Cream header + gold bar; 8 survivor cards with portraits/names/roles; 3D preview with live rig; `START` disabled until 1/2–4 selected. |
| 07 | `07_name.png` | ✅ | White card, navy input (`Explorer` placeholder), yellow `LET'S GO`. |
| 08 | `08_how_to.png` | ✅ | Cream tagline (navy text) + 6 white step cards with 84 px navy-rimmed bubbles (1–6). |
| 09 | `09_settings.png` | ✅ | Cream header; white rows, 72 px medallions, blue `ON` toggles, rimmed sliders/knobs, gold section rules. |
| 10/11/12 | `10_badges.png`, `11_progress.png`, `12_bag.png` | ✅ | Cream headers, white cards, pills/chips deep; brightened art (scrim 0.40). Empty space below lists is breathing room, not defect. |
| 13 | `13_lessons.png` | ✅ | Dark glass header + white speech card + dots + `YES` candy; **live 3D explorer** left (farmer hat, podium, posed). Educational copy/sequence intact. |
| 14 | `14_world_map.png` | ✅ | 3D island, dark HUD, 6 navy-rim glossy pins with white labels, journey tracker with gold edge, cream dock. Labels legible, no overlap. |
| 15 | `15_mission_simile.png` | ✅ | 10 navy-rimmed discs on dotted path, band tabs (white active / green done), footer `WORLD MAP` light / `OPEN SESSION HUB` yellow. |
| 16 | `16_session_hub.png` | ✅ | Dark top + competency strip + 4 white stage cards (navy-rim medals, outlined glyphs, 36 px titles, `START`/`COMPLETE` circles, yellow CTAs); dock with yellow `VIEW SESSION ENDING` vs white locked `START PLAY` — correct states. |
| 17 | `17_learn.png` | ✅ | Dark top + white/gold active rail item + gold-rimmed canvas; dots/counter/footer. Canvas whitespace on briefing page is content-correct. |
| 18/19 | `18_explore.png`, `19_simulate.png` | ✅ | Diorama + dark HUD + white panels; question/answer candy inherited. |
| 20 | `20_play.png` | ✅ | Dark HUD ( LEVEL/MULTIPLE CHOICE/hearts/points), gold question card, 108 px MCQ navy rims, timer 9 s, rimmed progress bar, tip. |
| 21/22 | `21_crash_modal.png`, `22_after_yes.png` | ✅ | Cream crash panel + offset, gold `★ THE PLANE CRASH` banner, framed hero, `BACK` white / `YES!` yellow; post-YES routes to mission map. |
| 23/24 | `23_session_end.png`, `24_transition_modal.png` | ✅ | Biome backdrop + ending card; cream transition + framed art + navy display title; `LATER` white / `START METAPHOR…` yellow. |
| 25 | `25_mastery.png` | ✅ | Dark top + white briefing/mission + 5 cards; **unlocked `START · +25★` light chip vs `OPEN` yellow** (dual-yellow resolved); locked grey. |
| 26 | `26_finale.png` | ✅ | Night art, `MISSION COMPLETE` chip, white outlined title, white body, 8 portraits, `HOME` white / `NEXT` yellow. |

## 2. Cross-checks

- **Typography:** Baloo 2 display + Nunito body throughout; smallest copy 15–16 px captions (survivor role), body 20–23 px, promotions 34 px, brands 42–76 px. All legible at 960×540.
- **Buttons:** yellow primary / blue continue / white secondary / navy icons / cream dock — hierarchy identical on every screen (no website tabs, no flat rectangles).
- **Inputs:** name input white + navy 3 px + shadow; focus blue 4 px. Tabs/pills/chips navy-rimmed.
- **Spacing/alignment:** `safe_margins` + gold-bar headers; columns 10–18 px separation; no text overflow anywhere in the final set.
- **Shadows:** hard offset on cream/heroes + soft (0,13) on cards + deep glass (0,12) on HUDs — layered, consistent.
- **Orientation:** landscape 1920×1080 `canvas_items`/`expand` design space throughout (verified `project.godot`).
- **Client alignment:** checkerboard/cream/offset/gold/yellow-navy and explorer identity match the reference direction; educational content untouched (95 questions, 10 sessions — `m4_test` 163/163).

## 3. Confirmed issues

**None blocking.** Two cosmetic notes carried from Phase 2/3 (both accepted, neither introduced in Phase 4):

1. Font-glyph stickers (`✦★✚❤`) depend on device fonts (decorative-only, decorative SVG pack is the follow-up if desired).
2. Play question-card scrollbar renders as a thin grey bar over the card edge (pre-existing `ScrollContainer` default style) — visible in `20_play.png` right edge, not clipping text.

See `FINAL_REMAINING_ISSUES.md`.
