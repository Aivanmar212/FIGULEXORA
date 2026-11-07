# M3 — Implementation Report

**Date:** 2026-11-08 (workspace time)  
**Milestone:** M3 — World & missions / core educational system (LEARN → EXPLORE → SIMULATE → PLAY)  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2 stable, landscape 1920×1080, Mobile renderer, Android-only target)  
**Baseline preserved:** Phase-2 PoC baseline kept; v0.2.0 M2 APK untouched. No source PDF/DOCX/Phase-2 release modified.

## 1. Scope delivered
M3 implements the real FIGULEXORA journey on top of the M2 shell:

- **Content (DOCX authority, read-only):** 10 sessions + 95 PLAY questions + 5 Mastery questions ported to `data/sessions.json` and `data/questions/*.json`. `Content` autoload loads/validates and exposes lookups + answer checking.
- **Save/progress (schema v2):** atomic local save, one-time v1 backup, per-question attempts/wrong/first-try/cleared/stars/best time, session learn/explore/simulate/ending_seen, badges, group players with per-player `earned[]`, duplicate-award guards. `intro_seen` (briefing done) and `story_complete` (finale finished) are distinct.
- **Journey & navigation:** world map (lock chain simile→metaphor→personification→mastery→home), mission maps (3 figure missions × 10 nodes in 3 bands + mastery), session hub (LEARN/EXPLORE/SIMULATE/PLAY), crash-site briefing → world map, Home CONTINUE resume.
- **Learning stages:** LEARN (paged teaching, marks read), EXPLORE (6 data-driven modes, all 10 sessions covered), SIMULATE (untimed practice, no points, no mission progress), PLAY (timed challenges, first-try scoring, unlimited retries/no hearts, endings once).
- **Special stages:** Mastery cockpit (5 pieces, 10s timers, 25 pts, card figures follow DOCX content) and 2-stage finale (marks story complete, awards Journey Home Hero).
- **Supporting screens upgraded to live data:** Progress (per-figure ledgers, 10-level bands, merged first/second/third answer record), Badges (live awards), Bag (statuses derived from progress), Settings EDT category levels (live counts).

## 2. Gameplay rules implemented
| Rule | Status | Notes |
|---|---|---|
| LEARN → EXPLORE → SIMULATE → PLAY | Implemented | PLAY gated behind LEARN+EXPLORE for figure sessions; Mastery exempt. SIMULATE accessible as practice. |
| Timers | Implemented | MCQ 10s; typed/typed2/arrange 30s; all Mastery 10s (content-driven via `Content.time_limit`). |
| Unlimited retries, no hearts | Implemented | Wrong/timeout never awards points; player retries until correct. |
| First-try scoring | Implemented | Solo: genuine first clear with no recorded wrong attempts awards points. |
| No duplicate reward awarding | Implemented/automated | Cleared replay pays 0; group uses per-player `earned[]` (no farming). |
| SIMULATE untimed, no mission progress | Implemented/automated | `mark_simulated` only; no points/clears. |
| Session endings fire once | Implemented/automated | `ending_seen` guard; cleared replay does not re-fire. |
| Mission completion/endings | Implemented | Ending copy from session data; mission-complete badge banner; next session/mission hand-off. |
| Group 2–4 pass-and-play | Implemented (core) | Individual names/scores, `advance_active_player`. Shared-lives rule unresolved → **not implemented** (kept unlimited retries/no hearts). |

## 3. New/changed components (high level)
- Autoloads: `Content`, `SaveService` (v2), `AudioManager`, `ThemeBootstrap`.
- Data: `scripts/data/content.gd`, `progress.gd`, `flow.gd`, `game_data.gd`; `data/sessions.json`; `data/questions/*.json`.
- UI: `scripts/ui/ui_kit.gd`, `question_card.gd`, `figulexora_screen.gd`, `theme_bootstrap.gd`; `scripts/world/diorama.gd`.
- Screens/scenes: `world_map`, `mission_map`, `session_hub`, `learn`, `explore`, `simulate`, `play`, `session_end`, `mastery`, `finale` (+ rewired `world` crash site, `home`, `lessons`, and upgraded `progress/badges/bag/settings`).
- Harnesses: `tools/m3_test.gd/.tscn` (146 checks), `tools/flow_test.gd` made scene-swap safe (25 checks), `tools/shot_runner.gd/.tscn` extended for M3 captures.

## 4. Content integrity notes
- Questions and session/ending copy are ported from the DOCX-derived JSON (authoritative). The runtime does **not** rewrite content JSON.
- Answer checking is normalized (case/punctuation/spacing) and supports MCQ, typed alternatives, `typed2` (two things), and arrange. `display_tiles()` shuffles arrange presentation; stored source tiles/answers are preserved.
- Mastery: 5 questions, 10s each, 25 pts. Card figure labels follow actual content (L4 is personification per source) — the PDF mockup label difference is documented, not “fixed” by changing content.
- The 95-question / timer / type matrix was validated by the automated harness (counts, arrange solvability, shuffle behavior, timer rules). A separate row-by-row `content_diff` against the DOCX is still recommended for M4/M7 hardening (see known issues).

## 5. Verification
| Check | Result | Evidence |
|---|---|---|
| M3 automated harness | **146 pass / 0 fail** (exit 0) | `tools/m3_test.gd` run headless; `C:\Users\aivan\AppData\Local\Temp\opencode\m3_test.log` |
| M2 regression flow | **25 pass / 0 fail** (exit 0) | `tools/flow_test.gd` |
| Headless import/boot | clean | Godot console; benign “build tools Target SDK” notice only |
| Windowed screenshots | 16 captures saved | `FIGULEXORA_PLANNING/PHASE3/screenshots/m3/` (engine output; not visually inspected in this environment) |
| Android build | not rebuilt this session | latest artifact remains v0.2.0 M2 APK |
| Android device | **not tested** | deferred to final pilot build (explicit project decision) |

## 6. Not yet done / deferred (by design)
- M4 hardening: exhaustive per-session ending/group edge automation, full `content_diff` report, broader negative tests.
- M6: production/original music + ambience mix/polish (architecture/SFX hooks present).
- M7: pilot APK (v0.3.x+), on-device QA/perf/safe-area, full manual playthrough, release packaging.
- **Shared-lives group rule:** unresolved — intentionally not implemented.
- Private GitHub push: local commits continue; remote push remains a user auth action.

## 7. Risks / watch items
- Windows captures are engine-rendered but not human-reviewed here; layout/font/3D issues may exist on real displays/devices.
- Mobile/Android performance of 3D diorama scenes is unverified.
- `typed2`/free-text acceptance depends on normalized variants; harness covers sampled cases, not every learner phrasing.
- Harnesses quit mid-transition and emit benign leak warnings on exit — tests still report pass/fail accurately.
