# FIGULEXORA — Client Requirements Traceability Audit

**Project:** FIGULEXORA — The Great Language Adventure
**Engine:** Godot 4.7.2
**Project Path:** `D:\FIGURIXORA`
**Branch:** `wip/pre-world-map-transform`
**Audit Type:** Full Project Requirements Compliance Audit
**Mode:** READ-ONLY — no production implementation performed
**Date:** November 12, 2026

---

## 1. Executive Summary

FIGULEXORA is a substantially implemented Godot 4.7.2 educational game covering the full 10-session, 95-question curriculum (Simile / Metaphor / Personification / Mastery), with working solo and group gameplay, save/load, navigation, and a 3D World Map. Automated regression suites pass at 512/512 checks with 0 failures. However, the application is **not yet client-compliant** in several important dimensions: session-ending interstitials are wired only for Session 1 in the automated flow (the DOCX requires an ending after every session), the approved client visual identity (Y2K Blue Yellow, parchment UI, 8 named survivors) is only partially reflected in the running UI, the new 2D World Map from Phase 5.2.1 is **not connected to runtime navigation** (the 3D map remains active), and Android device compatibility has not been validated. Verbatim question-text fidelity against the DOCX has not been independently diffed in this audit.

**Overall classification: PARTIALLY COMPLIANT** — important requirements remain incomplete or unverified.

Separate status:
- Functional completeness: Substantially compliant (core learning loop, scoring, save/load, navigation verified).
- Educational content compliance: Substantially compliant (counts, session structure, types, timers verified; verbatim wording and session endings partially verified).
- Visual compliance: Partially compliant (core screens exist; portrait-framed mockups not re-laid-out; 2D map unused; placeholder/simplified art).
- Navigation and gameplay: Substantially compliant (512/512 automated checks pass).
- Android readiness: Not verified (landscape config present; no APK built or device tested in this audit).

---

## 2. Source Document Authority

- **Primary visual/UI authority:** `Blue Yellow Y2K Project Presentation.pdf` (8 pages) — inspected visually (all 8 pages rendered and reviewed).
- **Primary educational authority:** `TAGORA_10_SESSIONS-REVISED.docx` — full text extracted and analyzed (10 sessions, 95 PLAY questions, activity instructions, scoring/progression rules).
- **Supporting:** `FIGULEXORA_PLANNING/*` planning reports and matrices (supporting evidence only).
- **Rule applied:** Existing implementation is evidence of what was built, not authority to redefine client requirements. PDF/DOCX take precedence over implementation and prior reports.

Conflict register maintained in `CLIENT_REQUIREMENTS_GAP_REGISTER.md` (conflict issues tagged `CONF-*`).

---

## 3. Complete Screen Compliance Matrix

36 client-required screens (S01–S36 per `COMPLETE_SCREEN_INVENTORY.md`) vs 27 scene files. Status legend: **IMPL** = implemented & reachable, **PART** = partial, **GAP** = missing/not wired, **N/V** = not verified.

| # | Screen | Client source | Scene/script (actual) | Reachable | Status |
|---|--------|---------------|-----------------------|-----------|--------|
| S01 | Splash/Brand | PDF p1 | `scenes/splash/splash.tscn` / `splash_screen.gd` | Yes (main scene) | IMPL (visuals simplified) |
| S02 | Home | PDF p2/p3 | `scenes/home/home.tscn` / `home_screen.gd` | Yes | IMPL |
| S03 | Settings | PDF p2 | `scenes/settings/settings.tscn` / `settings_screen.gd` | Yes | IMPL (difficulty pills meaning unresolved) |
| S04 | Survivor select SOLO | PDF p2 | `scenes/survivor/survivor.tscn` / `survivor_screen.gd` | Yes | IMPL (8 cards present) |
| S05 | Survivor select GROUP | PDF p2 | same (group mode) | Yes | IMPL (2–4 multi-select) |
| S06 | How to Play | PDF p3 | `scenes/how_to/how_to.tscn` / `how_to_screen.gd` | Yes | IMPL |
| S07 | My Badges | PDF p3 | `scenes/badges/badges.tscn` / `badges_screen.gd` | Yes | IMPL (badge names differ from PDF) |
| S08 | My Progress | PDF p3 | `scenes/progress/progress.tscn` / `progress_screen.gd` | Yes | PART (mock-data styling; attempts 3/3 conflict) |
| S09 | Explorer Bag | PDF p3 | `scenes/bag/bag.tscn` / `bag_screen.gd` | Yes | IMPL |
| S10 | Story Intro "Are you ready?" | PDF p4 / DOCX S1 | `scenes/story/story.tscn` / `story_screen.gd` | Yes | IMPL |
| S11 | Transition "Great! Let's start…" | PDF p4 | part of story flow | Yes | IMPL |
| S12–S14 | Mini Lessons (Simile/Metaphor/Personification) | PDF p4 / DOCX | `scenes/lessons/lessons.tscn` / `lessons_screen.gd` | Yes | IMPL |
| S15 | Mini Lesson final START | PDF p4 | part of lessons flow | Yes | IMPL |
| S16 | World Map / Adventure Hub | PDF p5 | `scenes/world_map/world_map.tscn` (3D) / `world_map_screen.gd` | Yes | IMPL (3D active; 2D unused) |
| S17 | Crash-site story | PDF p5 / DOCX S1 | `scenes/story/story.tscn` | Yes | IMPL |
| S18 | Jungle Mission Simile map | PDF p5 / DOCX S1–3 | `scenes/mission_map/mission_map.tscn` / `mission_map_screen.gd` | Yes | IMPL |
| S19 | Mission-complete Simile | PDF p5 / DOCX S3 | session end interstitial | PART (wired only S1 in automated flow) |
| S20 | River Hunt Metaphor scene | PDF p5 / DOCX S4–6 | 3D `river_biome` + HUD | PART (visual simplification) |
| S21 | Mission-complete Metaphor | PDF p5 / DOCX S6 | interstitial | PART |
| S22 | Repair Mission Personification scene | PDF p6 / DOCX S7–9 | 3D `repair_biome` + HUD | PART |
| S23 | Mission-complete Personification | PDF p6 / DOCX S9 | interstitial | PART |
| S24 | Mastery cockpit | PDF p6 / DOCX S10 | `scenes/mastery/mastery.tscn` / `mastery_screen.gd` | Yes | IMPL |
| S25 | Mastery ending "Congratulations… NEXT" | PDF p6 / DOCX S10 | `scenes/finale/finale.tscn` (stage 1) | Yes | IMPL |
| S26 | Final "Journey Home Complete… FINISH" | PDF p6 / DOCX S10 | `scenes/finale/finale.tscn` (stage 2) | Yes | IMPL |
| S27 | Session hub | DOCX S1–S10 | `scenes/session_hub/session_hub.tscn` / `session_hub_screen.gd` | Yes | IMPL |
| S28 | LEARN screen | DOCX S1–S10 | `scenes/learn/learn.tscn` / `learn_screen.gd` | Yes | IMPL |
| S29 | EXPLORE hotspot mode | DOCX S1/S4/S7 | `scenes/explore/explore.tscn` / `explore_screen.gd` | Yes | IMPL |
| S30 | EXPLORE match mode | DOCX S2/S5/S8 | same | Yes | IMPL |
| S31 | EXPLORE passage/toggle mode | DOCX S3/S6/S9 | same | Yes | IMPL |
| S32 | EXPLORE sort map pieces | DOCX S10 | same | Yes | IMPL |
| S33 | SIMULATE practice | DOCX S1–S10 | `scenes/simulate/simulate.tscn` / `simulate_screen.gd` | Yes | IMPL |
| S34 | PLAY challenge HUD | DOCX S1–S10 | `scenes/play/play.tscn` / `play_screen.gd` | Yes | IMPL |
| S35 | End-of-Session interstitials ×10 | DOCX S1–S10 | `scenes/session_end/session_end.tscn` / `session_end_screen.gd` | PART | GAP (only S1 verified in automated flow; wiring for S2–S10 not verified) |
| S36 | Rewards/items/points summary | PDF implied | `scenes/reward` (if present) / `reward_screen.gd` | Yes | PART |

Plus game-mode route: `scenes/mode/mode.tscn`, `scenes/name/name.tscn` (TAGORA_dev). PDF merges SOLO/GROUP into survivor-select directly; current app routes Mode → Survivor → Name (project decision, documented in conflict register).

---

## 4. Character Compliance Matrix

All eight client characters present with correct names and portraits (`data/characters.json`, source PDF p2).

| Character | Name matches PDF | Card in survivor screen | Selectable solo | Selectable group (2–4) | Persisted in save | Status |
|-----------|------------------|------------------------|-----------------|------------------------|-------------------|--------|
| Adrian | Yes | Yes | Yes | Yes | Yes | IMPL |
| Ruby | Yes | Yes | Yes | Yes | Yes | IMPL |
| Kai | Yes | Yes | Yes | Yes | Yes | IMPL |
| Aivan | Yes | Yes | Yes | Yes | Yes | IMPL |
| Dimple | Yes | Yes | Yes | Yes | Yes | IMPL |
| Flor | Yes | Yes | Yes | Yes | Yes | IMPL |
| Kate | Yes | Yes | Yes | Yes | Yes | IMPL |
| Marie | Yes | Yes | Yes | Yes | Yes | IMPL |

Group Mode genuinely supports multiple players: survivor screen allows 2–4 selection, name entry collects per-player names, save stores per-player points/correct/answered/earned, pass-and-play advances active player, individual scoring verified (m3_test group checks). Status: **IMPL** (automated-tested for scoring; visual presentation not client pixel-verified).

---

## 5. Solo Mode Compliance

Flow: Home → Solo → Survivor Selection → Player Name → Story → Learning Journey → World Map → Missions → Completion → Home.

- Verified by `flow_test` (34/0) and `m3_test` (146/0): mini-lesson intro → world map; crash story → SIMILE mission map; home plank navigation; settings round-trip; survivor cards; save integrity.
- Returning players: `intro_seen`, `crash_story_seen`, `has_profile` flags gate repeated setup; CONTINUE button appears only after briefing seen (m4_test). Status: **IMPL / automated-tested**.
- Not verified: full end-to-end Solo run to finale on a clean profile in this audit (covered by m3_test mastery+finale section, which passes).

---

## 6. Group Mode Compliance

- Player count rules: 2–4 survivors (`survivor_screen.gd`: `_confirm.disabled = (_selected.size() < 2 if _is_group)`). Matches implementation decision (PDF does not specify exact count).
- Multiple identities: name entry collects names per roster player; `SaveService.set_group_players` persists.
- Individual score tracking: per-player points/correct/wrong/answered/earned; `active_points()` returns active player's points.
- Pass-and-play: `advance_active_player()` rotates; verified m3_test (Adrian → Ruby → Kai → back to Adrian, no farming).
- Shared progress: PLAY levels are shared (level cleared state shared), but points earned per player once (`earned[]` guard). Documented in save service.
- Group completion and returning state: handled via same flags; not independently device-tested.
- Status: **IMPL / automated-tested (scoring)**; visual client fidelity not verified.

Conflict: PDF does not specify group player count (2–4 is a project decision) — recorded as project decision, not client requirement.

---

## 7. World Map Compliance

- Active map at runtime: `scenes/world_map/world_map.tscn` (3D), loaded by Flow defaults and ~15 production screens (`return_scene`, `story_next_scene`).
- New 2D map: `scenes/world_map/world_map_2d.tscn` / `world_map_2d_screen.gd` exists, instantiates cleanly (headless probe verified all 16 expected nodes), preserves mission IDs/unlock chain, but is **not wired to any runtime navigation** (Phase 5.2.1 was additive-only). See `PHASE_5_2_1_1_INTEGRATION_AUDIT.md`.
- Mission route/landmarks: Crash Site, Jungle Trail (Simile), Tagbina River (Metaphor), Repair Site (Personification), Mastery cockpit, Home — present in 3D map and mission map.
- Numbered level selection: 10 nodes per mission map (`Node1..Node10`) verified m3_test.
- Locked/unlocked states: `Progress.region_unlocked` / `level_unlocked` verified.
- Touch/click selection: verified in automated tests (node clicks).
- Progress indicators: journey tracker present.
- Back navigation: verified.
- Responsive landscape layout: viewport 1920×1080, stretch expand; map is 3D scene (not portrait-framed).
- Status: **IMPL (3D) / 2D NOT CONNECTED** (readiness: CONDITIONALLY READY per Phase 5.2.1.1 audit).

Conflict: PDF shows 6 labelled locations on an island; implementation uses 3D biome world — visual identity gap recorded.

---

## 8. Ten-Session Compliance Matrix

All 10 sessions present in `data/sessions.json` with correct figure, level bands, and IDs.

| Session | Figure | Levels | LEARN content | EXPLORE mode | SIMULATE (5 random) | PLAY type/timer | Session ending | Status |
|---------|--------|--------|---------------|--------------|---------------------|-----------------|----------------|--------|
| 1 | Simile (recognizing) | 1–10 | Present | Hotspot | 5 random | MCQ 10s | Ending text present (S1 only verified in flow) | IMPL/PART |
| 2 | Simile (explaining) | 11–20 | Present | Meaning Match | 5 random | typed 30s | Ending text present | PART (ending wiring unverified) |
| 3 | Simile (analyze/construct) | 21–30 | Present | Passage + toggle | 5 random | arrange 30s | Ending + START METAPHOR | PART |
| 4 | Metaphor (recognizing) | 1–10 | Present | Hotspot | 5 random | MCQ 10s | Ending text present | PART |
| 5 | Metaphor (explaining) | 11–20 | Present | Meaning Match | 5 random | mixed | Ending text present | PART |
| 6 | Metaphor (analyze/construct) | 21–30 | Present | Passage + toggle | 5 random | arrange/typed 30s | Ending + Metaphor badge | PART |
| 7 | Personification (recognizing) | 1–10 | Present | Hotspot | 5 random | MCQ 10s | Ending text present | PART |
| 8 | Personification (explaining) | 11–20 | Present | Action Match | 5 random | typed 30s | Ending text present | PART |
| 9 | Personification (analyze/construct) | 21–30 | Present | Passage + toggle | 5 random | arrange 30s | Ending + START MASTERY + badge | PART |
| 10 | Mastery | 1–5 | Present | Sort Map Pieces | 5 (all) | L1–3,L5 arrange 10s; L4 MCQ | Final completion screens | IMPL |

Session completion gated by clearing all of a session's PLAY levels; verified m3_test (session 1 fully cleared through PLAY → SessionEndScreen). Ending screen shown once; replay does not re-fire ending (verified). Extension to S2–S10 not independently verified in this audit (gap).

---

## 9. Ninety-Five-Question Verification

- Count: 30 simile + 30 metaphor + 30 personification + 5 mastery = **95** (verified `data/questions/*.json` and Content audit).
- Question IDs, types, timers, level assignment, session assignment present in JSON.
- Type matrix matches DOCX: S1/S4/S7 MCQ 10s; S2/S8 typed 30s; S3/S6/S9 arrange 30s; S5 mixed; S10 L1–3,L5 arrange + L4 MCQ.
- Answer checking logic: `Content.check_mcq/check_typed/check_arrange` verified m3_test (correct/wrong rejection, typed2 multi-token, arrange solvability for all arrange items).
- **Not verified in this audit:** verbatim wording of all 95 questions/answers/explanations against the DOCX. Counts and structure verified; text fidelity not independently diffed (requires extraction + comparison tooling not run here). Classified as **not verified** (not a failure, but a documented gap).

---

## 10. Activity-Type Compliance

| Activity type | DOCX requirement | Implementation | Status |
|---------------|------------------|----------------|--------|
| Multiple choice (3 options) | S1/S4/S7/S5 MCQ/S10 L4 | `play_screen` AnswerButtons | IMPL |
| Typed answers (one/two answer) | S2/S5/S8 | typed/typed2 with token matching | IMPL |
| Word arrangement (tiles) | S3/S6/S9/S10 | arrange with shuffle display | IMPL |
| Sentence construction | S3/S6/S9/S10 | arrange accepted_texts | IMPL |
| Passage interpretation | S3/S6/S9 | explore passage mode + toggle | IMPL |
| Sorting/classification | S10 | explore sort mode | IMPL |
| Hotspot tapping | S1/S4/S7 | explore hotspot mode | IMPL |
| Match boards | S2/S5/S8 | explore match mode | IMPL |
| Untimed practice (SIMULATE) | all sessions | simulate_screen, 5 questions, no points/progress | IMPL |

Status: **IMPL / automated-tested** (explore modes load for all 10 sessions; verified m3_test).

---

## 11. Scoring and Progression Compliance

- Correct-answer scoring: 10 points per level; verified.
- Incorrect feedback: "Try again!" + hint; unlimited retries, no hearts/lives (matches DOCX; conflicts PDF "hearts" — see conflict register).
- Retry behavior: `mark_wrong` increments attempts; first-try flag cleared; verified.
- Hints: present (never reveals answer per DOCX).
- Timers: MCQ 10s; typed/arrange 30s; mastery 10s; verified.
- Stars: 5 first-try, 3 otherwise; practice stars 0–5 separate; verified.
- Badges: 5 badges (`badge_jungle`, `badge_river`, `badge_rookie` @15 first-try, `badge_mapmaster`, `badge_homehero`); auto-evaluated on level completion. Names differ from PDF (Jungle Trail Explorer, River Route Explorer, Rookie Helper, Map Master, Journey Home Hero) — conflict recorded.
- Mission unlocks: lock chain Simile → Metaphor → Personification → Mastery → Home; verified.
- Session endings: interstitial shown once after full session clear; verified for S1.
- Mastery completion: 5 map pieces; verified.
- Progress indicators: answer record, improvement trends, summary cards; present.
- Save/load consistency: atomic writes, schema v3, QA-isolated profiles; verified.

Conflict: DOCX mastery length (5 levels) vs PDF mockup "5 locked level cards" — consistent. Mission numbering vs session numbering documented.

---

## 12. Navigation Compliance

- Every required screen reachable through normal navigation: verified for home planks, settings, survivor, world map, mission map, session hub, learn, explore, simulate, play, mastery, finale, badges, progress, bag, how-to.
- Every button has working action: verified for home planks, settings gear/close, survivor cards, continue/cta.
- Back navigation: present on settings, how-to, etc.
- Locked content cannot be entered: PLAY redirects to hub until LEARN+EXPLORE done (m4_test); region unlock gates verified.
- Unlocked content can be entered: verified.
- Session completion → correct next screen: S1 → SessionEndScreen verified; S10 → finale → home verified.
- Final completion → Home: verified.
- Home, Settings, Badges, Progress, Bag, How To work: verified.
- No critical dead ends found in automated tests.
- Status: **IMPL / automated-tested (512/512)**.

---

## 13. Save/Load Compliance

- Schema: v3, ConfigFile at `user://figulexora.cfg`; sections meta/profile/progress/levels/sessions/badges/settings/group/transitions.
- Player identity, selected character, mode, mission/session progress, stars, badges, group data, settings all persisted.
- Returning-player flow: flags gate repeated setup; verified.
- Recovery after interrupted gameplay: atomic tmp+rename write; backup of v1; migration logic present.
- QA isolation: `--qa-fresh-profile --qa-fresh-reset` uses separate file; production saves never touched in this audit.
- Risks: group players share level-clear state but earn points individually (documented); schema migration v1→v3 one-time .bak; `has_profile` derived logic. No destructive migration tests performed.
- Status: **IMPL / automated-tested (unit)**; device-level not verified.

---

## 14. Visual Identity Compliance

- PDF authority: Y2K "Blue Yellow" art direction, pastel-yellow/cream parchment, baby-blue + navy, chrome/star accents, arched FIGULEXORA lockup, wooden-sign headers, plank bars, medallions, lock pills.
- Implementation: home screen, survivor select, settings, badges, progress, bag, lessons, world map use themed assets; landscape 1920×1080.
- Gaps: PDF mockups on pages 2–3 are portrait-framed and must be re-laid-out for landscape (planning note); several screens still use simplified/placeholder art; badge names differ; My Progress uses mock-style data; 3D map (not the hand-drawn island) is active; 2D map uses SVG not reference art.
- Status: **PARTIAL** — client identity recognizable but not pixel-verified; visual approval not claimed.

---

## 15. Android Readiness

- Config: landscape orientation, gl_compatibility renderer, ETC2/ASTC compression, ARMv7+ARM64, immersive mode, all screen sizes supported.
- No external runtime APIs/cloud backend (offline-only, local save) — compliant with N-05.
- Not verified: APK build/install, touch input on device, performance, audio on device, UI scaling on real Android landscape ratios.
- Status: **NOT VERIFIED** (config present; no device test in this audit).

---

## 16. Test Results

Re-run in this audit (QA-isolated, temporary profiles only):

| Suite | Checks | Failures | Exit |
|-------|--------|----------|------|
| flow_test | 34 | 0 | 0 |
| m3_test | 146 | 0 | 0 |
| m4_test | 163 | 0 | 0 |
| nav_flow_test | 49 | 0 | 0 |
| nav_stabilization_test | 120 | 0 | 0 |
| **Total** | **512** | **0** | **0** |

Godot binary: `/c/Godot/Godot_v4.7.2-stable_win64_console.exe`; project path `D:\FIGURIXORA`; flags `--headless --path D:\FIGURIXORA res://tools/<suite>.tscn -- --qa-fresh-profile --qa-fresh-reset --<suite-flag>`.

Missing automated coverage identified: 95-question verbatim content comparison, all ten session endings, Group gameplay end-to-end, World Map 2D interactions, complete navigation on device, visual regression. Existing suites test functional flows, not client visual fidelity.

---

## 17. Critical Defects

1. **CD-1 Session endings not wired for S2–S10** (or at least not verified) — DOCX requires an ending interstitial after every session; only S1 verified in automated flow. Impact: progression narrative incomplete.
2. **CD-2 2D World Map not connected to runtime** — Phase 5.2.1 additive; all entry points still load 3D map. Impact: client's intended map experience not delivered; 2D work invisible to players.
3. **CD-3 Badge names mismatch client/PDF** (Jungle Trail Explorer, River Route Explorer, Rookie Helper, Map Master, Journey Home Hero vs implementation's badge_jungle/river/rookie/mapmaster/homehero). Impact: badge identity mismatch.
4. **CD-4 Question verbatim fidelity unverified** — count/type verified, wording not diffed. Impact: educational content accuracy risk.
5. **CD-5 Android device untested** — config present only. Impact: delivery risk for target platform.

---

## 18. Requirements Conflicts

Detailed register in `CLIENT_REQUIREMENTS_GAP_REGISTER.md` (IDs CONF-01…). Summary:

| ID | Source A (PDF) | Source B (DOCX) | Current impl | Recommendation |
|----|----------------|-----------------|--------------|----------------|
| CONF-01 | "Points and Hearts, Three Attempts, Heart Jar" (p7) | Unlimited retries, no hearts (all 10 sessions) | Unlimited retries, no hearts | Follow DOCX (revised) |
| CONF-02 | My Progress "Attempts Used 3/3" (p3) | Unlimited retries | Unlimited retries | Follow DOCX |
| CONF-03 | 10 levels per mission + 5 mastery mockups | 30 levels per figure (3×10) + 5 mastery = 95 | 30/5 model | Follow DOCX |
| CONF-04 | 8 survivor characters | 3 role types (explorer/scientist/medic) in TAGORA_dev | 8 named (PDF) | Follow PDF (implemented) |
| CONF-05 | Badge names (Jungle Trail Explorer etc.) | Only "Metaphor badge"/"Personification badge" named | 5 badges (Jungle/River/Repair/Language/Master) | Unify 5-badge set (decision needed) |
| CONF-06 | "EDT CATEGORY LEVEL", "Hot Style", 4 difficulty pills | Undocumented | Cosmetic settings only | Decide meaning or drop |
| CONF-07 | S10 mastery "10 seconds" for all | 30s for arrange (S1–S9 rule) | 10s mastery (per JSON) | Keep per-question time_limit |
| CONF-08 | S10 intro "All sentence construction… 10s" vs L4 MCQ | "Four levels construction + L4 MCQ" | L4 = MCQ | L4 = MCQ (implemented) |
| CONF-09 | Progress mock "24/30 challenges" | 95-level model | 95-level model | Follow DOCX |
| CONF-10 | Session endings after each of 10 sessions | TAGORA_dev wires only S10 finale | Only S1 verified | New interstitial required |

---

## 19. Missing Features

- Session-ending interstitials for S2–S10 (wiring/verification).
- 2D World Map runtime integration.
- Verbatim question-text audit tooling.
- Android APK build + device smoke test.
- Visual pixel verification against PDF (landscape re-layout of portrait-framed screens).
- Badge naming unification.
- Settings "EDT CATEGORY LEVEL" / difficulty pills meaning (or removal).
- Audio/narration device verification.

---

## 20. Recommended Implementation Priorities

1. Critical gameplay/educational gaps: session endings wiring + verification; verbatim content audit.
2. Client visual identity + World Map: integrate 2D map (Phase 5.2.2) after approval; landscape re-layout; badge naming decision.
3. Complete navigation and player modes: Group end-to-end verification; continue button/returning-player QA.
4. Save/progression correctness: schema migration review; group progress rules confirmation.
5. UI consistency: portrait-framed screens re-laid-out; placeholder art replacement.
6. Audio, polish, performance.
7. Final QA + Android readiness: APK build, device smoke test.

Dependency note: World Map 2D integration (Phase 5.2.2) should follow session-ending and content verification so navigation changes are batched; visual re-layout can proceed in parallel on non-map screens.

---

**Stop.** No implementation performed. Awaiting review/approval before remediation. See `CLIENT_REQUIREMENTS_GAP_REGISTER.md` and `CLIENT_REQUIREMENTS_REMEDIATION_ROADMAP.md`.
