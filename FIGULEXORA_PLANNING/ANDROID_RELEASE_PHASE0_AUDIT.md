# FIGULEXORA — Phase 0 Read-Only Audit & Optimization Plan

**Date:** 2026-11-22  
**Project:** `D:\FIGURIXORA`  
**Engine:** Godot 4.7.2-stable  
**Audit status:** COMPLETE — no production file was modified  
**Implementation status:** NOT STARTED — awaiting approval

---

## 0. Executive Summary

- The shipped pilot APK is `PILOT_DELIVERY/FIGULEXORA_ANDROID_COMPATIBILITY_FIX.apk`:
  **65,202,338 bytes (62.18 MiB)**, package `ph.educ.figulexora`, version
  `1.0.4-pilot` (code 7), minSdk 24, target/compileSdk 36, landscape,
  `arm64-v8a` + `armeabi-v7a`.
- That APK is **stale**. It predates the approved illustrated world map and the
  new fantasy main-menu art. A measurement-only export of the current working
  tree is **73,285,853 bytes (69.89 MiB)**. This is the correct BEFORE baseline
  for optimization.
- **65.6% of the current APK is native Godot libraries**: 141.52 MiB
  uncompressed / 48.06 MiB compressed. The single largest size lever is ABI
  selection. Dropping `armeabi-v7a` saves **24.71 MiB compressed**.
- **9.01 MiB of the APK is imported 3D `.scn` data**. Of that, **6.71 MiB is an
  unused Quaternius character pack**. The shipping adventure map is the **2D
  illustrated map** (`world_map.tscn` → `world_map_illustrated.gd`). The 3D map
  and 3D character stage are a rollback path, not part of the shipping flow.
- **1.03 MiB of the APK is redundant source SVGs** for the illustrated
  adventurers. The game loads only the PNGs.
- **0.87 MiB is unused legacy background art** with no runtime references.
- Audio is already IMA-ADPCM compressed (0.54 MiB total). No audio work is
  needed.
- Recommended safe package (both ABIs, keep 3D rollback): **~61.28 MiB**,
  slightly smaller than the shipped APK despite the new art.
- Recommended release package (arm64-only + safe excludes + 1× hero art):
  **~35.03 MiB projected**, about **50% smaller** than the current-tree
  baseline. This is a projection, not a measured AFTER.
- **Two release blockers are outside code:**
  1. **No production signing identity exists.** The preset uses the Godot debug
     keystore. A debug-signed APK cannot be the final production release.
  2. **No hardware-accelerated Android device or emulator is available.**
     Android cold start, warm start, transition times, memory and FPS are
     **NOT MEASURED**.
- Baseline automated tests: **576 checks, 1 failure**. The failure is a stale
  test assertion (`m4_test.gd` expects save schema 3; the current schema is 5),
  not an app regression.

---

## 1. Method and Constraints

- The audit was read-only: no production script, scene, asset, `project.godot`
  or `export_presets.cfg` was modified.
- A measurement-only APK was exported to:
  `C:\Users\aivan\AppData\Local\Temp\opencode\FIGULEXORA_PHASE0_CURRENT_TREE.apk`
  - SHA-256: `04B599C01E3B8E4EC4589A37B1FDD663BBDB247F279091ED00AE5072E1CD2A2A`
  - This build is **debug-signed** and is not a release candidate.
- Tests were run with the QA profile
  (`--qa-fresh-profile --qa-fresh-reset`), so production save data was not
  touched.
- No external API, analytics, online service or new dependency was introduced.
- The working tree contains uncommitted user work (358 changed/untracked
  entries, mostly planning screenshots). Nothing was reverted.

---

## 2. Project Configuration

| Item | Value |
|---|---|
| Engine | Godot 4.7.2-stable |
| Renderer | `gl_compatibility` (desktop + mobile) |
| Design viewport | 1920×1080 |
| Window override | 960×540 |
| Stretch | `canvas_items`, aspect `expand` |
| Main scene | `res://scenes/splash/splash.tscn` |
| Orientation | Landscape-only (`screen/orientation="landscape"`) |
| Immersive mode | On |
| Screen support | small / normal / large / xlarge |
| Package ID | `ph.educ.figulexora` |
| Version | `1.0.4-pilot`, versionCode 7 |
| minSdk / target / compile | 24 / 36 / 36 |
| ABIs | `arm64-v8a`, `armeabi-v7a` |
| Export filter | `all_resources` |
| Script export mode | 1 (binary tokens) |
| Texture import | ETC2/ASTC enabled; 126 lossless, 15 VRAM-compressed |
| Release keystore | **Godot debug keystore** (blocker) |

**Autoloads:** `SaveService`, `PlayerCharacter`, `Content`, `ThemeBootstrap`,
`AudioManager`.

**Architecture:** small script-driven scenes; most UI is built procedurally in
`_ready()` through `UIKit` and `FigulexoraScreen`. Content is 95 PLAY questions
plus 10 session records loaded from JSON at startup. Save data is a
`ConfigFile` at `user://figulexora.cfg` with a `.v1.bak.cfg` backup, schema 5,
and a separate QA profile.

**Shipping screen chain:** splash → welcome → home / lessons / world map →
mission map → story / play → session end → hub / mastery / finale. Home is the
main menu.

---

## 3. Baseline APK Measurements

### 3.1 Shipped APK

| Metric | Value |
|---|---|
| Path | `PILOT_DELIVERY/FIGULEXORA_ANDROID_COMPATIBILITY_FIX.apk` |
| Size | 65,202,338 bytes / 62.18 MiB |
| SHA-256 | `2A56B632C0E7CE54C520E1C0A8DA6A7E8754AC30234098BAC730D74B61CF53D2` |
| Package / version | `ph.educ.figulexora` / `1.0.4-pilot` (7) |
| Native code | `arm64-v8a`, `armeabi-v7a` |
| Signature | APK Signature Scheme v2 + v3 |
| Signer | `CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL` |
| Cert SHA-256 | `617be2eeee142cdd110df6d480e134dde0d5f999498ef191c2896a83a22f4869` |
| Classification | **Not a production release** (debug certificate) |

### 3.2 Current Working-Tree Baseline

| Metric | Value |
|---|---|
| Path | `C:\Users\aivan\AppData\Local\Temp\opencode\FIGULEXORA_PHASE0_CURRENT_TREE.apk` |
| Size | 73,285,853 bytes / 69.89 MiB |
| SHA-256 | `04B599C01E3B8E4EC4589A37B1FDD663BBDB247F279091ED00AE5072E1CD2A2A` |
| Package / version | `ph.educ.figulexora` / `1.0.4-pilot` (7) |
| Native code | `arm64-v8a`, `armeabi-v7a` |
| Signature | Debug certificate (measurement build only) |
| Delta vs shipped | +8,083,515 bytes, because it includes the approved new art and current world-map assets |

### 3.3 APK Composition (Current Tree)

| Top-level group | Files | Uncompressed MiB | Zipped MiB |
|---|---:|---:|---:|
| `lib/` | 4 | 141.52 | 48.06 |
| `assets/` | 549 | 21.27 | 19.79 |
| `classes.dex` | 1 | 4.90 | 1.70 |
| `res/` | 69 | 0.12 | 0.10 |
| `META-INF/` | 3 | 0.16 | 0.06 |
| `resources.arsc` | 1 | 0.04 | 0.04 |
| `kotlin/` | 8 | 0.03 | 0.01 |
| Other | 3 | <0.01 | <0.01 |

**Assets by extension:**

| Extension | Files | MiB | Notes |
|---|---:|---:|---|
| `.ctex` | 125 | 9.11 | Imported textures |
| `.scn` | 42 | 9.01 | Imported 3D scenes |
| `.gdc` | 48 | 1.90 | Compiled scripts (0.57 MiB zipped) |
| `.sample` | 15 | 0.54 | IMA-ADPCM audio |
| `.fontdata` | 2 | 0.47 | Fonts |
| `.json` | 6 | 0.08 | Questions/sessions |
| Other | — | ~0.16 | Remaps, config, shader |

**Largest individual entries:**

| Entry | Bytes |
|---|---:|
| `lib/armeabi-v7a/libgodot_android.so` | 74,938,344 |
| `lib/arm64-v8a/libgodot_android.so` | 71,114,944 |
| `classes.dex` | 5,135,696 |
| `Humans_Master.fbx-*.scn` (unused external) | 2,956,465 |
| `world_map_illustrated.png-*.ctex` | 2,038,620 |
| `lib/arm64-v8a/libc++_shared.so` | 1,374,336 |
| `lib/armeabi-v7a/libc++_shared.so` | 963,028 |
| `bg_fantasy_menu.svg-*.ctex` | 749,236 |
| `Adventurer.fbx-*.scn` (unused external) | 571,183 |
| `Beach.fbx-*.scn` (unused external) | 464,313 |

### 3.4 Native Libraries and ABI

| ABI | `libgodot_android.so` | Zipped | `libc++_shared.so` | Zipped |
|---|---:|---:|---:|---:|
| `armeabi-v7a` | 74,938,344 | 25,511,821 | 963,028 | 400,909 |
| `arm64-v8a` | 71,114,944 | 24,023,949 | 1,374,336 | 454,850 |

Dropping `armeabi-v7a` removes **25,912,730 bytes (24.71 MiB)** from the APK.
This is the largest single optimization available.

### 3.5 Signing

- The current APK and the measurement export both use the Godot debug
  certificate.
- The release preset points `keystore/release` at the debug keystore and uses
  the `androiddebugkey` alias.
- **No authorized production keystore or alias is present in the project.**
- Existing installs signed with the debug key cannot be updated in place with a
  different production key. A production-signed release will require
  uninstall/reinstall for pilot testers, unless the same signing identity is
  retained (which is not acceptable for production).

---

## 4. Asset Audit

### 4.1 Source Footprint

| Area | Size |
|---|---:|
| `assets/` | 15.70 MiB |
| `external_assets/` (raw source packs) | 235.34 MiB |
| `FIGULEXORA_PLANNING/` + `FIGURIXORA_PLANNING/` | ~532 MiB (ignored, excluded) |
| `data/` JSON | 0.08 MiB |
| Scripts | 48 files, 17,941 lines |
| Scenes | 27 `.tscn` |

`assets/` breakdown by source type: 80 PNG (6.85 MiB), 27 FBX (4.09 MiB),
15 WAV (2.65 MiB), 45 SVG (1.01 MiB), 2 TTF (0.92 MiB).

### 4.2 3D Asset Usage Verification

**The shipping world map is 2D.** `scenes/world_map/world_map.tscn` attaches
`scripts/screens/world_map_illustrated.gd`, which uses
`assets/art/world_map/world_map_illustrated.png` and
`scripts/characters/illustrated_host.gd` (2D PNG hero).

The 3D stack is **rollback only**:

- `scripts/screens/world_map_screen.gd` (3D diorama screen) is not attached to
  any shipping scene.
- `scripts/world/adventure_map_3d.gd` is loaded only by that rollback screen.
- `scripts/ui/character_stage_3d.gd` is reached only through
  `UIKit.make_intro_hero()`, which is called only by the rollback
  `world_map_screen.gd` and `world_map_2d_screen.gd`.
- `scenes/character/survivor_3d.tscn` / `scripts/characters/survivor_3d.gd`
  are not instantiated anywhere in the shipping flow.
- The 8 survivor IDs resolve to `assets/characters/3d/<id>.fbx`. The 15
  Quaternius characters under `external_assets/characters/` are not named after
  any survivor ID and are not used.

**Imported 3D `.scn` in the APK:**

| Group | Files | Bytes | MiB |
|---|---:|---:|---:|
| Internal characters (`assets/characters/3d`) | 8 | 1,691,411 | 1.61 |
| Internal nature (`assets/environments/nature`) | 19 | 909,? | 0.87 |
| **Internal 3D total** | 27 | **2,416,407** | **2.30** |
| External Quaternius characters | 15 | **7,033,017** | **6.71** |
| **Total** | 42 | **9,449,424** | **9.01** |

The external pack is unused even by the 3D rollback path. The internal 3D
assets are needed only if the 3D rollback is retained.

### 4.3 Redundant Source SVGs

The 16 source SVGs under `assets/art/characters/adventurers/` are imported and
shipped as **1,083,226 bytes (1.03 MiB)** of `.ctex`. The game loads only the
rasterized PNGs under `assets/art/characters/rig/illustrated/`. No script or
scene references the `adventurers/` SVGs. Excluding the source SVGs from the
export is safe; the generator can still read them from the repository.

### 4.4 Unused Legacy Background Art

No current script or scene references these files:

| File | APK `.ctex` bytes |
|---|---:|
| `bg_intro_splash.svg` | 221,418 |
| `bg_intro_welcome.svg` | 216,514 |
| `bg_splash.svg` | 115,604 |
| `bg_splash_v2.svg` | 79,252 |
| `bg_home.svg` | 37,246 |
| `bg_adventure.png` (only an unused `GameKit.BG_ADVENTURE` constant) | 246,430 |
| **Total** | **916,464 (0.87 MiB)** |

`bg_map_metaphor_storybook.svg` (181,998 bytes) is **not** in this list. It is
the intended river-mission backdrop, but `mission_map_screen.gd` points at a
nonexistent `bg_map_metaphor_river_storybook.svg`. This is a real visual bug;
the fix is to correct the path, not to remove the asset.

### 4.5 Textures

- 126 texture imports use lossless mode; 15 use VRAM compression.
- Full-screen backgrounds are 1920×1080 lossless:
  - `world_map_illustrated.png`: 2,038,620 bytes `.ctex`, ~7.9 MiB VRAM.
  - `bg_fantasy_menu.svg`: 749,236 bytes `.ctex`, ~7.9 MiB VRAM.
- The 16 illustrated adventurer PNGs are **1120×2000** and total
  **2,149,510 bytes** of `.ctex`. Each is ~8.96 MiB in VRAM when loaded.
  - Home displays the hero in a **448 px** column.
  - The world-map guide displays it at **340×450**.
  - The source canvas is **560×1000**, so the shipped PNGs are 2× oversampled
    for their actual display size.
  - Regenerating at 560×1000 is projected to save ~1.54 MiB of APK and
    ~13.4 MiB of VRAM for the two loaded textures (body + blink), with no
    layout change.

### 4.6 Audio

- 15 WAV files, all 22,050 Hz / 16-bit mono.
- Five music/ambience loops are 11.9–13.9 s each.
- Imports use `compress/mode=2` (IMA ADPCM); APK audio is **0.54 MiB**.
- No audio optimization is recommended. Quality and Settings controls are
  already preserved.

### 4.7 Fonts

- 2 fonts, 0.47 MiB of `.fontdata`.
- The variable Baloo 2 font is 344,536 bytes.
- Subsetting could save ~0.2 MiB but risks missing glyphs in player names and
  Filipino content. Not recommended.

### 4.8 Scripts and Data

- 48 scripts, 17,941 lines, 1.90 MiB `.gdc` (0.57 MiB zipped).
- 95 questions + 10 sessions, 0.08 MiB JSON.
- No action recommended. Script compression is a low-value tradeoff.

---

## 5. Runtime Architecture and Performance Risks

### 5.1 Scene Transitions

`FigulexoraScreen.change_scene()`:

1. Plays the transition SFX.
2. Creates a full-screen black overlay on a `CanvasLayer`.
3. Fades to black over `UIKit.ANIM_FAST` (**0.14 s**).
4. Calls `get_tree().change_scene_to_file(path)` synchronously.

Findings:

- **No in-flight guard.** A rapid double-tap can create multiple overlays and
  call `change_scene_to_file()` twice. This is a real reliability risk on
  touch devices.
- `add_backdrop()` calls `load(path)` without `ResourceLoader.exists()`. A
  missing path logs an error and leaves a null texture. The river-map bug is
  one such case.
- There is no threaded resource loading. Scenes are script-driven and build UI
  in `_ready()`; on desktop this is fast. On Android, first-use texture decode
  is the main variable cost. Downscaling the hero art is the safest mitigation.
- Do not add threaded loading without Android profiling evidence; it would add
  complexity and risk without a measured bottleneck.

### 5.2 Shipping World Map

`world_map_illustrated.gd` is a 2D composition:

- 1920×1080 illustrated background.
- Six markers, explorer host, HUD, journey panel, bottom navigation.
- Desktop reference (Godot 4.7.2, gl_compatibility, 1920×1080):
  **60.0 FPS average / 60 min**, **115 draw calls**, **1,019 objects**,
  **10,774 primitives**, **58.34 MiB static memory**, **53.12 MiB texture
  memory**.
- At 1600×900: **59.3 FPS average / 57 min**, **81 draw calls**, **49.50 MiB
  texture memory**.
- The draw-call count is moderate. Texture memory is the main concern; the
  16 large hero PNGs and full-screen backgrounds dominate.
- The 3D SubViewport `UPDATE_ALWAYS` path described in earlier planning notes
  belongs to the rollback screen, **not** the shipping map. It is not a
  shipping performance cost.

### 5.3 Home Menu

- Procedurally built; no `_process()` loop.
- Animated elements: portal glow, 12 fireflies, water shimmer, hero sway and
  blink, each via Tweens. These are cheap on desktop and should be retained;
  they are part of the approved visual identity.
- The hero body + blink PNGs are the largest memory cost on this screen.

### 5.4 Startup

- Splash screen auto-advances after a fixed **4.2 s** timer and a 4.2 s load
  bar. It is tappable, but most users will wait.
- This is the largest fixed cold-start component. Reducing it to ~2.2 s would
  cut ~2 s from every cold start, but it changes the approved intro pacing and
  therefore requires explicit approval.
- Save load and content JSON load are small and synchronous; no evidence of a
  startup bottleneck there.

### 5.5 3D Rollback Stack

`adventure_map_3d.gd`, `character_stage_3d.gd`, `survivor_3d.gd` and
`diorama.gd` contain continuous `_process()` animation and 3D viewports. They
are not in the shipping flow. They should not be optimized for this release
unless the rollback path is explicitly retired. If retained, their cost is
zero in the shipping app because they are never instantiated.

---

## 6. Baseline Measurements

### 6.1 Measured

| Metric | Value |
|---|---|
| Shipped APK size | 65,202,338 bytes / 62.18 MiB |
| Current-tree APK size | 73,285,853 bytes / 69.89 MiB |
| Native libs | 141.52 MiB uncompressed / 48.06 MiB zipped |
| APK assets | 21.27 MiB uncompressed / 19.79 MiB zipped |
| `.scn` | 9.01 MiB |
| `.ctex` | 9.11 MiB |
| `.gdc` | 1.90 MiB (0.57 MiB zipped) |
| Audio | 0.54 MiB |
| Fonts | 0.47 MiB |
| Desktop world-map FPS | 60.0 avg / 60 min at 1920×1080 |
| Desktop world-map draws | 115 at 1920×1080 |
| Desktop texture memory | 53.12 MiB at 1920×1080 |
| Automated checks | 576 checks, 1 failure (stale test assertion) |

### 6.2 NOT MEASURED

The following are **NOT MEASURED** because no usable Android device or
hardware-accelerated emulator is available:

- Android cold-start time
- Android warm-start time
- Android main-menu loading time
- Android main-menu → adventure-map transition time
- Android adventure-map → gameplay transition time
- Android quiz loading time
- Android memory consumption
- Android FPS / frame-time stability

**Exact blocker:** `adb devices` is empty; no AVD is configured;
`emulator -accel-check` reports
“Android Emulator hypervisor driver is not installed on this machine.”
An `android-36.1;google_apis_playstore;x86_64` system image exists, but without
hardware acceleration it is not usable for meaningful timing or FPS. The APK is
also ARM-only, so an x86_64 emulator would require a temporary x86_64 build.

**Desktop reference conditions:** Windows 11 Home 10.0.26200, Intel Core
i3-1115G4, Intel UHD Graphics (1 GB shared), 8 GB RAM, Godot 4.7.2
`gl_compatibility`, windowed 1920×1080 and 1600×900. These numbers are a
desktop reference only and must not be presented as Android results.

---

## 7. Automated Test Baseline

All tests were run headless with the QA profile:

| Harness | Command flag | Checks | Failed |
|---|---|---:|---:|
| `tools/m3_test` | `--m3-test` | 146 | 0 |
| `tools/flow_test` | `--flow-test` | 35 | 0 |
| `tools/m4_test` | `--m4-test` | 163 | **1** |
| `tools/nav_flow_test` | `--nav-flow-test` | 47 | 0 |
| `tools/nav_stabilization_test` | `--nav-stabilization-test` | 124 | 0 |
| `tools/world_map_illustrated_test` | `--qa-worldmap-test` | 61 | 0 |
| **Total** | | **576** | **1** |

**The single failure:** `tools/m4_test.gd:333` asserts
`SaveService._cfg.get_value("meta", "schema", 0) == 3` with the label
“save schema is v3”. The current `SaveService.SCHEMA_VERSION` is **5**, and the
schema/migration checks in `m3` and `nav_stabilization` pass. This is a stale
test expectation, not an app regression. It should be updated to reference
`SaveService.SCHEMA_VERSION` (test-only change).

**Leak warnings:** `m3` reports 27 “Leaked instance dependency” warnings at
exit; `flow` reports 109–189 leaked ObjectDB instances. These occur in the test
harnesses during repeated scene swaps and are not proven production leaks. They
should be investigated after functional verification, not “fixed” blindly.

---

## 8. Existing Errors and Warnings

1. **Missing river backdrop (real visual bug).**
   `scripts/screens/mission_map_screen.gd:34` sets
   `RIVER_BG = "res://assets/art/backgrounds/bg_map_metaphor_river_storybook.svg"`.
   That file does not exist. The intended file is
   `bg_map_metaphor_storybook.svg`. Runtime logs show
   “Resource file not found” in `nav_flow` and `nav_stab`. The correct asset is
   shipped but unused. Fix the path.

2. **Unguarded `add_backdrop()`.**
   `scripts/ui/figulexora_screen.gd:18` loads the path without an existence
   check. Add a guard and a safe fallback so a missing asset cannot log an
   error or leave a null texture.

3. **No transition guard.**
   `scripts/ui/figulexora_screen.gd:132` can be re-entered by a rapid
   double-tap. Add a `_transitioning` flag and return early while a fade/swap is
   in flight.

4. **Legacy 3D `look_at()` warning.**
   “Node not inside tree. Use `look_at_from_position()` instead.” originates
   from the 3D rollback code path (not the shipping map). It is not a shipping
   blocker, but it will remain in logs if the rollback is retained.

5. **Test-only save-migration errors.**
   “Cannot erase nonexistent key …” comes from
   `tools/nav_stabilization_test.gd`, which erases a key to simulate a legacy
   save. It is test noise, not production behavior.

6. **Exit-time leak warnings.**
   ObjectDB/RID/resource leak warnings occur at test shutdown. They should be
   triaged after the release build is functionally verified.

---

## 9. Prioritized Optimization Plan

### Batch A — Zero-Visual-Change APK Excludes and Reliability Fixes

**A1. Exclude the unused external 3D character pack.**
- Add `external_assets/characters/*` to `exclude_filter`.
- Savings: **7,033,017 bytes (6.71 MiB)**.
- Verification: the 8 survivor IDs resolve to `assets/characters/3d/<id>.fbx`;
  `survivor_3d.gd` also probes `external_assets/characters/<id>.glb|fbx`, and
  no such files exist for the 8 IDs. The 15 Quaternius files are not used by
  the shipping flow or the rollback 3D stage.
- Risk: low.

**A2. Exclude redundant source SVGs and unused legacy backgrounds.**
- Add `assets/art/characters/adventurers/*` (source SVGs): **1,083,226 bytes**.
- Add the five unused backgrounds plus `bg_adventure.png`: **916,464 bytes**.
- Total: **1,999,690 bytes (1.91 MiB)**.
- Verification: no current script/scene references these paths; the PNGs and
  all used backgrounds remain.
- Risk: low. The source SVGs stay in the repository and remain available to the
  art generator.

**A3. Fix the river backdrop path.**
- Change `mission_map_screen.gd` `RIVER_BG` to
  `res://assets/art/backgrounds/bg_map_metaphor_storybook.svg`.
- No size change; restores the intended river-mission art and removes runtime
  errors.

**A4. Harden transitions and backdrop loading.**
- Add a `_transitioning` guard to `FigulexoraScreen.change_scene()`.
- Add `ResourceLoader.exists()` handling to `add_backdrop()`.
- No size change; prevents duplicate scene swaps and missing-asset errors.

**A5. Update the stale test assertion.**
- Change `tools/m4_test.gd:333` to compare against
  `SaveService.SCHEMA_VERSION`.
- Test-only change; expected m4 result becomes 164/0.

**A6. Verify Batch A.**
- Run m3, flow, m4, nav_flow, nav_stabilization, worldmap.
- Build a temp APK and compare size/SHA.
- Expected size: **~61.28 MiB** with both ABIs (projected).

### Batch B — ABI Strategy (Decision Required)

**B1. arm64-only (recommended for a single modern APK).**
- Remove `armeabi-v7a` from the preset.
- Savings: **25,912,730 bytes (24.71 MiB)**.
- Consequence: no 32-bit installs. Confirm that the target school/device fleet
  is 64-bit before choosing this.

**B2. Universal (both ABIs).**
- Keep both ABIs. Larger by ~24.71 MiB, but maximum device compatibility.

**B3. Two per-ABI APKs.**
- Produce `arm64-v8a` and `armeabi-v7a` deliverables from the same code.
- Preserves 32-bit support while keeping each download small.
- Requires two APKs and two verification passes.

**Recommendation:** B1 if the fleet is known to be 64-bit; otherwise B3. Do not
silently drop 32-bit support without confirmation.

### Batch C — Illustrated Hero Texture Reduction (Visual A/B Required)

- Regenerate the 16 illustrated PNGs at **560×1000** from the existing source
  SVGs (`tools/adventurer_art_gen.py` + `tools/svg_to_png.gd`), then reimport.
- Expected savings: **~1.54 MiB APK**, **~13.4 MiB VRAM** for the two loaded
  textures (body + blink).
- Visual checks: 1920×1080 and 960×540; hero line crispness, alpha edges, blink
  alignment, nameplate spacing, world-map guide at 340×450.
- Reversible: keep the 2× PNGs in a backup branch/directory until approved.
- Do not downscale full-screen backgrounds in this batch.

### Batch D — Optional Visual-Quality Tradeoffs (Not Recommended by Default)

- Lossy/VRAM compression for `world_map_illustrated.png` (~1.4 MiB saving) and
  `bg_fantasy_menu.svg` (~0.4 MiB saving). Risk: banding/softening on painterly
  gradients; requires side-by-side approval.
- Font subsetting (~0.2 MiB). Risk: missing glyphs; skip.
- Aggressive UI texture VRAM compression (~2–4 MiB). Risk: alpha halos and
  edge artifacts; skip unless a device test proves otherwise.

### Batch E — Startup and Transition Latency (Optional)

- Reduce the splash auto-advance from **4.2 s to ~2.2 s** (and the load bar to
  match). Saves ~2 s of cold-start latency, but changes approved intro pacing;
  requires approval.
- The transition guard from A4 removes duplicate swaps.
- Do not add threaded loading without Android profiling evidence.

### Batch F — Retire the Legacy 3D Rollback Assets (Explicit Approval Required)

- Exclude `assets/characters/3d/*`, `assets/environments/nature/*`, and the
  unused `survivor_3d.tscn` from the export.
- Savings: **2,416,407 bytes (2.30 MiB)**.
- This does not change the shipping 2D map. It removes the ability to roll back
  to the 3D diorama without restoring assets.
- Only choose this if the client confirms the 3D map is retired.

### Projected Sizes (to be measured after implementation)

| Configuration | Projected size | Projected MiB | vs current tree |
|---|---:|---:|---:|
| Current tree (BEFORE) | 73,285,853 | 69.89 | — |
| A1 + A2 (both ABIs) | 64,253,146 | 61.28 | −12.3% |
| A1 + A2 + B1 (arm64) | 38,340,416 | 36.56 | −47.7% |
| A1 + A2 + B1 + C | 36,730,416 | 35.03 | −49.9% |
| A1 + A2 + B1 + C + F | 34,314,009 | 32.72 | −53.2% |
| A1 + A2 + C (both ABIs) | 62,643,146 | 59.74 | −14.5% |

These are arithmetic projections from the measured entries, not final
measurements. Final AFTER values will be measured from the built APK.

### Risk Register

| Risk | Impact | Mitigation |
|---|---|---|
| Dropping 32-bit support | Some devices cannot install | Confirm fleet or use B3 per-ABI APKs |
| Hero downscale softens art | Visual quality regression | A/B at 1920×1080 and 960×540; revert if needed |
| Excluded asset is loaded dynamically | Missing visual at runtime | Path audit + `ResourceLoader.exists()` guard + full test run |
| Production signing identity absent | Cannot ship | Provide authorized keystore/alias; do not use debug key |
| No Android device/emulator | Cannot verify runtime claims | Connect a device or enable hardware acceleration |
| Stale test expectation | False failure in release report | Update m4 assertion (test-only) |
| Test leak warnings | Unclear production impact | Triage after functional verification; do not change blindly |
| Save data loss | Player progress loss | Full backup; QA profile for tests; no schema changes |

---

## 10. Release Blockers and Decisions Required

1. **Production signing identity.** Provide an authorized release keystore and
   alias, with passwords set locally (never in chat). Alternatively, authorize
   generating a new production keystore, accepting that existing debug-signed
   installs must be uninstalled/reinstalled. A debug-signed APK will not be
   classified as a final production release.
2. **ABI strategy:** B1 (arm64-only), B2 (universal), or B3 (two per-ABI APKs).
3. **Version identity:** keep `1.0.4-pilot` / code 7, or bump to a final
   version (e.g., `1.0.5` / code 8). The package ID `ph.educ.figulexora` must
   not change.
4. **Splash pacing:** keep 4.2 s, or reduce to ~2.2 s for faster cold start.
5. **Legacy 3D rollback:** keep the 3D assets, or approve Batch F removal.
6. **Android verification hardware:** connect a device or enable a
   hardware-accelerated emulator. Without one, Phase 5 Android metrics remain
   **NOT MEASURED**.
7. **Approve Batch A fixes:** river backdrop path, transition guard,
   `add_backdrop` guard, and the test-only m4 assertion update.
8. **Approve Batch C:** 560×1000 hero regeneration with visual A/B.

---

## 11. Approval Checklist

- [ ] Approve Batch A (safe excludes + reliability fixes)
- [ ] Choose ABI strategy: B1 / B2 / B3
- [ ] Approve Batch C (hero downscale) or defer
- [ ] Approve or decline Batch D (optional lossy textures)
- [ ] Approve or decline Batch E (splash timing)
- [ ] Approve or decline Batch F (retire 3D rollback assets)
- [ ] Provide production keystore path + alias (passwords set locally)
- [ ] Confirm final version name and versionCode
- [ ] Provide an Android device/emulator for verification
- [ ] Authorize full backup and implementation start

---

## Appendix A — Baseline Commands

```powershell
# Tests (QA profile; production save untouched)
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/m3_test.tscn -- --qa-fresh-profile --qa-fresh-reset --m3-test
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/flow_test.tscn -- --qa-fresh-profile --qa-fresh-reset --flow-test
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/m4_test.tscn -- --qa-fresh-profile --qa-fresh-reset --m4-test
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/nav_flow_test.tscn -- --qa-fresh-profile --qa-fresh-reset --nav-flow-test
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/nav_stabilization_test.tscn -- --qa-fresh-profile --qa-fresh-reset --nav-stabilization-test
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/world_map_illustrated_test.tscn -- --qa-fresh-profile --qa-fresh-reset --qa-worldmap-test

# Desktop reference performance probe
.\.tools\Godot_v4.7.2-stable_win64_console.exe --path . --resolution 1920x1080 res://tools/world_map_perf.tscn -- --qa-fresh-profile --qa-perf

# Measurement-only current-tree export
.\.tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Android" "C:\Users\aivan\AppData\Local\Temp\opencode\FIGULEXORA_PHASE0_CURRENT_TREE.apk"

# Signature / package verification (JAVA_HOME must point to JDK 17)
$env:JAVA_HOME='C:\JAVA\jdk-17'
& 'C:\Android\Sdk\build-tools\35.0.1\apksigner.bat' verify --verbose --print-certs <apk>
& 'C:\Android\Sdk\build-tools\35.0.1\aapt.exe' dump badging <apk>
```

## Appendix B — Key File References

| Area | File |
|---|---|
| Main menu | `scripts/screens/home_screen.gd` |
| Shared UI / backgrounds | `scripts/ui/ui_kit.gd` |
| Base screen / transitions | `scripts/ui/figulexora_screen.gd` |
| Shipping world map | `scripts/screens/world_map_illustrated.gd` |
| Mission map / river backdrop bug | `scripts/screens/mission_map_screen.gd:34` |
| 2D explorer host | `scripts/characters/illustrated_host.gd` |
| Illustrated art + generator | `assets/art/characters/rig/illustrated/`, `assets/art/characters/adventurers/`, `tools/adventurer_art_gen.py` |
| 3D rollback | `scripts/screens/world_map_screen.gd`, `scripts/world/adventure_map_3d.gd`, `scripts/ui/character_stage_3d.gd`, `scripts/characters/survivor_3d.gd` |
| Save system | `scripts/services/save_service.gd` |
| Content | `scripts/data/content.gd`, `data/questions/*.json`, `data/sessions.json` |
| Export config | `export_presets.cfg` |
| Project config | `project.godot` |
| Test harnesses | `tools/m3_test.gd`, `flow_test.gd`, `m4_test.gd`, `nav_flow_test.gd`, `nav_stabilization_test.gd`, `world_map_illustrated_test.gd`, `world_map_perf.gd` |

---

**End of Phase 0 report. No production file has been modified. Awaiting approval.**
