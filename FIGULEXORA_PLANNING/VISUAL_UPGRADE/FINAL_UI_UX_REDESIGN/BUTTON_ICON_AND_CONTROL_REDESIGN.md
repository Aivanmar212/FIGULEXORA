# Button, Icon & Control Redesign

## Button system — before/after
**Before:** `UIKit.make_button(text, kind, size)` with scattered heights 62-104, no press anim, no minima. Locked PLAY used `light` but still glowed like a CTA.

**After:** Three-tier hierarchy centralized in `ui_kit.gd`:
- `make_game_primary` — **START / CONTINUE / PLAY / NEXT / CONFIRM / YES! / FINISH / START MISSION**. YELLOW (`YELLOW #FFD23F`, lip `#E0A400`), `360×104`, font 32-42 Baloo, scale press 0.96.
- `make_game_secondary` — **BACK / CANCEL / SETTINGS / VIEW DETAILS**. WHITE bg `#FFFFFF`, lip `#D8E3F5`, `240×88`, font 22-26 navy.
- `make_game_compact` — small actions `220×76`.
- Locked/disabled: `#DCE4F0` bg, `#8B99AD` text, 3px lip, **no shadow**. Never primary color. `session_hub` PLAY-locked now uses secondary + toast on tap.
- Every button gets `add_press_animation` (0.06 down, 0.10 back). No logic/timing change.

Sizes come from tokens `BTN_H_PRIMARY 104 / SECONDARY 88 / COMPACT 76`, `TOUCH_MIN 88`. Primary minimum width 360 prevents collapse on narrow phones.

## Icon buttons
`make_game_icon(glyph, accent, size)` wraps `make_medallion`:
- Visual face 68px, hit area boosted to 88px `ICON_TOUCH` if smaller.
- White face `#FFFFFF` 0.94 alpha, 3px accent border, 999 radius, 12px shadow.
- Glyph 40% of size, darkened for contrast (`NAVY_DEEP` if accent too light).
- Used for **Back `‹` / Close `✕` / Settings `⚙` / Sound `🔊` / Music `♪` / Info `?` / Bag `🎒` / Badge `★`**.
- Press scales 0.96; hover brightens 8%.

## Iconography — single family
Defined in `ui_kit.gd` constants (`ICON_HOME`, `ICON_SETTINGS`, …). One bold geometric/emoji set, consistent 3px weight, readable at 56-88px:

| Concept | Glyph | Notes |
|---|---|---|
| Home | `⌂` | camp/house |
| Settings | `⚙` | mechanical gear |
| Learn | `📖` | book |
| Explore | `🧭` | compass |
| Simulate | `🔬` | experiment |
| Play | `▶` | play symbol |
| Map | `🗺` | island map |
| Badge | `★` | medal/star |
| Bag | `🎒` | backpack |
| Sound | `🔊` | speaker |
| Music | `♪` | note |
| Back | `‹` | 44px in 84px medallion |
| Close | `✕` | 44px |
| Check | `✓` | cleared |
| Lock | `🔒` | locked overlay |

Removed mixing: previously `make_medallion("‹")`, `make_plank_button("🎒")`, raw `"⚙"` strings scattered. Now all dock/HUD buttons use `UIKit.ICON_*`.

## Controls — toggles, sliders, inputs, cards

**Toggle (`make_toggle`):** pill `160×72`, radius 999, ON = accent bg + white text, OFF = `#DCE6F2` + muted. Shadow 10px ON / 4px OFF. Replaces Settings ON/OFF web buttons. Used for SFX, Music, Push.

**Slider (`make_game_slider`):** `340×56`, track `#E4EBF6` 10px, fill accent, knob 30-34px solid. Used for SFX Volume, Music Volume, Font Size. Value pill shows SMALL/NORMAL/LARGE.

**Settings row (`make_settings_row`):** 20px padding card, 64px medallion + title 26 Baloo + caption 18 muted + control right-aligned, vertical center. Compact vs old full-width rows; groups in `SettingsScreen` under `make_section_header`.

**Input (`make_input`):** 104px min height, white bg, 3px `#D8E3F5` border, focus blue 4px + 10px shadow. `NameScreen` field `560×100` centered.

**Cards:** `make_game_card` white, radius 30, 24px shadow. `make_selection_card` adds 4px accent ring when chosen (survivor/mode).

**Modals:** `make_modal_panel` 900-1100 wide, radius 38, entrance `animate_modal_enter` 0.22s (fade + slide + scale). Crash modal now 1100×680 (was 1300×740) + responsive center anchoring.

**Level discs / HUD:** `make_node_disc` 108px (was 92), next-level pulses, locked enables toast feedback. World markers `176×176` with halo + shadow texture (procedural), label plates 999 radius.

## States & feedback
- **Hover:** lightened 6-8%, border brightens.
- **Pressed:** darkened 6%, shadow 4px, offset 2px, scale 0.96.
- **Disabled:** `#DCE4F0`/`#E7EDF7`, `#93A2B8` text, no shadow.
- **Correct:** jungle green; **wrong:** coral/orange; **next:** yellow; **locked:** muted grey. Never color-alone — shape + label also changes.

## Migration
Old `make_button/make_medallion/make_plank_button` remain (backward compat). New screens should prefer `make_game_*` / `make_toggle` / `make_settings_row`. `SettingsScreen`, `CrashStoryModal`, `WorldMap` dock, `SessionHub` stage CTAs already migrated.
