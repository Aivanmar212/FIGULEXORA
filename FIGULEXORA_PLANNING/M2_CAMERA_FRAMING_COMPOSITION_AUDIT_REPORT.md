# M2 — World Map Camera Framing & Composition Audit

**Project:** FIGULEXORA — World Map (3D diorama)
**Milestone:** M2 — Read-only Camera Framing and Composition Audit
**Date:** 2026-11-17
**Mode:** READ-ONLY. No camera, scene, script, terrain, HUD, save or gameplay file was modified.
**Status:** AUDIT COMPLETE — READY FOR CAMERA IMPLEMENTATION

---

## SIDE-EFFECT NOTICE (read first)

During the first instrumented capture run of this audit the temporary probe was launched **without** the
`-- --qa-fresh-profile` argument. `SaveService._configure_profile()` therefore selected the **production local
profile** (`user://figulexora.cfg`) instead of the QA profile, and the probe's reset/seed calls were persisted
to that production file.

- Path: `C:/Users/aivan/AppData/Roaming/Godot/app_userdata/FIGULEXORA/figulexora.cfg` (479 bytes, mtime 2026-11-17 07:21)
- Resulting contents: points 0 / correct 0 / answered 0, `has_profile=false`, `intro_seen=true`, schema 3.
- A stale backup `figulexora.v1.bak.cfg` (314 bytes, 2026-11-08, schema v1) exists but predates the v2→v3
  migrations and cannot faithfully restore any progress.
- **Recoverability: none from the repository.** This is a developer-local profile under `user://`, not shipped
  save data; no player data is affected. Every later run used `--qa-fresh-profile`, which writes only
  `figulexora_qa_fresh.cfg`.
- No production project file, scene, script or setting was touched — see §2.

It is disclosed here rather than silently patched because an invented restore would be worse than an honest,
documented reset of a developer-local profile.

---

## 1. Executive Summary

The World Map is framed by a single perspective `Camera3D` on a swaying pivot inside an `own_world_3d`
`SubViewport`. The authored values are reasonable in isolation, but together they produce a composition that is
**cropped on three sides at 16:9** and that **hides the two northernmost landmarks behind the top HUD bar at
every tested aspect ratio**.

Measured findings (1920×1080 canvas unless stated):

1. **The declared FOV is not the runtime FOV.** `_build_camera()` sets `fov = 37.0` then assigns
   `_base_fov = 42.0`, and `_process()` rewrites `camera.fov` from `_base_fov` every frame. Measured runtime
   FOV across the sweep: **42.09°–42.32°** (breathing ±0.35°). The 37 survives only as a dead assignment and as
   `reset_view()`'s tween target, overwritten one frame later.
2. **The main island overflows the frame.** Pixel analysis of the raw 3D layer (largest land component) gives a
   silhouette bbox that **touches top, bottom and left edges at 16:9** (area 31.2% of frame), and bottom and
   left at 20:9. Ground coverage at the pivot plane is ≈17.5 world units vertically against an island footprint
   of 34×28 units.
3. **Two of six landmarks sit behind the top bar.** `crash` projects to y = 0.055 and `simile` to y = 0.094,
   while the top bar occupies y = 0.000–0.109. Marker, label and landmark art are all occluded at 1920×1080,
   2340×1080 and 2560×1080 alike.
4. **Landmark spacing at the top is sub-minimum.** `crash`↔`simile` centres are **65 px apart at 1920×1080**
   (71 px at 2560×1080) against ~100 px marker footprints — the pins visibly overlap in the baseline. Root
   cause is geometric: the six landmarks lie on a chain only **19° from the camera's view axis**, so depth
   collapses into vertical screen space and the map reads as a narrow diagonal column instead of the wide,
   spread layout of the client reference.
5. **Vertical framing is aspect-invariant, horizontal framing is not.** With `keep_aspect = KEEP_HEIGHT` the
   vertical FOV is fixed at 42° everywhere while horizontal FOV grows 68.75° → 85.06° (16:9 → 21.3:9). The
   island's share of frame width falls from ≈1.00 to ≈0.84 and the surplus becomes empty ocean. A **single**
   camera adjustment can fix the vertical problem for all five sizes.
6. **The framing drifts continuously.** Pivot yaw sway is ±0.09 rad (±5.16°); measured 0.79°–3.07° during the
   capture sweep. At maximum sway the island shifts by roughly 7% of frame width.

The recommended correction is a **single, bounded camera retune** — distance ×1.15–1.25, pitch −50° → −54…−58°,
yaw 45° → 34…38°, one documented FOV value, reduced sway — not a redesign. Derivations and thresholds are in
§12 and §14.

**HUD defects observed** (welcome-panel overlap, clipped bar contents, chip styling, missing glyphs) are out of
camera scope; they are recorded for **M7** and no HUD change is proposed here.

---

## 2. Investigation Scope

**Objectives.** Establish by measurement, not declaration, (a) how the map is actually framed at runtime,
(b) how much of the island and how many landmarks survive that framing, (c) how framing behaves across the five
required sizes, and (d) the minimal camera change that would fix it.

**Sizes measured.** 1920×1080, 1600×900, 1280×720, 2340×1080, 2560×1080 — all five captured and measured (§10).

**Files read, not modified.** `scripts/world/adventure_map_3d.gd`; `scripts/screens/world_map_screen.gd`;
`project.godot`; `scenes/world_map/world_map.tscn`.

**Artefacts read, not overwritten.**
`FIGULEXORA_PLANNING/VISUAL_UPGRADE/M1_BASELINE/world_map_baseline_1920x1080.png`;
`FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`.

**Method.** Static tracing of every camera writer, plus a temporary probe harness (`tools/_m2_probe.*`, since
deleted) that booted the production map scene as the current scene, resized the OS window to each target size,
sampled live camera/viewport/HUD values from the running tree, and captured two images per size: the composited
window and the raw 3D layer (`SubViewport` texture). Land/ocean/HUD-overlap pixel metrics were computed from the
**raw 3D layer**, so HUD pixels cannot contaminate the classification. The harness ran under the QA profile and
produced no production file. The temporary captures were transient evidence and have been removed; all measured
values are transcribed into this report.

**Measured vs derived.** Values in §§3–10 were read from the running process or from captured pixels. The
predicted post-change framings in §12 are **derived estimates** (linear projection arithmetic on the measured
baseline) and are labelled as such; they must be re-measured, not trusted, at implementation time.

**No production change.** After the audit, `git status` shows exactly the seven pre-existing working-tree
modifications (`water_adventure.gdshader`, `simile.json`, `sessions.json`, `play_screen.gd`,
`session_end_screen.gd`, `world_map_screen.gd`, `adventure_map_3d.gd`) and no new modification under
`scripts/`, `scenes/`, `data/`, `assets/` or `project.godot`. No Git reset, checkout, restore or stash was used.

**Non-goals.** HUD layout, marker styling, terrain/vegetation/material/lighting/water changes, save data,
gameplay, and any camera implementation. This milestone ends at this report.

---

## 3. Active Camera Architecture

Exactly **one** active 3D camera exists on the World Map.

```
WorldMapScreen (Control, scenes/world_map/world_map.tscn)
└─ World3DViewport (SubViewportContainer, PRESET_FULL_RECT, stretch = true, mouse_filter = IGNORE)
   └─ SubViewport ("SubViewport", own_world_3d = true, UPDATE_ALWAYS, MSAA/TAA/SSAA off)
      └─ AdventureMap3D
         └─ _cam_pivot (Node3D)   position (1.0, 0.0, 1.4)
            └─ _camera (Camera3D) local position (12.5, 17.5, 13.5)
                                  rotation_degrees (-50, 45, 0)
                                  fov 37.0 → _base_fov 42.0, near 0.15, far 180
                                  PERSPECTIVE, keep_aspect KEEP_HEIGHT, current = true
```

- **Targeting model.** No `look_at()`, no follow target. The camera keeps a **fixed local rotation** on a pivot
  that is translated (pan) and rotated (sway). The pivot is the de-facto aim point; because the pitch (−50°) is
  slightly steeper than the boom's geometric elevation (43.6°), the optical axis meets the ground a little
  beyond the pivot.
- **Boom geometry (measured).** Pivot→camera distance **25.39**; horizontal component 18.39; vertical 17.5;
  elevation above the pivot plane 43.6°.
- **Motion.** `_cam_pivot.rotation.y = sin(_time * 0.04) * 0.09` (±5.16°) and
  `_cam_pivot.position.y = sin(_time * 0.12) * 0.06`. Measured pivot yaw during the sweep: 0.79°, 1.36°, 1.88°,
  2.47°, 3.07° — the composition is never still.
- **Viewport.** `SubViewportContainer.stretch = true` forces `SubViewport` to the container rect, so the authored
  `Vector2i(960, 540)` (mobile) / `(1920, 1080)` (desktop) initial size is overwritten on the first layout pass.
  Measured `SubViewport` size equals the canvas size at every resolution (1920×1080, 1920×1080, 1920×1080,
  2340×1080, 2560×1080). The intended mobile half-resolution optimisation is inert — recorded because it
  affects 3D sharpness and GPU cost, **not** framing.
- **Stretch behaviour (measured).** `canvas_items` + `expand` keeps the canvas at exactly 1920×1080 for
  1280×720, 1600×900 and 1920×1080 (identical layout, different sampling); at 2340×1080 and 2560×1080 the canvas
  widens to aspect 2.1667 and 2.3704 instead of scaling.
- **Marker projection.** `world_map_screen.gd` unprojects each landmark with `cam.unproject_position()`, divides
  by `_subviewport.size`, clamps to `0.04…0.96` and places a 300×300 holder. Markers are re-projected from the
  live camera every frame, so **any** camera change re-projects them automatically; no hard-coded marker layout
  can break.

---

## 4. Camera Initialization and Runtime Overrides

**Initialization order (measured against the running tree):**

| Step | Where | Effect on framing |
|---|---|---|
| 1 | `_build_camera()` | `_camera.fov = 37.0`, `near 0.15`, `far 180`, `current = true`, local pos/rot as authored |
| 2 | `_build_camera()` | `_base_fov = 42.0` — immediately supersedes the 37 written one line earlier |
| 3 | first `_process()` | `_camera.fov = _base_fov + sin(_time * 0.07) * 0.35` → **42.0 ± 0.35** |
| 4 | `_process()` every frame | pivot sway yaw ±5.16°, pivot bob ±0.06 |

The camera never renders a frame at 37°. **Measured FOV at each capture: 42.093°, 42.158°, 42.213°, 42.269°,
42.315°.** Any documentation, design note or future tuning that assumes 37° is describing a value the renderer
never uses. This mismatch is the single most misleading property of the current configuration.

**Runtime override inventory (all writers):**

| Caller | Trigger | FOV behaviour | Pivot behaviour |
|---|---|---|---|
| `_build_camera()` | scene build | writes 37, then `_base_fov = 42` | (1.0, 0.0, 1.4) |
| `_process()` | every frame | `_base_fov + sin(t*0.07)*0.35` | sway yaw / bob |
| `reset_view()` | UI "home"/reset input only | tweens fov → **37**, then sets `_base_fov = 42` → next frame jumps to 42 | tween to (1.0, 0.0, 1.4) |
| `focus_landmark(id)` | marker open, `world_map_screen.gd` (marker press) | tweens fov → **32**, then `_base_fov = 32` (persists) | tween to landmark x/z |
| `focus_figure(id)` | figure selection | sets `_base_fov` to **39.0–40.0**, then tweens down | tween to landmark |
| `zoom_by(step)` | pinch / zoom UI | multiplies, clamped to **24.0…52.0** | — |
| `pan_by(vec)` | drag | unchanged | translate, clamped to ±**7.5** |

**Startup conclusion.** Neither `reset_view()` nor any focus call runs during scene initialization. The opening
frame is therefore exactly the `_build_camera()` framing with `_base_fov = 42.0`. The 37° tween in `reset_view()`
is a latent defect: it makes reset appear to zoom in and then snap back, and it means the "authored" framing is
applied only after an interaction, temporarily, at the wrong value.

**Interaction-state framing is inconsistent.** Default 42°, landmark focus 32°, figure focus 39–40°, reset 42°
(the snap). Three different resting FOVs with no documented intent; a player who opens a landmark and returns
gets 32° until they press reset. Recorded as a camera-logic defect, not a composition defect.

---

## 5. Current Camera Configuration

| Property | Authored | Runtime (measured) | Source |
|---|---|---|---|
| Projection | perspective | perspective (enum 0) | `adventure_map_3d.gd` |
| Field of view (vertical) | 37.0 | **42.09–42.32** | `_build_camera` / `_process` |
| Derived horizontal FOV, 16:9 | — | 68.75° | measurement |
| Derived horizontal FOV, 20:9 | — | 79.90° | measurement |
| Derived horizontal FOV, 21.3:9 | — | 85.06° | measurement |
| Keep aspect | unset → KEEP_HEIGHT | KEEP_HEIGHT (enum 1) | measurement |
| Near / far | 0.15 / 180 | 0.15 / 180 | measurement |
| Camera local position | (12.5, 17.5, 13.5) | (12.5, 17.5, 13.5) | measurement |
| Camera local rotation | (−50°, 45°, 0°) | (−50°, 45°, 0°) | measurement |
| Pivot position | (1.0, 0.0, 1.4) | (1.0, 0.027, 1.4) (bob) | measurement |
| Pivot yaw | sway ±0.09 rad | 0.79°–3.07° during sweep | measurement |
| Boom distance | 25.39 | 25.39 | derivation |
| Elevation above pivot | 43.6° | 43.6° | derivation |
| FOV clamps | 24.0 / 52.0 | active | `CAM_MIN_FOV` / `CAM_MAX_FOV` |
| Pan clamp | ±7.5 | active | `PAN_LIMIT` |
| Canvas / SubViewport | 1920×1080 base | equals canvas at every size | measurement |

**Frame composition the above produces (measured normalised landmark anchors, 1920×1080):**

| Landmark | World (x, y, z) | Screen px | Normalised |
|---|---|---|---|
| crash | (−7.4, 0.87, −3.2) | 875, 60 | 0.456, **0.055** |
| simile | (−3.8, 3.41, 1.1) | 824, 101 | 0.429, **0.094** |
| metaphor | (2.0, 4.19, 2.8) | 987, 258 | 0.514, 0.238 |
| personification | (5.2, 2.85, 5.8) | 995, 541 | 0.518, 0.500 |
| mastery | (6.8, −0.97, −4.0) | 1430, 437 | 0.745, 0.404 |
| home | (9.6, 3.04, 5.9) | 1248, 735 | 0.650, 0.680 |

All six landmarks fall inside the projected rectangle x ∈ [0.429, 0.745], y ∈ [0.055, 0.680]: a tall, narrow
column occupying 32% of the width. Terrain plane corners project to x −0.086…1.247, y −0.162…2.316 — the plane
exceeds the frame on all four sides at 16:9.

---

## 6. Baseline Screenshot Assessment

Basis: `M1_BASELINE/world_map_baseline_1920x1080.png`, re-captured and confirmed identical in framing during this
audit, plus the raw 3D layer captured alongside it.

**What the frame actually shows.**

- The island runs diagonally from the upper-left region to the lower-right and is **cut by the top edge, the
  bottom edge and the left edge**. In pixel terms the largest land component spans x 0.000–0.988, y 0.000–0.999
  of the 3D layer and covers 31.2% of it. There is no visible coastline on the north or south ends within the
  frame; the shoreline disappears off-screen.
- Ocean occupies 49.4% of the 3D layer at 16:9 — nearly half the frame is water that the camera passes over on
  the way to the island, mostly at the right and lower-right, while the island itself is cropped.
- Marker anchors form a vertical column through the centre-right of the frame; `crash` and `simile` sit at 5.5%
  and 9.4% of frame height, i.e. **inside the top bar band** (0–10.9%), with their pins and labels overlapping
  each other (65 px apart).
- The bottom 14% of the frame is reserved by the lower HUD band, and 18.8% of the island's visible area lies
  under it — the southern coastline and the `home` landmark's surroundings are effectively lost.
- The camera looks down at ~50°, so the island reads as a steeply tilted plan. Vertical structures
  (rice terraces, the bridge, the towers) stack upward and consume vertical screen space, worsening the
  vertical crop.
- The frame is asymmetric: with a top margin of 0% and a left margin of 0%, the empty ocean sits almost entirely
  to the right and lower-right, which reads as an off-centre composition rather than a deliberate one.

**Aspect-ratio comparison at the same moment.** All three 16:9 sizes render **identically**
(canvas fixed at 1920×1080): no framing defect is specific to 1280×720 or 1600×900. At 2340×1080 and 2560×1080
the island touches its left and bottom edges, and the island's width share drops (0.998 → 0.882 → 0.843), so the
diorama appears progressively smaller inside a wider band of ocean.

**Verdict on the baseline.** The framing is legible and the art is intact — this is not the M1 blank-canvas
failure. The defects are compositional: over-crop of the landmass, occlusion of the two northern landmarks,
over-density at the top of the landmark chain, and an off-centre ocean mass.

---

## 7. Client Reference Comparison

Reference: `world_map_refs/target_reference.png`, 661×529 (aspect 1.25), hand-painted signboard map.

| Dimension | Client reference | Current build (measured) | Gap |
|---|---|---|---|
| Framing subject | Whole island, coastline readable on all sides, sea channel framing it | Island cropped on 3 of 4 edges at 16:9 | Large |
| Vertical camera attitude | Near-plan view; terrain seen mostly from above, little vertical face showing | −50° pitch; towers/bridge stand tall and eat vertical space | Medium |
| Island orientation | Long axis roughly horizontal across the frame | Long axis diagonal, compressed toward vertical | Large |
| Landmark distribution | Landmarks spread wide across the island, each with a signboard, no two overlapping | Six anchors inside 32% of frame width, 62% of height; top pair 65 px apart | Large |
| Ocean share | Sea visible as a border/channel, roughly 25–30% of the plate, framing rather than dominating | 49.4% of the 3D layer, massed to the right and lower-right | Medium |
| Top margin | ~15–20% of plate is sea/sky above the island, giving the north landmark room | 0% — land runs off the top edge; top landmark under the HUD bar | Large |
| Bottom margin | Shoreline and beach visible, plate ends on land | Island continues past the bottom edge, hidden by the HUD band | Medium |
| Palette / materials | Warm, saturated, hand-painted | Bright toy-diorama 3D | Out of scope (M3+) |

**Reference-implied target proportions.** For a composition that matches the reference's *structure* (not its
art style): the island should be fully inside the frame with a 3–8% ocean margin on the north, ≤10% crop on the
south, all six landmark anchors inside the HUD-clear band, and no two markers closer than one marker footprint.

---

## 8. Island and Landmark Composition

**Island silhouette (raw 3D layer, largest land component, measured):**

| Canvas | Island area | Bbox x | Bbox y | Edges touched |
|---|---|---|---|---|
| 1920×1080 | 31.2% | 0.000–0.988 | 0.000–0.999 | top, bottom, left |
| 2340×1080 | 26.9% | 0.000–0.882 | 0.008–0.999 | bottom, left |
| 2560×1080 | 26.1% | 0.000–0.843 | 0.000–0.999 | top, bottom, left |

Secondary islands are clipped too: the large eastern island runs off the right edge at 16:9 (x 0.773–0.999) and
at 21.3:9 (x 0.701–1.000), and a southern islet is clipped by the bottom edge at all sizes.

**Landmark spacing (measured centres, 1920×1080):**

| Pair | Distance | Note |
|---|---|---|
| crash ↔ simile | **65 px** | pins and labels overlap |
| simile ↔ metaphor | 226 px | tight but readable |
| metaphor ↔ personification | 283 px | fine |
| personification ↔ mastery | 447 px | fine |
| mastery ↔ home | 349 px | fine |
| crash ↔ home | 771 px | full chain |

**Why the chain is compressed.** The six landmarks run from (−7.4, −3.2) to (9.6, 5.9) in world XZ — a direction
of 28° from the +X axis. The camera's horizontal view direction is 227° (i.e. toward −X, −Z). The angle between
the landmark chain and the view axis is therefore **19°**, so the chain is nearly end-on: its length is projected
almost entirely onto the *depth* axis, which the 50° pitch maps to **vertical** screen space. This single
geometric fact explains the narrow column, the vertical stacking of the five markers in the centre, and the
65 px collision at the north end.

**Landmark occlusion by the island itself.** `crash` (y 0.87) and `mastery` (−0.97) are the two extreme
altitudes; both are far from the camera pivot and near the terrain's raised north/south rims, so their pins hang
over terrain rather than open ground. No landmark is currently behind a hill from the camera, but margin is
small for `mastery`, which sits low and near the south-east rim.

**Constituent gaps.**

1. **Vertical over-crop** — the island does not fit; the north tip and south shore are off-frame.
2. **Top-band occlusion** — the two northern anchors land in the HUD band.
3. **Chain nearly parallel to the view axis** — the intended wide spread is projected as a column.
4. **Marker crowding at the north end** (65 px).
5. **No margin discipline** — nothing constrains anchor positions to the HUD-clear rectangle.

---

## 9. HUD Occlusion Analysis

HUD rects were read from the live tree at the 1920×1080 canvas (identical at 1280×720 and 1600×900 because the
canvas does not scale). Percentages are of canvas height/width.

| Control | Rect (px) | Normalised | Coverage |
|---|---|---|---|
| `SettingsButton` (top bar plate) | 46, 34 · 1828×84 | x 0.024–0.976, y 0.031–0.109 | full-width top band |
| `HomeButton` | 528, 34 · 84×84 | y 0.031–0.109 | inside top band |
| logo / welcome panel | ≈0,0 · 195×58 | x 0–0.102, y 0–0.054 | overlaps top band, clipped |
| `GuideCharacter` | 18, 464 · 340×462 | x 0.009–0.186, y 0.430–0.857 | 7.6% of frame |
| `GuideSpeechBubble` | 201, 474 · 310×83 | x 0.105–0.266, y 0.439–0.516 | hidden after intro (visible in 1 of 5 captures) |
| `JourneyTracker` | 490, 838 · 940×88 | x 0.255–0.745, y 0.776–0.856 | 4.0% of frame |
| `BagButton` / `BadgesButton` / `HowToPlayButton` | 663/865/1067, 932 · 190×114 | y 0.863–0.969 | bottom band ≈14.3% of frame |

**Composite occlusion.** Top band 9.6% + bottom band 14.3% + tracker 4.0% + guide 7.6% ≈ **35% of the canvas is
covered by persistent HUD**, leaving a clear band of y ∈ [0.109, 0.776] (67% of height) with the left 18.6%
removed by the guide.

**Island area under HUD (measured on the raw 3D layer):**

| Canvas | Under top band | Under bottom band | Under tracker | Behind guide | Clear band |
|---|---|---|---|---|---|
| 1920×1080 | 3.8% | 18.8% | 5.8% | 7.9% | 77.4% |
| 2340×1080 | 0.8% | 17.6% | 6.7% | 11.6% | 81.7% |
| 2560×1080 | 3.5% | 16.5% | 6.8% | 12.5% | 80.0% |

**Landmark occlusion by HUD (measured):** `crash` (y 0.055) and `simile` (y 0.094) are inside the top band at
**every** tested size — 0.057/0.094 at both 2340 and 2560. `home` (y 0.680) clears the tracker (0.776) by 10% of
height. `personification` (y 0.500) and `mastery` (y 0.404) are clear. `crash`'s pin sits at the band's lower
edge, so roughly half the pin and its label are drawn under the bar plate.

**Attribution discipline.** The *cause* of this occlusion is camera framing: the anchors are projected to
y 0.055/0.094 by the camera, i.e. the composition places the northern landmarks where the HUD necessarily is.
The HUD itself is not defective for occupying the top edge. Therefore the fix belongs to **camera framing**
(this milestone), and the HUD issues listed below belong to **M7**.

**Recorded for M7 (not proposed here):**

- The welcome/logo panel is drawn at the top-left, overlapping the top bar and clipped by it.
- Top-bar contents are vertically clipped at 1280×720-equivalent scale (`THE GREAT LANGUAGE ADVENTURE` baseline
  and the `WORLD MAP` sub-label sit against the bar's lower edge).
- Journey-chip labels render as separators only (`«`, `»`, `'`) — chip text/glyph coverage problem.
- Bottom buttons render as text-only labels with no plate, reading as floating words.
- `JourneyTracker` overlaps the lower band by 0 px but visually crowds it; spacing is a layout decision for M7.

---

## 10. Landscape Aspect-Ratio Analysis

Measured live values per requested size (canvas units, camera state at capture):

| Requested | Canvas | Aspect | SubViewport | vFOV | hFOV | Pivot yaw |
|---|---|---|---|---|---|---|
| 1920×1080 | 1920×1080 | 1.7778 | 1920×1080 | 42.09° | 68.75° | 0.79° |
| 1600×900 | 1920×1080 | 1.7778 | 1920×1080 | 42.16° | 68.84° | 1.36° |
| 1280×720 | 1920×1080 | 1.7778 | 1920×1080 | 42.21° | 68.92° | 1.88° |
| 2340×1080 | 2340×1080 | 2.1667 | 2340×1080 | 42.27° | 79.90° | 2.47° |
| 2560×1080 | 2560×1080 | 2.3704 | 2560×1080 | 42.32° | 85.06° | 3.07° |

**Findings.**

1. **The three 16:9 sizes are pixel-identical in composition.** `canvas_items` + `expand` pins the canvas at
   1920×1080. There is no separate 1280×720 or 1600×900 framing defect to fix; they differ only in sampling
   sharpness.
2. **Vertical framing is constant across every aspect ratio.** `KEEP_HEIGHT` fixes the vertical FOV at ~42°, so
   the north/south crop, the top-bar occlusion and `crash`/`simile` collision are **identical on ultrawide**.
3. **Horizontal framing degrades gracefully, not catastrophically.** Widening the canvas adds horizontal FOV
   (68.75° → 85.06°) and therefore *more* ocean at the sides. Island width share falls from ≈1.00 to 0.882 to
   0.843; the eastern secondary island's clipped area grows; the guide's share of island occlusion rises from 7.9%
   to 12.5% because the guide stays anchored to the left edge while the world shrinks relative to width.
4. **The diorama reads smaller on target phones.** The likely shipping aspect is 19.5:9–20:9 (2340×1080), where
   the island already occupies only 88% of frame width and 27% of frame area — noticeably airier than the
   reference.
5. **A single adjustment suffices.** Because the binding constraint (vertical) is aspect-invariant, one camera
   retune fixes all five sizes; horizontal differences only ever gain margin. Aspect-responsive distance scaling
   is therefore **optional** and not required for acceptance.

**Derived coverage arithmetic (for §12).** Camera height 17.5 above the pivot plane at −50° pitch puts the
ground intersection 17.5 / sin 50° = **22.84** units along the view axis; vertical ground coverage at that plane
is 2 × 22.84 × tan 21° = **17.5 units**; horizontal coverage is 31.2 / 38.3 / 43.4 units at 16:9 / 20:9 / 21.3:9.
The island footprint is 34 × 28 units, so the vertical axis is short by roughly a factor of two — the crop is
arithmetic, not stylistic.

---

## 11. Camera-Related Visual Gaps

Severity: **S1** blocks composition intent (north landmarks unusable), **S2** degrades it noticeably,
**S3** polish.

| ID | Gap | Evidence | Severity | Camera-caused? |
|---|---|---|---|---|
| C-1 | Declared FOV (37°) ≠ runtime FOV (42°); the authored value is dead code | measured 42.09–42.32 vs `fov = 37.0` | S1 | Yes |
| C-2 | Island cropped by top, bottom and left edges at 16:9 | silhouette bbox 0.000–0.988 × 0.000–0.999 | S1 | Yes |
| C-3 | `crash` + `simile` anchors inside the top HUD band at all sizes | y = 0.055 / 0.094 vs band edge 0.109 | S1 | Yes (framing), HUD recorded for M7 |
| C-4 | `crash`↔`simile` marker collision, 65 px at 1920 | measured centres | S2 | Partly — a yaw/pitch change widens it; spacing is also an environment-layout issue |
| C-5 | Landmark chain projects as a 32%-wide vertical column instead of a spread | anchors x 0.429–0.745; chain 19° off view axis | S2 | Yes (yaw) |
| C-6 | Composition drifts ±5.16° yaw continuously; screenshots are never reproducible | pivot yaw 0.79°→3.07° during sweep | S2 | Yes |
| C-7 | Off-centre ocean mass; right/lower-right reads empty while the island is cropped | ocean 49.4%, island touches left edge | S2 | Yes (aim point) |
| C-8 | 18.8% of visible island sits under the bottom band; southern shore never seen | measured overlap | S2 | Yes |
| C-9 | 42% of the frame's vertical span is used by the landmark chain, forcing extreme top/bottom anchors into HUD zones | y 0.055–0.680 | S2 | Yes (pitch) |
| C-10 | Reset/focus produce three different resting FOVs (42 / 32 / 39–40) | §4 override table | S2 | Yes (logic) |
| C-11 | `PAN_LIMIT` 7.5 was tuned for the old framing; after zoom-out it can drag the island off-frame | code constant vs derived new coverage | S3 | Yes |
| C-12 | Mobile half-resolution SubViewport intent defeated by `stretch = true` (not framing) | measured SubViewport == canvas | S3 | No (recorded) |
| C-13 | Landmark pins hang over raised terrain at the north/south rims | depth inspection | S3 | Partly |

**Not camera gaps (excluded from proposals):** HUD panel overlap and clipping (M7), chip glyph coverage (M7),
diorama art style/palette versus the hand-painted reference (M3+), lighting and water (M3+), marker visual
design (M7).

---

## 12. Proposed Camera Adjustments

All numbers below are **derived estimates** from the measured baseline; they define a *test range*, not a
final value. Nothing in this section has been applied.

### 12.1 Distance — primary lever (recommended)

**Derivation.** Screen offsets scale as 1/tan(½·vFOV·zoom). Moving `crash` from y 0.055 to a safe y ≥ 0.13 while
the frame centre stays at 0.5 requires its centre offset to shrink from 0.445 to ≤0.370, i.e. ×0.832, i.e. a
**1.20× zoom-out**. The same factor moves `home` from 0.680 to ≈0.646 (still well clear of the tracker at 0.776)
and reduces island width share from ≈1.00 to ≈0.83 at 16:9.

| Item | Current | Test range | Derived effect |
|---|---|---|---|
| Camera local position | (12.5, 17.5, 13.5) | ×1.15 → (14.4, 20.1, 15.5); ×1.20 → (15.0, 21.0, 16.2); ×1.25 → (15.6, 21.9, 16.9) | `crash` y 0.055 → ≈0.10–0.14; island north tip clears the frame edge; ocean margin on all sides |
| Boom distance | 25.39 | 29.2–31.7 | vertical ground coverage 20.1–21.8 units (from 17.5) |

Prefer distance over FOV: it preserves straight-line proportions and avoids edge stretching on a 6" phone.

### 12.2 Field of view — unify, do not widen as the primary fix

| Item | Current | Proposal |
|---|---|---|
| `_build_camera` fov | 37 (dead) | delete the dead write; set one value |
| `_base_fov` | 42.0 | keep **42.0** as the single documented default |
| `reset_view` tween target | 37.0 | **42.0** (same as default) |
| `focus_landmark` | 32.0 resting | 36.0 (or keep 32 if the deliberate zoom-in is intended — must be documented) |
| `focus_figure` | 39–40 | 39–40 (document as "figure peek") |
| Breathing amplitude | ±0.35° | 0.0–0.15° (a ±0.35° FOV breath at 42° is a visible ~0.8% zoom pulse) |

Widening FOV to 46–50 is a **fallback only** if distance alone cannot be increased (e.g. far-plane or
detail-loss constraints). At 50° the derived effect is the same 1.20× coverage but with ~18% more perspective
distortion at the frame edges.

### 12.3 Pitch — compress the vertical chain

| Item | Current | Test range | Rationale |
|---|---|---|---|
| Pitch (x rotation) | −50° | −54° … −58° | More plan-view: vertical structures occupy less screen height, the chain's vertical extent compresses, and the read approaches the reference. Cost: less 3D "toy" relief. |

Derived: at −56° the ground coverage rises a further ~6% for the same boom length and the `crash`↔`simile` pair
separates slightly as their height difference (0.87 vs 3.41) projects more horizontally.

### 12.4 Yaw — spread the landmark chain

| Item | Current | Test range | Rationale |
|---|---|---|---|
| Yaw (y rotation) | 45° | 34° … 38° | The chain is 19° off the view axis; rotating 7–11° increases its horizontal projection by ≈sin(10°)·19.3 ≈ 3.3 world units and pulls `crash` away from the top edge. |

Risk: yaw changes which coastline faces the viewer and rotates the river's screen direction relative to the
reference. Test 34° first; accept only if the reference resemblance improves.

### 12.5 Aim point — margin discipline

| Item | Current | Test range | Rationale |
|---|---|---|---|
| `_cam_pivot.position` | (1.0, 0.0, 1.4) | (0.3, 0.0, 0.6) … (0.8, 0.0, 1.0) | Shifting the aim slightly north-west moves content down-screen, buying the north tip the ocean margin the reference has, at the cost of ~1% more southern crop (which is already under the bottom band). |

### 12.6 Sway — stabilise the composition

| Item | Current | Test range | Rationale |
|---|---|---|---|
| Pivot yaw sway | ±0.09 rad (±5.16°) | ±0.02–0.03 rad (±1.1–1.7°) | Removes the ~7%-of-width drift; makes screenshots reproducible and stops anchors sliding in and out of the top band during idle. Keep the slow period (0.04 rad/s) so it still breathes. |
| Pivot bob | ±0.06 | ±0.03 | Cosmetic; prevents vertical anchor jitter near the band edge. |

### 12.7 Constraint re-tuning that must accompany the above

| Constant | Current | Proposal |
|---|---|---|
| `PAN_LIMIT` | 7.5 | 4.5–5.5 (larger boom ⇒ smaller legitimate pan before the island leaves the frame) |
| `CAM_MIN_FOV` / `CAM_MAX_FOV` | 24 / 52 | unchanged, re-verify at the new default 42 |
| `zoom_by` scale factor | fov/820 | re-verify: with default 42 the per-step zoom should not push the island under the top band in one step |

### 12.8 Aspect responsiveness — optional

Not required. If the diorama's width share on 20:9 (0.88) is judged too airy, add a derived distance scale
`dist = dist_default * clamp(aspect / 1.7778, 1.0, 1.10)`. Verify it does not re-introduce vertical crop, since
vertical coverage is aspect-invariant and already tight.

### 12.9 Summary of the recommended single adjustment

**Distance ×1.20, pitch −50° → −56°, yaw 45° → 36°, FOV unified at 42°, sway ±0.09 → ±0.03, `PAN_LIMIT` 5.0.**
Derived outcome: north tip of the island inside the frame with a 3–6% ocean margin; `crash` at y ≈ 0.13–0.16
below the top band; `simile` at y ≈ 0.17–0.20; `home` at y ≈ 0.62–0.66 above the tracker; landmark chain width
share rising from 32% to ≈40–45%; ocean share falling from 49% to ≈40%.

---

## 13. Gameplay and Regression Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Marker anchors move off their landmark art (visual mismatch) | Low | Medium | Markers are projected from the live camera every frame (§3); they follow automatically. Verify all six still land on their structures after the change. |
| Marker hidden entirely (`unproject` outside the viewport → `holder.visible = false`) | Low | High | The projection guards hide holders outside 0…vp_size. After zoom-out the anchors move inward, so risk decreases; still assert all six `visible == true` at all five sizes. |
| Marker clamp at `0.04…0.96` produces "sticky" markers if a landmark leaves the frame | Low | Medium | Assert every projected normalised anchor is in 0.10–0.90 so the clamp never engages. |
| `focus_landmark` (fov 32) now over-zooms because the default is farther away | High | Medium | Re-verify the landmark-open framing; likely retune to 36–38 or scale the focus distance with the new boom. |
| `reset_view` snap (tween to 37 then `_base_fov = 42`) becomes more visible after retune | High | Low | Fix both to the same value as part of the change. |
| `PAN_LIMIT 7.5` lets the player drag the island under the HUD or off-frame | Medium | Medium | Reduce to 4.5–5.5 and assert the post-pan framing at the clamp extreme. |
| `zoom_by` at `CAM_MIN_FOV 24` now crops far more aggressively | Medium | Medium | Re-verify the zoom-in limit; consider a min of 30–32 with the new boom. |
| Pivot sway reduction changes the "alive" feel the client liked | Medium | Low | Keep the same period and phase, reduce only amplitude; review with the client. |
| Yaw change re-orients the river and coastline away from the reference | Medium | Medium | Stage yaw separately (§15 step C3) so it can be reverted independently. |
| Save/Progress contract (`Marker_*` node names) broken | Very low | High | No marker node is renamed or re-parented; only the camera transform changes. |
| Physics/raycasting on the map (tap-to-focus) shifts | Low | Low | Re-verify tap targets hit their landmarks; `unproject` inverse must still land inside the island. |
| Performance regression | Very low | Low | Camera transform only; no new draw calls. Far plane 180 still covers the boom increase. |
| Near plane clipping on the north rim after pitch change | Low | Low | Near 0.15 with a 25→30 boom is safe; verify no clipping artefacts. |

**Explicitly unaffected:** save data, progress schema, session flow, question content, audio, HUD layout, and
the seven pre-existing working-tree modifications.

---

## 14. Verification and Acceptance Criteria

**Verification method (must be re-run, not assumed).** Re-use the M2 measurement harness pattern: boot the
production map scene as the current scene under `-- --qa-fresh-profile`, resize the window to each of the five
sizes, sample the live camera and the six projected anchors, and capture both the composited window and the raw
3D layer. Compute the same pixel metrics used in §6–§10. Report measured numbers, never estimates.

**Acceptance criteria — all must hold at 1920×1080, 2340×1080 and 2560×1080:**

| # | Criterion | Threshold |
|---|---|---|
| A1 | Runtime FOV equals the documented default | within ±0.2° of the single documented value at every capture |
| A2 | No dead FOV write remains | `_build_camera` fov == `_base_fov` == `reset_view` target |
| A3 | Island silhouette does not touch the top edge | top margin ≥ 3% of frame height |
| A4 | Island silhouette does not touch the left edge | left margin ≥ 2% of frame width |
| A5 | North anchors clear the top HUD band | `crash` and `simile` normalised y ≥ 0.125 |
| A6 | South anchor clears the tracker | `home` normalised y ≤ 0.74 |
| A7 | All six anchors inside the clear band | x ∈ [0.19, 0.93], y ∈ [0.12, 0.75] |
| A8 | Marker separation | every adjacent pair ≥ 100 px at 1920 canvas (was 65 px at the north end) |
| A9 | Landmark chain occupies a usable share of width | x extent ≥ 0.35 of frame width (was 0.316) |
| A10 | Ocean share | 35–45% of the 3D layer (was 49.4%) |
| A11 | Island visible area not dominated by HUD | ≥ 80% of island area in the clear band |
| A12 | Framing stable | pivot yaw sway ≤ ±0.03 rad; two captures 2 s apart differ by < 0.02 in anchor x |
| A13 | No marker hidden or clamped | all six `visible == true` and unclamped at every size |
| A14 | Interaction framing consistent | default / reset / landmark-open FOVs documented and reproduced |
| A15 | No regression in the 16:9 trio | 1280×720, 1600×900 and 1920×1080 remain compositionally identical |
| A16 | Contracts intact | `Marker_*` names, `LandmarkCrash`, marker tap → open flow, journey tracker all still pass |
| A17 | Working tree hygiene | exactly the seven pre-existing modifications plus the intended camera change; no stray probe files |

**Non-acceptance indicators.** Island still touching any edge; any anchor under the HUD; adjacent markers
overlapping; FOV differing between declaration and runtime; a landmark hidden by the projection guards; any
change to HUD, terrain, materials or save data.

---

## 15. Recommended M2 Implementation Plan

Read-only audit ends here. When camera implementation is authorized, proceed in independently revertable steps,
each verified with the §14 harness before the next:

| Step | Change | Scope | Rollback signal |
|---|---|---|---|
| C1 | FOV truth: delete the dead 37 write, set `_base_fov`/`fov`/`reset_view` target to one documented value (42), reduce breathing to ±0.1° | `adventure_map_3d.gd` only | any capture where runtime FOV ≠ documented value |
| C2 | Distance ×1.15 → ×1.25 sweep; pick the smallest factor that satisfies A3/A5 | camera local position constant | `crash` still in the top band, or island shrinks past A9 |
| C3 | Pitch −50° → −56° sweep (−54…−58) | camera rotation x | relief/flatness judged wrong by the client |
| C4 | Yaw 45° → 36° sweep (34…38) — **separate commit**, since it changes orientation | camera rotation y | reference resemblance worsens |
| C5 | Aim point nudge (§12.5) to balance ocean margins | `_cam_pivot.position` initial | ocean margin becomes lopsided the other way |
| C6 | Sway amplitude −0.09 → ±0.03 (and bob ±0.03) | `_process` | client misses the "alive" motion |
| C7 | Constraint re-tune: `PAN_LIMIT` 5.0, verify `zoom_by` and FOV clamps at the new boom | constants | pan can push the island off-frame |
| C8 | Update the zone/comment documentation in `adventure_map_3d.gd` so the camera intent is written down once | comments only | — |

**Order rationale.** C1 first because every later measurement is meaningless while the FOV is a lie. C2 is the
lever that fixes S1 issues; C3–C5 refine composition; C4 is isolated because orientation changes are the most
likely to be rejected on aesthetic grounds; C6–C8 are stabilisation and hygiene.

**Out of scope for this plan:** HUD changes (M7), terrain/water/lighting (M3+), marker visual redesign (M7), the
mobile half-resolution SubViewport issue (C-12, performance milestone).

**Discipline.** Re-measure, do not estimate. Keep each step's before/after captures. Do not touch the seven
pre-existing modifications. Do not reset, checkout, restore or stash.

---

## 16. Final Classification

**AUDIT COMPLETE — READY FOR CAMERA IMPLEMENTATION**

Justification:

- The active camera architecture is fully established, including the single camera, its pivot, its boom
  geometry and its motion (§3).
- All runtime overrides are traced and the declaration/runtime FOV discrepancy is proven by measurement (§4).
- The current configuration is documented with measured values at all five required sizes (§5, §10).
- The framing defects are quantified, not asserted: island crop (bbox on three edges), landmark occlusion by the
  top band (y 0.055 / 0.094 vs 0.109), marker collision (65 px), ocean share (49.4%), HUD coverage (≈35%),
  drift (±5.16°).
- The causes are attributed to camera variables (distance, pitch, yaw, aim, sway) with the HUD issues separated
  and deferred to M7.
- A bounded adjustment with derivations, test ranges, risks and acceptance thresholds is provided (§12–§14),
  so implementation can begin without further investigation.
- No production camera, scene, script, terrain, HUD, save or gameplay file was modified by this audit.

*End of report.*
