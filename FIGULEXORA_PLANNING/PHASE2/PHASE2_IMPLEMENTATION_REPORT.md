# PHASE 2 — IMPLEMENTATION REPORT (FIGULEXORA Android PoC)

**Date:** 2026-11-07 · **Phase boundary respected:** Yes — only the approved PoC sequence was built. No full app, no sessions, no character roster, no final art.

---

## 1. What was implemented

| # | Required sequence item | Status | Evidence |
|---|------------------------|--------|----------|
| 1 | FIGULEXORA Splash Screen | ✅ implemented | `scenes/splash/splash.tscn` + `scripts/screens/splash_screen.gd`; original SVG art `assets/art/backgrounds/bg_splash.svg`; brand wordmark drawn in-engine (Godot SVG importer drops `<text>` — see Known Issues); tap or 3.5 s auto-advance |
| 2 | FIGULEXORA Home Screen | ✅ implemented | `scenes/home/home.tscn` + `home_screen.gd`; cove backdrop (original SVG), gold-outlined FIGULEXORA wordmark, welcome panel with persisted stats (points/best streak/correct/wrong), Start Adventure CTA, How-to-Play overlay, reset-progress (2-tap confirm), Quit, points chip |
| 3 | 3D World Scene with 2D overlay UI | ✅ implemented | `scenes/world/world.tscn` + `world_screen.gd`; stylized low-poly original diorama built in code: terrain, dirt path, river, crashed plane, 7 palms, rocks, explorer figure, "JUNGLE MISSION 1–10" goal gate with floating rotating coin + Label3D; 2D cockpit HUD canvas: mission banner, points chip, YOUR JOURNEY panel, HOME / START SIMILE MISSION buttons; camera orbits on touch/mouse drag + wheel zoom |
| 4 | One representative PLAY question with timer and answer handling | ✅ implemented | `scenes/play/play.tscn` + `play_screen.gd`; EXACT source question: DOCX Session 1 / LEVEL 1 — "The children ran through the farm path like fast deer. What two things are being compared?" A. Children and deer (correct) B. Deer and trees C. Children and farms; 10-second TimerRing (10 s = DOCX PLAY MCQ rule); Unlimited retries; no hearts; first-try correct = 10 points, later correct = 0; wrong answer = "Try again!" + hint; wrong answers never cost points; explanation shown from DOCX |
| 5 | Local save capability | ✅ implemented | `scripts/services/save_service.gd` autoload `SaveService`; `user://figulexora.cfg`; backup-then-write flush; schema: points, correct, wrong, answered, streak, best_streak, figure, level; verified by probe + persistence across app restarts on Windows (see Screenshot Evidence: Home shows persisted 10 ☆ after re-run) |
| 6 | Android APK export | ✅ built & verified | `build/android/figulexora-debug.apk` — 28,720,165 bytes (27.4 MiB), arm64-v8a only |
| 7 | Physical Android installation and validation | ❌ NOT DONE | No device connected via adb; see PHASE2_ANDROID_TEST_REPORT.md |

## 2. Engineering decisions and deviations

1. **Original art only.** All art was created for this project (SVG splash/home backgrounds, app icon) or is procedural 3D geometry. No PDF image was reused, no TAGORA_dev asset was copied. Temporary-quality labels apply (see Known Issues #4).
2. **SVG `<text>` is not rendered** by Godot 4.7's SVG importer → brand wordmarks are Godot Labels with outlines; the wooden sign in the splash art carries no baked text.
3. **`handheld/orientation=0`** in `project.godot`. Please note: TAGORA_dev used `1` for portrait. `0` was verified as landscape by inspecting the built APK's manifest (`android:screenOrientation=0` = SCREEN_ORIENTATION_LANDSCAPE). This is *verified from the binary*, not assumed.
4. **Export preset deviations from TAGORA_dev:** orientation `"landscape"` (was `"portrait"`), package `ph.educ.figulexora`, label "FIGULEXORA", version 0.1.0/code 1, `exclude_filter` keeps planning docs/source documents/tools OUT of the APK (verified via aapt list: none present), ETC2/ASTC compression enabled (required by Android export).
5. **No git repo yet** — Git is not installed on this machine; `.gitignore`/`.gitattributes` prepared for later. No commits, no push (D-24 requires your auth approval for a remote later).
6. **Shot capture tool** (`tools/shot_runner.gd`) used to capture evidence; it was temporarily registered as an autoload for captures and then REMOVED from `project.godot`. File remains but is inert without `-- --capture`. `tools/shot.tscn` deleted. `tools/save_probe.gd/.tscn` remain as dev probes, documented, not exported.
7. **Rendering verified on Windows only** (Vulkan 1.3.240, Forward Mobile, Intel UHD Graphics). Android performance unknown until device test.

## 3. Files created (project)

`project.godot` · `export_presets.cfg` · `.gitignore` · `.gitattributes` · assets: 3 SVG · scenes: splash/home/world/play `.tscn` · scripts: `ui/ui_kit.gd`, `ui/figulexora_screen.gd`, `ui/timer_ring.gd`, `screens/{splash,home,world,play}_screen.gd`, `services/save_service.gd` · tools: `shot_runner.gd`, `save_probe.gd/.tscn` · screenshots: `FIGULEXORA_PLANNING/PHASE2/screenshots/0{1..5}.png` · reports: `FIGULEXORA_PLANNING/PHASE2/*.md`.

## 4. Test record (this machine)
| Check | Result |
|-------|--------|
| Headless boot of real project | ✅ ran, zero script errors |
| Windowed (Vulkan) run of all 4 screens | ✅ rendered; screenshots captured |
| Splash → Home (auto-advance) | ✅ exercised in capture run |
| Home → World | ✅ exercised in capture run (via direct scene change) |
| World → Play → correct answer → CONTINUE | ✅ exercised via `_on_answer(0)` call; feedback overlay shown |
| Points chip updates after answer | ✅ verified fixed (was broken; see Known Issues #2) |
| Save persists across process restarts | ✅ verified via probe + Home chip showing 10 after re-run |
| Wrong-answer path | ❌ not exercised in UI capture (code path reviewed only) |
| Timer expiry path | ❌ not exercised (code path reviewed only) |
| On-device (Android) | ❌ not possible — no device connected |

## 5. Honest status
**Built and verified as a Godot project. Verified visually on Windows (Vulkan). NOT verified on Android yet.** Phase 2 is complete from an implementation standpoint only after the on-device checklist in `PHASE2_ANDROID_TEST_REPORT.md` passes — which requires your phone. I have not done (and will not fabricate) that pass.
