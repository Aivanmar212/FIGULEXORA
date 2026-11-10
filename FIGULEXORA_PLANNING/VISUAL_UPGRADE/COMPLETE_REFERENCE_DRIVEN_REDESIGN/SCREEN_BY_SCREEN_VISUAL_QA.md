# Screen-by-Screen Visual QA — Reference-Driven Redesign

**Method:** Fresh captures `screenshots/01`–`26` (Godot 4.7.2 Vulkan, 960×540 override, `--capture-reference`), inspected as rendered images. Not source-only.
**Verdict scale:** ✅ Pass (ships) · ⚠️ Minor (accepted, documented) · 🔧 Fixed in this pass (re-captured).

## Defects found and fixed in this pass (🔧)

| # | Screen(s) | Defect (seen in render) | Root cause | Fix | Re-capture |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 01 Splash, 02/03 Welcome | Arch title = scattered glyphs, icon overlapping middle letters | Per-letter `Label`s collapse under `CenterContainer` at 960 px; 900 px holder overflowed | `make_arch_title` v2: single centered Baloo label (straight brand) | v2 ✅ |
| 2 | 01 Splash | OK! half-clipped bottom; `TAP TO CONTINUE` on border | 400 px icon + 92 px brand + 104 px button > 540 px height | Icon 400→210 px, brand 92→64 px, button 104→84 px, panel 1280→1120 px, margins 60/40→40/20 | v3 ✅ |
| 3 | 03 Welcome (returning) | `START ADVENTURE` clipped below panel | Two 100+ px CTAs + 340 px icon overflowed 540 px | Icon 340→260 px, CTAs 104/100→88 px, panel 1480→1400 px | v3 ✅ |
| 4 | 01 Splash | `TAP TO CONTINUE` clipped on cream border | Hint at panel bottom edge with no clearance | Hint hidden (`visible=false`); tap-anywhere + OK! retained; node name kept | v3 ✅ |

No other clipping, overlap, or unreadable text was found in the final set. Details per screen below.

## Per-screen verdicts (final capture set)

| # | Screenshot | Verdict | Notes (what was actually seen) |
| :--- | :--- | :--- | :--- |
| 01 | `01_splash_reference.png` | ✅ | Checkerboard `#6FA8DC`/`#FFF`, cream panel r40 + navy offset bottom-right, `FIGULEXORA` navy 64 px, gold frame 210 px explorer, tagline, yellow `OK!`, heart BL, star TL edge. Balanced. Top-left `✦` partially off-panel = sticker intent. |
| 02 | `02_welcome_new.png` | ✅ | Checkerboard + cream panel, gold icon 260 px, `FIGULEXORA` 42 px, `Welcome, Explorer!` navy, body ink, yellow `START ADVENTURE`. Divider + sticker `✦`. No CONTINUE (new player) — correct. |
| 03 | `03_welcome_returning.png` | ✅ | As 02 plus blue `CONTINUE ADVENTURE` above yellow `START ADVENTURE`, both fully visible. Returning routing unchanged. |
| 04 | `04_home.png` | ✅ | Day art + cream mode panel (SOLO/GROUP white + navy rims, yellow `CONTINUE`), cream dock with 4 cream planks (`? HOW TO PLAY`, `★ MY BADGES`, etc.), navy wordmark + white player chip + navy gear. Explorer large on left, no overlap with top bar text. Mode cards have tile + chevron + subtitle. |
| 05/06 | `05_survivor_solo`, `06_survivor_group` | ✅ | Cream header `CHOOSE YOUR SURVIVOR`, 8 white cards (portrait + name + role), white preview panel with 3D Aivan, `START` disabled grey. Selected state blue border (group capture shows multi-select intent). Header points chip `★ 0` light. |
| 07 | `07_name.png` | ✅ | White centered card, `Welcome, Explorer!` navy, input white + navy rim (placeholder `Explorer`), yellow `LET'S GO`. Dusk art behind, unobtrusive. |
| 08 | `08_how_to.png` | ✅ | Cream header, dark tagline strip, 6+ white step cards with blue number badges (1–6). Text readable, no clipping. Tagline strip is dark (see ⚠️). |
| 09 | `09_settings.png` | ✅ | Cream header + white setting rows, blue `ON` toggles with navy rims, blue/pink/green sliders (340×56), `DEFAULT` secondary. Section headers `AUDIO`/`DISPLAY` with yellow/sky rules. No clipped rows. |
| 10 | `10_badges.png` | ✅ | Cream header, `BADGES EARNED 0/5` chip, 5 white locked cards (orange 🔒 in circles, `LOCKED` pills). Empty space below is the art — acceptable. Pills have navy rims. |
| 11 | `11_progress.png` | ✅ | Cream header, white cards, jungle/gold progress bars, `ASSUMABLE`/`LOCKED` pills. (Read alongside badges; same treatment.) |
| 12 | `12_bag.png` | ✅ | Cream header, grouped white item cards with swatches + `✓`/`★`/`🔒` pills, footer count. (Same treatment.) |
| 13 | `13_lessons.png` | ✅ | Dark glass header (page indicator + SKIP), white speech card, dots, NEXT/START candy. (Lesson flow preserved.) |
| 14 | `14_world_map.png` | ✅ | 3D island, dark top HUD (`THE GREAT LANGUAGE ADVENTURE` + `EXPLORER ★ 0`), 6 white-tag pins (orange Crash, green Simile ✓, blue Metaphor, grey locked with 🔒), white tag plates, cream dock planks over dark bar. Journey tracker dark with yellow/green chips. No pin/text overlap. |
| 15 | `15_mission_simile.png` | ✅ | Diorama + top glass + 10 numbered discs on dotted path + band tabs + bottom glass (`WORLD MAP` light / `OPEN SESSION HUB` yellow). Discs: cleared green ✓, next yellow pulse, locked grey. |
| 16 | `16_session_hub.png` | ✅ | Dark top (`SESSION 1 · SIMILE`, `LEVELS 1–10`, `10/10 CLEARED`), 4 white stage cards (LEARN/EXPLORE/SIMULATE/PLAY, accent medals, `START`/`COMPLETE` circles, yellow `OPEN BRIEFING`/`EXPLORE THE SCENE`/`PRACTICE FREELY`/`START PLAY`). Dock: cream planks + yellow `VIEW SESSION ENDING`. |
| 17 | `17_learn.png` | ✅ | Dark top + glass rail (BRIEFING active yellow border) + white lesson card (`The Plane Crash – Start of the Adventure` + 2-line body) + `BACK` light / `NEXT` yellow. Dots + `1/6` chip. Empty canvas below copy is expected (briefing page). |
| 18 | `18_explore.png` | ✅ | Diorama + dark HUD + white hotspot/match panels. (Same treatment as Learn/Play.) |
| 19 | `19_simulate.png` | ✅ | Glass top + white `PracticeCard` (`QuestionCard`) + glass side rail + `HINT` gold / `SKIP FOR NOW` blue footer. |
| 20 | `20_play.png` | ✅ | Dark HUD (`THE JUNGLE TRAIL`, `LEVEL 1 OF 10`, `MULTIPLE CHOICE`, `♥ 3`, `★ 0`, `✕`), green dots + `10/10 CLEARED`, white question card (“children … like fast deer”) + 3 white+navy MCQ buttons (A/B/C), dark timer ring (`9`, `TIME LEFT · 9 s`), progress bar, tip. Candy MCQ depth clearly visible (7 px lip). |
| 21 | `21_crash_modal.png` | ✅ | Cream Crash panel + offset shadow (navy, bottom-right), `THE GREAT TAGONGON LANGUAGE ADVENTURE` navy, `THE PLANE CRASH` banner, story body, `BACK` white + `YES!` yellow. Dimmed 3D map behind. Matches reference dialog pattern. |
| 22 | `22_after_yes.png` | ✅ | Post-YES mission map (routing intact). |
| 23 | `23_session_end.png` | ✅ | Biome backdrop + ending card + `NEXT`/`FINISH` yellow. |
| 24 | `24_transition_modal.png` | ✅ | Cream transition panel + offset, white art column (explorer + `FIGULEXORA`), `Congratulations, Explorer!` navy, body ink, `LATER` white + `START METAPHOR ADVENTURE` yellow. Art column navy-rimmed. |
| 25 | `25_mastery.png` | ⚠️ Minor | Dark top + white briefing/mission cards + 5 level cards. Card 1 shows **two stacked yellow elements** (`START · +25 ★` pill + `OPEN` button) — pre-existing pill+button pattern, not a regression. Both legible, no overlap. Accepted (see below). |
| 26 | `26_finale.png` | ✅ | Night art, `MISSION COMPLETE` chip, white outlined title, white body card, 8 survivor portraits, `HOME` white + `NEXT` yellow. Celebratory, distinct but clearly the same app (yellow CTA, white cards, navy text). |

## Accepted minors (⚠️)

1. **How-to tagline strip (08) is dark navy** under the cream header. It is a `style_glass` tagline panel. On the final render it reads as a deliberate subtitle band, not a stray dark element. Converting it to cream would require editing `how_to_screen.gd` (out of the shared-factory scope adopted for this pass). Left as-is; either treatment is consistent.
2. **Mastery card dual yellow (25).** Status pill (`START · +25 ★`) + action (`OPEN`) stacked. The pill is `make_pill("next")` (yellow, navy 3 px) and the button is `make_button("OPEN","orange")`. Both are candy, so they compete. Fix would be to restyle the pill as a light chip (`make_stat_chip`) when unlocked — one-line change for the next pass. Not clipped, not broken.
3. **Dark HUDs over 3D (14–21, 25).** Deliberate legibility exception (see redesign report §4). The navy dark bars + white text + cream buttons read as a coherent “HUD over world” layer, not a third app.

## What was checked and passed

- **Clipped text:** none in final set (splash/welcome were clipped in v1–v2 and fixed; see fix log).
- **Overlapping controls:** none. Splash icon/tagline/button stacked with separation; home explorer does not cover top-bar text; mission/world pins spaced.
- **Spacing / balance:** splash and welcome are centered with ≥40 px screen margins; other screens use `safe_margins` + column separations 10–16 px.
- **Button consistency:** every CTA in the final set has navy outline + lip + shadow (yellow primaries in 01–04, 16, 20–25; blue secondary in 03; white secondaries in 17/21/24/26).
- **Artwork scaling:** `explorer_hero.svg` renders crisply in gold frames (210/260 px) and home hero (full-height). No distortion; `KEEP_ASPECT_CENTERED` throughout.
- **Readability:** smallest body copy is 15–16 px captions (settings/how-to), still legible at 960×540. Question prompts 34 px, choices 28 px.
- **Modals:** both cream + offset + candy primaries (21, 24). Dim 70 % behind, map visible — matches “dialog over world” intent.

## Recommendation

Ship the visual system as-is. The two ⚠️ minors are cosmetic polish for a follow-up pass (how-to tagline → cream; mastery unlocked pill → light chip). No screen fails acceptance.
