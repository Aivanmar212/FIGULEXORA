# Visual Enhancement Audit — Phase 2 (Baseline: Reference-Driven Redesign)

**Date:** 2026-11-09
Prompt: Inspect actual 26 screenshots (`COMPLETE_REFERENCE_DRIVEN_REDESIGN/screenshots/01–26`), not source alone.
Scope: Meaningful quality gaps the Phase 1 system left (flat, small, empty, generic), ranked by impact.

## 1. What Phase 1 got right (retain)

- Checkerboard + cream + offset language present on Splash/Welcome; cream headers unify 11 secondary screens; candy lips/shadows distinct from generic web buttons; all 26 screens readable with no clipping/overlap in final Phase 1 captures; flow 34/34, M3 146/146, M4 163/163.

## 2. Gaps found in renders (Phase 2 targets)

| # | Area (screenshots) | Observable defect | Impact |
| :--- | :--- | :--- | :--- |
| A1 | Splash 01 | Checkerboard huge hard blocks (110 px cells) alias at 960×540; panel small (~60% width) and lost in vast checker field; single 152–210 px icon, faint tagline, tiny OK!; only 1–2 stickers read; flat cream (2 px pinstripe border, no inner light); brand flat navy, no gold anchor | Intro not memorable; feels like wallpaper + card |
| A2 | Welcome 02/03 | Same checker emptiness; icon 232–260 px small for hero; thin navy divider; body/chips small; two stacked CTAs compete at bottom edge; sticker single `✦` | Second impression weak; returning state crowds/clips |
| A3 | Home 04 | Explorer raw SVG full-height, pixel-blocky rendering dominates; mode cards flat white (no top stripe, no hover weight); dock planks pale (low contrast icons `? ★ ≡ 🎒`); top wordmark small (44 px); background art muted by dark grade | Front door looks built, not produced |
| A4 | World map 14 | Pins are flat gradient discs with white halo only; labels tiny (17 px); journey tracker dark/translucent chips float; bottom dock dark heavy; top HUD flat navy | Travel fantasy under-sold; destinations don't invite tap |
| A5 | Session hub 16 | Stage cards white-flat; medals flat 76 px colored squares with tiny centered glyph (20 px); `START` circles generic; body copy grey/small; dark top HUD + competency strip flat | Core loop looks like a dashboard grid |
| A6 | Play 20 + Explore/Simulate/Learn 17–19 | HUD is flat dark navy (chips thin rims); lesson/question cards white-flat; MCQ buttons white-flat (borders only, no per-choice identity); side rail flat glass; dots tiny; rail items translucent-white (low contrast) | Gameplay screens look generic/empty; Learn card 60% blank white |
| A7 | Secondary lists 05–12 | Cream headers good, but bodies are white cards on muddy 0.62 scrim (art nearly invisible); group labels white-on-dark hard to read; mastery dual-yellow pill+button; how-to tagline dark strip fights header | Lists feel dim, flat, slightly dated |
| A8 | Modals 21/24 | Cream good but flat; Crash banner pale `#FFF3D0` text-on-pale unreadable; art raw `explorer_hero.svg` unframed; Transition art column pale, title flat | Story impact softened at the emotional peak |
| A9 | Buttons/factories (all) | Flat faces (no gloss), outline_size 0 labels (thin), lips 10 px (chunk but monochrome), medallions 4 px rim, planks 3 px, progress rims 0, chips 2 px; press bounce 0.96 only on some buttons; no hover identity for cards/choices; modal enter fade-only (no pop) | Interactive objects read flat; press/hover feedback weak |
| A10 | Typography/depth | Headings flat navy (no shadow cut); eyebrows 20 px white thin; dividers 2 px `#EDF2F9`; shadows single (0,10) 16% — no layered depth; radius uniform | Type and layers lack “produced” weight |

## 3. Design response (implemented — see other docs)

1. **Hero backdrop** (`make_hero_backdrop`): AA checker (96 px + 35% edge blend) + sky wash + center radial glow — panel pops, corners no longer empty-flat.
2. **Layered cream** (`style_cream` 3 px navy, soft shadow + hard offset; inner `CREAM_SOFT` highlight sheet) — panel reads lit, not flat.
3. **Brand**: shadow cut + gold rule (140×10); tagline navy; feature chips (SIMILE/METAPHOR/PERSONIFICATION) fill the panel and teach the game.
4. **Icons**: gold frame 12 px r44 + deep lift; Splash icon 152 px (fits 540 px height), Welcome 188 px.
5. **Buttons**: 4 px rims + 12 px lip + gloss lift + sticker outline (dark shade, size ~font/8) + shadow cut; hover lift 1.03 + press 0.94; hero primaries breathe (pulse 1.045). Medallions 5 px rim, planks 4 px + 8 px lip, discs navy 5–6 px rims + outlines, MCQ per-choice accent hovers.
6. **Cards**: 3 px navy + deep (0,13) shadow; Learn/Play question panels gold-rimmed; hub medals navy-rimmed + navy-rim tiles + 36 px titles; mastery unlocked pill → light chip (ends dual-yellow).
7. **HUD**: glass 3 px rim + 6 px bottom edge + deep shadow; chips darker solids + 3 px accent rims + shadows; dots/pills heavier; Learn rail active = white + gold 4 px + shadow, inactive translucent; World pins navy-rim texture + 3 px navy label plates + gold tracker edge; How-to tagline → cream; list scrims 0.62→0.40 (art visible).
8. **Modals**: gold crash banner + framed hero + shadowed titles; transition art display type; modal animation now fade + rise 26 + scale 0.94→1.0 back-ease; `animate_stagger` for heroes.
9. **Rooms left for polish**: explorer SVG itself is still simple vector (identity locked — glow pedestal framing instead of redraw); finale night art kept (celebration register); arch remains straight (per-letter fragments at 960×540 — documented tradeoff).

## 4. Risk control

All changes are style constants + additive layout children (glow, chips, gold bars). No scene renames, no signal changes, no content/save edits. Verified: headless load, flow 34/34, M3 146/146, M4 163/163 (see `FINAL_VISUAL_QA_REPORT.md`). Captures at 960×540 override (see `FINAL_VISUAL_QA_REPORT.md`).
