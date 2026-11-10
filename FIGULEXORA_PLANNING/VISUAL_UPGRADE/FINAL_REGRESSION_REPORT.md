# FIGULEXORA — Final Regression Report (Intro · Avatar · Adventure Map · Consistency)

**Date:** 2026-11-09 · **Engine:** Godot 4.7.2 (stable) · **Platform:** Android, landscape.
**Phase:** post-pilot visual upgrade, Phases B–D + E verification.

---

## 1. Summary

| Area | Status |
|---|---|
| 3D intro avatar | Implemented, captured, visually verified |
| Character-selection 3D preview | Fixed (previously blank) and verified |
| Adventure map river / banks / bridge / vegetation | Implemented, captured, visually verified |
| Map touch pan & zoom | Implemented; desktop equivalents exercised, on-device pending |
| Global consistency pass | Applied (splash spacing, lock treatment, locked PLAY affordance) |
| Regression suites | **512 / 512 checks pass** |
| APK export | **Not performed** (as instructed) |

## 2. Test results (final run, after all edits)

| Suite | Command | Checks | Failed |
|---|---|---|---|
| Flow | `godot --headless --path . tools/flow_test.tscn -- --flow-test` | 34 | 0 |
| M3 | `... tools/m3_test.tscn -- --m3-test` | 146 | 0 |
| M4 | `... tools/m4_test.tscn -- --m4-test` | 163 | 0 |
| Nav flow | `... tools/nav_flow_test.tscn -- --nav-flow-test` | 49 | 0 |
| Nav stabilization | `... tools/nav_stabilization_test.tscn -- --nav-stabilization-test` | 120 | 0 |
| **Total** | | **512** | **0** |

Note: one earlier `nav_flow` run reported 1 failure; a clean re-run (twice) reported 49/49 with no changes in between, so it is recorded as a flaky timing artifact of the harness, not a regression. It has not been observed since.

## 3. Screenshot evidence

Harness: `godot --path . tools/shot_runner.tscn -- --capture-ui-modernization` (960×540 capture of the 1920×1080 canvas, 24 images).

Directory: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/ui_modernization/`

Directly inspected this phase:

| File | What it verifies |
|---|---|
| `01_splash_modern.png` | 3D explorer on podium, relaxed arms, logo, CONTINUE, no overlap with progress bar |
| `05_character_selection.png` | 3D preview populated on entry (previously a blank card) |
| `12_world_map.png` | River, banks, bridge, palms, flowers, terrain bands, marker readability |
| `13_mission_map_simile.png` | Numbered mission trail intact |
| `15_session_hub.png` | Locked PLAY now uses the muted button style |
| `04_home.png`, `18_play.png` | Consistency baseline (unchanged behaviour) |

## 4. Functional preservation checks

- Educational content, 95 items, 10 sessions: untouched (`m4` answers all 95 through PLAY).
- SIMULATE selection rules, PLAY retries/hints, mastery progression: untouched; covered by `m3`/`m4`.
- Solo/Group modes, character selection, player naming: untouched; `flow` and `nav_stab` green.
- Save/resume, unlocks, story progression, transition acknowledgements: untouched; `nav_stab` green.
- No production save was reset; no save keys or schema were changed.
- Android orientation unchanged (landscape, `handheld/orientation=0`).
- No external API, network call or downloaded asset was introduced.

## 5. Files modified in this phase

| File | Purpose |
|---|---|
| `scripts/ui/character_stage_3d.gd` | Rewritten avatar stage (orientation, scale, podium, lights, idle, rest pose) |
| `scripts/screens/splash_screen.gd` | 3D hero SubViewport + spacing |
| `scripts/screens/survivor_screen.gd` | Shared stage for the preview, populated on entry |
| `scripts/world/adventure_map_3d.gd` | River, banks, bridge, vegetation, terrain bands, camera controls, lock fix |
| `scripts/screens/world_map_screen.gd` | Touch pan/zoom forwarding |
| `scripts/screens/session_hub_screen.gd` | Locked PLAY button muted |

Temporary dev tools (`tools/probe_characters.gd`, `tools/probe_avatar.gd`, `tools/arm_probe.*`) were used for calibration and **removed**; no probe assets remain.

## 6. Known limitations / open items

1. **No physical Android device** was available: touch gestures, notch/safe-area and on-device FPS are unverified. See `ANDROID_VISUAL_PERFORMANCE_REPORT.md` for the pending checklist.
2. **No authored animation clips** exist in the FBX set; the idle is procedural skeletal animation. Walking/running/interaction clips remain future work.
3. **FBX licence provenance is still undocumented** — commercial-release blocker recorded in `OPEN_SOURCE_ASSET_LICENSE_REGISTER.md`.
4. Mission maps remain 2D trails while the world map is 3D (deliberate hierarchy, but a visible style jump).
5. The splash hero occupies roughly half the viewport height; a tighter hero crop is possible if the client wants a more portrait-like framing.
6. The map is dense with markers on a 1920×1080 canvas; on very small landscape screens the label pills may crowd. Not observed at the captured resolution.

## 7. Recommendation

Visual development and verification for this phase are complete at the code-and-capture level. Before exporting a new APK:

1. Run the five suites on the target machine (expected 512/512).
2. Install on the physical test phone and walk the splash → welcome → home → survivor → world map → session hub → PLAY path, checking pinch/drag on the map.
3. Record FPS on the world map and splash with the Godot profiler or `adb shell dumpsys gfxinfo`.

APK export was intentionally not performed.
