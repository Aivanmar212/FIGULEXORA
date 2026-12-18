# FIGULEXORA — Client Requirements Remediation Roadmap

**Project:** FIGULEXORA — The Great Language Adventure
**Mode:** Planning only; no implementation performed in this audit.
**Overall classification:** PARTIALLY COMPLIANT.

---

## Guiding principles

- Do not modify production source until explicit approval.
- Preserve 3D World Map (rollback) when integrating 2D map.
- Use QA-isolated profiles for all testing (`--qa-fresh-profile --qa-fresh-reset`).
- Follow DOCX where PDF conflicts (revised curriculum).
- Keep offline-only, no external dependencies.

---

## Milestone 0 — Approval & Baseline (prerequisite)

- Review the three audit reports.
- Confirm scope and priority order.
- Re-run baseline 512/512 before any changes.
- Exit criteria: explicit approval to begin Milestone 1.

## Milestone 1 — Educational Content Fidelity (CRITICAL)

Priority: highest (content accuracy).

Tasks:
1. Build DOCX→JSON comparison tooling (unzip docx XML; extract PLAY questions/answers/explanations per session).
2. Diff all 95 questions against `data/questions/*.json` (wording, options, correct answer, explanation, type, timer, level, session).
3. Record discrepancies in gap register; fix data only (not code) where drift found.
4. Verify session endings text (10 interstitials) matches DOCX verbatim.
5. Confirm mastery L4 = MCQ decision and timer (10s) recorded.

Exit criteria: 95/95 questions verified verbatim; discrepancies resolved or documented as intentional.

## Milestone 2 — Session Endings Wiring (CRITICAL)

Tasks:
1. Wire `session_end_screen` for S2–S10 (ending text per DOCX, badge awards at S6/S9, START METAPHOR/PERSONIFICATION/MASTERY CTAs).
2. Ensure ending shows exactly once per session (`ending_seen` flag); replay does not re-fire.
3. Add automated coverage for all 10 session endings.
4. Verify badge award timing (Metaphor at S6 end, Personification at S9 end, Language Explorer/Mastery at S10).

Exit criteria: all 10 endings wired and verified; automated tests pass.

## Milestone 3 — World Map 2D Integration (HIGH)

Reference: `PHASE_5_2_1_1_INTEGRATION_AUDIT.md` (CONDITIONALLY READY).

Tasks:
1. Migrate Flow defaults and ~15 production screens from `world_map.tscn` to `world_map_2d.tscn`.
2. Update test expectations (`WorldMapScreen` → `WorldMap2DScreen`) without weakening assertions.
3. Add smoke coverage for 2D scene (markers, nav buttons, journey tracker).
4. Visual approval of 2D map vs client reference (`target_reference.png`); decide SVG vs hand-drawn art.
5. Confirm pan/zoom requirement (if any) with client.
6. Keep 3D map as rollback.

Exit criteria: 2D map active in runtime; all tests green; visual approval recorded.

## Milestone 4 — Client Visual Identity & UI Consistency (HIGH/MEDIUM)

Tasks:
1. Landscape re-layout of portrait-framed screens (settings, survivor, badges, progress, bag) per PDF p2–3.
2. Unify badge naming (decide final 5-badge set; align earned IDs with displayed names).
3. Resolve Settings "EDT CATEGORY LEVEL" / difficulty pills (decide meaning or remove).
4. Replace placeholder/simplified art with client-approved assets.
5. My Progress data alignment (remove mock 3/3 attempts conflict; follow DOCX unlimited retries).
6. Visual side-by-side review against PDF pages 1–8; record approval.

Exit criteria: visual identity recognizable and approved; no placeholder art in shipping screens.

## Milestone 5 — Navigation & Player Modes Verification (MEDIUM)

Tasks:
1. Group Mode end-to-end verification (multi-player scoring, pass-and-play, completion, returning state).
2. Returning-player flow QA (CONTINUE gating, intro/crash story flags).
3. Locked/unlocked content edge cases on device.
4. Back navigation and dead-end sweep.

Exit criteria: all navigation paths verified; no dead ends.

## Milestone 6 — Save/Progression Correctness (MEDIUM)

Tasks:
1. Review schema v3 migration and .bak recovery.
2. Confirm group progress rules (shared levels vs individual points) with client.
3. Star/points award idempotency review.
4. Non-destructive recovery tests with QA profiles.

Exit criteria: save/load robustness verified; risks documented.

## Milestone 7 — Audio & Accessibility (MEDIUM)

Tasks:
1. Verify TTS narration repeat-on-tap on device.
2. Verify Hint never reveals answer.
3. Audio settings (mute/volume) on device.
4. Font size / hot style behavior.

Exit criteria: audio/accessibility verified on device.

## Milestone 8 — Android Readiness (HIGH)

Tasks:
1. Build APK (landscape, ARM64, gl_compatibility).
2. Install on test device; smoke test all screens, touch, audio, performance.
3. Verify UI scaling on multiple landscape ratios.
4. Document device test results.

Exit criteria: APK builds and runs on device; smoke test passes; no crashes.

## Milestone 9 — Final QA & Sign-off

Tasks:
1. Re-run all automated suites (target ≥512 checks, 0 failures) plus new coverage.
2. Visual regression check (screenshots vs PDF).
3. Content verification sign-off.
4. Final classification update (target: SUBSTANTIALLY COMPLIANT or better).

Exit criteria: all gates green; client sign-off.

---

## Dependency order changes vs suggested order

Suggested order (task): content gaps → visual/map → navigation/modes → save/progression → UI consistency → audio/polish → final QA/Android.

Audit-adjusted order:
- Content fidelity (M1) and session endings (M2) first — educational correctness is the core value.
- World Map 2D integration (M3) before broad visual re-layout (M4) — map is a central screen; integrating after UI re-layout risks rework.
- Android readiness (M8) moved after audio (M7) — device testing should cover audio/accessibility; but APK build (M8.1) can start in parallel with M4.
- Final QA (M9) last.

Rationale: map integration touches navigation defaults used by many screens; doing it before UI consistency avoids duplicate scene edits. Audio verified before device test to reduce device-test iterations.

---

## Stop conditions

- Do not begin implementation without explicit approval.
- Do not replace or delete the 3D World Map.
- Do not modify client source documents (PDF/DOCX).
- Do not touch production saves.

Awaiting review.
