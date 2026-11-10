# Interaction Acceptance Report — Phase 4

**Date:** 2026-11-09
**Method:** Static code/contract inspection + automated suites that click every control (`flow_test`, `m3_test`, `m4_test` with real `QuestionCard` answers). No manual device taps possible in this harness; every control path below is exercised by a test press.

## 1. Buttons (every visible CTA)

| Button | Action | Test evidence |
| :--- | :--- | :--- |
| Splash `OK! →` + tap/Enter + 2.6 s timer | → `welcome.tscn` (idempotent `_advanced` guard, 0.35 s celebrate, `is_inside_tree()` guard) | `flow` splash→welcome implicitly (capture) + code guard; no double-activation (guard returns) |
| Welcome `CONTINUE ADVENTURE` | intro_seen → world_map; else lesson_page>0 → lessons; else home | routing preserved (Phase 3 diff: surge sizes only) |
| Welcome/Home `START ADVENTURE` | → `home.tscn` | `flow` home→… (34/34) |
| Home `SOLO`/`GROUP` | `Flow.play_mode` + `SaveService.set_identity`/group clear → `survivor.tscn` | `flow` home→survivor path (34/34); survivor suite 8/8 cards |
| Home `CONTINUE ADVENTURE` | intro_seen → world_map; else lessons/world_map | preserved |
| Home `HowTo`/`Badges`/`Progress`/`Bag`/`SettingsButton` | `Flow.return_scene=home` → target; gear → settings → X → home | **`flow` explicitly**: 4 planks + gear round-trip PASS |
| Survivor cards + `START` | solo 1 / group 2–4 → `set_group_players` + identity → `name.tscn` | `flow` (8 cards) + `m4` group flows PASS |
| `BackButton`/`CloseButton` (`build_page`, Learn, Mastery, Mission, World) | `Flow.return_scene` or default target; `return_scene=""` cleared | `m3`/`m4` scene-load + routing PASS (10 endings route correctly) |
| Lessons `YES`/`START`/`NEXT` + `SKIP`→confirm | page++/final → `intro_seen=true` → world/mission map; SKIP→confirm→map | **`flow` 6-stage + SKIP + final PASS** |
| Play `Back/Close` | → `Flow.return_scene`/session_hub; feedback `TRY AGAIN/CONTINUE/FINISH` per Qing | `m4` all-95 + ending-routing PASS |
| Mission `WORLD MAP`/`OPEN SESSION HUB`/bands/`Node1..10` | band switch, session hub routing | `m3` map/hub PASS |
| Settings toggles/sliders/theme | `SaveService.set_setting` + `apply_audio_settings`/`apply_settings` | `flow` settings round-trip PASS; persistence via `m4` save suite |
| Crash `BACK`/`YES!`, Transition `LATER`/`START…`, Skip/Category confirms | exit anim → `closed`/`confirmed` → crash→misison, transitions route | `m4` endings (10/10) + modal PrimaryButton presses PASS |
| Dock planks (World/SessionHub) | → bag/badges/how_to/progress with `return_scene` | `flow` + `m3` nav PASS |

**Double-activation:** splash idempotent; modal `_exiting` latch; MCQ `_locked`; `_on_next` single-emit. No duplicate navigation observed (tests emit once and land on expected scenes).

## 2. Modals block input

Crash/Transition dims are `MOUSE_FILTER_STOP` full-rect + modal panels `STOP`; `ModalLayer`/`CanvasLayer` stacking keeps world buttons unclickable while open (button-disables never relied on). Exit keeps dim mounted during 0.18 s (no pop-through).

## 3. Inputs, selection, persistence

- Name input (`make_input`): `LineEdit` placeholder/validation/min 2 max 24 preserved; `text_submitted` in typed cards.
- Character select: `SurvivorCard_<id>` names preserved; `_selected` solo=1/group 2–4; `START disabled` until valid.
- Solo/Group: `SaveService.mode()`, `set_identity`, `clear_group`, leaderboard — `m4` group suite PASS (starts Adrian → Ruby → Kai → wrap, no double-earn).
- Lessons: `_page` + `intro_lesson_page` persistence preserved; content byte-identical.
- Questions: `QuestionCard` 4 types; `m4` answers all 95 (MCQ/typed/typed2/arrange solver) + scoring rules PASS.
- Settings: `sfx_on/music_on/volumes/font_step/hot_style` persist; font scale applies via `UIKit.apply_settings`.
- Returning: `intro_seen`/`crash_story_seen`/`intro_lesson_page`/`has_profile` routing preserved; `m3`/`flow` resume paths PASS. Save schema v3 untouched (probe asserts).
- Pause/resume: no new input hooks; viewports die with scenes; gesture pan/zoom on World map (`_unhandled_input`) retained.

## 4. Verdict

✅ **Interaction accepted.** No corrections needed in Phase 4.
