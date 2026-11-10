# ANDROID PILOT TEST CHECKLIST — FIGULEXORA

**Date:** 2026-11-08
**APK:** `FIGULEXORA_RELEASES/FIGULEXORA_v1.0.0_PILOT_android.apk` (package `ph.educ.figulexora`, version 1.0.0-pilot, code 3, min SDK 24, target SDK 36, ABI arm64-v8a, debug-signed)
**Status:** Physical device not available in this session. All items below are **PENDING** (manual procedure provided). No device results fabricated.

---

## A. Install & launch
- [ ] Sideload APK; install succeeds (ADB optional: `adb install -r ...`).
- [ ] App launches in landscape; no crash on cold start.
- [ ] Splash → Home (new player) or Home (returning).

## B. Fresh player
- [ ] Name entry (solo) → Home → SOLO → Survivor → Name → Story (plane crash) → WorldMap → Lessons redirect (intro not seen).
- [ ] Complete 6-page intro (NEXT/SKIP) → WorldMap.
- [ ] Crash Site → Story → YES → SIMILE Mission Map.
- [ ] Mission Map band/node navigation; locked nodes show toast.
- [ ] Session Hub LEARN/EXPLORE/SIMULATE/PLAY gate (PLAY locked until LEARN+EXPLORE).
- [ ] Complete one full session → SessionEnd shows milestone copy + stats → next mission bridge.

## C. Returning player
- [ ] Splash → Home (CONTINUE visible).
- [ ] CONTINUE → WorldMap (if intro_seen) or Lessons (if mid-intro).
- [ ] Progress/badges/settings persist after kill/reopen.

## D. Layout & touch
- [ ] No clipping/overlap in landscape on 2+ screen sizes.
- [ ] Touch targets usable (buttons, markers, nodes, chips).
- [ ] Safe-area insets respected (notch/gesture bar).
- [ ] Text readable at font sizes.

## E. Solo & group
- [ ] Solo: name + survivor persist; scoring/points.
- [ ] Group: 2–4 survivors, sequential naming, pass-and-play, per-player scores, no farming.

## F. Gameplay
- [ ] Timers (mcq/mastery 10s; typed/typed2/arrange 30s) count down; timeout handling.
- [ ] Hearts (3/session) decrement; game over at 0 → continue.
- [ ] 3 attempts; hint; answer reveal on 3rd.
- [ ] First-try scoring; replay awards 0.
- [ ] Feedback copy + SFX.

## G. Results & progression
- [ ] Session completion → SessionEnd → correct bridge (simile→metaphor, metaphor→personification, personification→mastery, mastery→finale).
- [ ] Mission unlock chain; Mastery 5/5 → Finale 2-stage → Home.
- [ ] Badges award at thresholds.

## H. Settings
- [ ] Sound toggle, volume, theme, font size persist and apply after restart.

## I. Save/load
- [ ] Fresh init; returning restore; interrupted-session recovery (kill mid-play).
- [ ] No data loss across restarts.

## J. Performance
- [ ] Scene load times acceptable; no ANR; memory stable over 30-min session.
- [ ] 3D diorama (WorldMap) renders acceptably.

## Recording
For each device: model, Android version, ABI, install result, FPS/lag, crashes/ANRs, screenshots/video, pass/fail per area. Do not fabricate.