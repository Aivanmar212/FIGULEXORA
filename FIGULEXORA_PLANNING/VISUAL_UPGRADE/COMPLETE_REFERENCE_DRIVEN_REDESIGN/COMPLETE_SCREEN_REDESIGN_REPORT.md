# Complete Screen Redesign Report — Game-Wide Application

**Date:** 2026-11-09
**Strategy:** Redesign `UIKit` + `FigulexoraScreen` + two heroes once; every other screen inherits. Only 8 files changed + 1 capture harness (`shot_runner.gd`).
**Evidence:** `screenshots/01`–`26` (fresh captures, 960×540 override, Godot 4.7.2). See `SCREEN_BY_SCREEN_VISUAL_QA.md` for per-screen verdicts.

## 1. Files changed

| File | Change (visual only, no logic) |
| :--- | :--- |
| `scripts/ui/ui_kit.gd` | Palette (checker `#6FA8DC`, cream `#FFF3C0`, navy `#1E3A5F`); radii (16/24/32/40); `style_card` navy 3 px + (0,10) shadow; `style_glass` navy-rimmed; `style_cream` + `make_cream_panel` (offset shadow) + `checker_texture`/`make_checkerboard`; `make_icon_frame` (gold 10 px); `make_sticker`; `make_arch_title` (straight brand); candy `_button_style` (3 px outline + 10 px lip + (0,6) shadow); `make_medallion` (cream face + navy rim + hard shadow); `make_plank_button` (cream candy); `make_pill` (navy 3 px + shadow); `make_input` / `set_toggle_visual` navy rims |
| `scripts/ui/figulexora_screen.gd` | `build_page` header: dark glass → **cream panel + navy title + light points chip** (offset 8 px). Affects 11 screens at once; `BackButton`/`CloseButton` names preserved |
| `scripts/screens/splash_screen.gd` | Rebuilt hero (see intro report) |
| `scripts/screens/welcome_screen.gd` | Rebuilt hero: checkerboard + cream panel (gold icon 260 px + navy copy + blue/yellow CTAs 88 px) |
| `scripts/screens/home_screen.gd` | Top bar (navy wordmark, white player chip, navy gear), mode panel (cream wrap), dock (cream wrap + cream planks), mode cards (white + navy 3 px + accent hover) |
| `scripts/ui/question_card.gd` | MCQ choices: white + navy + 7 px lip + (0,5) shadow; navy border baseline |
| `scripts/ui/crash_story_modal.gd`, `scripts/ui/adventure_transition_modal.gd` | Panels: white `style_card` → **cream `style_cream` + 16 px offset shadow**; art column white + navy rim |
| `tools/shot_runner.gd` | Added `--capture-reference` (26-screen sequence → new screenshots dir) |

## 2. How each requirement was met

### 2.1 Buttons and interactive elements (brief §4)

| Element | Before → After |
| :--- | :--- |
| Primary | Flat 7 px lip, #E6EEF9 border → **candy: 3 px lip + navy outline + 10 px bottom lip + (0,6) hard shadow**, yellow/blue/green/white fills, Baloo 2 bold, 88–104 px tall |
| Secondary / Back / Close | White/translucent, hairline → **white/cream face + navy rim + lip + shadow**; medallions cream + (5,7) hard shadow, 88 px hit |
| Icon (HUD) | White face, accent 3 px → **cream face, navy 4 px rim, accent glyph** (guard for white accents retained) |
| Answer choices (MCQ) | `#F6FAFF` + `#CFDDF0` 3 px → **white + navy + 7 px lip + (0,5) shadow**; correct jungle / wrong red retained |
| Level markers | 108 px discs, white 5 px halo → navy-rimmed candy discs (state colors retained); next pulses |
| Nav tabs / pills / chips | Translucent pills, no rim → **`make_pill` navy 3 px + shadow**; dock planks cream candy; points/hearts chips retained but `build_page` points chip is now light (`make_stat_chip`) |
| Toggles / sliders / inputs | Grey-track pill / thin input → **navy-rimmed toggle (160×72), slider, input (white + navy 3 px + (0,5) shadow, blue focus)** |
| Cards | White, `#E6EEF9` 2 px → **white + navy 3 px (4 px accent when set) + (0,10) shadow, 32 px radius** |
| Dropdowns / selection | No dropdowns; survivor/mode cards white `#EAF2FF` + blue 4 px → **white + navy 3 px + accent hover 5 px** (Home), blue-selected retained (Survivor) |
| Dialogs | White `style_card` → **cream + 16 px offset** (Crash, Transition) |
| Progress / HUD | Dots, bars, timer retained; HUD dark glass kept over 3D only (documented exception) |
| Scrollable | `SURFACE_ALT` `#FFFDF5` retained; cream header frames the scroll |
| Tooltips / feedback | `tooltip_text` retained; correct jungle / wrong orange feedback retained; toast cream |

No generic rectangular web buttons remain: the smallest radius in the system is 14–16 px, the primary radius is 24 px, heroes are 40 px. Every button has lip + shadow + a pressed contraction (10→4 px).

### 2.2 Screen coverage (brief §3) — all 26 captured

- **Splash, Welcome (new/returning), Home** — heroes (checkerboard + cream). ✅
- **Character (Solo/Group), Name** — cream header + white cards. ✅
- **Solo/Group** — Home mode cards; Survivor solo/group captures. ✅
- **How to Play, Settings, Badges, Progress, Bag** — cream header + white cards/pills. ✅
- **World map, Crash Site modal, Mission map** — 3D + dark HUD + cream dock/planks + cream Crash modal. ✅
- **Session hub** — 3D + dark top + white stage cards + yellow CTAs + dark dock w/ cream planks. ✅
- **LEARN, EXPLORE, SIMULATE, PLAY** — 3D + dark HUD + white question/lesson panels + candy choices/buttons. ✅
- **Mastery, Finale, Session End, Transition modal** — white/cream cards + yellow CTAs; night art for mastery/finale. ✅
- **Loading, confirmation, locked, empty, error** — loading bar removed (splash taps instantly); locked = grey + 🔒 + disabled + toast; empty/error states inherit pills/cards (no new patterns needed). ✅

No screen was rewritten for layout; every screen was restyled via shared factories, so a screen cannot drift from the system.

### 2.3 Gameplay, content, progression, save (brief §8)

- **Zero gameplay logic touched.** Diffs are style constants + panel swaps + button sizes. `Content`, `SaveService`, `Flow`, timers, points, unlocking, group turns, and all 95 questions are byte-identical.
- **Navigation contracts:** every `find_child("NodeName")` in `flow_test`/`m3_test`/`m4_test` resolves (see §3).
- **Orientation/framework:** landscape 1920×1080, Godot 4.7 mobile, Android target, offline assets, explorer identity — all unchanged. No framework migration, no cleanup, no save reset, **no APK, no pilot** (per brief).

## 3. Verification (automated regression, post-change)

| Suite | Result |
| :--- | :--- |
| `flow_test` (mini-lesson → map, crash YES! → mission, home planks → 4 screens, settings round-trip, 8 survivor cards, save) | **34/34 PASS** (run twice: before + after candy pass) |
| `m3_test` (maps, hub/loop, endings, mastery 5 pieces, finale 2-stage) | **146/146 PASS** |
| `m4_test` (content 95 IDs, timer rules, scoring, simulate, 10 endings, group, all-95 through PLAY) | **163/163 PASS** |
| `shot_runner --capture-reference` (26 screens) | **26/26 captured, err=0** (3 iterations for sizing) |

Leaked-RID warnings at exit are pre-existing Godot dummy-renderer noise (present before the change) and do not affect verdicts.

## 4. What was intentionally left dark (and why)

Seven screens keep **dark-glass HUD bars** (`style_glass`) over live 3D dioramas: World Map, Mission Map, Session Hub, Learn, Explore, Simulate, Play, Mastery. Rationale: white text on a moving 3D jungle/river/repair scene at 960×540 fails contrast; the cream/white game surfaces already cover every non-3D screen. This is a **contrast exception, not a second language** — the same navy rims, candy buttons, pills, and typography sit inside the dark bars (see `20_play`, `16_session_hub` captures). If a future pass renders dioramas lighter, `style_glass` can be swapped for `style_cream` centrally without per-screen edits.

## 5. Risks / follow-ups (non-blocking)

1. **Mastery card dual prominence** (`25_mastery`): status pill `START · +25 ★` (yellow) + `OPEN` button both read as CTAs. Follows the pre-existing card design (pill = state, button = action); flagged in QA, left as-is to avoid scope creep.
2. **Arch title straight vs. reference curve** — documented tradeoff (`REFERENCE_DESIGN_ANALYSIS.md` §4). Straight is correct at phone widths.
3. **Sticker glyphs are font-dependent** (`✦ ★ ✚ ❤` via Baloo 2/emoji fallback). On devices without the glyphs the labels may render as tofu boxes. Mitigation: stickers are decorative (mouse-filtered, non-interactive); the app is fully usable if they fail. A future SVG sticker pack would remove the dependency (see asset register).
4. **Checkerboard flat vs. warped** — intentional. Warp would need a shader and would complicate tiling; flat reads as the same language at 540 px height.
