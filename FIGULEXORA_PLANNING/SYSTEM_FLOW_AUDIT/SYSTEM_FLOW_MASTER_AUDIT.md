# SYSTEM FLOW MASTER AUDIT — FIGULEXORA

**Project:** FIGULEXORA — The Great Language Adventure
**Workspace:** `D:\FIGURIXORA` | **Engine:** Godot 4.7 (Mobile) | **Target:** Android / Mobile-first (landscape 1920×1080, `canvas_items/expand`)
**Date:** 2026-11-08
**Audit mode:** SYSTEM FLOW ALIGNMENT — read-only. **No project files modified, no gameplay changed, no save data touched, no external APIs added.** All findings are code-evidenced from `scenes/`, `scripts/`, `data/`, `project.godot`, and client reference images (Images 1–7).
**Companion reports:** `SCREEN_INVENTORY.md`, `BUTTON_AND_NAVIGATION_MATRIX.md`, `MAP_INTERACTION_AUDIT.md`, `GAMEPLAY_FLOW_AUDIT.md`, `STATE_AND_SAVE_AUDIT.md`, `CLIENT_REFERENCE_COMPARISON.md`, `SYSTEM_FLOW_FIX_ROADMAP.md`

---

## 1. Executive Summary

FIGULEXORA is a **structurally complete, data-driven educational game** with 25 screens, 95 PLAY questions, 10 sessions, and a functioning lock chain (Simile 30 → Metaphor 30 → Personification 30 → Mastery 5 → Home). Core gameplay (answer checking, 3-attempt retry, first-try scoring, no replay farming, badges) is correctly implemented and matches client §§II–VIII.

However, the audit finds **two parallel ways to play with contradictory gating**, **broken back navigation**, and **missing completion narrative** — all high-learner-impact issues that must be resolved before pilot sign-off:

1. **Hub-gated path (correct):** Mission Map → Session Hub → LEARN → EXPLORE → (SIMULATE) → PLAY → Session End.
2. **Fast path (bypass):** World Map → Story Intro (`*_intro`) → Mini Lesson → **PLAY directly**, after force-marking LEARN+EXPLORE without showing session content. The learner skips the graded briefing and activity. This is the single most severe finding.
3. **Back buttons lose context:** Settings/Badges/Progress/Bag/HowTo always return to Home, even when opened from World Map / Session Hub / Mastery. Mastery → Learn/Explore strands the player in Session Hub.
4. **Session endings are hollow:** The milestone congratulations copy (which exists in `sessions.json` and reference Images 5–6) is never shown; only a 4-stat table is. Metaphor completion has no story bridge at all.
5. **Group naming is orphaned:** Survivor creates placeholder `Player 1..N`; the sequential naming screen is unreachable from the shipped flow.
6. **Intro skip:** Survivor → Story Intro sets `intro_seen`, bypassing the 6-page Mini Lesson Introduction that the Crash Site path preserves.

**Verdict counts (this audit):** Core loop and data **[PASS]**; gate/back/ending/group **[FAIL]**; visual/settings polish **[PARTIAL]**; DOCX-binary diff and on-device behavior **[UNVERIFIED]** without execution.

> **STOP POINT:** No fixes implemented. Await approval on this audit + `SYSTEM_FLOW_FIX_ROADMAP.md`.

---

## 2. Declared Flow vs Actual Flow (25 stages)

| # | Stage | Entry | Expected next | Actual next | Verdict |
|---|---|---|---|---|---|
| 1 | Splash | App launch | Home | Home (has profile) / Name (new) | **[PASS]** |
| 2 | Home Hub | Splash/Finale/Back | SOLO / GROUP | Survivor / Continue | **[PASS]** (+ conditional CONTINUE) |
| 3 | Solo / Group | Home buttons | Survivor | Survivor (mode persisted) | **[PASS]** |
| 4 | Survivor | Home | Name / Story | Story Intro (plane_crash) | **[FAIL]** — group naming skipped; solo name was earlier (Splash→Name). |
| 5 | Registration / Naming | Splash (solo) / Survivor (group) | Home | Home / Lessons or WorldMap | **[FAIL]** group unreachable |
| 6 | Story / Onboarding | Survivor / WorldMap Crash | Lessons / WorldMap | StoryIntro→WorldMap OR Story→MissionMap | **[FAIL]** dual paths diverge |
| 7–9 | Simile/Metaphor/Personification Mini-Lessons | Intro Lesson OR WorldMap landmark | Play (gated) | See §3 — three layers (Lessons 6p / MiniLesson per-figure / Learn per-session) | **[PARTIAL]** content matches, entry differs |
| 10 | World Map | Intro / SessionEnd / Leave | Mission / Mastery / Finale | Same | **[PARTIAL]** landmark routing adds `*_intro` + MiniLesson bypass |
| 11 | Mission Map | WorldMap landmark | Session Hub | Session Hub | **[PASS]** |
| 12 | Session Hub | Mission Map node | LEARN / EXPLORE / SIMULATE / PLAY | Same | **[PASS]** |
| 13 | Learn | Hub | Hub (marked) | Hub | **[PASS]** |
| 14 | Explore | Hub | Hub (marked) | Hub | **[PASS]** |
| 15 | Simulate | Hub | Hub (marked) | Hub | **[PASS]** |
| 16 | Play | Hub (gated) / MiniLesson (bypass) | Session End | Session End | **[PARTIAL]** mechanics PASS, entry FAIL |
| 17 | Session Results | Play finish | Next mission / Mastery / Finale / Home | Same routes, hollow copy | **[FAIL]** copy missing; metaphor bridge missing |
| 18 | Mastery | WorldMap / MiniLesson | Play / Learn / Explore | Same | **[PARTIAL]** Briefing/Sort return broken |
| 19 | Finale | Mastery / SessionEnd / WorldMap Home | Home | Home | **[PASS]** (3 entry paths) |
| 20 | Badges | Home / WorldMap / Hub | Back | Home (always) | **[FAIL]** back context |
| 21 | Progress | Home / WorldMap / Hub | Back | Home (always) | **[FAIL]** |
| 22 | Explorer Bag | Home / WorldMap / Hub | Back | Home (always) | **[FAIL]** |
| 23 | Settings | Home / WorldMap | Back | Home (always) | **[FAIL]** |
| 24 | How to Play | Home / WorldMap | Back | Home scene vs toast | **[FAIL]** inconsistent |
| 25 | Back / Continue | Any | Return / Resume | Hardcoded per screen | **[FAIL]** no back stack |

---

## 3. The Gate Bypass (critical path issue)

**Hub path (approved):**
```
WorldMap → MissionMap (band/node) → SessionHub → Learn → Explore → Simulate → Play
                                              (PLAY locked until learned+explored)
```

**Fast path (actual, via World Map landmarks):**
```
WorldMap (marker) → StoryIntro (*_intro) → MiniLesson (generic first-session card)
                                            → Play (marks learned+explored automatically)
```
`MiniLessonScreen._start_gameplay()` (lines ~138–155) calls `mark_learned()` + `mark_explored()` for non-mastery sessions. The learner never sees that session's `learn.intro/lesson/examples` (Sessions 2/3/5/6/8/9 content) nor the `explore` activity. `PlayScreen` itself enforces the gate (`if !learned||!explored → Hub`), but the fast path satisfies it synthetically.

**Impact:** Two contradictory save states (fast-path "learned" ≠ hub-path "learned"), teachers cannot assume LEARN/EXPLORE was experienced, and session-ending `ViewEndingButton` logic degrades (see State audit D7).

---

## 4. Architecture & Content Baseline

- **Data:** `sessions.json` (10 sessions, each `learn+explore+ending`), `questions/{simile,metaphor,personification,mastery}.json` (95 total, verified counts + type distribution), `characters.json` (8 survivors matching reference names).
- **State:** `SaveService` (persistent, atomic, schema v2, QA-isolated) / `Flow` (transient routing) / `Progress` (derived locks) / `Content` (read-only + answer checks). Separation is sound; duplications are documented in `STATE_AND_SAVE_AUDIT.md` (D1–D8) but cause no data corruption.
- **Scoring:** First-try + first-clear only, 10/15/20/25 pts, 3 attempts, 3 hearts/session, 10s/30s timers, group `earned[]` anti-farm. Matches client §§V–VIII mechanically (Heart Jar visual absent).
- **Tests (reported, not re-run):** Prior `CLIENT_FLOW_COMPARISON.md` reports `flow_test 34/0`, `m3_test 146/0`, `m4_test 155/0`. This audit did **not** re-execute harnesses (read-only constraint + no engine run). Current pass state is therefore **[UNVERIFIED]** and must be re-run before any fix phase.

---

## 5. Findings by Severity (learner impact)

### P0 — Fix before pilot (breaks the core promise)
| ID | Finding | Classification |
|---|---|---|
| F1 | MiniLesson fast path bypasses LEARN/EXPLORE/SIMULATE (force-mark) | **[FAIL]** |
| F2 | Utility Back buttons (Badges/Progress/Bag/Settings/HowTo) always → Home; Mastery→Learn/Explore → Hub | **[FAIL]** |
| F3 | SessionEnd omits milestone narrative; Metaphor bridge missing | **[FAIL]** |
| F4 | Group naming unreachable (placeholders persist) | **[FAIL]** |
| F5 | Survivor→StoryIntro sets `intro_seen`, skips 6-page intro for fresh players | **[FAIL]** |

### P1 — Fix soon (degrades learning / trust)
| ID | Finding | Classification |
|---|---|---|
| F6 | Settings Theme/Font Size persist but have no rendering effect; Music toggle absent; Push absent | **[FAIL]** effect / **[PASS]** persistence |
| F7 | Play Leave → WorldMap (not Hub); direct-entry guard asymmetric | **[PARTIAL]** |
| F8 | "Explorer" default name re-prompts (has_profile heuristic); `ending_seen` unreachable button; rookie-badge replay farming | **[PARTIAL]** |
| F9 | Progress screen omits Mastery % and answer-scale buckets; Heart Jar absent | **[PARTIAL]** |
| F10 | WorldMap HowTo = toast (vs scene on Home); Mastery Briefing/Sort return broken | **[FAIL]** |

### P2 — Polish / verify
| ID | Finding | Classification |
|---|---|---|
| F11 | Orphaned `world.tscn` PoC (dead code) | **[PARTIAL]** (harmless, confusing) |
| F12 | Y2K visual parity (parchment/wood vs blue/yellow pop) | **[PARTIAL]** |
| F13 | `UI_LABELS` "RIVER HOME" vs "RIVER HUNT"; `CARD_FIGURES` hardcoded | **[PARTIAL]** / **[UNVERIFIED]** vs DOCX |
| F14 | Brand sign shows `bg_home.svg` region (Home brand uses background texture as NinePatch) | **[PARTIAL]** — visual placeholder risk |

### UNVERIFIED (require run / device / DOCX diff)
- U1: All 95 questions through Play on-device (prior 155/155 claimed, not re-run).
- U2: DOCX binary row-by-row diff (text fidelity of prompts/explanations).
- U3: Android touch/safe-area/performance/rotation/background-resume on real devices.
- U4: Push notifications (appears unimplemented) vs "Push ON/OFF" in reference.

---

## 6. What is Working (preserve)

- 25/25 screens exist with live handlers; **no dead clickable markers/nodes/cards** (verified).
- Lock chain, band locks, sequential leveling, badges (5), bag (11 derived), group anti-farm, atomic save, QA isolation.
- Play mechanics: timers, hearts, 3-attempts, hints, encouraging feedback, PassOverlay for group.
- Explore 6 modes + Simulate untimed practice.
- Client-feature alignment (§§II–IV, VI–VIII) and Mini Lesson Introduction copy/order.

---

## 7. Proposed Implementation Sequence (regression-minimizing; no fixes yet)

1. **Phase A — Safety baseline:** Capture branch/backup, run `tools/flow_test/m3_test/m4_test/nav*` headless, record pass/fail. Add return-aware Back helper (no behavior change) behind a flag.
2. **Phase B — Return navigation (F2/F10):** Give utility screens a `Flow.return_scene` (set by callers) with Home fallback. Fix Mastery→Learn/Explore return. Single change, isolated to `change_scene` call sites.
3. **Phase C — Gate unification (F1):** Remove MiniLesson force-marks; route WorldMap markers through MissionMap→Hub (or make MiniLesson complete via Learn copy). Deprecate `*_intro` bridges or make them `Story` variants. No save-schema change.
4. **Phase D — Narrative end (F3):** Render `sessions.json ending` in SessionEnd; add metaphor bridge. Pure content surfacing.
5. **Phase E — Identity (F4/F5/D6):** Insert Name step into Survivor flow (solo+group); fix `has_profile`; unify intro flags (one `intro_seen`, one `crash_story_seen` rule).
6. **Phase F — Settings / Progress polish (F6/F9):** Wire Font Size + Theme to `ThemeBootstrap`/`UIKit` scale; add Music toggle; surface Mastery % + answer buckets.
7. **Phase G — Cleanup & visual sign-off:** Delete/archive `world.tscn`, fix copy, P7 visual diff, Android device pilot.

Each phase ends with headless harnesses + fresh-profile GUI replay (`tools/qa_fresh_flow.tscn`). See `SYSTEM_FLOW_FIX_ROADMAP.md` for the gated plan.

---

## 8. Audit Compliance & Stop Point

- **Rule 1–9:** No files modified/rewritten/deleted; no mechanics changed; no screens redesigned; no requirements invented; no functionality removed; no save data reset/overwritten (read-only inspection only); all scenes/scripts/architecture preserved; no external APIs introduced; inspection before conclusions; client images treated as references.
- **Deliverables:** 8 files in `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/` (new directory; no existing files touched).
- **Stop:** Awaiting client review + approval. **No fixes will be implemented until explicit approval.**

