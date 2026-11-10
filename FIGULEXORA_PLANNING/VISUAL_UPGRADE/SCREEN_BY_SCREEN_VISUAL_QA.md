# SCREEN_BY_SCREEN_VISUAL_QA

**Date:** 2026-11-08  
**Captures:** GUI `Godot_v4.7.2-stable_win64.exe`, QA-isolated, `err=0` — `VISUAL_UPGRADE/screenshots/ui_modernization/` (21 representative PNGs).  
**Method:** Visual parity **not pixel-verified** against PDF/raster baselines by agent. QA below = implementation/capture presence + automated regression evidence + **manual review required** for final visual sign-off.

| Screen | Screenshot | Design-system/changes | Automated evidence | Visual QA status | Notes / manual checks |
|---|---|---|---|---|---|
| Splash | `01_splash_modern.png` | Modernized: branding, hero, animation, tap/Continue/auto-advance → Welcome; Y2K accents | App loads; routing not in 5 suites (no break) | **Captured, manual review** | Verify animation smoothness on device; PDF p1 branding alignment. |
| Welcome / Intro (new) | `02_welcome_new.png`, `03_welcome_returning.png` | New screen: Welcome Explorer, FIGULEXORA/tagline, Start/Continue (when save) | Logic uses SaveService/Progress; 512/0 unaffected | **Captured, manual review** | Confirm continue/start routing for real save states; text contrast/readability. |
| Main Home | `04_home.png` | SOLO/GROUP/Continue/utility/settings preserved; UIKit polish global | nav_stab/m4/flow paths exercise home/navigation contracts | **Captured, manual review** | Touch target comfort on Android; SOLO/GROUP/Continue behavior. |
| Solo/Group selection | (via Home/Survivor flow) | Mechanics preserved | nav_stab group/name flows pass | **Partial (home captured)** | Capture explicit group-setup state on device if needed. |
| Character selection (Survivor) | `05_character_selection.png` | Structure preserved; UIKit benefit | Existing flows/tests stable | **Captured, manual review** | Selection states, safe areas, artwork alignment. |
| Player naming | `06_player_naming.png` | Flow/contracts preserved | nav_stab name/identity flows pass | **Captured, manual review** | Keyboard overlap on Android (critical). |
| How to Play | `07_how_to_play.png` | DOCX/PDF-aligned content preserved; UIKit benefit | m4/content checks; manual content sign-off prior | **Captured, manual review** | 7 steps + tagline readability/scroll. |
| Settings | `08_settings.png` | Functionality preserved (local states) | Existing behavior stable | **Captured, manual review** | Toggle/touch behavior on device. |
| World Map | `12_world_map.png` | Crash modal overlay preserved; 3D/UI preserved | nav_flow/nav_stab world-map routing 512/0 includes | **Captured, manual review** | 3D performance, marker touch targets, modal over map on Android. |
| Adventure/Mission maps | `13_mission_map_simile.png`, `14_mission_map_metaphor.png` | Progression/routing preserved; UIKit benefit | nav/m3/m4 progression checks pass | **Captured, manual review** | Personification map not separately captured in this set; add if needed. |
| Session Hub | `15_session_hub.png` | Gates/flow preserved | m3/nav tests cover hub/session flow | **Captured, manual review** | LEARN/EXPLORE/SIMULATE/PLAY gating clarity. |
| LEARN | `16_learn.png` | Content preserved | m3/session flow | **Captured, manual review** | Text readability, scroll, audio. |
| EXPLORE | (not in this 21-set) | Gameplay preserved | m3 covers explore interactions in logic/tests as applicable | **Not captured this pass** | Capture representative hotspot/sort/match states. |
| SIMULATE | `17_simulate.png` | 5 random questions, untimed/no points/progress (DOCX P0) preserved | m4 simulate tests pass | **Captured, manual review** | Confirm UI communicates untimed/practice. |
| PLAY | `18_play.png` | Unlimited retries, hint, hearts non-blocking, scoring rules preserved | m3/m4/play-through tests pass (95 items in m4) | **Captured, manual review** | Feedback, timer, typed/arrange inputs, keyboard on Android. |
| Mission completion / Session End | (modal state captured) `19_transition_modal.png` | Figure-complete transition modal overlay; stats/ending preserved | m4 endings + nav_stab T1–T14 pass | **Captured, manual review** | Non-figure-complete session ends not separately captured; verify routing. |
| Adventure transition modals | `19_transition_modal.png` + `SYSTEM_FLOW_AUDIT/screenshots/adventure_transition_modals/*` | Reusable modal, dim block, approved text, confirm/no-premature-open | 512/0 including modal assertions | **Captured, manual review** | Compare composition to PDF; check long text scrolling. |
| Mastery | `20_mastery.png` | Challenge/progression preserved; completion modal on genuine complete | m3/m4/nav mastery paths pass | **Captured, manual review** | 5 items, 10s rules preserved; end-state modal. |
| Finale | `21_finale.png` | Two-stage completion preserved; badge/story semantics preserved | m4/finale reachability context; nav_stab guards | **Captured, manual review** | Stage 2 + HOME/FINISH behavior on device. |
| Explorer Bag | `11_explorer_bag.png` | Data preserved | Tests stable | **Captured, manual review** | Inventory/progress display accuracy. |
| Badges | `09_my_badges.png` | Earned state preserved | Tests stable | **Captured, manual review** | Badge art/state. |
| My Progress | `10_my_progress.png` | Stats/progression preserved | Tests stable | **Captured, manual review** | Numbers match save state. |

## Confirmed mismatches / limitations (honest)
- **PDF pixel-perfect compliance not confirmed** (agent cannot inspect rasters/PDF). All visual parity requires human comparison.
- **Not all interaction substates captured** (e.g., EXPLORE modes, wrong/correct feedback overlays, group turn UI, every lesson page in new style, keyboard-open states). Automated tests cover much behavior; targeted manual captures recommended.
- **Desktop render only.** Android may differ in fonts, safe areas, performance, IME overlap, touch feel.
- **Portrait mode:** not implemented; 1920×1080 landscape baseline. 

## Navigation/behavior spot-check (automated)
- Intro/lesson gates, crash modal, mission/session routing, completion transitions, save/resume states, group/solo identity: covered by **512/0** regression (see `ADVENTURE_MODAL_REGRESSION_REPORT.md` and full suite outputs). Device-level manual confirmation still required.