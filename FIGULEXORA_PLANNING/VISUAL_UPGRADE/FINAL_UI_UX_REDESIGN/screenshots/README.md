# Screenshot Evidence — Final UI/UX Redesign
**Folder:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/FINAL_UI_UX_REDESIGN/screenshots/`

Capture on Android device (Godot 4.7, landscape). Do **not** report a screen verified without a PNG.

## Capture method
**Option A — Device:** Connect phone, run debug build, use Godot's screenshot or `adb screencap`, or in-editor `Viewport.get_texture().get_image().save_png("...")`.

**Option B — shot_runner (headless on host with Godot):**
```
godot --headless --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-all
godot --headless --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-crash-site-modal
```
Output to `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/screenshots/` — copy final set here and rename to `01_...png` … `24_...png`.

## Required files (24)
01_splash, 02_welcome, 03_home, 04_survivor, 05_name, 06_lessons, 07_world_map, 08_crash_modal, 09_mission_map, 10_session_hub, 11_learn, 12_explore, 13_simulate, 14_play_mcq, 15_play_arrange, 16_mastery, 17_session_end, 18_transition, 19_finale, 20_settings, 21_progress, 22_badges_bag, 23_locked, 24_feedback.

## Review each PNG for
- Proportions (button 88px+, icon ≥56px)
- Clipping / overlap (text cut, HUD over landmark)
- Website-like rows / tiny decorative controls
- Visual hierarchy (primary CTA obvious)
- Consistent components (same medallion/toggle/slider)
- HD decoration: controlled shadows, no excessive borders

## Naming
`01_splash.png` … `24_feedback.png` — replace the placeholder text files in this folder once captured. Keep this README.

Existing reference shots (pre-redesign) remain in `../../SYSTEM_FLOW_AUDIT/screenshots/` and `../FINAL_UI_UX_REDESIGN/../screenshots/` for before/after comparison.
