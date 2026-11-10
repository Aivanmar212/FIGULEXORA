# Current UI/UX Audit — FIGULEXORA (Pre-Redesign Baseline)

**Scope:** Complete visual audit before the reference-driven redesign (Phase A).
**Date:** 2026-11-09
**Design space:** 1920×1080 landscape, `canvas_items` stretch, `expand` aspect.
**Method:** Code audit of all 26 scenes + 42 scripts, `UIKit` / `FigulexoraScreen` / component factories, assets, and prior screenshot sets under `FIGULEXORA_PLANNING/VISUAL_UPGRADE/` (`current_app_screens/`, `contact_sheets/`, `screenshots/final_visual_pass/`). No live-device capture in this phase; renders were inspected from the prior capture sets.

## 1. Screen coverage audited

All 26 scenes were inventoried (from `FIGULEXORA_PLANNING/COMPLETE_SCREEN_INVENTORY.md` S01–S37, mapped to shipped scenes):

| Group | Scenes audited |
| :--- | :--- |
| Entry / onboarding | `splash`, `welcome`, `name`, `lessons` (6-page intro), `survivor` (Solo/Group) |
| Home / utility | `home`, `settings`, `how_to`, `badges`, `progress`, `bag` |
| Story / maps | `story`, `world_map` (3D), `mission_map` (3D diorama + 2D), `world` (Node3D PoC) |
| Learning loop | `session_hub`, `learn`, `explore` (6 modes), `simulate`, `play` |
| Completion | `session_end`, `mastery`, `finale` |
| Shared | `QuestionCard`, `AdventureTransitionModal`, `CrashStoryModal`, `FigulexoraScreen.build_page` |

Prior automated suites (`flow_test`, `m3_test`, `m4_test`) were re-run as the functional baseline: **flow 34/34, M3 146/146, M4 163/163 pass** before redesign. The redesign was therefore staged as a visual-only change preserving every node name, signal, and routing contract.

## 2. Prior visual system (what existed)

- **Palette (pre-redesign `UIKit`):** deep navy glass (`#0A1730`–`#14315F`) as the dominant surface, white cards (`#FFFFFF`, border `#E6EEF9`), yellow `#FFD23F` / blue `#2F6BFF` / jungle `#2BB673` accents. Checkerboard tokens (`#7FD0FF` / `#FFFBF0`) were declared but unused. Cream was `#FFFBF0` (near-white).
- **Buttons:** `UIKit.make_button` — flat style with 7 px bottom lip, 22 px radius, soft shadow. `make_game_primary` (104 px), `make_game_secondary` (88 px), `make_game_compact` (76 px), `make_cycle_medallion` / `make_game_icon` (68–108 px). States (normal/hover/pressed/disabled/locked) existed but the resting face read as a flat web button, not a game candy.
- **Headers:** `FigulexoraScreen.build_page` — dark glass header (96 px) with white title + outline, `★ points` dark chip. Used by 11 secondary screens (settings, survivor, name, how_to, badges, progress, bag, etc.). Title was white-on-navy even when the page background was light art.
- **Cards:** `style_card` white, 30 px radius, 2 px light border, (0,12) soft shadow. `style_glass` navy translucent. `make_parchment` / `make_wood_panel` were legacy aliases resolving to card/glass (no wood left — correctly purged).
- **Backgrounds:** scenic SVG art (`bg_home`, `bg_map_*`, `bg_mastery`, `bg_ending`, `bg_world_map`) or 3D dioramas (`Diorama`, `AdventureMap3D`). All were dimmed with `add_scrim(0.30–0.68)` + occasional sky-gradient grades. No checkerboard anywhere.
- **Typography:** Baloo 2 (display) + Nunito (body), OFL-bundled, `font_scale` (0.85/1.0/1.18) driven by `SaveService.font_step`. Sizes 15–122 px at 1920 ref.

## 3. Screen-by-screen findings (design gaps vs. reference)

### 3.1 Splash (`splash_screen.gd`, `bg_splash_v2.svg`)
- Scenic island backdrop (sky → sea → beach) with vignette. Brand lockup = yellow “F” medallion + white `FIGULEXORA` (122 px, white outline) + white tagline. 3D explorer podium (560×440 SubViewport) or fallback `explorer_hero.svg`. Loading bar + `CONTINUE` (360×92) + `TAP TO CONTINUE`.
- **Gap:** No checkerboard, no cream panel, no offset shadow, no stickers, no gold icon frame. White-on-sky branding at 122 px is large but thin; hierarchy reads “website hero” not “game dialog.” Auto-advance 2.6 s preserved; tap/OK/Enter advances (idempotent `_go_next`).
- **Reference target:** checkerboard + cream panel + offset shadow + navy rounded branding + gold-framed icon + stickers + chunky OK button.

### 3.2 Welcome (`welcome_screen.gd`)
- Left hero `explorer_hero.svg` (400 px), right dark-glass card (82 % navy) with yellow “F” mark + white `FIGULEXORA` (52 px) + `Welcome, Explorer!` (62 px white) + yellow tagline + white body + `CONTINUE ADVENTURE` (blue) / `START ADVENTURE` (orange) full-width.
- **Gap:** Glass-dark card is the opposite of the reference cream panel. Two stacked full-width CTAs compete; no icon frame, no stickers, no checkerboard. Routing (save → world_map / lessons / home) is correct and must be preserved.

### 3.3 Home (`home_screen.gd`, `bg_home.svg` + dark top grade)
- Top bar: yellow “F” mark + white `FIGULEXORA` (44 px, outline) + white tagline left; dark-glass player chip + gear right. Center: large `ExplorerArt` (full-height) + dark-glass mode panel (80 % navy) with white `SOLO` / `GROUP` mode cards (internal tile + chevron) + yellow `CONTINUE`. Dock: dark-glass bar with 4 `make_plank_button` translucent tiles.
- **Gap:** Mode panel and dock are dark glass — coherent with each other but incoherent with the reference cream dialog. White wordmark over busy art needs outline crutches. Plank buttons are low-contrast translucent (website tab style). Character dominates and can overlap the top bar.

### 3.4 `build_page` secondary screens (11 screens)
- Shared cream-header opportunity: all inherited dark-glass header + white outlined titles. Body cards were white `style_card` — consistent internally, but header (dark) + body (white) + art backdrop (muted by 0.62 scrim) + dark dock/planks produced three visual languages on one screen.
- **How to Play / Badges / Progress / Bag / Settings / Survivor / Name:** each individually readable, but titles, chips, and toggles used dark-glass or white pills with thin borders — generic dashboard feel the client rejected.
- **Settings:** toggles/sliders were already game-styled (160×72 pill, 340×56 slider) but track border was thin grey; rows were white cards on a darkened backdrop.
- **Survivor:** preview card (white, blue accent) + 8 small cards (250×196) grid; selected = `#EAF2FF` + 4 px blue border. Cards read as web tiles; no candy depth.
- **Name:** centered white card (900/820 px) + `UIKit.make_input` (white, 3 px `#D8E3F5` border) + yellow `LET'S GO`. Functional but plain.

### 3.5 Story, lessons, Learn
- `story_screen.gd` (Crash Site): `bg_map_jungle` + 0.58 scrim + white card with `#FFF3D0` banner + `#EAF2FF` mission panel. `BACK` (light) + `YES!` (orange). Readable; panels flat.
- `lessons_screen.gd` (6 pages): header glass + white speech card (`style_card`, per-page accent border) + dots (gold/`#DCE5F2`). SKIP confirm via `make_card`.
- `learn_screen.gd`: 3D diorama + 0.68 scrim + glass top bar + glass chapter rail (320 px) + white lesson canvas. Rail items translucent-white; active = yellow border. Body text 31–34 px. Footer `BACK` (light) / `NEXT` (orange→green).
- **Gap:** Three different header treatments (glass/mixed), progress dots tiny, rail low-contrast.

### 3.6 Maps and world
- `world_map_screen.gd`: 3D `AdventureMap3D` + top glass bar + 6 `Holder_*` landmark discs (176 px TextureButtons, white 999 tags) + dark journey tracker + dark bottom bar with cream `make_plank_button`s. Markers: `next` yellow, `cleared` jungle, `locked` grey `#9AA7BD` + 🔒.
- `mission_map_screen.gd`: diorama + top glass bar + dotted path + 10 `Node1..10` discs (108 px) + center-top band tabs (custom pill) + bottom glass `WORLD MAP` (light) / `OPEN SESSION HUB` (orange).
- **Gap:** Functionally strong; visually dark bars over colorful 3D. Tabs in mission map were raw `Button` custom `_tab_style` (white active / translucent unlocked) — inconsistent with the rest of the system.

### 3.7 Session loop (Learn / Explore / Simulate / Play)
- `session_hub_screen.gd`: diorama + glass top bar + competency glass panel + 2×2 stage cards (690×236, accent medal, `collected/next/locked` pills). `Stage_learn/explore/simulate/play` contracts preserved.
- `explore_screen.gd`: diorama + 0.58 scrim + glass instruction + `make_parchment` content columns; hotspot/match/passage/sort modes. Sort buttons custom `StyleBoxFlat(accent, WOOD_DARK 4px)`. `CHECK` (orange) / `GOT IT!` (green).
- `simulate_screen.gd`: glass top + white practice card (1080 px) + `QuestionCard` + 2× glass side panels + `HINT` (gold) / `SKIP` (blue) footer + jungle feedback card.
- `play_screen.gd`: diorama (orbit) + 0.52 scrim + glass HUD (back medallion, title, LEVEL/MULTIPLE CHOICE chips, hearts `#F04452`, points yellow, group turn chip, close) + green dots + white question card (1060 px, `QuestionCard`) + glass side rail (timer ring 180 px, progress bar, tip) + full-screen feedback card (jungle accent, `TRY AGAIN` orange / `CONTINUE` / `FINISH`).
- `QuestionCard` MCQ: white `#F6FAFF` buttons (104 px), 3 px `#CFDDF0` border, hover blue. Correct → jungle, wrong → red, else grey. Typed: `make_input` + `SUBMIT ANSWER` orange. Arrange: tray `#EAF2FF` + bank white + `CLEAR` blue / `CHECK SENTENCE` orange.
- **Gap:** Question card is white-on-dark (good), but answer buttons are flat with thin borders — no candy depth, letter prefix + text in one line. HUD chips are dark-on-dark with thin accent borders. Feedback overlay repeats the same white card + thin orange/green title.

### 3.8 Modals
- `CrashStoryModal`: dim 0.70 + white `style_card` panel (1100×680) + hero + body scroll + `BACK` (secondary 220×88) + `YES!` (primary 320×104). `AdventureTransitionModal`: dim + white card (1240 px) + art column `#EAF2FF` + banner chip + scroll body + `BACK` (light 200×92) + primary (orange).
- **Gap:** Both modals are white-on-dim — correct pattern, but no cream hero surface, no offset shadow, no sticker accents. Buttons already use the primary/secondary hierarchy; needs candy restyle only.

### 3.9 Mastery / Finale / Session End
- `mastery_screen.gd`: glass header + `make_card(GOLD)` briefing + `make_card(BLUE)` mission + 5 level cards (58 px number badge, pill, `OPEN` green/orange). Final `NEXT → FINALE` orange.
- `finale_screen.gd`: `bg_ending_v2` + 0.30 scrim + outlined white title + white card + portrait frames + `HOME` (light) / `NEXT`→`FINISH` (orange).
- `session_end_screen.gd`: dynamic biome backdrop + `AdventureTransitionModal` overlay.
- **Gap:** Mastery finale CTA row is correct; finale title outline crutch (12 px) is fragile over night art. No cream unifying the three (they each pick a different backdrop).

## 4. Buttons and controls (before)

| Element | Before | Issue |
| :--- | :--- | :--- |
| Primary (`make_button` orange/blue/green) | 7 px bottom lip, 22 px radius | Reads flat; no navy outline, no hard shadow; text 28–34 px but touch 88–104 px inconsistent |
| Secondary (`light`) | white, `#D8E3F5` lip | Low contrast on white cards; no outline |
| Back/close (`make_medallion` / `make_game_icon`) | white face, 3 px accent border, 68 px face / 88 px hit | Hairline border; glyph color guard needed for white accents |
| Dock (`make_plank_button`) | translucent white on dark, 2 px white border | Website-tab look; white text invisible on light scrims |
| Level discs (`make_node_disc`) | 108 px, 4–5 px white border | White halo reads as glow, not candy rim |
| MCQ choices | white, 3 px `#CFDDF0` | No depth; selected state = border color only |
| Toggle / slider / input | pill / 340×56 / white 3 px `#D8E3F5` | Toggle border thin grey; input focus 4 px blue only |
| Pills / chips | 999 radius, no navy border, 0–2 px | Float without weight; locked vs collected distinguished by fill only |

No screen used checkerboard, cream, or offset shadows. No sticker/decoration system existed. Every button was rectangular-rounded (radius 14–24) — “generic website buttons” per the brief.

## 5. Assets and fonts (before)

- **Art:** `explorer_hero.svg` (400×640 storybook explorer, reused everywhere), 8 survivor SVGs + 8 FBX rigs, `app_icon.svg` (512 compass + plank), biome SVGs (`bg_home`, `bg_splash_v2`, `bg_map_*_v2`, `bg_mastery_v2`, `bg_ending_v2`, `bg_world_map`). All local/offline; no external APIs. No unlicensed stock. Character identity stable (explorer hero + 8 survivors).
- **Fonts:** Baloo 2 Variable + Nunito Variable (OFL, `assets/fonts/*.txt` present). `ThemeBootstrap` sets default 24 px Nunito; `UIKit` applies display/body per control.
- **Missing:** no checkerboard texture (had to be procedural), no sticker glyph set, no gold icon-frame treatment (app icon was never framed in-game), no cream panel preset.

## 6. Inconsistencies and risks carried forward

1. **Three languages, one app:** dark glass (headers/docks), white cards (bodies), scenic art (backdrops) — no single hero surface to anchor the reference.
2. **Checkerboard declared but unused; cream declared as near-white** — the two strongest reference cues had zero production use.
3. **Button family lacks frames:** no consistent navy outline or hard shadow; hover/pressed/disabled states exist but vary by screen (e.g., mission tabs raw-styled).
4. **HUD text contrast crutches:** white titles with 6–12 px outlines over art (home, finale, mission) — breaks at 960×540 override when outlines scale.
5. **Modal/dialog pattern is white-only** — story and transition modals cannot be mistaken for the reference cream dialog.
6. **No decoration system:** stars/gems/hearts referenced in the brief have no owner; each screen improvises with emoji or nothing.
7. **Screenshot fragility:** window override 960×540 (design 1920×1080) already clips tall panels (welcome returning stacked CTAs) — any taller hero must be sized for 540 px, not 1080 px.

## 7. Redesign inputs (what the audit constrains)

- Preserve all gameplay, content (95 questions, 10 sessions), progression, Solo/Group, save schema (v3), navigation contracts and node names (full list in `REFERENCE_DESIGN_ANALYSIS.md` §5).
- Keep landscape 1920×1080 + `canvas_items` + `expand`; keep Android target, Godot framework, offline assets, and the explorer/survivor identity.
- Any new checkerboard/cream must be procedural or OFL-local — no unlicensed art, no external APIs.
- Fit the splash/welcome hero inside 960×540 override (verified by capture, not by math alone).

See `REFERENCE_DESIGN_ANALYSIS.md` for the reference breakdown, `UNIFIED_GAME_DESIGN_SYSTEM.md` for the tokens/components, and `INTRO_SCREEN_IMPLEMENTATION_REPORT.md` / `COMPLETE_SCREEN_REDESIGN_REPORT.md` for what changed.
