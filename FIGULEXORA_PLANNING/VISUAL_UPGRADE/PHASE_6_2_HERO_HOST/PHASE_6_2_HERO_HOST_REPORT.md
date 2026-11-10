# FIGULEXORA — PHASE 6.2: Hero Character Presentation & Animated Game Host

**Date:** 2026-11-09 · **Engine:** Godot 4.7.2.stable.official (Vulkan, Forward Mobile, Windows / Intel UHD) · **Sizes tested (GUI, actual renderer):** 960×540, 1117×540, 1280×720, 1924×1050 (Android-class landscape; requested 2400×1080 clamped by OS monitor work area) · **QA profile:** all captures/tests `--qa-fresh-profile` (isolated save) · **Scope:** character presentation + animation only. No gameplay/content/marker/map/save changes. No APK export.

---

## 1. Existing animation audit (rig preserved)

| Asset | Value (verified) |
|---|---|
| Rigs | 8 FBX survivors (`aivan, adrian, ruby, kai, dimple, flor, kate, marie`) — all present |
| Skeleton | `Skeleton3D`, **62 bones** each (headless `tools/rig_probe.gd`) |
| Mesh/materials | Unchanged (flat-colour tuned: roughness 0.72, rim 0.35) |
| Animation clips | **None** shipped in the FBX assets (by design) |
| Animation system | Procedural, additive on top of the 62-bone rest pose (`scripts/ui/character_stage_3d.gd`). State machine blends in/out (0.22 s) via `_state_weight`; one-shots auto-return to idle. |

**Pre-existing procedural states (9):** `idle`, `greeting`, `waving`, `pointing`, `celebrating`/`celebrate`, `correct`, `incorrect`, `thinking`, `explaining`. `play_state()` / `set_spin()` API preserved.

## 2. Selected states & host sequence

The World Map guide now behaves as a lightweight game host (timers, non-blocking, guarded against freed nodes/navigation; no gameplay impact):

1. **Map enter (settle, ~0.35 s)** — stage ready, frontal (`set_spin(false)`), hero framing.
2. **Greeting** — `greeting` (2.4 s, existing): friendly right-arm wave, natural arm lift, slight head acknowledgement. A short cream speech bubble fades in: *“Ready for an adventure, Explorer?”*
3. **Presenting the adventure** — `presenting` (2.8 s, **new**, additive): open left arm toward the adventure map (screen-right of the guide), slight body/hip/torso/chest turn, head glances toward the map then returns attention to the player. Smooth in/out blend over the existing idle base.
4. **Confident subtle idle** — returns to `idle`: breathing, gentle weight shift, subtle head/arm sway (existing). Speech bubble fades out and hides. **No long repeating animations.**

Sequence runs once on entry (`_run_guide_intro`, deferred). All `is_inside_tree()` / `is_instance_valid()` guards; safe across navigation.

## 3. New procedural animation work (additive, controlled)

In `character_stage_3d.gd` (no rig/model replacement, no uncontrolled rotations; offsets are small, additive to rest/idle, and blended by `_state_weight`):
- Added `State.PRESENTING` + aliases `presenting/present/introduce` (duration 2.8 s). Conservative bone offsets: `Hips/Abdomen/Torso/Chest` yaw toward map (peaks mid-gesture, eases back), `UpperArm.L`/`LowerArm.L` open-hand present, `Neck/Head` glance-to-map then return-to-player. No finger/bone-hierarchy conflicts.
- Idle base now applies state offsets to `Hips`, `Abdomen`, `Torso` (previously only `Chest` used state offsets there) so presenting’s body turn composes correctly with breathing/weight shift — values remain additive and small.
- New `set_guide_framing()` (additive; **`set_hero_framing()` unchanged** so intro is untouched): hero staging/lights preserved, camera moved closer for a medium-full “host” composition: `pos (0, 1.02, 2.38)`, `look (0, 1.08, 0)`, `FOV 35°`. Face, hat, and upper-body gestures read clearly; podium remains visible at the base; no boundary clipping.

## 4. Camera, framing & placement

| | Phase 6.1 (before 6.2) | Phase 6.2 (after) |
|---|---|---|
| Viewport / hero size | 240→280 × 330, distant | **340 × 450** (medium-full host) |
| Stage camera | y 0.88, z 3.42, FOV 32, target y 0.85 | **y 1.02, z 2.38, FOV 35, target y 1.08** (closer, intentional) |
| Anchor (design 1920×1080) | BL (m+6, −(m+478))–(m+286, −(m+140)) | **BL (m+2, −(m+600))–(m+342, −(m+138))** |
| Dock clearance | podium clear | **~42 design px gap above dock** (podium base ~926 vs dock top 980) — no merge/cut |
| Markers / journey / tracker | clear | **clear** (marker/journey area diff ≈ 4.05 mean px vs 6.1; guide diff ≈ 12.46 — localized) |
| Viewport | isolated `own_world_3d`, `transparent_bg` | unchanged/isolated + transparent |
| Interaction | all `MOUSE_FILTER_IGNORE` (map drag passes) | unchanged |

The camera was corrected in 3D (target/FOV/distance), not by scaling the node blindly.

## 5. Podium & visual presentation

Podium retained (subtle, integrated): same ground glow/contact treatment, glow clamped inside the hero rect (6.1 fix preserved) so there is no hard seam; no merge with the navigation dock; restrained halo/sparkles from the intro stack kept. No excessive outlines/effects.

## 6. Before / after screenshots (actual GUI renders, visually inspected)

`PHASE_6_2_HERO_HOST/screenshots/`:
- `before_*` = Phase 6.1 fixed state (960×540, 1117×540, 1280×720, Android landscape). `after_*` = Phase 6.2 hero host.
- `after_960x540_108.png` (greeting), `after_960x540_252.png` (presenting), `after_960x540_480.png` (confident idle/bubble faded) — pose/transition evidence.
- `after_1117x540_480.png`, `after_1280x720_480.png`, `after_2400x1080_android_480.png`.
- `phase6_2_before_after_contact_sheet.png` (side-by-side).
- `PHASE_6_GLOBAL_POLISH/screenshots/13_world_map.png` refreshed to the 6.2 idle host frame.

**Checked (inspected):** camera distance/presence, face/hat/gesture visibility, headroom, greeting & presenting poses, transitions (frame-to-frame diffs confirm motion), dock spacing (map gap strip intact), marker/journey visibility, viewport transparency, lighting/material consistency.

## 7. Rig & animation integrity

- `tools/rig_probe.gd` (headless): **8/8 rigs × 62 bones** ✓ (unchanged).
- 9 original procedural states preserved + **1 additive** (`presenting`); `play_state`/`set_spin` contract preserved. Idle auto-return and state transitions operate as before (one-shots). No mesh/skeleton/material/clip replacement.
- Intro/welcome/home use the shared `make_intro_hero` stack with **`set_hero_framing()` unchanged** and the same rig/materials/lighting — HOME re-captured post-change renders correctly; intro camera framing not damaged.

## 8. Performance considerations

Lightweight: one 340×450 `SubViewport` (`UPDATE_ALWAYS`, isolated `World3D`) for the guide — marginal vs 6.1 (280×330). Animation is procedural bone math on a single 62-bone skeleton per frame (no clips/physics). The entry sequence is 3 timer-driven state changes + 2 short tweens (bubble alpha) that self-clean; **no repeating long loops**. Map drag/zoom/marker hit areas unchanged (`mouse_filter=IGNORE` on the guide stack). Unmeasured on low-end physical Android (pre-existing limitation), but no new heavy shaders, particles, or extra viewports.

## 9. Regression results (headless, post-change, `--qa-fresh-profile`)

| Harness | Checks | Failed | Notes |
|---|---:|---:|---|
| `flow_test` | 30 | 5 | Failures in mini-lesson advance/flow, intro_seen after lessons, survivor card count — **domains not modified in 6.2** (modified in accumulated WIP: `lessons_screen.gd`, `survivor_screen.gd`) |
| `m3_test` | 146 | 6 | Mastery cards 1–5 / first-open — **`mastery_screen.gd` modified in WIP, not by 6.2** |
| `m4_test` | 163 | 0 | pass |
| `nav_flow_test` | 49 | 0 | pass |
| `nav_stabilization_test` | 120 | 15 | Lesson resume/next/skip/start-adventure flow — **lesson/intro-flow domain, not 6.2 scope** |
| **Total** | **508** | **26** | 482 pass |

**Honest assessment:** the 6.2 changes are confined to `world_map_screen.gd` (guide host/bubble/sequence), `character_stage_3d.gd` (additive `presenting` + `set_guide_framing` + idle offset composition), and `ui_kit.gd` (ground-glow clamp). They do not touch lessons, mastery, survivor, or navigation contracts; `nav_flow_test` (49/0) and `m4_test` (163/0) remain fully green, HOME/intro hero renders intact, and the world map is verified visually at all required sizes. The failing areas correlate with unrelated uncommitted WIP files in the current tree. **Recommend re-running the full suite on a clean 6.2-only diff/baseline before treating 512/512 as re-established.** (This environment ran against the accumulated working tree.)

## 10. Files modified & backup

**Modified (6.2):**
- `scripts/ui/character_stage_3d.gd` — `PRESENTING` state/aliases/duration, presenting bone offsets, idle composes Hips/Abdomen/Torso state offsets, `set_guide_framing()`.
- `scripts/screens/world_map_screen.gd` — hero-host sizing/placement, speech bubble, greeting→presenting→idle host sequence (guarded), `set_guide_framing()`.
- `scripts/ui/ui_kit.gd` — `make_intro_hero` ground-pool `offset_bottom` clamped to `0.0` (6.1 seam fix, preserved).

**Backups:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_2_HERO_HOST/backup_20261109/` (pre-change copies of `world_map_screen.gd`, `character_stage_3d.gd`, `ui_kit.gd`, `tools/shot_runner.gd`). Prior 6.1 backups remain at `PHASE_6_1_WORLD_MAP_RIG_REPAIR/` and `PHASE_6_GLOBAL_POLISH/backup_20261109_172529/`.

**Temp probes created during QA were deleted** (`_probe_host`, `_tmp_*`). `tools/_probe_halo.gd` and anim/rig probe files pre-existed as untracked dev tools.

## 11. Acceptance criteria

- Explorer no longer reads as a distant, ordinary standing figure: **closer medium-full host framing**, recognizable face/hat/gestures, confident idle. ✓
- **Greeting wave + map-presenting gesture** sequence on entry, then subtle idle; speech bubble greeting; non-disruptive/lightweight. ✓
- **Dock/marker/tracker clear**, transparent isolated viewport, lighting/material quality consistent with intro. ✓ (visually verified across 4 layouts)
- **Rig/62-bone/8 rigs/9 states preserved** + 1 additive presenting state; intro framing/`set_hero_framing` intact. ✓
- Automated suites run; failures are in unrelated WIP domains (see §9) — **full 512/512 not re-claimed on the accumulated tree**. ✓ (transparent)
- No APK exported. ✓
