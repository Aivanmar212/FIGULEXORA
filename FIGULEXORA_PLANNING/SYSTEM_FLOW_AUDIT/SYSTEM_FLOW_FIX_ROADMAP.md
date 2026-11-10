# SYSTEM FLOW FIX ROADMAP — FIGULEXORA

**Date:** 2026-11-08 | **Status:** PROPOSAL ONLY — **do not implement without explicit approval.**
**Goal:** Make FIGULEXORA follow the approved client system flow while preserving all working functionality. Every fix is sequenced to minimize regression risk.

**Classification key:** `PASS` = keep as-is · `PARTIAL` = fix forward · `FAIL` = fix required · `UNVERIFIED` = verify before changing.

---

## 1. Priority order (P0 → P2)

### P0 (learner-impact, ship-blockers)

| ID | Finding | Classification | Risk if unaddressed |
|---|---|---|---|
| F1 | MiniLesson fast path force-marks LEARN+EXPLORE (skips session content) | FAIL | Teachers unable to guarantee lesson/activity experience; save state lies about progress. |
| F2 | Utility Back buttons always → Home; Mastery→Learn/Explore → Hub | FAIL | Lost context, dead-end feel, support tickets ("where did my map go?"). |
| F3 | SessionEnd omits milestone text; Metaphor bridge missing | FAIL | Emotional payoff missing; learner doesn't see "next mission" framing from Images 5–6. |
| F4 | Group player naming unreachable (placeholders) | FAIL | Group mode unusable for named scoring/leaderboard. |
| F5 | Survivor path skips 6-page intro (`intro_seen` set early) | FAIL | Fresh learners miss Simile/Metaphor/Personification definitions before first mission. |

### P1

| ID | Finding | Classification |
|---|---|---|
| F6 | Settings save but don't render (Font/Theme); no Music toggle; no Push | FAIL (effect) |
| F7 | Play Leave → WorldMap asymmetry | PARTIAL |
| F8 | `has_profile` ("Explorer") heuristic; `ending_seen` button unreachable; rookie farming via replays | PARTIAL |
| F9 | Progress omits Mastery % + answer buckets; no Heart Jar | PARTIAL |
| F10 | WorldMap HowTo = toast vs scene | FAIL |

### P2

| ID | Finding | Classification |
|---|---|---|
| F11 | Orphan `world.tscn` | PARTIAL |
| F12 | Y2K visual parity vs parchment/wood | PARTIAL |
| F13 | Copy/maintenance (`RIVER HOME`, `CARD_FIGURES` hardcode) | PARTIAL / UNVERIFIED |
| F14 | Home brand NinePatch uses background texture | PARTIAL |

### UNVERIFIED — verify before fixing

| ID | Item | How to verify |
|---|---|---|
| U1 | 95-question Playthrough (prior 155/155) | Run `tools/flow_test/m3_test/m4_test/nav*` headless; record output. |
| U2 | DOCX binary row diff (prompts, explanations, hints) | LibreOffice/WPS export to text, diff against `data/questions/*.json` + `sessions.json`. |
| U3 | Android: touch, safe-area, resize, background-resume, install | Device pilot per `FIGULEXORA_v1.0.0_PILOT_INSTALLATION_AND_TESTING_GUIDE.md`. |
| U4 | Push ("Push ON/OFF" in reference) | Confirm with client: required feature or mockup-only? Search code for `Notification` / OS push stubs (none found). |

---

## 2. Proposed implementation sequence (regression-minimizing)

### Phase 0 — Baseline & guardrails (no behavior change)
1. Commit/backup current `D:\FIGURIXORA` state (outside the workspace, since workspace is not a git repo — record hash manifest of `scenes/`, `scripts/`, `data/`).
2. Re-run headless harnesses: `tools/flow_test.tscn -- --flow-test`, `tools/m3_test.tscn -- --m3-test`, `tools/m4_test.tscn -- --m4-test`, `tools/nav_flow_test.tscn`, `tools/nav_stabilization_test.tscn`. Record pass/fail + wall time.
3. Fresh-profile GUI replay: `tools/qa_fresh_flow.tscn -- --qa-fresh-profile --qa-fresh-reset --qa-fresh-flow`, screenshot Splash→Home→Survivor→WorldMap→MissionMap→Hub→Learn→Explore→Simulate→Play→SessionEnd→Mastery→Finale→Home.
4. **Gate:** If baseline is not fully green, stop and triage before fixing (distinguish pre-existing failures from regressions).

### Phase 1 — Return-aware navigation (F2, F7, F10) — smallest isolated change
1. Add a single helper: `Flow.return_scene` honored by `FigulexoraScreen` Back buttons (fallback = current hardcoded destination for safety).
2. Callers set `Flow.return_scene` before `change_scene(utility)`:
   - Home → utility: `home`
   - WorldMap → utility: `world_map`
   - SessionHub → utility: `session_hub`
   - Mastery → Learn/Explore: `mastery`
   - Play Leave: `session_hub` (was `world_map`)
   - WorldMap HowTo: open `how_to` scene (was toast)
3. Leave all other routing untouched.
4. **Regression check:** Nav harnesses + manual Back matrix (every screen × Back). Verify no caller forgets to set return (fallback covers it).
5. **Risk:** Low. Only `change_scene` arguments change; no save/state logic.

### Phase 2 — Gate unification (F1, F5) — core flow correction
1. **Remove force-marks** in `MiniLessonScreen._start_gameplay()` (`mark_learned`/`mark_explored`).
2. **Re-route WorldMap markers:** `figure → mission_map` (instead of `story_intro → mini_lesson → play`). Keep `*_intro` story bridges only as informational (optional `story_intro` → `mission_map`), never as Play shortcut.
3. **Keep MiniLesson as an optional helper** (reachable from WorldMap via a separate "Mini Lesson" entry if client wants it), but its NEXT goes to `session_hub` (not `play`), respecting the gate.
4. **Fix intro flags:** `Survivor → story_intro(plane_crash)` must **not** set `intro_seen`; it sets only `crash_story_seen` (or nothing). Lessons becomes the sole setter of `intro_seen`. WorldMap gate (`!intro_seen → Lessons`) then works for both entry paths.
5. Deprecate duplicate `plane_crash` in `StoryIntroScreen` (keep `StoryScreen` as the canonical crash narrative when arriving from Crash Site; keep `StoryIntro` for post-mission bridges only).
6. **Regression check:** `m4_test` (95 through Play via Hub path), `flow_test` (crash/mission routing), fresh-profile replay in both modes (Solo fast vs Group). Verify LEARN/EXPLORE are now visited.
7. **Risk:** Medium (touches entry routing). Mitigated by Phase 1 baseline + nav harness + no save-schema change. `Flow.entry_level` and `Progress` untouched.

### Phase 3 — Session endings (F3) — content surfacing, no logic change
1. Render `sessions.json ending.title/lines/next_label` in `SessionEndScreen` (above the stats; keep stats for teacher/record use).
2. Add metaphor bridge: in `SessionEnd._on_next()`, if `figure=="metaphor" && mission_complete("metaphor")` → `story_intro_id="car_breakdown"`, next=`world_map` (mirrors image "Amazing work ... PERSONIFICATION" framing; adjust copy to match DOCX).
3. Verify Simile→River and Personification→Map bridges match reference wording.
4. **Regression check:** Endings fire once (`ending_seen`), route correctly for sessions 3/6/9/10. No scoring change.
5. **Risk:** Low.

### Phase 4 — Identity (F4, F5, D6) — naming & profile
1. Insert `NameScreen` into Survivor flow: Survivor START → `name.tscn` (solo: single name → Story/Lessons per `intro_seen`; group: sequential naming → same). Remove placeholder generation from Survivor.
2. Fix `has_profile()`: use explicit flag (e.g., `profile.has_profile` bool) set by Name screen, instead of `name != "Explorer"` heuristic. Migrate existing saves: if name present and (cleared>0 OR `intro_seen`), treat as has-profile (no player data loss).
3. **Regression check:** Solo fresh, Solo returning (name preserved), Group 2–4 (each named), Solo with literal name "Explorer" (no re-prompt loop).
4. **Risk:** Medium-low. Save migration is additive (new key with default derived from old heuristic).

### Phase 5 — Settings & Progress (F6, F8, F9) — effect wiring + surfacing
1. Wire `font_step` (0/1/2) to `ThemeBootstrap` default size + `UIKit` scale factor (e.g., ×0.9/×1.0/×1.15) and `hot_style` to accent swap (Default = parchment/wood, Colored = saturated sky/jungle/orange). No data change.
2. Add Music toggle (mirrors `music_on` + `apply_audio_settings`) and keep Volume driving both `sfx_vol`/`music_vol` (as today) or split into two sliders if client confirms. Push: **do not implement** until client confirms requirement (U4) — mark as future.
3. Surface on Progress screen: Mastery % row + answer-scale buckets (`Progress.answer_record` first/second/third/unresolved).
4. Clarify rookie badge: either count only first-clear correct answers **or** document replay-farming as intended. (Recommend: first-clear only; change `badge_rookie` to use `first_try` clears if client agrees.)
5. Remove dead `ending_seen` check from `ViewEndingButton` or invert to `!session_complete` guard (after product confirm).
6. **Regression check:** Settings persist + apply on restart; Progress numbers match SaveService aggregates.
7. **Risk:** Low-medium (UI theming must be snapshot-tested).

### Phase 6 — Cleanup & sign-off (F11–F14, U1–U4)
1. Archive (not delete, for traceability) `scenes/world/world.tscn` PoC or rewire it as WorldMap background if product wants orbit camera.
2. Fix copy (`RIVER HUNT`), extract `CARD_FIGURES` from data or document DOCX source, restore Home brand art (remove `bg_home.svg` NinePatch hack).
3. P7 visual diff: every PDF p7 mockup state mapped to a screen/state (prior `CLIENT_FLOW_COMPARISON.md` action).
4. Docx diff (U2) for question text fidelity; Android device pilot (U3); Push decision (U4).
5. Final headless full pass + fresh-profile replay + pilot APK rebuild + install guide update.

---

## 3. Test plan per phase

| Phase | Headless | GUI (fresh profile) | Device (pilot) |
|---|---|---|---|
| 0 | `flow/m3/m4/nav*` | Full replay + screenshots | N/A |
| 1 | Nav harnesses | Back matrix (25 screens) | N/A |
| 2 | `flow/m4` + gate checks | Hub vs fast path, both modes | N/A until Phase 6 |
| 3 | Session-end checks | Sessions 3/6/9/10 endings | N/A |
| 4 | Save-schema checks | Solo/Group naming, "Explorer" edge | N/A |
| 5 | Settings persistence | Font/Theme visual + restart | N/A |
| 6 | Full suite | P7 diff | Full pilot checklist per `INSTALLATION_AND_TESTING_GUIDE.md` |

No phase introduces external APIs, rewrites files wholesale, or resets saves.

---

## 4. Approval gates

- **Gate 1 (now):** Approve this audit + roadmap. No code changes until approved.
- **Gate 2 (after Phase 0):** Approve baseline test results + return-navigation design (`Flow.return_scene` fallback).
- **Gate 3 (after Phase 2):** Approve gate-unification routing (MiniLesson role, intro-flag rule) — hardest product decision.
- **Gate 4 (after Phase 4):** Approve identity migration (new profile flag) + `has_profile` fix.
- **Gate 5 (pre-pilot):** Approve Phase 6 visual/docx/device evidence + pilot APK rebuild.

**Explicit non-goals:** No redesign of screens, no gameplay mechanic changes, no content rewrites, no save wipes. DOCX-binary content changes (if any) require separate, versioned data release with `question_id` stability review.
