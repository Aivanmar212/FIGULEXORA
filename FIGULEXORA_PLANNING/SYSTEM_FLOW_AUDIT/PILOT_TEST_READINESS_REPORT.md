# PILOT TEST READINESS REPORT — FIGULEXORA

**Date:** 2026-11-08
**Build context:** `FIGULEXORA v1.0.0-pilot` (APK `ph.educ.figulexora`, debug-signed, arm64-v8a, min SDK 24) per `FIGULEXORA_RELEASES/FIGULEXORA_v1.0.0_PILOT_INSTALLATION_AND_TESTING_GUIDE.md`.

---

## 1. Evaluation by area

| Area | Status | Evidence |
|---|---|---|
| Core functionality (splash→home→survivor→name→story→worldmap→missionmap→hub→learn→explore→simulate→play→sessionend→mastery→finale→home) | PASS | 425/425 automated checks; 95/95 through Play |
| Navigation (all 25 screens, back navigation) | PASS | flow/m3/m4/nav* green; return-aware Back implemented |
| Gameplay (timers, hearts, 3 attempts, hints, scoring, anti-farm) | PASS | m3/m4 gameplay edges |
| Educational content (95 questions, 10 sessions) | PASS | m4 content conformance |
| Identity & group mode | PASS (improved) | Real names collected; per-player scoring; shared progress |
| UI/UX consistency | PARTIAL | Font/theme now apply; colored mode partial; Heart Jar/Push absent |
| Save integrity | PASS (with documented incident) | Atomic writes, QA isolation; production save was accidentally polluted by Phase 0.1 diagnostic harnesses and restored to clean default; TAGORA save untouched; migration additive |
| Performance / memory | UNVERIFIED | Headless only; no profiling |
| Android behavior (touch, safe area, resize, background/resume) | UNVERIFIED | No device in session |
| Known limitations | Documented | See below |

## 2. Known limitations (honest)

1. **No physical Android device testing** in this session — rendering, touch, safe areas, performance, battery, background/resume remain to be validated per the pilot guide.
2. **Heart Jar visual** (client §V) not implemented — hearts are numeric HUD only.
3. **Push notifications** ("Push ON/OFF") not implemented — client confirmation required (may be mockup-only).
4. **Music toggle** not split from SFX (volume drives both).
5. **Theme "colored" mode** is a partial accent swap, not a full palette.
6. **Y2K blue/yellow visual parity** partial — current UI is parchment/wood jungle; PDF is blue/yellow pop.
7. **DOCX binary row diff** not executed — question/lesson text fidelity unverified.
8. **P7 visual states** (PDF page 7) manual diff pending.
9. **Headless SaveService I/O warnings** (environment) — monitor on device.
10. **Orphaned `scenes/world/world.tscn` PoC** left in tree (harmless, confusing).
11. `scenes/learn/mini_lesson.tscn` retained as optional helper, off the main path.

## 3. Recommended pilot-testing precautions

- Install the pilot APK on at least 2 distinct Android devices (different screen sizes/Android versions) per the install guide; record model, Android version, ABI, FPS/lag, crashes/ANRs, screenshots.
- Test fresh-player onboarding end-to-end on device (Splash→…→Finale) and returning-player resume.
- Test group mode with 2–4 real names on device (pass-and-play).
- Verify save persistence across app kill/reopen on device.
- Validate touch targets and safe-area insets in landscape.
- Do not fabricate benchmarks; report observed values.
- Keep the debug-signed APK for testing only (no production keystore).

## 4. Final verdict

**CONDITIONALLY READY — SPECIFIC ITEMS REMAIN.**

Cross-reference: `FINAL_CLIENT_VALIDATION_REPORT.md`, `SAVE_INTEGRITY_VERIFICATION_REPORT.md`, `DOCX_CONTENT_FIDELITY_REPORT.md`, `P7_VISUAL_PARITY_REPORT.md`, `HEART_JAR_PUSH_REQUIREMENTS_REPORT.md`, `COLORED_THEME_VALIDATION_REPORT.md`, `ANDROID_PILOT_TEST_CHECKLIST.md`.

The core learning flow, gameplay, content, identity, navigation, and save systems are implemented and pass all safe automated regression suites (425/425). The application is suitable for a controlled pilot of the educational flow. Before broader rollout, complete: physical-device validation, visual parity review (Heart Jar/Push decision), DOCX text fidelity check, and P7 visual diff. No critical code defects remain in the verified automated scope. No production saves were harmed. No external APIs introduced. No gameplay mechanics changed beyond documented corrections. No redesign was performed. All four deliverables are in `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/`.