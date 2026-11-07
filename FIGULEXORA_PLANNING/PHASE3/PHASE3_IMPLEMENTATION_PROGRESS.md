# PHASE 3 — IMPLEMENTATION PROGRESS (MILESTONE TRACKER)

**Rule:** a milestone is complete only when its deliverables exist AND are verified. A "complete" milestone still carries explicit honesty about what was *not* verified (especially Android device testing).

| Milestone | Scope | Status |
|-----------|-------|--------|
| M1 — Client alignment (traceability, audit, manifest, navigation, design system, credits, plan) | reports only | ✅ deliverables written; pending user review |
| M2 — Core experience (splash, intro, home, survivor selection (8), story, navigation, settings) | code + reports | ✅ implemented + 25/25 flow checks + 13 screenshots; **Android device pending** |
| M3 — World & missions (world map, mission maps, session hub, LEARN/EXPLORE/SIMULATE/PLAY, mastery, finale) | code + reports | ✅ implemented + 146/146 M3 checks + 25/25 M2 flow checks (regression) + 16 screenshots; **Android device pending** |
| M4 — Educational/gameplay hardening (all endings, group pass-and-play verification, duplicate-reward tests, edge cases) | after M3 | ◻ not started (M3 already implements the core; M4 hardens/extends) |
| M5 — Supporting screens polish / remaining client gaps | after M4 | ◻ not started |
| M6 — Audio & polish (music, ambience, animation, transitions) | after M5 | ◻ architecture present; production music/polish not started |
| M7 — Full QA (validation, navigation/save tests, Android perf, APK) | after M6 | ◻ not started — **device validation reserved for the final pilot build** |

## M1 deliverables checklist
- [x] Paths resolved & verified
- [x] Phase-2 baseline backed up: `build/backup_phase2_baseline_20261107/`
- [x] Traceability, UI audit, content manifest, navigation flow, design system, asset credits, progress/test/issues/next steps

## M2 deliverables checklist
- [x] Git installed; repo initialized; baseline + M2 commits
- [x] 13 scenes/screens, 8 original survivor portraits, original explorer art, 10 synthesized SFX, AudioManager + buses
- [x] Flow test 25/25 PASS; headless boot clean; 13 screenshots
- [x] v0.2.0 M2 APK delivered (device-tested by user earlier; no further device sessions before final pilot build)

## M3 deliverables checklist (this milestone)
- [x] DOCX content ported read-only: `data/sessions.json` + 95 questions (`data/questions/simile|metaphor|personification|mastery.json`)
- [x] `Content` autoload — load/validate/normalize, answer checking (mcq/typed/typed2/arrange), `display_tiles()`, timers/points
- [x] `SaveService` schema v2 — atomic saves, one-time v1 backup, per-question state, session learn/explore/simulate/ending_seen, badges, group `earned[]`, duplicate-award guards, `story_complete` = finale finished / `intro_seen` = briefing finished
- [x] `Flow` nav state + `Progress` lock-chain helper
- [x] Real journey screens: world map, mission map (3×10 bands + mastery), session hub, LEARN, EXPLORE (6 modes), SIMULATE, PLAY, session ending, Mastery cockpit, finale
- [x] `QuestionCard` (mcq/typed/typed2/arrange) with retry-safe reset
- [x] PLAY gated behind LEARN + EXPLORE (Mastery exempt); unlimited retries/no hearts; first-try scoring; SIMULATE untimed/no mission progress; endings fire once (`ending_seen`)
- [x] Group pass-and-play core: 2–4 named players, individual scores, per-player `earned[]` (no farming); shared-lives rule **not implemented** (kept unresolved per decision)
- [x] Crash-site/world briefing rewired to the real map; Home CONTINUE resume; Progress/Badges/Bag/Settings read live save
- [x] Automated M3 harness: **146 checks, 0 failed** (exit 0) — content DB, answer checking, tile shuffle/solvability, timers, save/duplicate awards, group scoring, lock chain, every screen load, LEARN completion, all 10 EXPLORE modes, SIMULATE no-points, full 10-question PLAY run through the real `QuestionCard`, ending-once, mastery + finale, gameplay edge cases
- [x] M2 regression: `tools/flow_test.gd` **25 checks, 0 failed** (harness made scene-swap safe like M3)
- [x] 16 windowed screenshots captured (`FIGULEXORA_PLANNING/PHASE3/screenshots/m3/`)
- [x] Headless import/boot clean (benign build-tools SDK notice only)

## M3 verification status (honest)
- **Implemented:** yes (M3 scope above).
- **Automated-tested:** yes — 146/146 M3, 25/25 M2 regression, headless; run via Godot console.
- **Windows-tested (engine output):** yes — windowed captures rendered (Vulkan Forward Mobile, Intel UHD). I cannot visually review pixels in this environment; captures are saved for human review.
- **Android-built:** not rebuilt in this M3 session (v0.2.0 M2 APK remains the latest artifact).
- **Android-device-tested:** **no / not in this session** — explicitly deferred to the final pilot build.
- **Unverified:** on-device rendering/perf/input/safe-area, font rendering with bundled Fredoka on device, 3D diorama perf on low-end phones, full manual playthrough on touch.

## Key M3 decisions implemented
- PLAY gate: LEARN + EXPLORE required per figure session; Mastery exempt.
- `story_complete` = finale finished; lessons set `intro_seen`; world map lock chain simile → metaphor → personification → mastery → home.
- Group: progress shared, each player earns a cleared question once (`earned[]`); solo awards require a genuine first clear (and no recorded wrong attempts).
- Mastery arrange tile scatter is presentation-only (`display_tiles()`); stored source tiles/answers preserved. Mastery L4 label follows DOCX content (personification) — documented.
- Arrange answers validated solvable at load/runtime harness (permutation check).

## Next (M4 → M6 → M7)
1. M4: harden all session endings/group flows/duplicate-reward edge cases; extend automated coverage to every session ending path.
2. M6: original/licensed music + ambience + polish, persistent mix (architecture already present).
3. M7: full QA matrix + pilot APK (v0.3.x+), release notes, on-device validation — the **only** planned device session before pilot.
