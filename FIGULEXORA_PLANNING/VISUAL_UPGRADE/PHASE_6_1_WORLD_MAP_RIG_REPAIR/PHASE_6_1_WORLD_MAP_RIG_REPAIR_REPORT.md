# FIGULEXORA — PHASE 6.1: World Map 3D Explorer Rig Rendering Repair

**Date:** 2026-11-09 · **Engine:** Godot 4.7.2.stable.official (Vulkan, Forward Mobile, Windows / Intel UHD) · **Window sizes tested:** 960×540 (default), 1117×540 (evidence size), 1280×720, 1924×1050 (Android-class landscape, OS monitor clamp of requested 2400×1080) · **QA save profile:** all captures/tests run with `--qa-fresh-profile` (isolated `user://figulexora_qa_fresh.cfg`; production save untouched)

---

## 1. Actual root cause

The defect was a **3D World3D isolation failure between the two 3D SubViewports on the World Map**, plus one hard UI overlay and one framing boundary clip:

1. **Shared World3D (primary).** `Viewport.own_world_3d` defaults to `false`. The rewritten `_build_3d_background()` created the diorama SubViewport and the character-stage SubViewport (`make_stage_viewport`) **without** setting `own_world_3d = true` — the previous (pre-Phase-6) diorama code had `vp.own_world_3d = true` and the rewrite dropped it. Both viewports therefore rendered the same shared World3D; the island geometry and the explorer rig existed in one world. The stage camera sits at (0, 0.94, 3.2) — *inside the island* — so the character box rendered the island's dark canopy silhouettes and fog-washed terrain (the big green diagonal wedge and blue water visible inside the box), and a canopy silhouette occluded the character's head/hat/face entirely. One shared world also forced a single environment on both cameras (the diorama's: ambient 0.30, exposure 0.88, fog) — the character rendered nearly black.
   - *Probe evidence:* both cameras reported `world3d=-9223372006521567797` (identical); diorama SubViewport `own_world_3d=false`, stage `own_world_3d=false`.
2. **Hard white "sheet".** `_build_guide_character()` added a `GuideSpotlight` TextureRect (0.78-alpha warm ellipse, 336×422) directly behind the rig. At that alpha it rendered as a **near-opaque white/cream card**, not a glow — it read as a rectangular background on top of the map. (The intro's own inscribed-radial `HeroHalo`, at the same 0.78 alpha, works because it fades to transparent well before its bounds; the spotlight's mid stop sat too high and its size/shape read as a panel.)
3. **Podium clipped flush at the viewport boundary.** The stage frustum bottom edge maps to the viewport's bottom pixel row, so the podium drum's flat bottom rendered flush against the container edge and fused with the dock's top edge; in addition, the hero's `GroundPool` glow TextureRect extended ~33 design px below the hero rect and was clipped by the SubViewportContainer into a faint hard seam.
4. **Lighting/hero staging** was not itself wrong — the intro hero uses the same key/fill/rim/ambient/exposure numbers and renders correctly *because* it runs in an isolated stage world.

This was **not** a rig problem, not a material problem, not a shader problem, and not a marker/dock/save problem.

---

## 2. Files modified (3 files, net ~+30 lines)

| File | Change |
|---|---|
| `scripts/screens/world_map_screen.gd` | `_build_3d_background()`: diorama SubViewport now `own_world_3d = true` (restored) + `transparent_bg = false` explicit. `_build_guide_character()`: removed the hard `GuideSpotlight` sheet; guide bumped 240×290 → 280×330; anchors re-pinned to keep the podium clear of the dock (`offset_top=-(m.bottom+478)`, `offset_bottom=-(m.bottom+140)`); calls the new stage `set_guide_framing()` after `set_spin(false)`. Comments updated. **Marker UI_POS, dock, journey tracker, crash modal flow, drag/zoom, save logic — untouched.** |
| `scripts/ui/ui_kit.gd` | `make_stage_viewport()`: stage SubViewport now `own_world_3d = true` (isolates the rig from every 3D SubViewport co-existing on a screen — map, home, intro, survivor, mastery). `make_intro_hero()`: ground pool glow `offset_bottom` 0.10H → `0.0` (glow stays inside its hero rect; kills the SubViewportContainer clip seam on every caller). |
| `scripts/ui/character_stage_3d.gd` | New additive method `set_guide_framing()`: same hero staging/lights/environment as `set_hero_framing(true)` but camera `y 0.94→0.88`, `z 3.2→3.42`, `target_y 0.88→0.85` — extra vertical headroom so the podium drum never renders flush at the viewport boundary. `set_hero_framing()` itself is unchanged (intro untouched). |

No rig, mesh, skeleton, material, animation, save, progression, map geometry, or marker changes. `UI_POS` unchanged (verified identical). Map drag/pan/zoom untouched.

---

## 3. Technical corrections

- **Viewport configuration (final):**
  - Diorama (`World3DViewport/SubViewport`): `size=1920×1080`, `own_world_3d=true`, `transparent_bg=false`, `render_target_update_mode=UPDATE_ALWAYS`, opaque sky (`Environment.BG_COLOR #78C3EE`, fog) — full-rect backdrop.
  - Guide stage (`IntroStageView/StageViewport`): `size=280×338` (stretch-forced by container), `own_world_3d=true`, **`transparent_bg=true`** (map shows through the character frame — no rectangle), `render_target_update_mode=UPDATE_ALWAYS`; world renders only the rig + podium/contact-shadow + nameplate-suppressed scene.
  - Container: `stretch=true`, `mouse_filter=IGNORE`, anchors bottom-left, 280×330, fully above the dock (bottom edge 924 design px vs dock top 980).
- **Lighting** (unchanged from the approved intro hero staging, now valid because the world is isolated): key `DirectionalLight3D` 1.32 warm `#FFF3DC` w/ shadow, cool fill 0.55, warm hero rim 0.85 (no shadow), `WorldEnvironment` ambient `#DCEFFB` @ 0.68, filmic tonemap exposure 1.05. Rig materials (roughness 0.72, rim 0.35) — untouched. Character is clearly readable against the bright diorama without washing out.
- **Framing:** guide camera `y=0.88 z=3.42 fov=32 target_y=0.85` → visible span ≈ y[−0.12, 1.84] at z=0: full body (0–1.72 m), hat, and the complete podium + ground pool fit inside the viewport with margin; nothing touches the viewport boundary. Feet stand on the podium at bottom-left; zero overlap with the dock (bottom gap ≈ 56 design px), journey tracker (x ≥ 490), crash landmark (y ≤ 463 vs hero top 586) or the four figure markers.
- **Integration:** sparkles + radial halo (inscribed glow, fades to 0) kept from the intro stack; guide sits on the island as a display-podium vignette; all interactive Controls keep `mouse_filter=IGNORE` so map drag-pan passes through; marker texture/hit/lock logic untouched.

## 4. Before / after (GUI renderer, actual engine output)

Screenshots in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_1_WORLD_MAP_RIG_REPAIR/screenshots/`:

| File | Content |
|---|---|
| `before_13_world_map_1117x540.png` | Defect evidence (attached, unchanged) — dark opaque box, head occluded, character dark/clipped, white sheet |
| `before_13_world_map_960x540.png` / `before_current_code_960x540.png` | Fresh reproduction of the current-code defect (err=0 capture) |
| `after_13_world_map_960x540.png` | **Fixed** — transparent viewport, lit rig facing camera, podium complete, soft halo, no box, no white sheet, no cut |
| `after_13_world_map_1117x540.png` | **Fixed** at the evidence window size |
| `after_13_world_map_1280x720.png` | **Fixed** — full layout scales correctly |
| `after_13_world_map_2400x1080_android.png` | **Fixed** — Android-class landscape (requested 2400×1080; window clamped by OS monitor work area to 1924×1050), identical composition |
| `phase6_1_before_after_contact_sheet.png` | Stacked before/after reference |

`FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_GLOBAL_POLISH/screenshots/13_world_map.png` now holds the re-rendered fixed 960×540 frame (err=0); `13_world_map_1117x540.png` left untouched as the attached defect evidence.

HOME screen re-captured after the shared-path changes (`make_stage_viewport`/ground-glow) — hero presentation identical to the approved render (podium, halo, mountains backdrop); no regression.

## 5. Rig & animation verification

- `tools/rig_probe.gd` (headless): **8/8 rigs, Skeleton3D = 62 bones each** (`aivan, adrian, ruby, kai, dimple, flor, kate, marie`) ✓
- FBX set ships **no AnimationPlayer clips** (by design); animations are procedural on the 62-bone rig via `character_stage_3d.gd`'s state machine — the "animation library" contract is the 9 procedural states.
- `tools/anim_probe.gd`: greeting, waving, pointing, celebrating, correct, incorrect, thinking, explaining, idle all apply and return to idle; `bogus` state ignored; `celebrate → 0 (idle)` auto-return confirmed; `set_spin(false)` frontal rest confirmed. (Probe prints a pre-existing `--script`-mode "Identifier not found: SaveService" noise from `game_data.gd` — autoload globals are not visible to `--script`-compiled project scripts; unrelated to this fix and not a runtime condition; game scenes run with autoloads registered.)
- Guide uses the **quiet procedural idle** (appropriate for the map; matches the resting map). No animation clips were replaced or re-authored.
- Bones/meshes/materials/AnimLibrary (procedural rig) identity preserved; no model or illustration substituted.

## 6. Regression results (headless, post-change)

| Harness | Checks | Failed |
|---|---:|---:|
| `flow_test` | 34 | 0 |
| `m3_test` | 146 | 0 |
| `m4_test` | 163 | 0 |
| `nav_flow_test` | 49 | 0 |
| `nav_stabilization_test` | 120 | 0 |
| **Total** | **512** | **0** |

Matches the previously verified baseline (512/512). `err=0` on every GUI capture. RID/ObjectDB exit warnings are the same pre-existing harness noise documented in Phase 3/4/6.

Marker contracts verified in the live scene tree dump (`ProbeWorldMap`, deleted after use): `LandmarkCrash`, `Marker_simile`, `Marker_metaphor`, `Marker_personification`, `Marker_mastery`, `Marker_home` (TextureButtons), `BagButton`, plus `BadgesButton`/`HowToPlayButton`/`ProgressButton` — all present, named per contract; lock-chain and `_is_landmark_open` untouched; map drag/pan/zoom unmodified.

## 7. Remaining limitations

1. **No physical-device verification.** All QA is engine-level GUI (Vulkan, Intel UHD, windowed). Notch/rounded-corner safe-area behavior on real Android hardware, and the actual touch hand-off (tap → feedback → scene change) remain device-test items (pre-existing project limitation).
2. **Requested 2400×1080 could not be honored** — the OS monitor work area clamped the window to 1924×1050; the capture is a valid Android-class landscape render, not the exact requested resolution. 960×540 / 1117×540 / 1280×720 were honored exactly via `--resolution`.
3. **`--script`-mode probes** (`anim_probe`) report a pre-existing autoload-visibility compile noise (`SaveService` in `game_data.gd`); unresolved in this environment by design; game scenes and project-mode tests compile cleanly.
4. **`make_spotlight()` in `ui_kit.gd` is now unused** (kept to minimize diff surface; harmless).
5. **The diorama camera slowly sways** (ambient motion, pre-existing); map screenshots differ slightly frame-to-frame — not a defect.
6. **No APK exported** (per scope). `PILOT_DELIVERY/FIGULEXORA_v1.0.3_ACCEPTED_android.apk` remains pre-change.
7. On-device performance of the enlarged guide stage at 280×330 (UPDATE_ALWAYS) is negligible (≈ one 280×338 render target) but unmeasured on low-end hardware.

## 8. Verdict

The World Map explorer now presents with the same polished character quality as the completed FIGULEXORA intro: approved rig, frontal hero staging, warm intro lighting, full head-to-toe visibility with podium, soft inscribed halo, sparkles — integrated into the diorama with **no rectangular background, no dark/occluded silhouette, no viewport clipping, no dock/marker/tracker obstruction**, and a clean 512/512 regression baseline preserved.
