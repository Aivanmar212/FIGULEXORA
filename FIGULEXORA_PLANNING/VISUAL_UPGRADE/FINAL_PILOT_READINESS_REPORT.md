# FIGULEXORA — FINAL PILOT READINESS REPORT

**Date:** 2026-11-09
**Release under review:** v1.0.0-pilot, Android landscape, Godot 4.7.2
**APK:** `build/android/FIGULEXORA_v1.0.0_PILOT_android.apk` — 55,787,792 bytes, signed debug
**Verdict:** **Ready for client presentation and supervised pilot testing on a physical Android device.** Not yet cleared for unrestricted public release (device QA and the FBX provenance item remain open).

---

## 1. What this pass delivered

A complete visual redesign of the running application, not a prototype:

* New design system in the actual `UIKit` used by all 25 screens (glass HUD, white cards, depth buttons, Baloo 2 + Nunito, client blue/yellow).
* Rebuilt compositions for splash, welcome (new + returning), home, survivor selection, naming, how-to, settings, badges, progress, bag, session hub, LEARN, EXPLORE header, SIMULATE, PLAY, session end, story/story-intro, lessons, mini-lesson, mastery, finale, world map, mission maps, plus both modal overlays.
* Six new original SVG backdrops (splash, three mission environments, mastery, finale) and a corrected 3D island palette.
* Shared page scaffold so secondary screens cannot drift apart visually.

## 2. Regression status — 512 / 512

| Suite | Checks | Failed |
|---|---|---|
| `flow_test` | 34 | 0 |
| `m3_test` | 146 | 0 |
| `m4_test` | 163 | 0 |
| `nav_flow_test` | 49 | 0 |
| `nav_stabilization_test` | 120 | 0 |
| **Total** | **512** | **0** |

All five suites were re-run after the final code change. No test was modified, skipped or loosened in this phase.

## 3. Gameplay and content preservation

Verified by code review and by the suites above:

* 95 approved questions and their answers/hints untouched (no content files edited).
* Correct-answer logic, retry, hints, timers, scoring, hearts unchanged.
* Solo and Group modes, roster naming and turn order unchanged.
* LEARN → EXPLORE → SIMULATE → PLAY gating, unlock chain, mastery and finale routing unchanged.
* Save keys, resume state, crash-story/intro flags and badge awards unchanged — **no production save was reset**.
* Every node-name contract used by tests and navigation is intact.

## 4. Visual QA evidence

* 24 post-redesign captures in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/ui_modernization/` (01–21 plus `18b_explore`, `18c_lessons`, `19a_session_end`).
* Before images remain in `current_app_screens/` for side-by-side comparison.
* 15 defects found by inspecting the running app were fixed and re-verified (full list and causes in `PREMIUM_UI_UX_REDESIGN_AUDIT.md` §3 and `COMPLETE_SCREEN_BY_SCREEN_VISUAL_QA.md`).
* Documented residuals: stylised low-poly world diorama, approved-but-simple vector characters, small text at 540p capture scale, explore object buttons still fairly plain.

## 5. Android build

* Exported with `--export-debug` for the existing `Android` preset; `[ DONE ] export`, `Signed`, `Verifying APK...` all succeeded.
* Landscape is now explicit in `project.godot` (`handheld/orientation=0`).
* Icon/HUD/dock respect computed safe-area insets; every overlay is full-rect anchored.
* See `ANDROID_UI_VALIDATION_REPORT.md` for measurements, the stress points (header medallions, soft keyboard) and the exact device checklist.

## 6. Known limitations and open items

| # | Item | Impact | Owner / next step |
|---|---|---|---|
| 1 | No physical Android device run in this environment | touch, keyboard, notch, 20:9/tablet and frame pacing unverified | run §10 checklist of the Android report |
| 2 | Header medallions are 68–78 design px (~5mm on a 6.4" phone) | possible mis-taps | raise floor to 84 if testers report it |
| 3 | Soft keyboard may cover the naming field | entry friction on small phones | verify on device; add resize/scroll-into-view then |
| 4 | `assets/characters/3d/*.fbx` have no recorded license | blocks commercial distribution | identify source or replace with original models (license register §6) |
| 5 | World-map diorama is stylised procedural geometry | art direction ceiling | optional hand-painted environment pass |
| 6 | Crash-story modal and several interaction states were code-rebuilt and test-covered but not visually captured | unverified pixels | capture in the next QA pass (a capture run stalled in this environment and was terminated) |
| 7 | Explore object buttons are utilitarian gold pills | weakest screen for "premium" feel | optional icon-tile pass |

## 7. How to reproduce this verification

```bash
G="/c/Godot/Godot_v4.7.2-stable_win64_console.exe"

# regression
for t in flow_test m3_test m4_test nav_flow_test nav_stabilization_test; do
  "$G" --headless --path . "tools/$t.tscn" -- "--${t//_/-}"
done

# screen captures (23-24 images)
"$G" --path . tools/shot_runner.tscn -- --capture-ui-modernization

# android build
"$G" --headless --path . --export-debug "Android" \
  build/android/FIGULEXORA_v1.0.0_PILOT_android.apk
```

## 8. Recommendation

Present the build to the client with this document set. Schedule one supervised pilot session on a real handset to close items 1–3, then either clear the FBX provenance (item 4) or replace those models before any commercial release. None of the open items affects the educational flow or the 512-check guarantee.
