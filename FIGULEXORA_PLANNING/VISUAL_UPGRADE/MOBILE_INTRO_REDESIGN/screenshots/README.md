# Screenshots — MOBILE_INTRO_REDESIGN QA evidence

**Method:** `Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-intro`
Dev-only harness; inert without the flag; inert offline. Each capture renders the **real** scene tree inside a `SubViewport` sized exactly to the device, with `size_2d_override` equal to the adaptive logical canvas (1080 px wide, height = 1080 × aspect, aspect-exact — identical to on-device content scaling).
Waits are wall-clock (2.55 s splash / 3.0 s welcome) so fade-in is complete; `_force_alpha()` then pins Controls to their final state for a deterministic still. Save profiles: `_intro_setup_fresh()` (brand-new player) and `_intro_setup_returning()` (mid-game: intro seen, crash seen, simile 30/30 + metaphor 12/30 cleared) via `reset_for_testing()` on the isolated QA profile.

| File | Resolution | State |
|---|---|---|
| `01_splash_new_720x1280.png` | 720×1280 | Fresh player — splash, CONTINUE CTA + auto-advance line |
| `02_splash_loaded_720x1280.png` | 720×1280 | Fresh player — load bar pinned to 0.78 (auto-advance cue) |
| `03_welcome_new_720x1280.png` | 720×1280 | Fresh player — START ADVENTURE only |
| `04_welcome_returning_720x1280.png` | 720×1280 | Returning player — CONTINUE ADVENTURE + START ADVENTURE |
| `01_splash_new_1080x1920.png` | 1080×1920 | Fresh player |
| `02_splash_loaded_1080x1920.png` | 1080×1920 | Fresh player, load bar 0.78 |
| `03_welcome_new_1080x1920.png` | 1080×1920 | Fresh player |
| `04_welcome_returning_1080x1920.png` | 1080×1920 | Returning player |
| `01_splash_new_1080x2340.png` | 1080×2340 | Fresh player (19.5:9 — no crop) |
| `02_splash_loaded_1080x2340.png` | 1080×2340 | Fresh player, load bar 0.78 |
| `03_welcome_new_1080x2340.png` | 1080×2340 | Fresh player (19.5:9) |
| `04_welcome_returning_1080x2340.png` | 1080×2340 | Returning player (19.5:9) |

Contact sheet: `../contact_sheets/mobile_intro_qa_contact_sheet.png` (3 resolutions × 4 states).

**Headless cannot capture these screens** (dummy GPU); all visual acceptance is GUI-verified.
