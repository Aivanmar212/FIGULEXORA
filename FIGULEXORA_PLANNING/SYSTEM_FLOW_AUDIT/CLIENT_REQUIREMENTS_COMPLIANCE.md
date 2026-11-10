# CLIENT REQUIREMENTS COMPLIANCE — FIGULEXORA

**Date:** 2026-11-08
**Reference:** Client PDF `Blue Yellow Y2K Project Presentation.pdf` (8 pages), `TAGORA_10_SESSIONS-REVISED.docx`, prior `CLIENT_FLOW_COMPARISON.md`, `CONTENT_AUDIT.md`.

Classification: PASS = verified; PARTIAL = implemented but incomplete; FAIL = not satisfied; UNVERIFIED = needs additional testing.

---

## A. Flow / Screens (PDF p1–p6)

| Requirement | Status | Notes |
|---|---|---|
| Splash / entry | PASS | `splash.tscn`, OK + tap; routes by profile |
| Home with SOLO/GROUP | PASS | `home.tscn` SoloButton/GroupButton |
| Settings entry (gear) | PASS | Top-right gear → settings |
| Survivor selection (8 named) | PASS | Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie from `characters.json` |
| Name entry | PASS | Solo via Splash→Name; group via Survivor→Name (now collecting real names) |
| Story / onboarding (plane crash) | PASS | `story.tscn` verbatim; `story_intro.tscn` bridge |
| Mini Lesson Introduction (6 pages, NEXT/SKIP) | PASS | `lessons.tscn`, 6 pages, SKIP modal |
| World Map (6 landmarks) | PASS | Crash, Simile, Metaphor, Personification, Mastery, Home |
| Mission Map (3 bands × 10 nodes) | PASS | `mission_map.tscn` |
| Session Hub (LEARN/EXPLORE/SIMULATE/PLAY) | PASS | Gate: PLAY locked until LEARN+EXPLORE |
| Learn (briefing) | PASS | Paginated from `sessions.json` |
| Explore (6 modes) | PASS | hotspot, hotspot_classify, hotspot_personification, match, passage, sort |
| Simulate (untimed, no points) | PASS | `simulate.tscn` |
| Play (timed, first-try points, 3 attempts) | PASS | `play.tscn` |
| Session Results | PARTIAL | Stats shown; milestone copy now rendered; metaphor bridge added |
| Mastery cockpit (5 pieces) | PASS | `mastery.tscn` |
| Finale (2-stage) | PASS | `finale.tscn` |
| Badges | PASS | 5 badges |
| Progress | PARTIAL | Now includes Mastery % + answer scale; Heart Jar absent |
| Explorer Bag | PASS | 11 items, 3 groups |
| Settings | PARTIAL | Font/Theme now affect UI; Music toggle not split; Push absent |
| How to Play | PASS | Dedicated screen (no longer toast-only on WorldMap) |
| Back navigation | PASS (improved) | Return-aware via `Flow.return_scene`; fallback Home |

## B. Client features (PDF p7 §I–VIII)

| Feature (root cause) | Status | Notes |
|---|---|---|
| §I Settings/Customization (Font, Size, Music/Sounds, Theme, Color, Editable) | PARTIAL | Font size + theme mode now apply; Music not separately toggled; Push absent; Color = theme toggle |
| §II Four Learning Categories | PASS | Simile, Metaphor, Personification, Mastery |
| §III Progressive Levels (simple→complex) | PASS | 10/band sequential, band lock chain, increasing types |
| §IV Interactive Challenges | PASS | Explore 6 modes + Simulate + Play 4 types |
| §V Points and Hearts (Points, Hearts, Heart Jar, Unlocking Categories) | PARTIAL | Points + session Hearts + mission unlock; Heart Jar visual absent |
| §VI Rewards and Recognition | PASS | SFX, jingles, badges, praise copy, stars |
| §VII Wrong Answer Feedback | PASS | Encouraging copy + hint + answer reveal on 3rd attempt |
| §VIII Try Again (button, 3 attempts) | PASS | TRY AGAIN, 3 attempts, hint loop |

## C. Content (CONTENT_AUDIT.md)

| Requirement | Status | Notes |
|---|---|---|
| 10 sessions, each learn+explore+ending | PASS | Verified by JSON parse + m4 |
| 95 questions (30/30/30/5) | PASS | Verified by m4 conformance |
| Question types mcq/typed/typed2/arrange | PASS | All handled by QuestionCard + Content checks |
| Timer rules (mcq/mastery 10s, others 30s) | PASS | m4 timer conformance |
| Points (10/15/20/25) | PASS | |
| Story bridges (plane crash, car breakdown, map torn, final congrats) | PASS | Content.story_intro payloads |
| Metaphor completion bridge | PASS (added) | `metaphor_complete` bridge |
| Session ending milestone copy | PASS (now rendered) | session_end_screen |

## D. Identity / Group

| Requirement | Status | Notes |
|---|---|---|
| Solo identity (name + survivor) | PASS | Splash→Name→Home or Survivor→Name→Story |
| Group 2–4 players | PASS | Survivor multi-select |
| Group real names | PASS (fixed) | Survivor→Name sequential naming; no placeholders |
| Per-player scores / anti-farm | PASS | `earned[]` guard |
| Shared progress | PASS | Levels shared |

## E. Save / Data

| Requirement | Status | Notes |
|---|---|---|
| Offline save (user://) | PASS | schema v2, atomic writes |
| Backward compat (v1→v2) | PASS | `.bak` copy |
| QA isolation | PASS | `--qa-fresh-profile` |
| Production save protection | PASS | Verified untouched |
| Settings persistence | PASS | Volume/theme/font/rank persist |
| Settings effect on UI | PARTIAL | Font + theme mode apply; colored mode partial |

## F. Visual / Map

| Requirement | Status | Notes |
|---|---|---|
| WorldMap 6 landmarks, lock chain | PASS | Simile→Metaphor→Personification→Mastery→Home |
| Mission Map bands/nodes | PASS | 3 bands × 10 |
| Mastery cockpit 5 pieces | PASS | CARD_FIGURES matches ref |
| Map interactions (all markers have handlers) | PASS | Verified (no dead markers) |
| Y2K blue/yellow visual parity | PARTIAL | Current is parchment/wood jungle; PDF is blue/yellow pop (design divergence, not functional) |
| Heart Jar visual | FAIL/absent | Not implemented |
| Push notifications | FAIL/absent | Not implemented (client confirmation pending) |

## G. Navigation

| Requirement | Status | Notes |
|---|---|---|
| All 25 screens reachable | PASS | |
| Back navigation consistent | PASS (improved) | Return-aware |
| No dead-end buttons | PASS | Play game-over continues; endings fire once |

## H. Testing / Pilot

| Requirement | Status | Notes |
|---|---|---|
| Automated suites (flow/m3/m4/nav*) | PASS | 425/425 |
| Android device verification | UNVERIFIED | No device in session |
| DOCX text fidelity | UNVERIFIED | Not diffed |
| P7 visual states | UNVERIFIED | Manual diff pending |

---

## Overall

Core flow, gameplay, content, identity, navigation, and save systems: **PASS** (with the PARTIAL items above).
Visual parity, Heart Jar, Push, device-level behavior: **PARTIAL / UNVERIFIED** (documented, not blockers for core pilot of learning flow).

## Final validation cross-reference

See `FINAL_CLIENT_VALIDATION_REPORT.md`, `SAVE_INTEGRITY_VERIFICATION_REPORT.md`, `DOCX_CONTENT_FIDELITY_REPORT.md`, `P7_VISUAL_PARITY_REPORT.md`, `HEART_JAR_PUSH_REQUIREMENTS_REPORT.md`, `COLORED_THEME_VALIDATION_REPORT.md`, `ANDROID_PILOT_TEST_CHECKLIST.md` for evidence. Hearts/attempts conflict (PDF vs DOCX) is a PENDING CLIENT DECISION. Heart Jar and Push are not implemented (client decision pending).