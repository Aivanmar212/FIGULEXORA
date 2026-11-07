# FIGULEXORA v1.0.0-pilot — Installation & Pilot Testing Guide

**APK:** `FIGULEXORA_RELEASES/FIGULEXORA_v1.0.0_PILOT_android.apk`  
**Package:** `ph.educ.figulexora` | **Version:** `1.0.0-pilot` (code 3) | **Min SDK:** 24 | **Target SDK:** 36 | **ABI:** arm64-v8a (lib present) | **Signing:** debug/testing (Godot default debug keystore; **no production keystore**)  
**SHA-256:** `90104F00311F0722646CB13A1FF828D88ACEF426D92F5B5044165BCD21D036B6`  
**Previous releases preserved:** `FIGULEXORA_v0.1.0_android.apk`, `FIGULEXORA_v0.2.0_M2_android.apk` (not overwritten)

## 1. Install (sideload)
1. Copy `FIGULEXORA_v1.0.0_PILOT_android.apk` to the Android device.
2. Enable install from the chosen source if prompted (Files/Drive/browser/ADB), then install.
3. If upgrading from a previous FIGULEXORA build, Android may replace the app; local save behavior depends on device/package state — for clean pilot data, uninstall old test builds first **only if** losing prior test saves is acceptable.
4. Launch **FIGULEXORA**. Use **landscape** orientation.

**ADB (optional):** `adb install -r FIGULEXORA_v1.0.0_PILOT_android.apk`

## 2. Pilot test checklist (prioritized)
### Core flow
- [ ] Splash → Home loads; **OK · TAP TO BEGIN** works.
- [ ] **SOLO** and **GROUP** start survivor selection; all 8 survivors (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie) visible/selectable.
- [ ] Name entry → story/lessons → crash-site briefing → **CONTINUE TO THE MAP** → world map.
- [ ] Home **CONTINUE** resumes to world map after progress exists.

### Learning & gameplay
- [ ] World map markers/locks: Simile → Metaphor → Personification → Mastery → Home.
- [ ] Mission map shows 10 numbered levels/bands, paths, locked/unlocked/current states; node/session hub opens.
- [ ] Session hub: **LEARN / EXPLORE / SIMULATE / PLAY**. PLAY locked until LEARN+EXPLORE done.
- [ ] **EXPLORE** interactions work (hotspot/match/passage/classify/sort modes encountered across sessions).
- [ ] **SIMULATE** is untimed and awards no points/mission progress.
- [ ] **PLAY**: MCQ 10s; typed/typed2/arrange 30s; Mastery 10s. Correct/wrong feedback, retry, no hearts. First-try scoring; no duplicate rewards on replay.
- [ ] **Session endings** show correct message, fire once, route correctly (next session/mission/mastery/finale). Complete/verify representative sessions incl. 3,6,9,10.
- [ ] **Mastery** (5 pieces) completes → finale 2-stage → Home; story complete.

### Modes & persistence
- [ ] **Group (2–4):** pass-and-play names, individual scores, no duplicate farming, resumes sensibly. (Shared lives not implemented.)
- [ ] Close/reopen app: progress/settings/badges/ending states persist; resume behaves correctly.

### Supporting screens & UI
- [ ] **How to Play** (7 steps), **My Progress**, **My Badges**, **Explorer Bag**, **Settings** — all controls work; stats are real (not placeholders).
- [ ] Settings: music/SFX volume/mute persist; category/rank controls behave as implemented.
- [ ] No dead-end buttons; Back/Home/Exit confirm behave.
- [ ] Layout readable in landscape; no critical clipping/overlap; touch targets usable.

### Audio/visual (M6)
- [ ] SFX play (tap/correct/wrong/complete/transition). Music/ambience play per context and respect mute/volume.
- [ ] 3D/visual scenes render acceptably; transitions/feedback present.

## 3. Record pilot evidence
For each device: model, Android version, ABI, install result, FPS/lag observations, crashes/ANRs, screenshots/video of key issues, and pass/fail per checklist area. **Do not fabricate benchmarks.**

## 4. Known limits (read before pilot sign-off)
- Automated-tested on Windows/headless logic: M4 155/155, M3 146/146, M2 flow 25/25. Screenshots are engine output (human review advised).
- **Not Android-device-tested in this build session.** Real-device rendering, touch, safe areas, performance, battery, and background/resume need pilot validation.
- Content validated vs ported JSON + manifest matrix; **live DOCX-binary row diff not executed** here.
- Music/ambience are **original synthesized loops** (functional) — not commercial tracks.
- Shared-lives group rule unresolved/not implemented. See `M3_KNOWN_ISSUES.md` / final report.
