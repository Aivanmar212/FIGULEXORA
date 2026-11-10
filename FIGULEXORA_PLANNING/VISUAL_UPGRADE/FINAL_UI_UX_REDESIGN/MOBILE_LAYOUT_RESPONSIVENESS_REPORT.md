# Mobile Layout & Responsiveness Report
**Target:** Android phones (5″–7″, landscape 19.5:9 to 16:9). Godot `canvas_items / expand`, design 1920×1080.

## Strategy
Not desktop-first. All screens are composed from `MarginContainer` + `HBox/VBox` with `SIZE_EXPAND_FILL`, safe-area margins via `DisplayServer.get_display_safe_area()`, and twin 88px touch minima. No global UI scale change — composition is per-screen.

## Viewport & camera
- `project.godot`: `viewport 1920×1080`, `stretch canvas_items`, `aspect expand` — handles notch/rounded corners via `FigulexoraScreen.safe_margins()` (16px min, 180px cap).
- `WorldMapScreen` 3D: `SubViewport 1920×1080`, `stretch=true`. Camera tightened in this pass: position `(10.8,14.5,10.8)` (was `(12.5,17,12.5)`), FOV `42°` (was `38°`), pivot `(1,0,1.4)`. Landmarks now fill ~70% width on a 1080×2400 phone instead of 45%. `AdventAdventureMap3D.focus_figure` zooms `FOV 39-40` per landmark.
- `SubViewport` HUD hidden behind: `World3DViewport` is `MOUSE_FILTER_IGNORE`; markers are 2D `TextureButton`s at normalized `UI_POS` (0.15-0.92, 0.24-0.63) so HUD never covers landmarks.

## Screen-by-screen mobile checks (static)
| Screen | Composition | Mobile risk |
|---|---|---|
| Splash/Welcome/Home | `MarginContainer` + `HBox` hero 640 / panel expand | Hero + panel side-by-side cramped on portrait — uses landscape assumption; portrait phones should rotate. Acceptable for landscape-targeted adventure. |
| Survivor/Name | Grid 4 cols, preview 400 wide | On 800px-wide phone, 4×250=1000 > viewport → `ScrollContainer` handles vertical; horizontal may clip. Grid wraps via scroll. |
| World Map | Full-rect stage, top bar 108px, bottom dock 88px, tracker 138-226px | Markers `176px` tap-safe; tracker chips wrap in `HBox` — on narrow widths they overflow; need `ScrollContainer` if <900px. Current: `offset ±470` fixed — **watch on small phones**. |
| Mission Map | `NODE_LAYOUT` 10 points 0.13-0.90, discs 108px | Path dots 14px may overlap HUD top (118px) on short screens. Tabs `1300` wide centered — overflow on <1300. Should wrap to `ScrollContainer`. |
| Session Hub | 2×2 grid `690×236` cards | Total width 1404 + margins 60 → overflow on budget phones; `CenterContainer` centers but crops. Consider 1-col on <900px (future). |
| Learn/Explore/Simulate/Play | Two-column: content expand + rail 300-320 | Rail squeezes card; `ScrollContainer` vertical only. Play card `1060` + rail `300` = 1360 > 1080 height? Landscape 1920 width OK; portrait will stack (needs `HBox→VBox` switch). |
| Settings | `ScrollContainer` vertical | Safe: single column, rows wrap. Sliders `340` fixed — OK on ≥400px width. |
| Progress/Badges/Bag | `HBox` two-col + scroll right | Right scrolls; left 0.85 ratio may squeeze on narrow. |
| Finale/SessionEnd | Centered card `1180-1280` | Fixed minima crop on <1280; `SIZE_SHRINK_CENTER` + scroll horizontally disabled → may clip on small phones. |

**Known gaps (P1 for device pass):** Mission band tabs and Session Hub grid need responsive breakpoints (`if viewport.x < 1200: columns=1` / `tabs scroll`). World journey tracker needs horizontal scroll on narrow. SessionEnd/Finale cards need `max_width 92%`. Crash modal fixed to 1100 wide — capped by `CenterContainer` but prefers `custom_minimum` — test 720p phones.

## Safe areas & thumb reach
- `safe_margins()` reads `get_display_safe_area()` + `screen_get_usable_rect()`; caps 180px. All `build_page` screens add `+20` (was `+32`) — more usable width.
- Primary CTAs bottom-anchored where possible: `WorldMap` dock at `-(m.bottom+100)`, `MissionMap` footer `-(m.bottom+108)`, `Lessons` actions center. Within 120px of bottom edge = thumb zone for landscape hold.
- HUD bars (top 96-118px) never overlay center 60% where markers live; markers normalized 0.24-0.63 vertical avoid top/bottom bars.
- `Toast` at `-(190..70)` bottom-center — may overlap dock on 540px-high window; accepted (transient 2.4s).

## Typography & tap
- Smallest body 16 (eyebrow), dialogue 20-25, titles 28-62. Scaled by `font_scale` 0.85/1.0/1.18.
- All buttons ≥88px hit; icon medallions boosted to 88 even when visual 68. Mission discs 108, world markers 176.
- No tiny decorative controls: previous 62-66px tabs bumped to 76px min.

## Testing checklist (manual, Android)
- [ ] Rotate landscape: verify no clipped text on 5.5″ (720×1280) and 6.7″ (1080×2400).
- [ ] Check World markers: `CRASH SITE` at (0.15,0.29) not under top bar; Home (0.92,0.62) not under dock.
- [ ] Mission discs: 10 nodes spaced, no HUD cover; band tabs scroll if needed.
- [ ] Settings: toggle ON/OFF visible, sliders thumb-draggable, value pill updates.
- [ ] Crash modal: YES!/BACK ≥88px, modal fits 92% width, dim blocks map.
- [ ] Performance: `AdventureMap3D` MultiMesh + `UPDATE_ALWAYS` — maintain 60fps on Mali; reduce if needed.

## Recommendation
Ship landscape-only for this RPG (orientation `0` landscape). Portrait support requires per-screen `orientation` layout pass — out of scope for this visual pass, noted as follow-up.
