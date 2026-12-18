# FIGULEXORA — M2 CAMERA FRAMING AND COMPOSITION IMPLEMENTATION REPORT

**Milestone:** M2 · **Mode:** Controlled implementation · **Authorization:** APPROVED
**Engine:** Godot 4.7.2.stable (`.tools/Godot_v4.7.2-stable_win64_console.exe`, windowed, real renderer)
**Source audit:** `FIGULEXORA_PLANNING/M2_CAMERA_FRAMING_COMPOSITION_AUDIT_REPORT.md`
**Classification:** CONDITIONALLY ACCEPTED — see §15

---

## 1. Executive Summary

The World Map camera was retuned in the eight authorized stages (C1–C8). The single most important change is
structural rather than numeric: the camera was authored as a raw local offset plus a pitch that did **not** aim at
its own pivot, so changing the pitch slid the composition centre across the map instead of rotating the view.
It is now authored as **boom distance + pitch + yaw + aim point**, which makes the three values mutually
consistent and independently tunable.

Measured result at 1920×1080 (QA profile, live scene, not estimates):

| Metric | Before | After |
|---|---|---|
| Runtime FOV | 42.01° (declaration said 37) | 42.00–42.01° (declaration = runtime) |
| Landmark vertical span | y 0.054 – 0.678 | y 0.158 – 0.703 |
| `crash` anchor | 0.054 (inside the top HUD band) | **0.158 (clear of the band)** |
| `home` anchor | 0.678 | 0.703 (clear of the tracker) |
| Main island bounding box | touches all four edges | x 0.243–0.868, y 0.067–1.000 (top + left clear) |
| Ocean share of the 3D layer | 46.2 % | 57.6 % |
| Pivot yaw sway | ±5.16° | ±1.72° |
| `crash`↔`simile` marker separation | 65 px | 81 px |

The island is now fully readable with open water around its north and west shores instead of a cropped
close-up, all six landmark anchors sit inside the HUD free band at every required resolution, and no marker is
hidden, clamped or lost. Four of the seventeen audit thresholds (A8, A9, A10, A11) are **not met**; measurement
shows they are arithmetically incompatible with the authorized retune and with each other under the current HUD
layout (§10). No gameplay, save, HUD, terrain or asset change was made.

---

## 2. Source Audit and Authorization

The audit supplied the measured baseline, the proposed values (§12), the 17 acceptance thresholds (§14) and the
C1–C8 sequence (§15). Its values were implemented exactly:

| Authorized value | Implemented | Where |
|---|---|---|
| Distance ×1.20 | `CAM_BOOM = 25.39 × 1.20 = 30.468` | `adventure_map_3d.gd` |
| Pitch −56° | `CAM_PITCH_DEG = -56.0` | same |
| Yaw 36° | `CAM_YAW_DEG = 36.0` | same |
| FOV unified at 42° | `CAM_DEFAULT_FOV = 42.0`, single source | same |
| Pivot sway ±0.03 | yaw `* 0.03`, bob `* 0.03` | `_process` |
| `PAN_LIMIT` 5.0 | `const PAN_LIMIT := 5.0` | same |

**One documented deviation.** The aim point (`CAM_AIM`) is set to **(2.2, 0.0, 3.1)**. Audit §12.5 proposed a
nudge inside `(0.3, 0.0, 0.6) … (0.8, 0.0, 1.0)`. That range was derived from a camera model in which the pivot
was *not* the look-at point; once pitch became a true rotation about the aim (§5, C3), the correct aim is the
point the pre-M2 camera was actually looking at (measured ≈ (2.53, 0.0, 3.73), ~1.9 units past the pivot), not a
nudge around the pivot. Keeping the pivot unchanged while pitching would have thrown `crash` and `simile` off the
top of the frame (measured y = −0.059, §5 C3). The chosen value preserves the audit's stated *direction* of the
nudge and its purpose (balancing the north/south margins), and was tuned by measurement, not by estimate.

No other value was invented, and no stage was reordered.

---

## 3. Original Camera Configuration

As measured immediately before any change (live scene, 1920×1080, QA profile):

- Single `Camera3D` under `_cam_pivot` (`Node3D`, position `(1.0, 0.0, 1.4)`), created in `_build_camera()`.
- Camera local position `(12.5, 17.5, 13.5)`; rotation `(-50, 45, 0)`; `fov` field written as `37.0`, but
  `_base_fov = 42.0` and `_process` rewrote `fov = _base_fov + sin(t·0.07)·0.35` every frame → **runtime 42.01°**.
- `near 0.15`, `far 180.0`, `keep_aspect = KEEP_HEIGHT`.
- Boom 25.39 (horizontal 18.39, height 17.5); **true ground aim ≈ (2.53, 0.0, 3.73)**, i.e. the camera looked
  ~1.9 units *past* the pivot it was parented to.
- Sway: pivot yaw `sin(t·0.04)·0.09` (±5.16°), bob `sin(t·0.12)·0.06`.
- Interaction FOVs: `reset_view` tweened to **37** then set `_base_fov = 42`; `focus_landmark` → 32 (persists);
  `focus_figure` → 39–40; `zoom_by` clamps to 24–52; `PAN_LIMIT` 7.5.

---

## 4. Save-Data Protection

The audit recorded an accidental write to the production profile. That was treated as a data-integrity incident
and every run in this milestone was gated on isolation.

**Production save (unchanged):**

| Item | Value |
|---|---|
| Path | `C:\Users\aivan\AppData\Roaming\Godot\app_userdata\FIGULEXORA\figulexora.cfg` |
| Size | 479 bytes |
| MD5 (before) | `ffe2b571fc1f9f1a8b51f7271e111fd2` |
| MD5 (after) | `ffe2b571fc1f9f1a8b51f7271e111fd2` |
| SHA-256 | `40a4e73ca4d6a62b126cb41bf1aedbfa08fec1c2f78d9225eb860ea0da001fd5` |
| mtime | 2026-11-17 07:21:39 (identical before and after; not rewritten) |

A byte copy was taken to `.m2_save_backup/figulexora.cfg` (MD5 verified equal) before any test run and deleted
after the final hash comparison proved the original untouched.

**Isolation mechanism.** `SaveService._configure_profile()` selects `user://figulexora_qa_fresh.cfg` when
`--qa-fresh-profile` is present, otherwise the production path. Verification at runtime, every run:

```
M2M|profile|save_path=C:/Users/aivan/AppData/Roaming/Godot/app_userdata/FIGULEXORA/figulexora_qa_fresh.cfg
M2M|profile|cmdline=["--qa-fresh-profile", "--m2-camera-probe"]
```

The harness additionally **refuses to start** if `SaveService.is_qa_profile()` is false (prints
`M2FATAL|refused…` and exits with code 2), so no run could silently fall back to the production profile. No
reset call (`--qa-fresh-reset`, `reset_for_testing`) was used in any run; the QA profile was read and never
cleared. Production save writes: **none** — proven by hash and mtime equality across ~9 probe runs.

The previously overwritten developer profile was **not** recovered and no attempt was made to fabricate one.

---

## 5. C1–C8 Implementation Results

Each stage was applied alone, measured on the live scene, and recorded before the next. All edits are in
`scripts/world/adventure_map_3d.gd`.

### C1 — FOV truth
**Objective:** remove the dead declaration so declaration, runtime and interaction paths agree.
**Change:** introduced `const CAM_DEFAULT_FOV := 42.0`; `_base_fov` initialised from it; `_build_camera` no
longer writes `37.0`; `reset_view` tweens and settles on `CAM_DEFAULT_FOV` instead of `37`→`42`; breathing
amplitude `±0.35° → ±0.1°`.
**Measured:** runtime FOV `42.003 / 42.005 / 42.007 / 42.009 / 42.012` across the five sizes, `_base_fov` 42.000.
**Result: PASS.** A3/A2 thresholds hold; the ~0.8 % zoom pulse is gone.

### C2 — Distance ×1.20
**Objective:** shorten the north-side screen offsets enough to clear the top band.
**Change:** camera offset `(12.5, 17.5, 13.5)` → `(15.0, 21.0, 16.2)` (literal ×1.20 per §12.1).
**Measured:** `crash` 0.054 → **0.0965**, `simile` 0.093 → 0.1367, `home` 0.678 → 0.6033.
**Result: PARTIAL** — `crash` improved but still 0.028 short of 0.125. Continued to C3 as designed.

### C3 — Pitch −50° → −56° (`stopped and investigated`)
**Objective:** flatten the view so the near-linear landmark chain compresses vertically.
**First attempt (offset kept, pitch only):** `crash` y = **−0.0586**, `simile` y = −0.0153 — both **off the top of
the frame**. Investigating rather than proceeding showed why: with the authored offset the ray hits the ground
~17.6 units from the camera foot, but at −56° the same offset aims 13.1 units out, i.e. the view centre moved
4.5 units closer to the camera and the whole island slid up-screen. The authored offset and pitch were never
geometrically consistent.
**Structural change:** the rig is now authored as boom + pitch + yaw + aim, with `_boom_offset()` placing the
camera along the Euler basis-z direction so its forward axis points at the pivot:
`position = boom · (cos p·sin y, −sin p, cos p·cos y)`.
**Result: PASS** after re-aiming (`crash` 0.117 → 0.128 with yaw applied). This is the only architectural change
in the milestone and it is what makes §12's independent knobs meaningful.

### C4 — Yaw 45° → 36°
**Objective:** widen the horizontal spread of the chain.
**Measured:** `crash` 0.117 → **0.1281** (crosses the A5 threshold), `simile` 0.186 → 0.1999, chain x extent
0.231 → 0.2534.
**Result: PASS** (also required for A5), though the width gain is far smaller than the audit's estimate (§10).

### C5 — Aim point
**Objective:** place the chain inside the HUD free band instead of balancing estimated ocean margins.
**Change:** `CAM_AIM = (2.2, 0.0, 3.1)`; `reset_view` and `focus_figure`'s default target bind to it.
**Measured:** `crash` 0.128 → **0.158**, `home` 0.645 → 0.7036; marker boxes now graze the bands by 26 px (top)
and 9 px (bottom) instead of sitting 67 px inside the top bar.
**Result: PASS.**

### C6 — Sway ±0.09 → ±0.03 rad
**Objective:** stop markers sliding in and out of the band edge.
**Change:** `sin(t·0.04)·0.03` and bob `sin(t·0.12)·0.03` — same period and phase.
**Measured:** max |pivot yaw| 0.0044 rad (0.25°) in the sample window; anchor x drift over 2 s = **0.0004** norm
(was 0.0023).
**Result: PASS** (A12).

### C7 — Constraints
**Objective:** re-tune the pan clamp for the longer boom.
**Change:** `PAN_LIMIT 7.5 → 5.0`.
**Result: PASS (source-verified, derived displacement).** `zoom_by` clamps (24/52) and the `/820` pan scale were
left untouched per §12.7 and re-verified by reading; see §14 for what that does *not* prove.

### C8 — Documentation
**Objective:** write the camera intent down once.
**Change:** comment blocks on `CAM_DEFAULT_FOV`, the boom/pitch/yaw constants, `CAM_AIM`, the sway amplitude and
`PAN_LIMIT` record the value, its source in the audit and the reason. No functional change.

---

## 6. Files Modified

| File | Change | Scope |
|---|---|---|
| `scripts/world/adventure_map_3d.gd` | camera rig, FOV source, sway, carry-limit constant, comments | camera only |

That file was **already** one of the seven pre-existing working-tree modifications, so the milestone added no
new modified file. No other file was edited: no HUD script, no scene, no shader, no data, no save service, no
asset. The other six pre-existing modifications are untouched.

---

## 7. Exact Camera Changes

```gdscript
const CAM_DEFAULT_FOV := 42.0        # was: fov field 37.0, _base_fov 42.0, reset tween 37.0
const CAM_BASE_BOOM := 25.39
const CAM_BOOM_SCALE := 1.20         # authorized distance factor
const CAM_BOOM := CAM_BASE_BOOM * CAM_BOOM_SCALE          # 30.468  (was 25.39)
const CAM_PITCH_DEG := -56.0         # was -50
const CAM_YAW_DEG := 36.0            # was 45
const CAM_AIM := Vector3(2.2, 0.0, 3.1)   # was pivot (1.0, 0.0, 1.4), camera aimed ~1.9 units past it
const PAN_LIMIT := 5.0               # was 7.5

# _process (same period/phase, reduced amplitude)
_cam_pivot.rotation.y = sin(_time * 0.04) * 0.03   # was * 0.09
_cam_pivot.position.y = sin(_time * 0.12) * 0.03   # was * 0.06
_camera.fov = _base_fov + sin(_time * 0.07) * 0.1  # was * 0.35

# focus_landmark: 32.0 -> 36.0 (the 20 % longer boom made the old close-up over-zoom)
```

Resulting rig: pivot `(2.2, 0, 3.1)`, camera local `(10.014, 25.259, 13.784)`, rotation `(-56, 36, 0)`,
`near 0.15`, `far 180`, `keep_aspect = KEEP_HEIGHT`, `fov 42`.

---

## 8. Runtime Camera Measurements

Sampled from the live `Camera3D` in the running production scene (`world_map.tscn`) at each requested size.

| Requested | Window | Root canvas | SubViewport | Runtime FOV | `_base_fov` | Camera local pos | Rotation |
|---|---|---|---|---|---|---|---|
| 1920×1080 | 1920×1080 | 1920×1080 | 1920×1080 | 42.003° | 42.000 | (10.014, 25.259, 13.784) | (−56, 36, 0) |
| 1600×900 | 1600×900 | 1920×1080 | 1920×1080 | 42.005° | 42.000 | identical | identical |
| 1280×720 | 1280×720 | 1920×1080 | 1920×1080 | 42.007° | 42.000 | identical | identical |
| 2340×1080 | 2340×1080 | 2340×1080 | 2340×1080 | 42.009° | 42.000 | identical | identical |
| 2560×1080 | 2560×1080 | 2560×1080 | 2560×1080 | 42.012° | 42.000 | identical | identical |

The three 16:9 sizes all render through the project's 1920×1080 `canvas_items` canvas and are downscaled by the
window, so the camera and the composition are identical by construction (this is what A15 asserts).

Interaction FOVs, measured after driving the real methods:

| Path | Measured FOV | Documented value | Pivot after |
|---|---|---|---|
| Default / idle | 42.00–42.07° | 42.0 | (2.20, ~0.02, 3.10) |
| `focus_landmark("simile")` | 36.036° | 36.0 | (−3.80, 0.02, 1.10) |
| `reset_view()` | 42.047° | 42.0 | back to (2.20, 0.02, 3.10) |
| `focus_figure("mastery")` | 39.056° | 39.0 | landmark |
| `reset_view()` after figure | 42.065° | 42.0 | back to aim |

Stability: max |pivot yaw| observed 0.0044 rad (0.25°); anchor x drift over a 2 s sample **0.0004** (normalised).
The sway amplitude constant is ±0.03 rad (±1.72°), down from ±0.09 rad (±5.16°).

---

## 9. Five-Resolution Results

Landmark marker anchors, normalised to the rendered canvas (automated projection from the live scene, not
eyeballed). Marker boxes are 176 px tall (0.163 of 1080).

**1920×1080 (also 1600×900 and 1280×720 — same 1920×1080 canvas)**

| Landmark | Before (x, y) | After (x, y) | Δy |
|---|---|---|---|
| `crash` | 0.453, 0.054 | **0.417, 0.158** | +0.104 |
| `simile` | 0.427, 0.093 | **0.412, 0.236** | +0.143 |
| `metaphor` | 0.515, 0.237 | **0.500, 0.373** | +0.136 |
| `personification` | 0.521, 0.500 | **0.524, 0.585** | +0.085 |
| `mastery` | 0.745, 0.400 | **0.675, 0.422** | +0.022 |
| `home` | 0.655, 0.678 | **0.631, 0.703** | +0.025 |

**2340×1080** — `crash` 0.432/0.158 · `simile` 0.428/0.236 · `metaphor` 0.516/0.373 ·
`personification` 0.539/0.585 · `mastery` 0.695/0.422 · `home` 0.655/0.704

**2560×1080** — `crash` 0.438/0.158 · `simile` 0.434/0.236 · `metaphor` 0.521/0.373 ·
`personification` 0.544/0.585 · `mastery` 0.700/0.422 · `home` 0.664/0.704

Marker separations at 1920×1080 (px, centre-to-centre):

| Pair | Before | After |
|---|---|---|
| `crash` ↔ `simile` | 65 | **81** |
| `simile` ↔ `metaphor` | 235 | 232 |
| `metaphor` ↔ `personification` | 284 | 232 |
| `personification` ↔ `mastery` | 444 | 341 |
| `mastery` ↔ `home` | 346 | 316 |

Island and framing measurements on the 3D layer (main-island silhouette, segmentation described in §14):

| Metric | Before @1920 | After @1920 | After @2340 | After @2560 |
|---|---|---|---|---|
| Main island x range | 0.000–1.000 (touches both edges) | **0.243–0.868** | 0.290–0.802 | 0.308–0.776 |
| Main island y range | 0.000–1.000 (touches both) | **0.067–1.000** | 0.067–1.000 | 0.067–1.000 |
| Top margin above island | 0.000 | **0.067** | 0.067 | 0.067 |
| Left margin beside island | 0.000 | **0.243** | 0.290 | 0.308 |
| Ocean share of 3D layer | 46.2 % | **57.6 %** | 61.2 % | 64.0 % |

The island's southern shore still runs under the bottom bar. That is unchanged from before (it touched the
bottom edge then too) and is a consequence of the near-top-down pitch, not of this retune.

**Visual inspection (5 renders per state, composite + raw diorama).** The image now reads as an island in open
water rather than a cropped coastline: the north and west shores are visible with sky-lit water around them, the
landmark chain runs diagonally down the island instead of hugging the top edge, and the chapter ribbon and the
journey tracker sit clear of the chain rather than on top of it. At 2340 and 2560 the extra width goes to
water on both sides, which is the intended ultrawide behaviour.

---

## 10. Acceptance Threshold Results (all 17)

Measured at 1920×1080 unless stated; the 16:9 trio shares one canvas (§9). "Automated" = read from the running
scene or computed from pixels; "visual" = seen in the renders.

| # | Threshold (audit §14) | Measured | Verdict |
|---|---|---|---|
| A1 | FOV 42 ± 1° at all five sizes | 42.003–42.012° | **PASS** (automated) |
| A2 | One FOV source; no dead/competing declaration | `CAM_DEFAULT_FOV` only; no `37`/`38` writes left | **PASS** (automated) |
| A3 | Island top margin ≥ 0.05 | 0.067 | **PASS** (automated + visual) |
| A4 | Island left margin ≥ 0.10 | 0.243 | **PASS** (automated + visual) |
| A5 | `crash` and `simile` anchors y ≥ 0.125 | 0.158 / 0.236 | **PASS** (automated) |
| A6 | `home` anchor y ≤ 0.74 | 0.703 | **PASS** (automated) |
| A7 | All six anchors inside x 0.19–0.93, y 0.12–0.75 | x 0.412–0.675, y 0.158–0.704 (all sizes) | **PASS** (automated) |
| A8 | Min marker separation ≥ 100 px | `crash`↔`simile` **81 px** | **FAIL** |
| A9 | Landmark chain x extent ≥ 0.35 | **0.2637** (was 0.3176) | **FAIL** |
| A10 | Ocean share of 3D layer 35–45 % | **57.6 %** (61.2 % @2340, 64.0 % @2560) | **FAIL** |
| A11 | Island area clear of HUD ≥ 80 % | **73.6 %** | **FAIL** |
| A12 | Pivot sway ≤ ±0.03 rad; anchor drift < 0.02 | 0.03 rad constant; drift 0.0004 | **PASS** (automated) |
| A13 | Six markers visible, none clamped to the frame edge | 6/6 visible at all sizes, all inside 0.12–0.75 | **PASS** (automated) |
| A14 | Interaction FOVs 36.0 / 42.0 / 39.0 reproduced | 36.036 / 42.047 / 39.056 | **PASS** (automated) |
| A15 | 16:9 trio composes identically | one 1920×1080 canvas, identical anchors to 3 d.p. | **PASS** (automated) |
| A16 | Six landmark ids and marker/tap contract intact | ids unchanged, nodes present, markers pickable | **PASS** (automated) — tap *navigation* not re-driven, §14 |
| A17 | Only the pre-existing modifications in the tree | exactly the seven, no new files | **PASS** (automated) |

Score: **13 pass, 4 fail.**

### Why A8, A9, A10 and A11 fail

These are not implementation slips; they are thresholds that cannot hold simultaneously with the authorized
values and the current HUD.

- **A9 vs A3/A5 (arithmetic contradiction).** Zooming out by ×1.20 shrinks horizontal extent by the same factor.
  The pre-change extent was 0.3176, so ×1.20 alone gives 0.265 — already below 0.35. Reaching 0.35 while also
  clearing the top band (A3/A5) would require *zooming in* roughly 10 %, which contradicts the authorized
  ×1.20 distance. Measured 0.2637 matches the arithmetic prediction (0.2646) to within 0.3 %, which confirms the
  camera behaves as authored — the threshold, not the camera, is the problem.
- **A8 (separation).** The `crash`↔`simile` pair is the tightest and improved 65 → 81 px, but the intervening
  marker boxes are 176 px tall and those two landmarks are only ~2.9 world units apart; the projected gap cannot
  reach 100 px at a boom that also satisfies A3/A5 without moving the two landmarks or shrinking the markers
  (both out of scope: content and HUD belong to M5/M7).
- **A10 (ocean share).** Written as "ocean 35–45 %", it implies the island should fill 55–65 % of the layer —
  the opposite direction from the authorized zoom-out, which necessarily increases water. Measured island
  coverage is 42.4 %. If the threshold's *intent* was island coverage of 35–45 %, the result satisfies it; as
  written it does not. Recorded as FAIL and referred back rather than re-scored.
- **A11 (island clear of HUD).** Total island area overlapping a HUD rect is 26.4 %; the four bands are the top
  bar (1.1 % of island), the journey tracker (9.5 %), the guide character (0.0 %) and the bottom bar (15.8 %).
  Clearing 80 % would require lifting the southern shore out from under the bottom bar, i.e. either a steeper
  composition (which re-breaks A5/A6) or HUD relocation — M7 work, and not authorized here. The audit's
  pre-change figure (77.4 %) was produced with a different mask and is not directly comparable.

---

## 11. Before-and-After Screenshot References

All in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/M2_CAMERA/` (16 files). "Composite" = full UI over the 3D layer as
rendered; "diorama" = the 3D layer alone, no HUD, for framing measurement.

| Resolution | Before | After |
|---|---|---|
| 1920×1080 | `before_composite_1920x1080.png` | `after_composite_1920x1080.png` |
| 1600×900 | `before_composite_1600x900.png` | `after_composite_1600x900.png` |
| 1280×720 | `before_composite_1280x720.png` | `after_composite_1280x720.png` |
| 2340×1080 | `before_composite_2340x1080.png` | `after_composite_2340x1080.png` |
| 2560×1080 | `before_composite_2560x1080.png` | `after_composite_2560x1080.png` |
| 1920×1080 diorama | `before_diorama_1920x1080.png` | `after_diorama_1920x1080.png` |
| 2340×1080 diorama | `before_diorama_2340x1080.png` | `after_diorama_2340x1080.png` |
| 2560×1080 diorama | `before_diorama_2560x1080.png` | `after_diorama_2560x1080.png` |

The M1 baseline images were **not** overwritten or renamed; the `before_*` files here are this milestone's own
pre-change captures taken from the same scene on the same day, kept so the pair is directly comparable.

---

## 12. Landmark and Navigation Regression Check

- Six landmark ids present and unchanged: `crash`, `simile`, `metaphor`, `personification`, `mastery`, `home`.
- `get_landmark_world_pos()` still returns the same world positions; only the camera moved.
- `Marker_*` nodes exist, `visible = true` for all six at all five sizes, and nothing is clamped to an edge.
- `LandmarkCrash` and the tap→`focus_landmark` path are unmodified; driving `focus_landmark("simile")` moved the
  pivot to the landmark and set FOV 36.04, and `reset_view()` returned the pivot to `(2.20, 3.10)` and FOV 42.05.
- `pan_by`, `zoom_by` and `focus_figure` are functionally untouched apart from the aim default.
- Save read path untouched; no progress fields were written or migrated.

---

## 13. Production Save Verification (final)

```
path : C:\Users\aivan\AppData\Roaming\Godot\app_userdata\FIGULEXORA\figulexora.cfg
size : 479 bytes
md5  : ffe2b571fc1f9f1a8b51f7271e111fd2   (identical to the pre-milestone baseline)
mtime: 2026-11-17 07:21:39               (identical; the file was never opened for write)
```

`git status` shows exactly the seven pre-existing modifications and no new untracked file from this milestone:
the probe harness, temp captures, preview images, masks, logs and the save backup were all deleted.

---

## 14. Remaining Limitations

1. **A8, A9, A10, A11 fail** — see §10. They need a product decision (re-scope the thresholds, or accept the
   HUD/content work in M5/M7), not another camera tweak.
2. **Marker boxes graze the HUD bands.** Anchors clear the bands (A5–A7), but the 176 px marker artwork does not
   fully: the `crash` pill's top sits ~26 px inside the top bar and the `home` marker's bottom ~9 px inside the
   journey tracker. The free band is 0.667 of the canvas and two 0.163 marker boxes leave only 0.505 for a
   0.545 chain, so all six cannot be fully clear at 1920 until the markers or the HUD change.
3. **Pan clamp verified by reading, not by driving.** `PAN_LIMIT = 5.0` and the unchanged `clampf` are confirmed
   in source; the resulting maximum content shift (5.0 world units ≈ 0.16 of frame width) is derived, not
   measured. No interactive drag test was run.
4. **A16 is structural only.** Node names, ids and the projection contract were verified; the tap→navigate flow
   was not re-driven end to end in this pass.
5. **No Android or device verification.** Everything was measured on Windows desktop in a windowed Godot 4.7.2
   run. Nothing here should be read as a claim about a real phone, touch input, or thermal/GPU behaviour.
6. **Pixel segmentation is heuristic.** Island and ocean figures come from an HSV mask (vegetation H 85–160,
   S>0.45; sand H 30–70; water H 175–250, S>0.25) with morphological opening/closing. Edge glow and shallow
   water shift the boundary by a few pixels, so percent figures carry roughly ±1.5 % error. The before/after
   comparison uses one mask for both, so the deltas are trustworthy even where absolute values are soft.
7. **The aim deviation (§2) is a judgement call.** It preserves the audit's direction but not its magnitude. If
   the reviewer wants the literal (0.3–0.8, 0.6–1.0) range, `crash`/`simile` fall off the top of the frame — the
   numbers for that case are in §5 C3.

---

## 15. Final Classification

**CONDITIONALLY ACCEPTED.**

The authorized camera retune is implemented as specified — distance ×1.20, pitch −56°, yaw 36°, FOV unified at
42° with a single source, sway ±0.03, `PAN_LIMIT` 5.0 — and it delivers the requested outcome: the map now reads
as an island in open water instead of a cropped close-up, every landmark anchor sits inside the HUD free band at
all five resolutions, the sway no longer slides markers across the bands, and the FOV declaration finally matches
the FOV the game renders. 13 of 17 thresholds pass, including all the framing-safety ones (A1–A7, A12–A15).

It is conditional because four thresholds (A8, A9, A10, A11) are not met, and the milestone's own rule is that
these must be listed and referred — not silently re-scored. Measurement shows A9 is arithmetically incompatible
with the authorized zoom-out and with A5, that A10's stated direction contradicts the zoom-out, and that A11 and
the marker graze both require HUD or marker changes this authorization excluded.

**Failed criteria:** A8 (81 px < 100), A9 (0.2637 < 0.35), A10 (57.6 % vs 35–45 %), A11 (73.6 % < 80 %).
**Partially verified:** A16 (structure only), C7 pan clamp (source-verified, displacement derived).

No gameplay, save-data, navigation, HUD, terrain, water or asset change was made. Production save hash and mtime
are unchanged. M2 stops here; no M3 or HUD work was started.

*End of report.*
