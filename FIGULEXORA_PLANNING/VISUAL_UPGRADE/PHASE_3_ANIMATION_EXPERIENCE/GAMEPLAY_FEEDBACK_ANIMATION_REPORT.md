# Gameplay Feedback Animation Report — Phase 3

**Date:** 2026-11-09
**Files:** `scripts/ui/question_card.gd`, `scripts/screens/play_screen.gd`, `scripts/ui/ui_kit.gd` (discs/pills/progress)
**Evidence:** `screenshots/20_play.png` + `tools/anim_probe.gd` logger (state transitions)

## 1. Answers (`QuestionCard`)

- **Correct MCQ:** green fill (existing) + **pop** — scale 1.04 `BACK_OUT` 0.12 s → 1.0 0.14 s (pivot-centered). Validation/points/hearts unchanged; `answered` emits on the same call.
- **Wrong MCQ:** red fill + **gentle shake** — rotation ±0.03 rad 0.06 s ×3 (never scale-stretch). Same emit path; parent shows TRY AGAIN with hint.
- **Typed/Arrange:** submit/check handlers unchanged; tiles inherit candy buttons (press 0.94 + hover 1.03). No new feedback invented — correctness is the parent’s verdict.
- **Retry:** `reset_for_retry` restores styles (unchanged); tweens are finite (0.26 s max) and never strand the card.

## 2. Progress & HUD (`PlayScreen`)

- **Progress bar:** `_refresh_progress` now tweens `value` → cleared over **0.45 s** `CUBIC_OUT` (was snap). Dots rebuild instantly (cheap `PanelContainer`s) — the bar carries the motion.
- **Points chip:** pops 1.10 → 1.0 (`BACK_OUT` 0.10 + 0.16) on every `_refresh_hud` (correct/wrong both refresh hearts/points; points pop is the reward-adjacent beat).
- **Hearts chip:** text update instant (no tween — hearts are state, pop belongs to points).
- **Feedback overlay (`FeedbackOverlay`):** show/hide fade (existing); panel inherits modal scale/fade family. Buttons `TRY AGAIN`/`CONTINUE`/`FINISH` unchanged logic (unlimited retries, no game-over block preserved).

## 3. Level markers (World/Mission maps)

- World pins: hover 1.1→1.0, `next` loop 1.06 pulse 0.55 s, tap success 1.18→1.0 (all pre-existing, verified retained in `14_world_map.png` navy-rim render).
- Mission discs (`make_node_disc`): navy rims + hover/press (Phase 2 + Phase 3 press/hover latches). Pulse retained for `next`.
- Unlock/completion: pin/dot/pill recolor is instant (state) + bar tween (motion) — no misleading progression timing (bar tween 0.45 s never gates `SaveService` writes, which happen in the answer handler).

## 4. Rewards (Mastery/Finale/Session End)

- Mastery `_animate_next` shimmer retained; card pills/chips static state (no new reward animation needed).
- Session End stats + transition modal: modal pop family (see modal report); no points animation (points banked in handler).

## 5. Misleading-feedback guard

Every animation is a **reaction to a committed verdict** (correct/wrong/cleared already in `SaveService`/`Progress`). Validation, scoring (+10/+25, first-try only, duplicates 0), hearts, attempts, and unlock logic are byte-identical (`m4_test` 163/163 answers all 95 through real `QuestionCard` paths).
