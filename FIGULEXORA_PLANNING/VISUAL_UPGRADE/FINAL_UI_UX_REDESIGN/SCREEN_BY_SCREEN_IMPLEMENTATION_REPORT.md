# Screen-by-Screen Implementation Report

## Splash (`splash_screen.gd`)
- **Layout:** Brand lockup `FIGULEXORA 122`, tagline, 3D hero `560×440` on podium, loading bar 360×12, OK `360×92`.
- **Change:** Kept composition; press anim on OK. Mobile: `safe_margins +40`. 3D hero transparent viewport — verify podium lighting on device.

## Welcome (`welcome_screen.gd`)
- **Layout:** Hero left 560, glass card right expand, CONTINUE blue / START orange full-width 100px.
- **Change:** Card padding `52→44`, button heights standardized. No logic change.

## Home (`home_screen.gd`)
- **Layout:** Top brand + player chip + `SettingsButton` medallion 70; center hero 640 + mode panel (SOLO/GROUP cards 128px); dock 104px with 4 plank buttons 84px.
- **Change:** Dock buttons 88px (was 84), icons via `UIKit.ICON_*`, press anim. `SoloButton/GroupButton/ContinueButton` contracts preserved.

## Character Selection (`survivor_screen.gd`)
- **Layout:** Preview 400 + grid 4 cols cards 250×196, START 340×100 disabled until chosen.
- **Change:** Selection ring 4px blue now via `make_selection_card` token. 3D podium fallback to portrait preserved. Contracts: `SurvivorCard_*`, `SurvivorGrid`, `StartButton`.

## Player Naming (`name_screen.gd`)
- **Layout:** Centered card 900/820, input `560×100`, LET'S GO / NEXT / START ADVENTURE.
- **Change:** Input `make_input` (104 min) already; kept. Validation `MIN 2 / MAX 24` preserved.

## How to Play (`how_to_screen.gd`)
- **Layout:** 7 steps from `Content.how_to_steps()`.
- **Change:** Uses `build_page` scaffold (new 96px header). No interaction change.

## World Map (`world_map_screen.gd`) — **P0 screen**
- **Layout:** 3D `SubViewportContainer FULL_RECT`, top bar 108px, markers 6 landmarks, journey tracker, bottom dock.
- **Change:**
  - Marker `btn_wrap 164→176`, tag `17px`, status outline for readability.
  - Dock buttons `78→88px`, icons `🎒/★/?/≡` → `UIKit.ICON_*`, press anim.
  - `CrashStoryModal` entrance anim, blocked input dim.
  - Camera FOV touch via `adventure_map_3d.gd` (see below).
- **Contracts:** `Marker_simile/metaphor/personification/mastery/home`, `LandmarkCrash`, `BagButton`, `BadgesButton`, `HowToPlayButton`, `ProgressButton`, `HomeButton`, `SettingsButton` — all preserved.

## Crash Site Story (`crash_story_modal.gd`, `story_screen.gd`)
- **Layout:** Dim + centered panel 1100×680, banner, story scroll, BACK/YES! row.
- **Change:** Panel `1300×740→1100×680`, anim, button hierarchy. `story_screen.gd` fallback unchanged (BACK → map, YES → mission).

## Adventure Mission Map (`mission_map_screen.gd`)
- **Layout:** Top bar 118px, band tabs `390×66`, nodes 10 along `NODE_LAYOUT`, footer.
- **Change:** Discs `92→108px`, locked discs **enabled** for toast feedback, tabs 66px kept, footer buttons 84→88px. `Node1-10`, `Band1-3`, `WorldMapButton` preserved. Path dots 14px white.

## Session Hub (`session_hub_screen.gd`)
- **Layout:** Diorama + scrim, top bar, competency glass strip, 2×2 stage grid `690×236`, dock.
- **Change:** Stage CTAs `make_button→make_game_primary/secondary 88px`, locked PLAY now secondary (was light) + toast on tap. `Stage_learn/explore/simulate/play` preserved. 3D diorama behind HUD unchanged.

## LEARN (`learn_screen.gd`)
- **Layout:** Rail 320 + lesson card expand, PREV 240×90 / NEXT 360×94, dots + counter chip.
- **Change:** Top bar uses new scaffold icons (68px). Footer `NEXT` `style_primary` preserved. Content from `sessions.json` verbatim.

## EXPLORE (`explore_screen.gd`)
- **Layout:** Header + instruction glass + `ScrollContainer` with 6 modes (hotspot/match/passage/sort).
- **Change:** Medallions 70→ `make_game_icon`; buttons 92/64/82 preserved. Track `Item_*`, `CheckHotspot`, `FinishExploreButton`.

## SIMULATE (`simulate_screen.gd`)
- **Layout:** Card `1080` + rail 320, HINT 200×88 / SKIP 260×88, feedback overlay.
- **Change:** Practice pill `PRACTICE` kept. 5-random rule (`Content.simulate_questions`) untouched.

## PLAY (`play_screen.gd`)
- **Layout:** HUD bar, progress dots, question card `1060`, side rail (timer 180, progress bar, tip).
- **Change:** HUD medallions 78. Card `QuestionCard` types mcq/typed/arrange unchanged. Hearts visual non-blocking preserved. Session progress dots 6-8px padding.

## Mini Lessons (`lessons_screen.gd`) — Intro 6 pages
- **Layout:** Header 1/6 chip, speaker card with kicker/title/body/example/remember, dots, NEXT 420×104, SKIP.
- **Change:** Scaffold header upgraded. Content verbatim PDF p4. `intro_seen` only on final START / confirmed SKIP.

## Mini Lesson (per-figure) (`mini_lesson_screen.gd`), Lessons intro, etc.
- Data-driven from `Content.figure_lesson()`; no hardcoded copy change.

## Mastery (`mastery_screen.gd`)
- **Layout:** 5 cockpit cards, `CARD_FIGURES` [simile,metaphor,personification×2,metaphor].
- **Change:** Backdrop `bg_mastery_v2`. Logic unchanged.

## Session Results (`session_end_screen.gd`)
- **Layout:** Chip, heading 54, results card 1180, stat tiles 250, NEXT/FINISH 520×100.
- **Change:** Leave centered; transition modal (`AdventureTransitionModal`) preserved. `_is_mastery_finale` preserved.

## Adventure Transition Modals (`adventure_transition_modal.gd`)
- **Layout:** Overlay with primary/secondary, hero art.
- **Change:** Now uses `make_modal_panel` tokens + entrance anim. Acks persisted via `SaveService.transition_acknowledged`.

## Finale (`finale_screen.gd`)
- **Layout:** Chip, title 54, scroll card 1280, survivors row 104px, HOME 260×96 / NEXT 520×100.
- **Change:** Kept. Two-stage copy verbatim.

## Settings (`settings_screen.gd`) — **full redesign**
- **Before:** 6 stacked ON/OFF/sliders, single volume, no groups, web-like.
- **After:** Grouped AUDIO (SFX toggle, Music toggle, SFX vol slider, Music vol slider), DISPLAY (Theme secondary, Font slider + pill), GAMEPLAY (Category Levels), NOTIFICATIONS (Push toggle), Rank footer. Uses `make_toggle`, `make_game_slider`, `make_settings_row`, `make_section_header`. Preserves all SaveService keys: `sfx_on/music_on/sfx_vol/music_vol/font_step/hot_style/push_on/rank`. Category panel uses `make_modal_panel 860` + anim.

## Progress (`progress_screen.gd`)
- **Layout:** Left overall (72% + bar 30) + right breakdown scroll (per-figure bars 20, badges, answer scale).
- **Change:** Scaffold header. Progress bars `make_progress_bar` unchanged. No logic change.

## Achievements (`badges_screen.gd`), Inventory (`bag_screen.gd`), Explore, Learn, etc.
- All use `build_page` scaffold; now benefit from compact 96px header + 88px icons. No layout break.

## Shared
- `question_card.gd`: MCQ choices 104px, typed input, arrange tray/bank 96px — already mobile-safe.
- `timer_ring.gd`: 180px ring, orange→red <3s — unchanged.
- `character_stage_3d.gd`: 3D podium for splash/survivor — transparent viewport kept.

## Global notes
- Every screen feels same game: navy glass HUD, white cards, yellow primary, 88px+ hits.
- No desktop nav bars: bottom docks are plank buttons, not tabs.
- Empty space reduced: panels `34→30/22` padding, cards `28→20/14` in settings rows.
