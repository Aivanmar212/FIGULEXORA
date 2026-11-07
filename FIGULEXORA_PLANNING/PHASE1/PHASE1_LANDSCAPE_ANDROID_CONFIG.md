# PHASE 1 — LANDSCAPE ANDROID CONFIGURATION SPECIFICATION

**Verified today (read-only):** FIGURIXORA workspace contains no `project.godot` yet. The reference configuration below is taken from `D:\TAGORA_dev` (marked ⬤ current) and restated as the FIGULEXORA target (marked ➜ target). Values not yet validated on-device are marked 🟡 and must be confirmed in the Godot 4.7 editor — **no value is to be typed into `project.godot` by guessing.**

---

## 1. `project.godot` target configuration (Phase 1 deliverable to ratify)

```
config_version = 5
[application]
config/name        = "FIGULEXORA"                     ➜ (⬤ "TAGORA")
config/description = "FIGULEXORA — The Great Language Adventure. Learn simile, metaphor and personification through a jungle adventure." ➜ (⬤ analogue)
config/version     = "1.0.0"                          ➜ (⬤ "0.1.0")
run/main_scene     = "res://scenes/main/main.tscn"    ➜ (⬤ same pattern)
config/features    = PackedStringArray("4.7", "Mobile")  ⬤ ✔ (4.7 features tag present)
config/icon        = "res://assets/ui/app_icon.svg"   ➜ (⬤ same path pattern; new art Phase 5)
boot_splash/show_image = false                        ⬤ ✔

[autoload] (⬤ pattern retained; names unchanged)
SaveManager, ProgressManager, QuestionManager, AudioManager, NarrationManager, GameManager, WorldDirector

[display]
window/size/viewport_width          = 1920            ➜ (⬤ 1080)
window/size/viewport_height         = 1080            ➜ (⬤ 1920)
window/size/window_width_override   = 960             ➜ (⬤ 540; dev window, optional)
window/size/window_height_override  = 540             ➜ (⬤ 960)
window/stretch/mode                 = "canvas_items"  ⬤ ✔
window/stretch/aspect               = "expand"        ⬤ ✔
window/handheld/orientation         = LANDSCAPE       ➜ (⬤ 1 = portrait; 🟡 exact landscape enum "0" to be set ONLY via Editor → Project Settings → Display → Window → Handheld → Orientation = Landscape; do NOT hand-edit integer blindly)

[rendering]
renderer/rendering_method = "mobile"                  ⬤ ✔ (validated in TAGORA_dev; device validation gate in Phase 2)

[input] ⬤ keys unchanged (move_forward/back/left/right + deadzone 0.2 = WASD+arrows)

[input_devices] ⬤ unchanged defaults
```

**Why `canvas_items` + `expand` (not `viewport`):** KEEPS text sharp at native device resolution; no letterboxing; matches TAGORA_dev production config; correct for the illustrated 2D-UI-over-3D pattern (report PHASE1-01).

**Why 1920×1080 logical viewport:** the user ratified 1920×1080 as reference (approved §A.4); HUD fonts scale from it; `stretch/aspect=expand` covers other landscape ratios via anchor growth (safe-area rules in PHASE1-09).

## 2. Landscape orientation — implementation rules
1. Desktop/Editor dev window stays resizable; orientation only constrains handheld.
2. **Android preset** is the enforcement point: `screen/orientation = "landscape"` 🟡 propose; verify exact accepted string in the Godot 4.7 export dialog (options include landscape/portrait/sensor variants); do not invent a value not offered by the editor.
3. **Strict lock (approved §C.3):** user-selectable "sensorLandscape" is NOT enabled; rotation to portrait must do nothing.
4. Orientation is also declared in the manifest Godot generates (`app_metadata.orientation`); no manual manifest edits — Godot owns it.
5. Acceptance device check: rotating the device while the APK runs must keep the UI landscape (Phase 2 test T-02).
6. `boot_splash/show_image=false` hides any engine splash; branded intro is S01 (custom scene), shown instantly.

## 3. Export presets — target `export_presets.cfg`

| Field | ⬤ Current (TAGORA_dev) | ➜ FIGULEXORA target |
|-------|------------------------|---------------------|
| preset.0 name | "Android" | "Android (landscape)" or keep "Android" |
| export_path | `build/android/tagora-debug.apk` | `build/android/figulexora-debug.apk` (builds stay out of git) |
| export_filter | all_resources | all_resources, exclude `FIGULEXORA_PLANNING/`, `docs/`, `tools/dev_*` |
| architectures | arm64-v8a only | keep arm64-v8a (98% coverage); add x86_64 ONLY for emulator CI (🟡 optional) |
| package/unique_name | `com.tagora.tagora` | **🔴 D-01: `ph.educ.figulexora` (approved-leaning §C.1)** — confirm |
| package/name | "TAGORA" | **"FIGULEXORA"** |
| package/signed | true | true for release (keystore user-held — 🔴 D-03); debug builds use built-in debug keystore, passwords NEVER stored |
| version/code / name | 1 / "0.1.0" | 1 / "1.0.0" at release |
| screen/orientation | `"portrait"` | **`"landscape"`** 🟡 verify dialog string |
| screen/support_* | all true | all true |
| screen/immersive_mode | true | true |
| launcher icons | empty | adaptive fg/bg 432 px + main 192 px from PDF key art — **🔴 D-23 approval of icon art**; path `res://assets/ui/icon_*.png` |
| keystore/release* | empty | **empty by policy — user injects at release time; never committed** |
| gradle_build | false | false (Godot single-APK path) — revisit only if plugin needs force it (documented reason required) |
| graphics/opengl_debug | false | false |
| xr_features | 0 | 0 |

**Release build:** AAB via same preset with `export_format=1` 🟡 confirm in dialog; Google Play requires AAB (approved §C.6 D-06 pending store decision).

## 4. Target devices & minimums (proposed 🟡)
- minSdk 24 (Android 7.0) — covers ~99% active devices; Godot 4.x baseline compliant
- targetSdk: latest stable the Godot 4.7 export template declares (verify; do not hand-set beyond template)
- Screen support: small/normal/large/xlarge all true (landscape phones + tablets)
- RAM floor: 2 GB (with 3D world suspended on budget devices — WorldDirector already supports suspend)
- GPU: Vulkan (Mobile renderer); fallback Compatibility export only if Phase-2 device test fails (🔴 D-20)
- Test matrix (Phase 7): ≥2 phones (low/mid) + 1 tablet; Android 9→15; installed via `adb` / internal share

## 5. Permissions (inventory — each must appear in <uses-permission> only if listed)
Godot Android template requests: INTERNET (only if enabled — **set `internet=false`** unless required; offline app ⚪ avoids it), plus audio recording NO, camera NO, location NO. **Target: zero sensitive permissions** 🟡 verify in merged manifest before release (report PHASE1-ACCEPTANCE).

## 6. Resource budget (gates)
| Metric | Budget | Measured in |
|--------|--------|-------------|
| APK (debug) | ≤ 45 MB | Phase 2 |
| APK (release, stripped) | ≤ 30 MB | Phase 7 |
| AAB | ≤ 45 MB | Phase 7 |
| Runtime RAM | ≤ 250 MB | Phase 7 |
| Cold start → interactive | ≤ 4 s | Phase 7 |
| Frame rate | ≥ 55 fps mid-tier | Phase 2 |

## 7. Verified vs unverified — explicit status
- ✅ Verified: current TAGORA_dev values (§1–§3 tables, read from files today)
- 🟡 Proposed: application id, icon paths, aab format — await user/editor confirmation 🔴 D-01, D-23
- ❌ Not tested: on-device orientation lock, manifest permission merge, install size — all Phase 2/7
- ⚪ Assumed: Vulkan present on min-spec device (Phase-2 test will disprove if wrong → Compatibility fallback)
