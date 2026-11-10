# FIGULEXORA — COMPLETE SCREEN-BY-SCREEN VISUAL QA

**Date:** 2026-11-09
**Build inspected:** Godot 4.7.2 desktop run at 1920×1080 canvas, captured at 960×540
**Capture set:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/ui_modernization/` (23 images)
**Method:** run the real application via `tools/shot_runner.tscn -- --capture-ui-modernization`, open every capture, list defects, fix, re-capture.

Status key: **PASS** = inspected after the fix and accepted · **PASS\*** = inspected, accepted with a noted residual · **CODE** = rebuilt and test-covered but not visually captured in this pass.

> All captures are 2× downscales of the design canvas. Text below ~18px design size therefore looks softer here than on a 1080p+ device.

| # | Screen | Capture | Status | Notes / residual |
|---|---|---|---|---|
| 01 | Splash | `01_splash_modern.png` | PASS | Logo lockup, hero, gold progress bar, CONTINUE, hint under the CTA (moved out from behind the button). |
| 02 | Welcome — new player | `02_welcome_new.png` | PASS | Full hero (hat no longer clipped), navy glass card, single gold CTA. |
| 03 | Welcome — returning | `03_welcome_returning.png` | PASS | Continue (blue) + Start (gold); resume logic untouched. |
| 04 | Home | `04_home.png` | PASS\* | Brand, mode cards, glass dock. Player chip text is small at 540p capture; readable at device size. |
| 05 | Character selection | `05_character_selection.png` | PASS | Approved portrait now fills the preview panel when no rigged GLB exists; cards show selection state. |
| 06 | Player naming | `06_player_naming.png` | PASS | White card, rounded input, gold CTA, validation line below. |
| 07 | Group naming | — | CODE | Same card system, per-player step chip; roster logic covered by `m4_test`/`nav_flow_test`. Not captured (seed data produces a solo profile). |
| 08 | How to Play | `07_how_to_play.png` | PASS | Glass header, tagline chip, numbered blue bubbles, white step cards, scrollable. |
| 09 | Settings | `08_settings.png` | PASS | Glass header, white rows, themed sliders (blue / green), ON/OFF depth buttons, close medallion. |
| 10 | My Badges | `09_my_badges.png` | PASS | Medal circles, earned/locked pills, 3-up grid, count chip. |
| 11 | My Progress | `10_my_progress.png` | PASS | Overall card + scrollable breakdown, answer scale, badges. |
| 12 | Explorer Bag | `11_explorer_bag.png` | PASS | Grouped item cards, status pills, tinted glyph tiles. |
| 13 | World Map | `12_world_map.png` | PASS\* | Circular pins, label plates, glass HUD, tracker, dock. Terrain is stylised low-poly; labels are small at capture scale. |
| 14 | Mission Map — Jungle | `13_mission_map_simile.png` | PASS | Glass HUD, segmented band tabs, v2 backdrop, info line clear of the tabs, level path. |
| 15 | Mission Map — River | `14_mission_map_metaphor.png` | PASS\* | Same system with the river backdrop; captured, spot-checked. |
| 16 | Session Hub | `15_session_hub.png` | PASS | Stage cards with state-aware CTA, progress ring, glass dock. |
| 17 | LEARN | `16_learn.png` | PASS | Chapter rail + lesson canvas; BACK/NEXT actions. |
| 18 | EXPLORE | `18b_explore.png` | PASS\* | Glass header, instruction chip, object list and analysis panel. Object buttons are plain gold pills (functional, slightly utilitarian). |
| 19 | SIMULATE | `17_simulate.png` | PASS | Practice card, progress chip, choice rows, ghost buttons. |
| 20 | PLAY | `18_play.png` | PASS | Glass HUD (hearts/timer/points), question card, feedback overlay contract intact. |
| 21 | Mini lesson / introduction | `18c_lessons.png` | PASS | Glass header with page chip and SKIP, white lesson card, dot progress, gold YES/START. |
| 22 | Session end | `19a_session_end.png` | PASS | v2 backdrop, result stat tiles, ending copy, single CTA. |
| 23 | Adventure transition modal | `19_transition_modal.png` | PASS | Now correctly centred with the brand art panel, banner chip, scroll body and two actions. |
| 24 | Mastery cockpit | `20_mastery.png` | PASS | Night backdrop, mission + briefing cards, five piece cards, finale CTA when complete. |
| 25 | Finale | `21_finale.png` | PASS | Sunset backdrop, celebration card, survivor row, HOME/NEXT. |
| 26 | Crash story modal | — | CODE | Rebuilt surface (white card, art panel, warm banner, full-rect anchoring) and covered by flow tests, but the dedicated capture run stalled in this environment and was killed; **not visually verified**. |
| 27 | Crash story full screen | — | CODE | Rebuilt (hero + card + gold CTA); not captured. |
| 28 | Story intro bridge | — | CODE | Rebuilt (v2 backdrop preference, hero column, card, CTA); not captured. |
| 29 | PLAY correct / wrong / hint states | — | CODE | Feedback overlay rebuilt and exercised by `m3_test`/`m4_test`; not individually captured. |
| 30 | Group turn states | — | CODE | Roster/turn logic covered by `m4_test`; not captured. |
| 31 | Keyboard-open / text-entry states | — | UNVERIFIED | Desktop environment has no soft keyboard; see Android report. |

---

## Defects fixed during QA (recap with evidence)

1. **Transition modal** was drawn to the left with its art column detached → anchoring fixed; re-capture shows a centred card (`19_transition_modal.png`).
2. **Session end** initially failed to load at all (missing `return` in `_stat_tile`), then lacked readable stats → tiles added, contrast raised, v2 backdrop applied (`19a_session_end.png`).
3. **World map** had overlapping destination labels and clipped status text → short labels, re-spaced markers, outlined navy status text.
4. **World map** island rendered washed-out mint → linear vertex colours + lighting re-tune.
5. **Mission map** info line sat inside the band tabs → moved below.
6. **Explore** header sign collided with the counter and its instruction was unreadable → glass header + instruction chip.
7. **Mini lesson** card covered the YES button → scroll-bounded card, smaller type scale.
8. **Splash** hint was invisible under the CTA → moved below, dark text with white outline.
9. **Welcome** hero was clipped → height reduced.
10. **Home** header overflowed the safe area → type/chip/medallion sizes reduced.
11. **Character preview** was an empty white box → approved portrait fallback.
12. **Settings sliders** were raw engine widgets → themed.
13. **Locked mastery cards** were invisible on the dark backdrop → light-grey surface.

---

## Cross-screen consistency check

| Check | Result |
|---|---|
| One header pattern (glass + back + title + chip) | PASS — every secondary screen |
| One button language (lip, radius, type) | PASS |
| Radii only 14 / 22 / 30 / 38 / 999 | PASS |
| Card shadow identical across screens | PASS (`style_card`) |
| Status never colour-only | PASS (text pills) |
| No parchment/wood surfaces remain in reviewed screens | PASS |
| No text directly on art without outline/chip | PASS in reviewed screens |
| Copy identical to approved content | PASS (no content edits this phase) |

## Remaining visual work (not blocking pilot)

* Give EXPLORE's object list a richer affordance (icon tiles instead of plain pills).
* Capture items 26–30 and the keyboard state on a physical Android device.
* Consider a hand-painted environment pass for the world-map diorama if the client wants photoreal depth.
