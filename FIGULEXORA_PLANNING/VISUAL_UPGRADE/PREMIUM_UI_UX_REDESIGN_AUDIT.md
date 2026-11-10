# FIGULEXORA — PREMIUM UI/UX REDESIGN AUDIT

**Date:** 2026-11-09
**Scope:** full application visual redesign (Godot 4.7.2, Android-first, landscape 1920×1080 canvas)
**Baseline:** 512 automated checks passing before any change (flow 34, m3 146, m4 163, nav_flow 49, nav_stabilization 120)
**Evidence:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/ui_modernization/` (after) and `current_app_screens/` (before)

---

## 1. Audit method

1. Read the client DOCX (content authority) and the PDF (visual authority) to establish what must stay recognizable: FIGULEXORA wordmark + "F" mark, blue/yellow Y2K palette, explorer + 8 named survivors, tropical island, mission/level structure.
2. Captured every reachable screen in the running application with `tools/shot_runner.gd --capture-ui-modernization`.
3. Reviewed each capture and logged defects against four criteria: **hierarchy, legibility, composition, component consistency**.
4. Rebuilt the shared visual system first (`scripts/ui/ui_kit.gd`), then each screen, then re-captured and re-inspected.
5. Re-ran the five regression suites after every structural batch.

The old direction failed the brief on five recurring grounds:

| # | Old problem | Impact |
|---|---|---|
| A1 | Wooden planks, parchment panels, thick brown outlines | read as "website in a Godot window", dated |
| A2 | Flat single-state buttons with no depth/press feedback | actions not obviously tappable |
| A3 | Inconsistent card shapes, radii and borders per screen | screens did not feel like one product |
| A4 | Small muted text on busy illustration backdrops | unreadable at phone size |
| A5 | HUDs crowded with decorative chrome instead of information | weak hierarchy |

---

## 2. Screen-by-screen audit (before → decision)

Legend: **R** = rebuilt, **P** = patched, **K** = kept (already acceptable after the design-system change).

| # | Screen | Before (audit finding) | Decision | After |
|---|---|---|---|---|
| 01 | Splash | wooden sign logo, dim tap hint buried under the CTA | R | logo lockup, hero, gold progress bar, CTA + hint |
| 02 | Welcome (new) | clipped hero, parchment card | R | full hero, deep-navy glass card, single gold CTA |
| 03 | Welcome (returning) | same, plus duplicate intro risk | R | Continue (blue) + Start (gold), unchanged resume logic |
| 04 | Character introduction / survivor select | parchment cards, empty white 3D box, wooden START | R | white cards, selection state, ghost portrait in preview, gold START |
| 05 | Home | wooden mode buttons, crowded header | R | brand lockup, mode cards, glass dock, player chip |
| 06 | Player naming | 5px brown-bordered inputs | R | white card, rounded input, gold CTA |
| 07 | Group naming | roster step buried in parchment | R | same card system, per-player step chip |
| 08 | How to Play | parchment scroll, brown step bubbles | R | numbered blue bubbles, white step cards |
| 09 | Settings | wooden toggle buttons, raw unstyled sliders | R | glass header, white rows, themed sliders, category modal |
| 10 | My Badges | grey-on-grey locked cards | R | medal cards, earned/locked pills, 3-up grid |
| 11 | My Progress | one flat panel, muddy contrast | R | overall card + scrollable breakdown, stat chips |
| 12 | Explorer Bag | grey modulate on locked items | R | grouped item cards, status pills, tinted glyph tiles |
| 13 | World Map | parchment sign labels overlapping pins, washed-out island, guide over crash pin | P | circular pins, short label plates, re-laid out markers, richer terrain, glass HUD + tracker |
| 14 | Mission Map (Jungle/River/Repair) | parchment band tabs, info text under the tabs | P | glass HUD, segmented band tabs, new v2 backdrops, info line moved clear |
| 15 | Session Hub | wooden stage cards | R | 2×2 stage cards, state-aware CTA, progress ring |
| 16 | LEARN | parchment lesson page | R | chapter rail + lesson canvas |
| 17 | EXPLORE | signs colliding, unreadable instruction line | P | glass header, instruction chip, kept interaction panels |
| 18 | SIMULATE | parchment lab panel | R | support rail + feedback overlay |
| 19 | PLAY | antique HUD, cramped question card | R | glass HUD, hearts/timer chips, modern choice rows |
| 20 | Session end | no stat summary after redesign attempt, centred text wall | R | stat tiles + ending copy card + single CTA |
| 21 | Adventure transition modal | modal rendered off-centre/clipped, detached art panel | R | centred card, brand art panel, scroll body, two actions |
| 22 | Mastery cockpit | floating parchment fragments over old mockup art | R | night backdrop, mission cards, five piece cards, finale CTA |
| 23 | Finale | dark green blob backdrop, cramped body | R | sunset backdrop, celebration cards, two-stage CTA |

---

## 3. Root-cause defects found during review (and their fixes)

These were found by inspecting the *running* application, not by reading code.

| ID | Defect observed | Cause | Fix |
|---|---|---|---|
| D1 | Mission-map info line sat inside the band tabs | absolute offset 196–230 overlapped the 84px tab bar | moved to 228–264 |
| D2 | World-map destination labels collided and clipped | 2-line labels in 320px holders at close positions | short single-line labels at 17px, 300px holders, re-spaced `UI_POS` |
| D3 | World-map status lines were unreadable on grass | translucent white text over bright terrain | navy text + white outline, small-caps font |
| D4 | World-map year tracker chips bled outside their glass panel | 5 icon+label chips + arrows wider than the panel | dropped emoji, 13px labels, tighter padding, panel widened and raised |
| D5 | Island terrain rendered pale mint | mesh vertex colours were authored sRGB but consumed as linear | `c.srgb_to_linear()` + light/exposure re-tune |
| D6 | Transition modal drew off-centre with its art panel detached | `set_anchors_preset` kept stale offsets on a non-container parent | `set_anchors_and_offsets_preset(FULL_RECT)` on modal, dim and centring container |
| D7 | Session-end screen failed to load (`Not all code paths return a value`) | new `_stat_tile()` missed its `return` | returned the tile; suites re-run |
| D8 | Settings sliders were raw engine widgets | no theme overrides | `UIKit.apply_slider_theme()` (rounded track, solid knob) |
| D9 | Survivor preview was an empty white rectangle | SubViewport transparent with no rigged GLB present | faint approved portrait behind the viewport + white card |
| D10 | Splash "tap to continue" was invisible over the CTA | white text on sand/loading bar | moved under the CTA, navy text with white outline |
| D11 | Welcome hero had its hat clipped by the screen edge | hero min height 620 exceeded the row | 400 with centred column |
| D12 | Home header overflowed (player chip and gear pushed off-screen) | oversized wordmark/mark/chip against a 120px row | reduced type and medallion sizes, 110px row |
| D13 | Explore header sign collided with the counter and hint | fixed-width sign in a flexible row | glass header row (back / title stack / counter / hint) |
| D14 | Mini-lesson card covered the YES button | card + dots + CTA exceeded the column | card wrapped in a 400px scroll region, type scale reduced |
| D15 | Locked mastery cards were invisible on the night backdrop | transparent card + 0.92 modulate | explicit light-grey surface |

---

## 4. What was deliberately preserved

* All 95 approved questions, answers, hints and feedback strings (content loaded from `Content`, untouched).
* Correct-answer logic, retries, 10s timers, 25-point mastery scoring, hearts.
* Solo and Group modes, roster naming, turns.
* LEARN / EXPLORE / SIMULATE / PLAY gating and unlock chain.
* Save format, resume, crash-story flags, intro flags, badge awards, progress counters.
* Every node name the tests and flow depend on (`SoloButton`, `GroupButton`, `Marker_simile`, `YesButton`, `StartButton`, `NextButton`, `FinishButton`, `WorldMapButton`, `BriefingButton`, `SortButton`, `MasteryCardN`, …).
* Client copy verbatim (story, lesson definitions, how-to steps, endings).
* Approved characters, names and the explorer identity.

## 5. What was intentionally not done

* No engine change, no external API/cloud, no network dependency.
* No client PDF artwork was extracted into the build; backdrops are original SVG.
* No 3D character art pass: the diorama is procedural and the podium uses the approved 2D portrait when no rigged GLB is installed.
* No change to educational copy, and no new content invented.
