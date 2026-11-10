# FIGULEXORA — Client Flow (PDF) vs Current Development

**Sources**
- **Client**: `Blue Yellow Y2K Project Presentation.pdf` (8 pages). Rendered refs: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/pdf_pages/page_01-08.png`, contact sheet `.../contact_sheets/client_uiux_flow_p1-7_contact_sheet.png`.
- **Implemented**: Godot 4.7 scenes/scripts in this repo. Fresh app shots: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/client_visual_production/` (24). Comparison sheet: `.../contact_sheets/client_pdf_vs_app_flow_comparison.png`.

**Legend**: `Aligned` = present and matches intent; `Expanded` = present with extra behavior/structure; `Verify` = needs visual/copy check against PDF (p7 is visual-only); `Drift` = contract/test mismatch noted.

## Screen / Flow Checklist

| PDF ref | Client expectation (from labels/structure) | Implemented scene/script | Status | Action / notes |
|---|---|---|---|---|
| P1 | FIGULEXORA cover/title / entry | `scenes/splash/splash.tscn` (`splash_screen.gd`), main scene in `project.godot` | Aligned | Verify Y2K blue/yellow styling vs `page_01.png`. |
| P2 | Home + Settings + **SOLO / GROUP** | `scenes/home/home.tscn` (`home_screen.gd`): `SoloButton`, `GroupButton`, `SettingsButton`, continue flow; `Flow.play_mode`, `SaveService` identity/mode | Aligned | Verify layout/CTA art vs `page_02.png`. |
| P2/P3 | Character/survivor selection (onboarding for modes) | `scenes/survivor/survivor.tscn`, `scenes/name/name.tscn`, `scripts/data/game_data.gd`, `data/characters.json` (8 cards per `flow_test`) | Aligned / Implied | Visual check vs PDF mockups. |
| P3 | **How to Play, My Badges, My Progress, Explorer Bag** | Home bottom bar + `scenes/how_to`, `badges`, `progress`, `bag`; also world-map/hub shortcuts. `Content.how_to_steps()`, `GameData`/`SaveService`/`Progress` | Aligned | Verify utility screen UI/copy vs `page_03.png`. |
| P3/P2 | Settings | `scenes/settings/settings.tscn` (`settings_screen.gd`), `SaveService` settings + audio apply | Aligned | Check available options vs client mockup. |
| P4 | **MINI LESSON** | `scenes/lessons/lessons.tscn`, `scenes/learn/learn.tscn`, `scenes/learn/mini_lesson.tscn`; session `learn` data in `Content/sessions.json`; LEARN/EXPLORE gate before PLAY | Expanded | Confirm page/step count, copy, visuals vs `page_04.png`. |
| P5–P6 | **MAIN GAME** | `scenes/play/play.tscn` (`play_screen.gd`) + `ui/question_card.gd`, timer/hearts/feedback/attempts; `Content` question types (`mcq/typed/typed2/arrange`); session/mission/world flow; M4 validates 95 items through PLAY | Expanded | Verify gameplay UI states vs `page_05-06.png` (question card, timer, choices, feedback, rewards). |
| P7 | Visual-only UI/flow frames | Cross-cutting: play states, `session_end`, mastery, story/crash, explore/simulate, finale (`scenes/session_end`, `mastery`, `story*`, `explore`, `simulate`, `finale`) | Verify | **No extractable text in PDF** — manual visual diff against `page_07.png` required. |
| Narrative (expanded) | Crash site / mission progression / mastery / home | `scenes/world_map`, `mission_map`, `session_hub`, `story/story.tscn`, `story/story_intro.tscn`; `Flow` + `Progress` lock chain (Simile→Metaphor→Personification→Mastery→Home); story intros in `Content.story_intro()` | Expanded | Ensure crash story/mission order matches client narrative; map crash now routes to `story/story.tscn` (YES→SIMILE mission). |
| P8 | Existing Application RRL | N/A (presentation reference) | N/A | Text extracted in prior scan; not an app screen. |

## Automated Validation Snapshot
- `tools/flow_test.tscn -- --flow-test`: **34/0 pass** (core corrected flow).
- `tools/m3_test.tscn -- --m3-test`: **146/0 pass**.
- `tools/m4_test.tscn -- --m4-test`: **155/0 pass** (95 questions through PLAY).
- `tools/nav_flow_test.tscn -- --nav-flow-test` / `nav_stabilization_test.tscn -- --nav-stabilization-test`: updated to accept `LandmarkCrash` (current world-map node) and current mission-path routing; rerun after changes to confirm.
- `tools/qa_fresh_flow.tscn` (visible GUI, `--qa-fresh-profile --qa-fresh-reset --qa-fresh-flow`): use for fresh-player GUI validation/screenshots.

## Key Risks / Follow-ups
1. **Visual parity**: compare `client_pdf_vs_app_flow_comparison.png` + `page_01-07.png` against `client_visual_production` screenshots for styling/layout/copy.
2. **P7 confirmation**: identify every mockup state on page 7 and map to an implemented screen/state.
3. **Nav harness contracts**: keep nav tests aligned with intended crash/mission routing; `tools/shot_runner.gd` `set_mode` issue fixed to use `SaveService.set_identity/clear_group`.
4. **Dev tooling safety**: `tools/save_probe.gd` resets testing state on the active save profile — use only with isolated QA profile/intent.

*Generated from codebase scan + PDF text/structure extraction + test runs on 2026-11-08.*
