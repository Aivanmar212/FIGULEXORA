# FIGULEXORA — Client Requirements Gap Register

**Project:** FIGULEXORA — The Great Language Adventure
**Mode:** READ-ONLY audit; no fixes applied.
**Source authority:** PDF (visual/UI) + DOCX (educational).

Severity: **CRITICAL** (blocks client compliance / core gameplay), **HIGH** (important requirement incomplete), **MEDIUM** (partial/quality), **LOW** (polish/cosmetic).

---

## GAP-01 — Session-ending interstitials not wired/verified for S2–S10
- Requirement: End-of-session interstitial after each of 10 sessions (DOCX §S1–S10).
- Source reference: DOCX Session 1–10 "End of Session"; PDF p5 (S3), p5 (S6), p6 (S9).
- Actual implementation: `session_end_screen.gd` exists; automated flow verifies only S1 (`m3_test` play_run). S2–S10 wiring not verified.
- Evidence: `m3_test.gd` `_play_run` asserts ending only for session 1.
- Severity: HIGH
- Impact: Progression narrative and badge timing incomplete; client-mandated endings missing.
- Recommended corrective phase: Phase 6 (session-ending wiring).
- Dependencies: SaveService `ending_seen`/`mark_ending_seen` (exists).

## GAP-02 — 2D World Map not connected to runtime navigation
- Requirement: World Map client visual identity (PDF p5).
- Source reference: PDF p5; Phase 5.2.1 audit.
- Actual implementation: `world_map_2d.tscn` exists and instantiates; Flow defaults and ~15 screens still load `world_map.tscn` (3D).
- Evidence: `flow.gd` lines 9,15,27,34,44; `PHASE_5_2_1_1_INTEGRATION_AUDIT.md`.
- Severity: HIGH
- Impact: 2D map work invisible to players; 3D remains active.
- Recommended corrective phase: Phase 5.2.2 (after approval).
- Dependencies: test expectation updates (`WorldMapScreen` → `WorldMap2DScreen`).

## GAP-03 — Badge names mismatch client PDF
- Requirement: Badge set (PDF p3: Jungle Trail Explorer, River Route Explorer, Rookie Helper, Map Master, Journey Home Hero).
- Source reference: PDF p3 MY BADGES; DOCX S6/S9 (Metaphor/Personification badges).
- Actual implementation: `SaveService._evaluate_badges` awards `badge_jungle/river/rookie/mapmaster/homehero`; UI shows 5 slots with PDF names but earning logic uses internal IDs.
- Evidence: `save_service.gd` `_evaluate_badges`; planning traceability matrix CONFLICT C-5.
- Severity: MEDIUM
- Impact: Badge identity inconsistency between earned state and displayed names.
- Recommended corrective phase: Phase 6 (badge unification decision).
- Dependencies: client decision on final 5-badge set.

## GAP-04 — Verbatim 95-question content not independently verified
- Requirement: 95 PLAY questions verbatim with answers + explanations (DOCX).
- Source reference: DOCX §Sessions 1–10 PLAY sections.
- Actual implementation: JSON has 95 questions with types/timers/levels; Content audit passes; `Content.check_*` verified.
- Evidence: `content.gd` `_audit`; m3_test `_unit_content`.
- Severity: HIGH
- Impact: Educational fidelity risk; wording/answers may drift from client source.
- Recommended corrective phase: Phase 6 (content diff tooling).
- Dependencies: DOCX extraction tooling (python-docx unavailable; use XML unzip).

## GAP-05 — Android device compatibility unverified
- Requirement: Landscape Android app, ARM64, touch, offline (N-01/N-04).
- Source reference: PDF all pages; project.godot; export_presets.cfg.
- Actual implementation: landscape orientation set, gl_compatibility, ARMv7+ARM64, immersive mode; no APK built or device tested in this audit.
- Evidence: `export_presets.cfg`; project.godot display/rendering.
- Severity: HIGH
- Impact: Delivery risk for target platform.
- Recommended corrective phase: Phase 7 (Android readiness).
- Dependencies: build environment, test device.

## GAP-06 — Portrait-framed screens not re-laid-out for landscape
- Requirement: Landscape 1440×810 everywhere (PDF p2–3 mockups portrait-framed).
- Source reference: PDF p2–3; COMPLETE_SCREEN_INVENTORY notes.
- Actual implementation: viewport landscape; settings/survivor/badges/progress/bag built landscape but content density may not match PDF mockup.
- Evidence: planning screen inventory; visual inspection of p2/p3.
- Severity: MEDIUM
- Impact: Visual identity not fully matched; information density.
- Recommended corrective phase: Phase 5/6 (UI consistency).
- Dependencies: visual review.

## GAP-07 — Settings "EDT CATEGORY LEVEL" / difficulty pills meaning unresolved
- Requirement: Settings rows (PDF p2).
- Source reference: PDF p2; conflict CONFLICT-06.
- Actual implementation: `settings_screen.gd` shows category levels button + 4 pills (Safe/Beginner/Intermediate/Master) cosmetic; rank has no gameplay effect.
- Evidence: `save_service.gd` DEFAULT_SETTINGS rank "cosmetic ONLY"; m4_test settings checks.
- Severity: LOW
- Impact: Ambiguous UI element; potential user confusion.
- Recommended corrective phase: Phase 6 (decision or removal).
- Dependencies: client clarification.

## GAP-08 — My Progress uses mock-style data / attempts 3/3 conflict
- Requirement: My Progress (PDF p3); unlimited retries (DOCX).
- Source reference: PDF p3 "Attempts Used 3/3"; DOCX unlimited retries.
- Actual implementation: progress_screen shows answer record, trends, summary; attempts buckets derived from save (first/second/third/unresolved).
- Evidence: `progress.gd` `answer_record`; save_service.
- Severity: MEDIUM
- Impact: Visual mismatch with PDF mockup; conflict with DOCX retry rule.
- Recommended corrective phase: Phase 6.
- Dependencies: CONFLICT-02 resolution.

## GAP-09 — Visual fidelity not pixel-verified
- Requirement: Client visual identity recognizable (PDF).
- Source reference: PDF all pages.
- Actual implementation: themed assets present; no side-by-side visual approval recorded.
- Evidence: planning visual audit; screenshots exist in VISUAL_UPGRADE.
- Severity: MEDIUM
- Impact: Cannot claim visual compliance.
- Recommended corrective phase: Phase 5 (visual fidelity).
- Dependencies: screenshot capture tooling.

## GAP-10 — Group Mode visual presentation not client-verified
- Requirement: Group selection multi-select (PDF p2).
- Source reference: PDF p2 GROUP screen.
- Actual implementation: functional (2–4 select, naming, pass-and-play); visual not compared.
- Evidence: `survivor_screen.gd`; m3_test group scoring.
- Severity: LOW
- Impact: Visual compliance gap only.
- Recommended corrective phase: Phase 6.
- Dependencies: GAP-09.

## GAP-11 — Audio/narration not device-verified
- Requirement: Speaker icon repeats narration; Hint never reveals answer (DOCX).
- Source reference: DOCX universal scaffolding.
- Actual implementation: AudioManager, TTS via DisplayServer; not tested on device.
- Evidence: `audio_manager.gd`; settings audio.
- Severity: MEDIUM
- Impact: Accessibility/audio risk on Android.
- Recommended corrective phase: Phase 7.
- Dependencies: device test.

## GAP-12 — Placeholder/simplified art in several scenes
- Requirement: Client art direction (PDF).
- Source reference: PDF all pages.
- Actual implementation: some scenes use simplified SVGs/placeholders (e.g., 2D map SVG vs hand-drawn reference).
- Evidence: VISUAL_UPGRADE reports.
- Severity: MEDIUM
- Impact: Visual identity gap.
- Recommended corrective phase: Phase 5.
- Dependencies: asset pipeline.

## CONF-01 — Hearts vs unlimited retries
- Requirement conflict: PDF p7 "Points and Hearts, Three Attempts, Heart Jar" vs DOCX unlimited retries no hearts.
- Source A: PDF p7 feature cards.
- Source B: DOCX (all 10 sessions).
- Current implementation: unlimited retries, no hearts (DOCX).
- Impact: PDF-derived UI (heart jar) not implemented; intentional per revised DOCX.
- Recommended corrective phase: None (resolved by following DOCX); document decision.

## CONF-02 — My Progress attempts 3/3
- Source A: PDF p3.
- Source B: DOCX unlimited retries.
- Current implementation: unlimited retries.
- Impact: PDF mockup data inconsistent.
- Recommended: follow DOCX.

## CONF-03 — 10 levels per mission mockup vs 30
- Source A: PDF p5 mockups.
- Source B: DOCX 30 per figure.
- Current implementation: 30/5 model.
- Impact: mockup data only.
- Recommended: follow DOCX.

## CONF-04 — 8 survivors vs 3 role types
- Source A: PDF p2 (8 named).
- Source B: TAGORA_dev 3 roles.
- Current implementation: 8 named (PDF).
- Impact: none (PDF followed).
- Recommended: follow PDF (implemented).

## CONF-05 — Badge names
- Source A: PDF p3 (Jungle Trail Explorer, River Route Explorer, Rookie Helper, Map Master, Journey Home Hero).
- Source B: DOCX (Metaphor badge, Personification badge only).
- Current implementation: 5 badges with internal IDs.
- Impact: naming unification needed.
- Recommended: decide final 5-badge set.

## CONF-06 — EDT CATEGORY LEVEL / difficulty pills
- Source A: PDF p2.
- Source B: (undocumented).
- Current implementation: cosmetic.
- Impact: ambiguous.
- Recommended: decide or drop.

## CONF-07 — Mastery timer
- Source A: PDF/DOCX S10 "10 seconds".
- Source B: DOCX 30s for arrange (S1–S9).
- Current implementation: 10s mastery.
- Impact: per-question time_limit recorded; confirm.
- Recommended: keep per-question time_limit.

## CONF-08 — S10 L4 MCQ vs all construction
- Source A: DOCX S10 intro "All sentence construction… 10s".
- Source B: DOCX SIMULATE "Four levels construction + L4 MCQ".
- Current implementation: L4 = MCQ.
- Impact: internal DOCX inconsistency; implementation decision recorded.
- Recommended: L4 = MCQ.

## CONF-09 — Progress totals mock 24/30
- Source A: PDF p3 mock data.
- Source B: DOCX 95 levels.
- Current implementation: 95-level model.
- Impact: mock data only.

## CONF-10 — Session endings wiring
- Source A: DOCX endings after each session.
- Source B: implementation only S10 finale.
- Current implementation: session_end_screen exists; S1 verified.
- Impact: endings for S2–S9 unverified.
- Recommended: wire + verify.

## Summary counts

- Total gap/conflict items: 22 (12 gaps + 10 conflicts).
- Critical: 0 (no total blocker preventing launch of functional core) — but 5 HIGH items.
- HIGH: GAP-01, GAP-02, GAP-04, GAP-05 (+ CONF items informational).
- MEDIUM: GAP-03 (badge names? medium), GAP-06, GAP-08, GAP-09, GAP-11, GAP-12.
- LOW: GAP-07, GAP-10.
