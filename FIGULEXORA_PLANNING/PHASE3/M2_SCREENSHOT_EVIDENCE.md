# M2 — SCREENSHOT EVIDENCE

**Capture method:** windowed Godot process (Vulkan, Forward Mobile, Intel UHD Graphics, Windows; dev window 960×540), dev-only runner activated by a temporary autoload (removed afterwards) that saved viewport PNGs. These are **engine output, not mockups**. 13 captures, all listed in `PHASE3/screenshots/m2/`.

| File | Screen | Proves |
|------|--------|--------|
| 01_splash.png | Splash v2 | tap-to-begin; FIGULEXORA wordmark + tagline; 3.5 s auto-advance; Y2K sign art |
| 02_home.png | Home (client composition) | explorer art, sign wordmark, SOLO/GROUP planks, bottom plank bar (How To/Badges/Progress/Bag) — gear + red ✕ |
| 03_settings.png | Settings | MUSIC + volume, SOUND FX + volume, HOT STYLE (DEFAULT), FONT SIZE (SMALL/NORMAL/LARGE), EDT CATEGORY LEVEL (VIEW), ADVENTURER RANK (SAFE) — all persisted |
| 04_survivor.png | Survivor selection | all eight client survivors with original portraits + roles; tap-to-select; START gated by selection |
| 05_name.png | Name entry | survivor card + validated text field (white parchment field, placeholder visible) |
| 06_story.png | Story intro | verbatim plane-crash copy; THE PLANE CRASH banner; YES! → lessons |
| 07_lessons.png | Mini lessons (page 1) | BEGIN intro page; dots progress; NEXT/START chain; DOCX copy |
| 08_world.png | 3D crash site | diorama unchanged; points chip; YOUR JOURNEY panel |
| 09_play.png | PLAY question | DOCX S1 L1 verbatim; 10 s TimerRing; A/B/C; unlimited retry |
| 10_how_to.png | HOW TO PLAY | 7 client steps as journal; Back → Home |
| 11_badges.png | MY BADGES | 0/5 medallion; 5 locked badges with conditions (Rookie Helper auto-check) |
| 12_progress.png | MY PROGRESS | 2-column; figure bars (honest 0/30); live summary stats |
| 13_bag.png | EXPLORER BAG | ADVENTURE TOOLS + LANGUAGE CARDS + JOURNEY ITEMS sections; Collected/Next/Locked |

## Caveats
- Windows captures only — Android render unverified until device session (same status as Phase 2).
- Lessons pages 2–5 (Simile/Metaphor/Personification/final) verified by flow test + code path, not by screenshot (capture shows page 1 only).
- The name-entry placeholder styling went through one revision (white field) after the first capture pass.
- All art is original PoC quality; M5/M6 replace with production art.
