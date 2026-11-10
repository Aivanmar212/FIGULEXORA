# ANDROID_PILOT_READINESS_REPORT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (FIGULEXORA, Godot 4.7.2, Mobile features)  
**Status:** **Conditionally ready for controlled pilot preparation** — core functionality, content, progression, save behavior, and modal flows are regression-verified on desktop (QA-isolated). **Physical Android device validation is still required before pilot deployment.**

## 1. Automated readiness (passed)
| Area | Evidence | Result |
|---|---|---|
| Regression baseline | flow 34, m3 146, m4 163, nav_flow 49, nav_stabilization 120 (`--qa-fresh-profile --qa-fresh-reset`) | **512/512 pass, 0 fail** |
| Educational content/rules | m3/m4/flow (95 questions, timers/types, scoring, simulate/practice rules, mastery/finale paths) | Pass |
| Progression/unlocks | nav suites + m3/m4 progression checks | Pass |
| Solo/Group | nav_stabilization group/solo modal + identity/progression checks; existing group mechanics preserved | Pass |
| Save/resume/migration | Save schema v3 crash-story controlled migration; transition acks additive/persistent; no production save modification in tests | Pass |
| Story/transition modals | CRASH SITE modal + figure-completion/mastery transition modals (genuine triggers, no premature open, back/close safe, ack persistence/restart-pending) | Pass |
| Intro flow | New splash→welcome→home/start/continue implemented; 512 baseline unaffected | Pass (automated baseline) |

## 2. UI/UX modernization delivered
- Global premium design-system refinements in `UIKit` (consistent surfaces/buttons/chips, backward-compatible).
- Modernized Splash + new Welcome screen (branding, hero, “Welcome, Explorer!”, Start/Continue for saved progress, subtle animation/auto-advance + tap/continue).
- Reusable modal system for crash and adventure transitions (dim/blocked, scrollable).
- Representative GUI captures: `VISUAL_UPGRADE/screenshots/ui_modernization/` and `SYSTEM_FLOW_AUDIT/screenshots/adventure_transition_modals/` (`err=0`).

## 3. Android/mobile risks (not yet validated)
| Risk | Current state | Required action |
|---|---|---|
| Physical safe areas (notch/cutouts/rounded corners) | `safe_margins()` implemented; desktop behavior only observed | Test on real Android devices (multiple aspect ratios). |
| Touch targets & interaction | UIKit touch constants exist; custom controls not fully device-audited | On-device UX pass; enlarge any cramped targets. |
| Keyboard/IME overlap | Player naming/typed answers use text input | Verify on Android keyboard (portrait/landscape behaviors). |
| Performance (3D World Map, transitions, modals) | No Android profiling in this pass | Profile on target pilot hardware; optimize if frame drops/audio stutter. |
| Orientation | Project 1920×1080, `canvas_items`/`expand` (landscape) | Confirm client-required orientation; implement portrait reflow only if required (major change). |
| Audio | Autoload audio preserved | Validate music/SFX/context on Android devices/speakers/headphones. |
| Visual parity | Desktop GUI captures; agent cannot verify PDF pixel parity | Human review vs `Blue Yellow Y2K Project Presentation.pdf` + on-device readability. |
| Save behavior on device | ConfigFile `user://` logic verified in QA/desktop paths; production not touched | Validate install/upgrade/migration on Android app data path; back up pilot profiles. |

## 4. Pilot readiness checklist (before controlled pilot)
- [ ] Run full regression on release candidate build config (if different from editor/headless).
- [ ] Export Android build; install on target devices.
- [ ] Fresh install: splash→welcome→start→solo/group→character→name→lessons/crash modal→first mission→play/simulate→completion modal→save/resume.
- [ ] Upgrade/migration test using a copy of a real/representative legacy profile (never on production original without backup) — especially crash-story schema v3 recovery case.
- [ ] Group mode end-to-end on device.
- [ ] Complete at least Simile→Metaphor→Personification→Mastery path on device (or scripted QA states) and verify modals/rewards/progression.
- [ ] Verify no external API calls; offline operation.
- [ ] Confirm text readability, child-friendly tap targets, and no blocking UI overlaps.
- [ ] Capture device screenshots/video evidence for pilot sign-off.

## 5. Known limitations
- Full bespoke redesign of every gameplay sub-screen not completed in this pass; global UIKit + targeted intro/modal modernization applied.
- “Finale completion modal” evidence uses the existing `FinaleScreen` two-stage completion experience (and mastery completion modal) per implemented flow; PDF form-factor nuances require manual confirmation.
- DOCX binary not programmatically diffed in-session; runtime uses existing DOCX-derived content (no invented copy). Human content sign-off recommended.

## 6. Recommendation
Proceed to **controlled Android device QA** using the passing 512-check baseline build. Do **not** treat desktop GUI captures as proof of Android readiness. Fix any device-specific layout/input/performance issues, then run a final pilot build verification.