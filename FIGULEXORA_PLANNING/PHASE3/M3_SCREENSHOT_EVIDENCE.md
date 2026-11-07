# M3 — Screenshot Evidence

**Date:** 2026-11-08  
**Output folder:** `FIGULEXORA_PLANNING/PHASE3/screenshots/m3/` (16 PNGs, all saved with `err=0`)  
**Method:** windowed Godot 4.7.2 process, `--path D:\FIGURIXORA --resolution 1600x900 res://tools/shot_runner.tscn -- --capture-m3` (Vulkan, Forward Mobile, Intel UHD Graphics, Windows). Dev-only runner; inert without the flag. **Engine output, not mockups.**

> Honesty: captures were generated successfully, but I cannot visually review pixel content in this environment. Treat these as automated evidence pending human/QA review, and **not** as Android/device proof.

| # | File | Scene | Save/setup state | Proves (intended) |
|---|------|-------|------------------|-------------------|
| 01 | `01_world_map.png` | World map | `early` (intro seen, 6 simile cleared) | Real journey map with region nodes/lock presentation |
| 02 | `02_mission_map.png` | Mission map (Simile) | `early`, session 1 | 10-node mission map / banded session structure |
| 03 | `03_session_hub.png` | Session hub | `early`, session 1 | LEARN/EXPLORE/SIMULATE/PLAY stage hub |
| 04 | `04_learn.png` | LEARN | `early`, session 1 | Paged lesson/teaching screen |
| 05 | `05_explore_hotspot.png` | EXPLORE (hotspot) | `early`, session 1 | Interactive explore mode (jungle hotspot) |
| 06 | `06_simulate.png` | SIMULATE | `early`, session 1 | Untimed practice flow |
| 07 | `07_play.png` | PLAY | `play_ready`, session 1 (LEARN+EXPLORE marked) | Timed challenge/question card UI |
| 08 | `08_session_end.png` | Session ending | `session_done`, session 1 (10/10 cleared) | Ending screen fires with session copy/hand-off |
| 09 | `09_explore_sort.png` | EXPLORE (sort) | `mastery_ready`, session 10 | Mastery/sort explore mode coverage |
| 10 | `10_mastery.png` | Mastery cockpit | `mastery_ready` (2/5 pieces) | 5-piece Mastery cockpit state |
| 11 | `11_finale.png` | Finale (stage 1) | `finale_ready` (95/95 equivalent cleared) | Finale screen / completion flow |
| 12 | `12_home_continue.png` | Home | `mid` (partial progress) | CONTINUE/resume presence on Home |
| 13 | `13_progress.png` | Progress | `mid` | Live ledgers, session bands, answer record |
| 14 | `14_badges.png` | Badges | `mid` | Live badge states |
| 15 | `15_bag.png` | Bag | `mid` | Live derived item statuses |
| 16 | `16_settings.png` | Settings | `mid` | Settings incl. live EDT category levels |

## Notes / limitations
- **Windows engine captures only.** Android rendering, touch targets, safe areas, and performance are **unverified** (device validation deferred to final pilot build).
- Setups are synthetic (scripted `SaveService` states) to show representative states; they are not a substitute for a manual end-to-end playthrough.
- The runner swaps scenes rapidly and may not show mid-animation/feedback states; gameplay correctness for those paths is covered by the automated harness instead.
- No capture of group pass-and-play UI state or every session ending variant in this pass (core behavior automated; full ending matrix is M4 hardening work).
