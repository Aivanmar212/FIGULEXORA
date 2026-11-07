# DEVELOPMENT ROADMAP — FIGULEXORA

**Current step:** Phase 0 (this audit). **No production implementation until the user approves the audit + architecture.** Dates are indicative only — confirm after approval.

Legend: effort in person-days (pd), single full-time developer + OpenCode assistance unless stated.

---

## PHASE 0 — Source document audit and requirements extraction *(THIS DOCUMENT SET)*
- **Objective:** capture and reconcile everything the two source documents specify; inventory workspace; record conflicts.
- **Tasks:** PDF page-by-page analysis (done) · DOCX content extraction (done) · workspace/file audit (done) · flow + screen inventories (done) · traceability matrix + this plan.
- **Outputs:** 11 reports in `FIGULEXORA_PLANNING/`; decision list (report 11).
- **Dependencies:** both source files readable — ✔.
- **Acceptance criteria:** every PDF page inspected; DOCX fully extracted; conflicts enumerated; no production files created; source docs untouched.
- **Risks:** user disagrees with recommended conflict resolutions → re-open affected requirements.
- **Required tests:** none (documentation phase); DOCX media CRC documented.
- **Effort:** 1 pd (sunk). **Gate:** user approval.

## PHASE 1 — Framework selection and architecture
- **Objective:** freeze technology choice and the system architecture; scaffold repository.
- **Tasks:** confirm Godot 4.7+ Mobile renderer on target GPU (sample device check); Unity comparison decision (approve skip/defer); create new project folder structure per report 8; init git; port `project.godot` to landscape (viewport 1920×1080, orientation landscape, features `4.7`, `Mobile`); Android preset corrected (`screen/orientation="landscape"`, arm64); license/id decisions (RPT-11 §A).
- **Outputs:** `project.godot`, landscape export preset, empty-scene booting APK (hello-world), git repo with .gitignore, ADR (architecture decision records) document.
- **Dependencies:** Phase-0 approval; keystore/id decisions (RPT-11 §A); Godot 4.7.2 install ✔.
- **Acceptance criteria:** headless boot clean; landscape APK installs and shows new splash on ≥1 physical Android device; portrait rotation impossible; no TAGORA strings in artifact.
- **Risks:** export-template/keystore friction (R-07); orientation enum mis-set (verify in editor, never by guess).
- **Required tests:** landscape smoke screenshot; APK install/launch on device.
- **Effort:** 2–3 pd. **Gate:** audit + id sign-off.

## PHASE 2 — Landscape UI and 3D Android proof of concept
- **Objective:** de-risk the two defining technical bets: (a) all-landscape layout system; (b) stylized 3D terrain + 2D HUD hybrid at acceptable FPS on low-end Android.
- **Tasks:** build one slice end-to-end: landscape Splash → Home (static art) → 3D jungle biome scene → one MCQ PLAY screen with timer ring → save round-trip. Profiling pass (FPS, memory, APK size) on minimum-spec device. Unity comparison slice ONLY if user mandates it (else skip by decision).
- **Outputs:** playable PoC APK; perf report (fps, MB, startup ms); renderer decision record (Mobile vs Compatibility fallback).
- **Dependencies:** Phase 1; test device(s); one biome's worth of placeholder-to-art budget.
- **Acceptance criteria:** ≥ 55 fps (or documented acceptable) at 1080p on mid-tier (e.g., 4 GB RAM) Android; landscape letterboxing correct on 21:9 and 4:3; save persists across restarts; cold start < 4 s.
- **Risks:** Mobile renderer gaps on old GPUs (R-04); art pipeline too heavy (R-08).
- **Required tests:** device matrix smoke; boot/save test on-device; orientation-lock test.
- **Effort:** 5–8 pd + art. **Gate:** PoC perf sign-off.

## PHASE 3 — Core application structure and navigation
- **Objective:** skeleton of the full app: scenes, routing, landscape shells, save/load, mode selection.
- **Tasks:** port autoloads (Save/Progress/Question/Audio/Narration/Game/WorldDirector) with brand renames; build remaining screen shells (S03–S09, S27–S34 skeletons with placeholder content); Home ↔ Settings/HowTo/Badges/Progress/Bag wiring; Mode screen (SOLO/GROUP) → Survivor select → (Group: name roster) → Story intro; world map shell with 4 mission nodes (locked states); session hub skeleton (10 bands); end-of-session interstitial screen (`session_complete.tscn`) — closes known TAGORA_dev gap; timer enforcement (`time_limit`) wired; landscape safe-area system.
- **Outputs:** navigable but content-incomplete app; all transitions reachable; `tools/` harness suite adapted (5 suites incl. new `session_ending_test`, `landscape_smoke_test`).
- **Dependencies:** Phase 2 PoC; empty data files.
- **Acceptance criteria:** every screen reachable; back/X semantics consistent; boot_test+session_flow_test adapted to FIGULEXORA identifiers all green (self-reported current state preserved, then re-verified for the new namespace); timer counts down and expiry = wrong answer.
- **Risks:** routing regressions during rename (mitigate: keep API names, change string constants only); portrait remnants (mitigate: landscape lint checklist).
- **Required tests:** compile_check_scene; boot_test; session_flow_test; session_ending_test; landscape_smoke_test; double-tap Back test.
- **Effort:** 8–12 pd. **Gate:** navigation freeze.

## PHASE 4 — Educational content and activity implementation
- **Objective:** all 95 questions live with correct types, timing, hints, explanations; all 4 EXPLORE modes; SIMULATE pools; scoring/stars; badges; interstitials.
- **Tasks:** automated DOCX→JSON verbatim answer-key diff (build once from the extracted text in this audit); port/verify `question_manager` contract; implement S29–S32 explore modes ×3 figure contexts; SIMULATE (5-draw, star isolation); PLAY timers; badge award hooks (S6 Metaphor, S9 Personification, S10 duo); items/Explorer-Bag progression unlocks; interstitials ×10 verbatim text; TTS narration pass for all learn/explore strings; localisation-ready string table.
- **Outputs:** complete educational loop, offline; answer-key conformance report (0 mismatches required); badge/item award verification.
- **Dependencies:** Phase 3; final badge/character decisions (RPT-11 §F).
- **Acceptance criteria:** 95/95 items match DOCX verbatim (text modulo documented normalisation: case-insensitive, pair order, curly quotes); mastery L4 = MCQ enforced; unlimited retries verified; practice isolation verified (progress untouched by SIMULATE); session ending for every session shows correct copy and routes correctly.
- **Risks:** DOCX answer-key anomalies already cataloged (report 3 §0.3) — resolution per RPT-11 §E; TTS voice quality varies (R-05).
- **Required tests:** question-bank diff; unit (stars/pool draw); session_flow; reliability; E2E scripted playthrough of all 10 sessions.
- **Effort:** 6–9 pd. **Gate:** content freeze.

## PHASE 5 — 2D artwork, 3D environments, characters and animation
- **Objective:** replace SVG/placeholder visuals with production Y2K "Blue Yellow" illustration per PDF.
- **Tasks:** style frames (splash, home, 3 missions + mastery + ending) signed off vs PDF; 4 biome 3D scenes to art (jungle/river/repair/summit) with GLB pipeline; 8 survivor portraits (pending RPT-11 §F); 5 badge emblems; 15 bag items; UI nine-patch set (wood/parchment/buttons/icons); SFX + (optional) BGM; character idle/hop/shake animations; particle FX (stars, sparkles).
- **Outputs:** complete asset library; APK size budget met (≤ 60 MB install footprint target); art credit doc.
- **Dependencies:** Phase 3 skeleton; style-frame approval; Blender/Krita pipelines.
- **Acceptance criteria:** every screen matches PDF art direction (review checklist per report 9); no missing/stretched textures; memory < 250 MB runtime; no placeholder text sprites shipped.
- **Risks:** scope explosion (R-08, R-09: art quality is the largest single cost); icon/adaptive icon legal sign-off.
- **Required tests:** asset loading test; perf budget re-check; no-texture-missing CI grep.
- **Effort:** 10–18 pd (art-heavy). **Gate:** art sign-off by user.

## PHASE 6 — Complete feature integration
- **Objective:** everything end-to-end, including group mode parity, progress reporting accuracy, polish items.
- **Tasks:** Group pass-and-play gameplay test + fixes; MY PROGRESS real metrics wiring (completion %, accuracy, attempt classes, learning-improvement vs first-session baseline); Explorer Bag unlock pipeline; Settings completion (font size 3 steps, sound/volume, Hot Style variants if retained, difficulty pills decision RPT-11 §B); completion celebration (S25/S26) with sound + particles; analytics-free crash logging note; final copy pass (no TAGORA strings; Filipino/English copy review).
- **Outputs:** feature-complete candidate; release-notes draft; teacher/parent one-page guide.
- **Dependencies:** Phases 4+5; RPT-11 decisions locked.
- **Acceptance criteria:** 100% requirement IDs of matrix marked COV (or explicitly deferred by user); no placeholder screens; group roster round-trip works; bag/badges/progress all mutate correctly through a scripted full run.
- **Risks:** late scope creep (R-10); attempt-tracking metrics subtly wrong (extra unit tests).
- **Required tests:** E2E scripted playthrough ×2 (one full solo run, one group run); save-migration test from v1 fixtures; accessibility audit (font size, TTS, contrast).
- **Effort:** 5–8 pd. **Gate:** feature freeze.

## PHASE 7 — Android testing and optimization
- **Objective:** store-quality stability, performance and packaging.
- **Tasks:** device matrix (≥2 phones + 1 tablet, 2 Android versions, 1 low-RAM); perf pass (startup, frame pacing, memory, battery proxy); APK/AAB builds (debug + signed release; keystore via user); R8/minify not applicable (Godot) — instead: texture compression audit (ASTC), pck size trim, splash; crash triage via `logcat` + Godot logs; back-gesture handling; edge-to-edge; install/uninstall loops; migration test from TAGORA-era save if import is approved (default: none); privacy/store listing assets (screenshots from real device).
- **Outputs:** signed release candidate AAB + debug APK; test matrix report; size < budget; Play Console listing draft.
- **Dependencies:** Phase 6; keystore; store account.
- **Acceptance criteria:** zero crash/ANR in 30-min scripted play; install size ≤ target; cold start < 4 s; all matrix cells green; save survives kill/restart/upgrade.
- **Risks:** signing/keystore custody (R-07); device-specific TTS voice gaps (R-05); store review timing.
- **Required tests:** device matrix; soak test; upgrade-migration test; ANR/crash-free verification.
- **Effort:** 4–6 pd. **Gate:** release candidate.

## PHASE 8 — Final polish, release build and documentation
- **Objective:** ship-ready package + documentation.
- **Tasks:** polish pass (micro-animations, juice, edge cases, copy final); version 1.0.0; release notes; README + teacher guide + Google Play listing + content rating (Everyone); final documentation set = this planning folder + ADRs + asset credits + changelog; tag `v1.0.0`; post-release support note.
- **Outputs:** FIGULEXORA 1.0.0 AAB published (or delivered as build artifact if store not in scope), complete docs, repo tagged.
- **Dependencies:** Phase 7 green; store approvals.
- **Acceptance criteria:** checklist sign-off; artifact checksums recorded; all reports archived in `FIGULEXORA_PLANNING/release-1.0.0/`.
- **Risks:** store metadata rejection; last-minute copy changes breaking verbatim answer keys (freeze).
- **Required tests:** final smoke of release build; docs completeness review.
- **Effort:** 2–3 pd. **Gate:** release approval.

---

## Milestone summary
| Phase | Gate | Est. cumulative |
|-------|------|-----------------|
| 0 Audit | user approval | 1 pd |
| 1 Framework | id/keystore sign-off | 3–4 pd |
| 2 PoC | perf sign-off | 8–12 pd |
| 3 Structure | navigation freeze | 16–24 pd |
| 4 Content | content freeze | 22–33 pd |
| 5 Art | art sign-off | 32–51 pd |
| 6 Integration | feature freeze | 37–59 pd |
| 7 Device | release candidate | 41–65 pd |
| 8 Release | release | 43–68 pd |

**Critical path:** Phase 0 (approval) → Phase 1 (keystore/id) → Phase 2 (device perf) → Phases 3→4→6 (code) with Phase 5 (art) parallelizable from Phase 3.

**Definition of done (app-wide):** landscape-only; 95 verbatim questions; all 36 screens wired; zero TAGORA strings; offline; 3 verified devices; APK/AAB signed; docs complete.
