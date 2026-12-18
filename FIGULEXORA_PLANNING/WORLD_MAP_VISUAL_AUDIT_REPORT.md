# FIGULEXORA — WORLD MAP VISUAL AUDIT
## Gate 1: Read-Only Investigation and Visual Quality Assessment

**Date:** 2026-11-17
**Role:** Senior Godot 4 Environment Artist / Technical Art Director / UI-UX Designer / Software Architect
**Status:** READ-ONLY AUDIT — no production files modified, no visual changes implemented
**Deliverable:** this single Markdown report

---

## 1. EXECUTIVE SUMMARY

The FIGULEXORA World Map is an **active 3D low-poly diorama** (`scripts/world/adventure_map_3d.gd`, 1,518 lines) hosted inside a `SubViewport` behind a 2D marker/HUD layer (`scripts/screens/world_map_screen.gd`, 947 lines). The client's illustrated reference (`FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`) is a hand-painted tropical adventure map with dense jungle, layered coastline, a waterfall, illustrated landmark signposts and carved-wood UI chrome.

Three findings dominate this audit:

1. **The active World Map screen currently does not compile.** `world_map_screen.gd` produces 8 GDScript parse errors (undeclared `_logo_welcome_panel`, undeclared `row` × 5, and a `UIkit`/`UIKit` typo). The scene cannot be constructed in its current working-tree state. This was introduced by an in-progress top-bar rewrite on 2026-11-16 that removed the `var row := HBoxContainer.new()` declaration while leaving its legacy usages in place. It is a **CRITICAL delivery blocker**, not a matter of taste.
2. **The artistic gap is structural, not cosmetic.** The implementation is a stylised low-poly 3D terrain with flat-shaded large green surfaces, sparse instanced trees, procedural water and generic circular map pins. The reference is a dense, hand-illustrated 2D composition with layered depth, a coastline/waterfall, illustrated signpost landmarks and ornate wooden UI framing. Closing this gap is an art-direction decision (low-poly 3D vs. illustrated 2D/2.5D) before it is a modelling task.
3. **The only available current-state visual evidence is stale and non-device.** `current_map.png` is dated 2026-11-10, includes Godot editor chrome, and is 1911×988 (not a clean 16:9 Android landscape capture). The active script was modified 2026-11-16. No fresh render and no Android landscape capture exist.

All six landmark identities (`crash`, `simile`, `metaphor`, `personification`, `mastery`, `home`), their node names, the marker contracts (`Marker_simile`/`metaphor`/`personification`/`mastery`/`home`, `LandmarkCrash`), lock progression (`Progress`) and routing (`Flow`) are intact in source. They are currently unexecutable only because of the parse regression above.

**Classification: AUDIT COMPLETE — ADDITIONAL EVIDENCE REQUIRED** (see §16).

---

## 2. INVESTIGATION SCOPE

### Inspected
- `project.godot` — application, display, renderer configuration
- `scenes/world_map/world_map.tscn` and `scenes/world_map/world_map_2d.tscn`
- `scripts/screens/world_map_screen.gd` (full read, 947 lines)
- `scripts/world/adventure_map_3d.gd` (full read, 1,518 lines)
- `assets/shaders/water_adventure.gdshader`
- `assets/environments/nature/` (Plant_01–05, Tree_07–08 FBX set)
- Reference imagery: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` (661×529) and `current_map.png` (1911×988)
- Godot 4.7.2 static script validation (`--headless --check-only --script`) on both active scripts

### Not inspected / unavailable
- No physical Android device or emulator session
- No fresh runtime render of the current working tree (blocked by the parse regression)
- No clean, chrome-free device screenshot at landscape aspect
- No prior audit screenshots were treated as current evidence

### Constraints honoured
No production script, scene, shader, asset, texture, material, configuration or project setting was changed. No asset was deleted, renamed, moved or regenerated. No Git reset/stash/checkout/restore was performed. All seven pre-existing working-tree modifications remain intact. No plugin, asset download or external dependency was introduced. No gameplay, progression, navigation, save-data or educational content was altered. Exactly one new Markdown file was created.

---

## 3. CURRENT WORLD MAP ARCHITECTURE

### Startup and navigation path
- Application entry: `project.godot:16` → `res://scenes/splash/splash.tscn`
- World Map entry points (source-verified): `scripts/screens/home_screen.gd:339,343`, `scripts/screens/lessons_screen.gd:391,405`, `scripts/data/flow.gd:9,15,27,34,44` (default return scene), and mission/mastery/mini-lesson close buttons
- Active scene: `scenes/world_map/world_map.tscn` → root `Control` named `WorldMapScreen` with `res://scripts/screens/world_map_screen.gd`

### Composition of the active screen
`world_map_screen.gd::_ready()` builds, in order:
1. `_build_3d_background()` — `SubViewportContainer` (full rect, stretch) → `SubViewport` → `AdventureMap3D` (`Node3D` with `adventure_map_3d.gd` attached at runtime)
2. `CanvasLayer` `MapUILayer` (layer 10): top bar, guide character, marker stage, journey tracker, bottom bar
3. `ModalLayer` (layer 20): crash story modal

Viewport configuration (`world_map_screen.gd:59–107`):
- Size `960×540` on mobile, `1920×1080` on desktop
- `own_world_3d = true` (isolates the diorama from the character stage world)
- `msaa_3d = MSAA_DISABLED`, `screen_space_aa = DISABLED`, `use_taa = false`
- `render_target_update_mode = UPDATE_ALWAYS` (the diorama renders every frame, even when static)

### Dependencies
- `assets/shaders/water_adventure.gdshader` (shore-map driven water; shader compiles as written)
- `assets/environments/nature/*.fbx` (curated low-poly nature set, 8 meshes)
- Autoloads: `SaveService`, `Content`, `ThemeBootstrap`, `AudioManager`; plus `Progress`, `Flow`, `UIKit`
- Fallback backdrop `assets/art/backgrounds/bg_world_map.svg` (exists) used when `--no-island` is passed or when the map script fails to load

### Active vs. unused implementations
| Implementation | Status | Evidence |
|---|---|---|
| `world_map.tscn` + `world_map_screen.gd` + `adventure_map_3d.gd` | **ACTIVE** | Referenced by all navigation entry points; `Flow.return_scene` default |
| `world_map_2d.tscn` + `world_map_2d_screen.gd` | **ORPHANED / EXPERIMENTAL** | Only self-references (`world_map_2d_screen.gd` pointing back at its own scene); no other script, scene or project setting references it |
| `bg_world_map.svg` | Fallback only | `world_map_screen.gd:63–65`, `:103–106` |
| `.backup_20261110_black_screen_fix/`, `.PRE_*`, `_BACKUP`, phase screenshot folders | Historical | Not referenced at runtime |

**Conclusion:** the active map is a **3D diorama + 2D overlay hybrid**, not a 2D illustrated map. Any visual remediation must decide whether to raise the 3D diorama to reference quality or replace the presentation layer — that decision is deferred to Gate 2.

---

## 4. ACTIVE MAP IMPLEMENTATION

### 4.1 Structural facts (`adventure_map_3d.gd`)
- Extends `Node3D`; `_ready()` builds materials → environment → lighting → terrain → water → river channel/crossing/extra bridges → paths → instanced nature → river palms/secondary vegetation → landmarks → camera
- Terrain: `SurfaceTool` grid, `size_x = 34.0`, `size_z = 28.0`, `div = 72` → ~10.4k triangles, vertex-coloured with three grass tones plus wet-sand shallows (`:275–330`)
- River: `RIVER_HALF_WIDTH = 2.3`, `RIVER_BANK = 5.2` (`:185–186`); Catmull-Rom sampled channel, one trail crossing plus three extra "tropical" bridges
- Vegetation: 96 procedural tree attempts plus ≈56 rocks in a single pass, each subject to rejection tests (river bank clearance, landmark radius 2.6, corridor exclusions) (`:678–760`); external FBX scatter as an alternative path; riverbank palms and a secondary ground-cover pass
- Landmarks: `_landmark_nodes` populated by `_build_crash_site`, `_build_jungle`, `_build_river`, `_build_repair`, `_build_mastery`, `_build_home` at fixed world positions (`:966–972`)
- Camera: `_cam_pivot` at `(1.0, 0.0, 1.4)`; `Camera3D` at `(12.5, 17.5, 13.5)`, rotation `(-50, 45, 0)`, `fov = 37.0`, near `0.15`, far `180.0` — then **`_base_fov` is reassigned to `42.0` at the end of `_build_camera()`** (`:1440–1452`), and `_process()` drives `_camera.fov = _base_fov + sin(t*0.07)*0.35` (`:52`)

### 4.2 Rendering/lighting facts
- Environment (`:99–126`): BG colour `#6FB7E8`; ambient source colour `#CFE9FB` at energy `0.40`; filmic tonemap, exposure `0.92`, white `1.0`; fog light `#9FD0EE`, energy `0.82`, density `0.0015`, sky affect `0.35`, aerial perspective `0.18`; glow enabled on desktop only (`intensity 0.16`); adjustment saturation `1.12`, contrast `1.06`
- Lighting (`:128–155`): warm key `#FFF5D8` energy `1.05`, 4-split directional shadows to 45 units, **shadows disabled when `OS.has_feature("mobile")`**; cool fill `#A6D4F0` energy `0.45`; omni rim `#FFF0C8` energy `0.35`, range 30
- Materials: 29 flat `StandardMaterial3D` entries, no textures (`:68–96`)
- Water: single plane + `water_adventure.gdshader`; shore-distance R8 texture baked from the heightfield; three-band colour ramp, procedural ripple, surf band, fresnel

### 4.3 UI overlay facts (`world_map_screen.gd`)
- Markers: one `VBoxContainer` per landmark containing a white pill label plate, a 176×176 `TextureButton` whose texture is **generated at runtime** as a flat coloured circle with navy rim/white halo (`_make_sign_texture`, `:547–589`), a status line, and optional lock/check overlay glyphs
- Marker screen position is projected from the 3D landmark world position every frame (`_update_marker_projection`, `:369–406`), clamped to 4–96% of the viewport
- Guide: `UIKit.make_intro_hero(...)` 3D character stage at 340×450 px in the lower-left (`:255–348`), with a greeting bubble and a timed wave/present sequence
- Chrome: glass-style top bar with logo text + subtitle pill + welcome panel (`:110–253`), glass "YOUR JOURNEY" tracker (`:591–636`), brown-tinted bottom bar that **also contains a second "YOUR JOURNEY" box** (`:638`+)
- Icon glyphs in the top bar are literal placeholders: `compass_label.text = "$"` (`:139`), `gear_icon.text = "$"` (`:213`), `compass_tag.text = "$"` (`:222`)

### 4.4 Current compile state (verified, not inferred)
Running `Godot_v4.7.2 --headless --check-only --script scripts/screens/world_map_screen.gd` reports:

```
Parse Error: Identifier "_logo_welcome_panel" not declared in the current scope.  (line 186)
Parse Error: Identifier "row" not declared in the current scope.                   (lines 241, 242, 246, 252, 253)
Parse Error: Identifier "UIkit" not declared in the current scope.                 (line 772)
Failed to load script "res://scripts/screens/world_map_screen.gd" with error "Parse error".
```

`scripts/world/adventure_map_3d.gd` **parses cleanly** under the same check.

Git evidence: the working-tree diff for `_build_top_bar()` inserts the new logo/welcome/gear block (`@@ -117,10 +120,121 @@`) and removes 13 legacy lines (`@@ -137,13 +251,6 @@`) — the removed block contained `var row := HBoxContainer.new()` and the gear medallion, but the legacy `row.add_child(...)`/title/chip statements were left behind. This is an incomplete merge, not an intentional design choice.

**Consequence:** the World Map scene cannot currently be instantiated; the only visual evidence available is a pre-regression capture.

---

## 5. CLIENT REFERENCE IMAGE ASSESSMENT

**Located and inspected:** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png`, 661×529 px, aspect ≈1.25:1.

Observed characteristics (objective description):
- Hand-painted 2D illustration, thick dark outlines, high-saturation cartoon shading with painted highlights
- Dense layered jungle canopy filling nearly the whole frame; multiple green values, palm silhouettes, clustered foliage
- Layered coastline: bright turquoise shallows → mid-blue → deep navy, with white surf and small rock outcrops
- A river running from an upper waterfall through the centre of the island, crossed by wooden bridges
- Six illustrated landmark signs, each with a distinct icon (plane wreck, jungle badge, river badge, jeep, temple/mountain, cabin) on carved wooden boards with ropes and leaf trim
- Carved-wood UI: curved plank logo banner with compass rose, parchment "Welcome, Explorer!" note, hanging wooden action buttons (Explorer Bag / My Badges / How to Play), and a wooden "YOUR JOURNEY" tracker with green/gold check nodes
- An illustrated explorer child character with backpack and pith helmet, integrated into the composition rather than overlaid
- Warm golden hour palette with cyan water contrast; atmosphere via painted haze, not a fog volume

**Explicit limitation:** the reference is a 2D illustration. It defines *target look, palette, density, silhouette and UI language*, not a literal 3D asset list. Judgements below separate objective differences (density, framings, palette range, chrome style) from subjective recommendations (e.g. how stylised the 3D should remain).

---

## 6. VISUAL COMPOSITION ASSESSMENT

Based on the 2026-11-10 capture (stale, editor chrome included) plus source verification of the current composition parameters:

| Aspect | Observation | Assessment |
|---|---|---|
| Overall composition | Camera is high isometric at ~42° FOV, island fills the frame with large contiguous green surfaces; ocean is a thin band at the edges | Weak focal hierarchy; no foreground/midground/background layering |
| Island silhouette | Single landmass outline with rounded noise-derived edges; no cliffs, stacks, coves or peninsulas | Reads as a terrain patch, not a hand-composed archipelago |
| Terrain | 72×72 vertex-coloured grid; smooth noise undulation; no rock strata, cliffs or beach ring | Flat and undifferentiated at gameplay distance |
| Ocean / beach | Water plane with 3-band colour ramp; sand only below y≈0.16; no shallow lagoon, no foam depth beyond shader band | Lacks the reference's turquoise shelf and readable surf |
| River / waterfall | River channel with crossings and three bridges; **no waterfall** | Reference's central waterfall is absent |
| Vegetation | 96 tree attempts pre-filter (river bank, landmark radius 2.6, corridor exclusions) → visible clusters with wide empty gaps | Sparse; canopy does not read as jungle |
| Landmark placement | Six fixed world positions spread across the island; markers projected from 3D and clamped to 4–96% | Spread is acceptable but markers are large relative to landmarks, which are small props |
| Pathway visibility | Path boxes between landmarks plus dirt trail segments; low contrast against grass | Adventure route is hard to read |
| Atmosphere | Fog density 0.0015, aerial perspective 0.18, filmic tonemap | Subtle; little depth separation |
| Empty / unfinished areas | Large unpopulated green fields, particularly centre-left and lower-left behind the guide | Reads as unfinished |
| Clutter | Two separate "YOUR JOURNEY" constructs (tracker panel + bottom-bar box); top bar layers logo, subtitle pill, welcome panel and settings | Redundant UI competes with the map |

---

## 7. ART DIRECTION ASSESSMENT

### Objective differences from the reference
| Dimension | Current | Reference |
|---|---|---|
| Medium | Low-poly 3D diorama, flat `StandardMaterial3D` colours, no textures | Hand-painted 2D illustration with outlines and painted shading |
| Palette range | Narrow greens (`#3A9A4A`, `#2E7D3F`, `#4CAF56`) plus blue-grey fog | Wide warm/cool range: golden wood, lime and deep jungle greens, turquoise to navy water, parchment |
| Density | Sparse instanced props on open terrain | Near-total canopy coverage with layered undergrowth |
| Landmark identity | Small 3D prop clusters; the *marker pin* carries the identity | Large illustrated signboard per landmark with icon and rope/leaf trim |
| Character | Low-poly 3D guide figure with real-time gestures | Illustrated explorer with expressive face, integrated into the map art |
| UI chrome | Glass/translucent panels, plain text labels, one "$" glyph placeholder | Carved wood, parchment, rope, leaf trim, golden check nodes |
| Depth cues | Fog + directional shadow (desktop only) | Painted haze, scale variation, foreground foliage silhouettes |
| Shape language | Rounded noise terrain, cylindrical trunks, spherical canopies | Exaggerated curves, clustered organic silhouettes, chunky readable icons |

### Subjective recommendations (explicitly non-objective)
- Whether to keep a 3D diorama at all, or move to a 2D illustrated map with a 3D parallax layer, is a product/art-direction decision, not a defect.
- If 3D is retained, a stylised "low-poly but dressed" look (dense canopy cards, painted textures, stronger rim light) can approach the reference's mood without matching its medium.

### Cohesion verdict
The 3D diorama, the 2D marker pins, the glass HUD and the low-poly guide currently represent **four different visual languages**. The reference is a single unified illustrated language.

---

## 8. TECHNICAL ART ASSESSMENT

| Area | Finding | Evidence |
|---|---|---|
| Textures / materials | No textures anywhere in the diorama; 29 flat colours; no triplanar detail, no normal maps | `adventure_map_3d.gd:68–96` |
| Terrain rendering | Vertex-coloured `SurfaceTool` mesh, 34×28 units, 72 divisions; no LOD, no detail overlay | `:275–330` |
| Water rendering | Procedural, texture-free apart from one baked R8 shore map; 3-band ramp + surf; gl_compatibility-safe | `water_adventure.gdshader` |
| Lighting | Warm key + cool fill + omni rim; ambient 0.40 with filmic 0.92 exposure; **directional shadows disabled on mobile** | `:99–155` |
| Camera | `fov = 37.0` is immediately overridden by `_base_fov = 42.0`, so the effective framing is ~42° with a ±0.35° breathing animation | `:1440–1452`, `:52` |
| Vegetation assets | 8 low-poly FBX meshes (Plant_01–05, Tree_07–08) scattered via MultiMesh; no LOD variants, no billboards | `assets/environments/nature/`, `:678–963` |
| Instancing | `MultiMesh` for trunks, canopy, rocks, bushes — draw-call efficient | `_add_multimesh`, `:665–676` |
| Procedural generation | Deterministic seed `4242` for nature; heightfield from `FastNoiseLite`; shore map baked once | `:699`, `:283` |
| Marker textures | 176×176 textures generated per landmark at runtime with per-pixel loops (≈31k `set_pixel` calls × 6) | `_make_sign_texture`, `:547–589` |
| UI glyphs | Three literal `"$"` placeholders where compass/gear/compass-tag icons belong | `:139`, `:213`, `:222` |
| Duplicate HUD | "YOUR JOURNEY" built twice (`_build_journey_tracker` and inside `_build_bottom_bar`) | `:591`, `:638`+ |
| Script integrity | `world_map_screen.gd` fails to parse (8 errors); `adventure_map_3d.gd` parses clean | Godot `--check-only` output |

**Technical strengths:** instancing discipline, no large textures, gl_compatibility-safe water, isolated `World3D`, resolution-scaled mobile viewport. **Technical weaknesses:** no texturing or detail anywhere, flat lighting, no mobile shadows, the FOV override makes the diorama read smaller than designed, and per-frame `UPDATE_ALWAYS` plus per-frame marker projection add constant cost for a static scene.

---

## 9. ANDROID LANDSCAPE ASSESSMENT

| Item | Finding | Evidence |
|---|---|---|
| Target orientation | No explicit `display/window/handheld/orientation` key → Godot default **landscape**; project description and build features target Mobile | `project.godot` (no orientation override), `config/features=("4.7","Mobile")` |
| Base resolution | 1920×1080 viewport with 960×540 window override; `stretch/mode="canvas_items"`, `aspect="expand"` | `project.godot:31–36` |
| Renderer | `rendering_method.mobile="gl_compatibility"` | `project.godot:68` |
| Diorama resolution | `SubViewport` at 960×540 on mobile, stretched to fill | `world_map_screen.gd:76–78` |
| Anti-aliasing | MSAA, screen-space AA and TAA all explicitly disabled | `:79–81` |
| Shadows | Directional shadows disabled on mobile | `adventure_map_3d.gd:139–142` |
| Glow | Disabled on mobile | `:118–119` |
| Camera framing | High isometric, ~42° effective FOV, pivot `(1.0, 0.0, 1.4)` | `:1440–1452` |
| Landmark visibility | Markers projected from world space and clamped to 4–96% of viewport — robust to aspect changes | `:369–406` |
| Marker readability | 176 px pins with 17 px white pills; on bright terrain the white plate has border-only contrast (3 px navy) | `:408–546` |
| Touch targets | 176 px visual inside the button; hit area = button rect | `:437`, `:457` |
| UI safe areas | `safe_margins()` used for top/bottom bars; guide anchored to bottom-left | `:111`, `:639` |
| Aspect behaviour | `stretch/aspect="expand"` means the 3D framing changes with device aspect; UI anchors adapt but the diorama composition does not | `project.godot:36`, camera fixed FOV |
| Performance considerations | 960×540 mobile viewport, no MSAA/TAA/glow/shadows, MultiMesh vegetation — reasonable; `UPDATE_ALWAYS` + per-frame CPU marker projection is avoidable overhead | `:84`, `:369` |

**No Android landscape screenshot exists.** The only capture available is a 1911×988 desktop editor window with editor chrome visible.

---

## 10. GAMEPLAY AND NAVIGATION PROTECTION

| Contract | Status | Evidence |
|---|---|---|
| Six landmark identities | **PRESERVED** | `_landmark_nodes["crash"|"simile"|"metaphor"|"personification"|"mastery"|"home"]`, `adventure_map_3d.gd:966–972` |
| Marker node names | **PRESERVED** | `_marker_node_name()` returns `Marker_*` / `LandmarkCrash`, `world_map_screen.gd:407` |
| Lock chain | **PRESERVED** | `_is_landmark_open()` — crash→simile→metaphor→personification→mastery→home, `:507–524` |
| Level progression | **PRESERVED** | `Progress.region_unlocked` / `mission_complete` / `next_region` used for gating and badges |
| Level-marker interaction | **PRESERVED** | `_on_marker_pressed` → focus → pulse → route (`:800`+) |
| Camera navigation | **PRESERVED** | `pan_by`, `zoom_by`, `reset_view`, `focus_landmark` called from `_unhandled_input` and marker presses |
| World Map transitions | **PRESERVED** | `Flow.figure`, `Flow.set_session`, `Flow.return_scene` set before every `change_scene` |
| 3D lock-state sync | **PRESERVED** | `_sync_3d_lock_states()` calls `set_landmark_unlocked` for all six |
| Runtime executability | **BLOCKED** | The screen script does not parse, so none of the above can currently run |

**Important:** every contract is intact *in source*. The blocker is syntactic, not behavioural. Any Gate 2 work must restore parse validity first and must not alter these names or the lock chain.

---

## 11. EVIDENCE-BASED VISUAL GAP ANALYSIS

| Visual Area | Current Implementation | Desired Quality | Identified Gap | Evidence | Priority |
|---|---|---|---|---|---|
| Screen integrity | `world_map_screen.gd` fails to parse (8 errors) | Scene loads and renders | World Map cannot be displayed at all | Godot `--check-only`: lines 186, 241–253, 772; diff `@@ -117,10 +120,121 @@`, `@@ -137,13 +251,6 @@` | **CRITICAL** |
| Art medium / identity | Low-poly 3D diorama with flat colours; 2D glass HUD; low-poly guide; flat circular pins — four visual languages | One unified hand-illustrated tropical language | No cohesive art direction across map, markers, guide and chrome | `adventure_map_3d.gd:68–96`; `world_map_screen.gd:110–253`, `:547–589` | **CRITICAL** |
| Vegetation density | 96 tree attempts, many rejected; large bare green fields | Dense layered canopy with undergrowth and silhouette variety | Jungle reads as sparse parkland | `:678–760` (rejection filters), `:699` seed | **CRITICAL** |
| Landmark signal | Small 3D props; the identity is carried by a generic coloured circle + white pill | Illustrated signboard per landmark with icon, rope/leaf trim, strong silhouette | Landmarks lack character and are dominated by UI pins | `_make_sign_texture` `:547–589` | **HIGH** |
| Terrain & coastline | Smooth 72×72 noise grid, 34×28 units; sand below y≈0.16; no cliffs/coves | Layered coast with cliffs, coves, turquoise shelf | Monotonous landform; no readable shoreline | `:275–330`; shader `:22–40` | **HIGH** |
| Water & waterfall | Procedural 3-band water, surf band; **no waterfall** | Turquoise-to-navy sea, prominent central waterfall, river cascade | Missing hero water feature; flat sea | `water_adventure.gdshader`; river build has no cascade | **HIGH** |
| Camera framing | `fov=37` overridden to `_base_fov=42`; fixed pivot | Curated landscape framing with the island filling the safe area | Diorama reads small; excess empty frame | `:1440–1452`, `:52` | **HIGH** |
| UI chrome | Translucent glass panels, plain labels, duplicate "YOUR JOURNEY", three `"$"` placeholder glyphs | Carved wood, parchment, rope/leaf trim, golden nodes, single journey tracker | HUD feels like a prototype, not a premium game | `:139`, `:213`, `:222`, `:591`, `:638` | **HIGH** |
| Guide character | Low-poly 3D figure, 340×450 px, waving/presenting | Expressive illustrated explorer integrated into the composition | Character reads as a technical placeholder | `UIKit.make_intro_hero`, `:255–348` | **HIGH** |
| Lighting & depth | Ambient 0.40 + fill 0.45 + filmic 0.92; shadows off on mobile; fog 0.0015 | Warm key with readable shadows, AO, depth haze | Flat, low-contrast scene; mobile loses all shadows | `:99–155` | **MEDIUM** |
| Colour palette | Three greens, grey rocks, blue-grey fog | Warm golden wood + lime/deep jungle + turquoise/navy water | Narrow, cool palette versus warm reference | `:68–96`, `:99–126` | **MEDIUM** |
| Pathway legibility | Dirt boxes between landmarks, low contrast | Visible adventure trail winding between landmarks | Player cannot read the route | `_build_paths` | **MEDIUM** |
| Marker readability | White pills with 3 px navy border over bright grass | High-contrast illustrated plates with drop shadow | Labels wash out on lit terrain | `:408–546` | **MEDIUM** |
| Typography | Theme fonts, 13–19 px HUD sizes | Display/carved type matching the illustrated brand | Type contributes no identity | `:110–253`, `:591` | **MEDIUM** |
| Atmosphere / background | Solid `#6FB7E8` background with fog | Painted sky, distant islands, cloud shadows | No depth beyond the island | `:101–117` | **MEDIUM** |
| Marker rendering cost | 6 × 176² per-pixel textures generated at load | Pre-authored or cached textures | ~186k `set_pixel` calls at startup | `:547–589` | **LOW** |
| Per-frame overhead | `UPDATE_ALWAYS` + per-frame unproject for 6 markers | Update on demand | Wasted CPU/GPU on a static diorama | `:84`, `:369` | **LOW** |

No defect in this table was invented: each row cites source lines, shader code, configuration, or the inspected image.

---

## 12. PROPOSED ART DIRECTION

**Goal:** make the World Map read as the client's illustrated tropical adventure map while preserving the existing 3D architecture, landmark identities, lock chain and routing.

### 12.1 Direction
Adopt a **"storybook diorama"** treatment: keep the 3D island (it enables camera pan/zoom and depth), but dress it to read as a hand-painted illustration through density, silhouette, palette and UI language rather than through a wholesale medium change.

### 12.2 Island composition
- Reshape the landmass into a **central island plus two to three readable satellite islets**, each with its own silhouette; keep the six landmark world positions stable.
- Ring the main island with a **beach shelf** (sand band, 0.6–1.2 units) and a shallow **turquoise lagoon** before deep water.
- Add two to three **cliff faces** on the outer edge and a **rock stack** or two in the water for silhouette interest.

### 12.3 Tropical environment
- Raise canopy coverage from sparse clusters to **continuous layered cover**, using instanced canopy cards/spheres in three size classes plus a low undergrowth layer.
- Vary green values by height and distance rather than by noise only; introduce two accent hues (lime highlight, deep blue-green shadow).
- Keep the river corridor and landmark radii clear — the existing rejection tests already encode this.

### 12.4 Ocean and shoreline
- Keep the shore-map shader; widen the shallow band and strengthen the surf band so the coast reads at gameplay distance.
- Add a **central waterfall** at the river source (two stacked planes + foam particles or an animated UV band), and a short cascade where the river meets the sea.

### 12.5 Terrain and vegetation materials
- Introduce **painted-gradient textures** (small 256–512 px, hand-painted foliage and ground) applied via triplanar or UV on terrain, canopy and rocks; this is the single largest step toward the reference look.
- Add a subtle **edge-darkening / outline** pass (inverted hull or shader rim) if the stylised look is retained.

### 12.6 Landmarks
- Give each landmark a **large illustrated signboard** (2D texture on a 3D board) with its icon, rope trim and leaf motif, modelled after the reference.
- Keep 3D props but scale them so the landmark, not the UI pin, is the focal point.
- Replace the runtime-generated circular pins with authored pin textures in five states (locked, available, in-progress, complete, home).

### 12.7 Level pathway
- Make the trail a **continuous readable ribbon** (warm dirt with stone edging) from crash site through simile, metaphor, personification, mastery to home, with small milestone markers.
- Ensure the trail is visible against grass at mobile resolution by increasing value contrast.

### 12.8 Lighting and atmosphere
- Raise key/fill contrast, lower ambient slightly, enable a **cheap mobile shadow path** (lower-resolution directional shadow or blob shadows under props).
- Warm the key further toward golden hour and shift fog toward a warm haze; keep the current filmic tonemap.
- Re-enable a low-cost glow on mobile only if profiling permits.

### 12.9 Colors and materials
- Extend the palette to include **carved wood (`#8A5A2B`, `#4A2C14`), parchment (`#F4E9CF`), gold (`#FFC93C`), turquoise (`#3FD5C8`) and deep navy (`#0B2E47`)** consistently across map props, markers and HUD.
- Remove the cool blue-grey fog cast that currently desaturates the greens.

### 12.10 Camera framing
- Resolve the FOV override: pick one authoritative value (37–40°) and remove the `_base_fov = 42.0` reassignment.
- Frame the island to fill ~85% of the safe area at 16:9 and verify at 20:9 and 4:3.

### 12.11 Mobile presentation
- Keep the 960×540 mobile `SubViewport`.
- Switch marker textures to authored assets to remove startup `set_pixel` cost.
- Set `render_target_update_mode` to update-on-demand (with explicit refresh on pan/zoom/focus) to cut idle GPU cost.
- Validate touch targets ≥ 96 px and label legibility at 960×540.

---

## 13. PRIORITIZED REMEDIATION ROADMAP

Each milestone is separately reviewable. **No milestone is started in this audit.**

### M1 — Restore a renderable World Map (blocker)
- **Objective:** make `world_map_screen.gd` compile and the scene render again, with no visual or behavioural change.
- **Files:** `scripts/screens/world_map_screen.gd` (restore `var row` declaration, declare or remove `_logo_welcome_panel`, correct `UIkit` → `UIKit`; decide the intended top-bar layout).
- **Expected visual improvement:** none directly — it makes every later milestone reviewable.
- **Dependencies:** none.
- **Technical risks:** low; the fix is syntactic. Risk of two competing top-bar designs being merged incorrectly.
- **Gameplay regression risks:** low if only declarations/typos are touched.
- **Verification:** `--check-only` returns 0 errors; scene instantiates; fresh screenshot captured.
- **Acceptance:** 0 parse errors, World Map renders, six markers visible, existing tests unaffected.

### M2 — Camera framing and composition
- **Objective:** authoritative FOV, island fills the frame, stable across aspect ratios.
- **Files:** `scripts/world/adventure_map_3d.gd` (`_build_camera`, `_base_fov`, `_process`).
- **Expected improvement:** diorama reads larger and more intentional; less dead frame.
- **Dependencies:** M1.
- **Technical risks:** low.
- **Gameplay regression risks:** none (markers are projected, not hard-coded).
- **Verification:** screenshots at 16:9, 20:9, 4:3; marker positions still inside bounds.
- **Acceptance:** island occupies ≈85% of the safe area; no marker clipping.

### M3 — Landmark identity pass
- **Objective:** illustrated signboards and authored pin states replace runtime circles.
- **Files:** `world_map_screen.gd` (`_make_sign_texture`, `_add_landmark`), new textures under `assets/ui/world_map/`.
- **Expected improvement:** the strongest single visual upgrade; landmarks become destinations.
- **Dependencies:** M1; art assets.
- **Technical risks:** medium (texture import settings, mobile memory).
- **Gameplay regression risks:** marker node names and lock states must not change.
- **Verification:** visual comparison to reference; contract test on `Marker_*` names.
- **Acceptance:** six distinct illustrated signs; locked/complete states legible at 960×540.

### M4 — Environment density and silhouette
- **Objective:** continuous canopy, coastline shelf, cliffs, waterfall.
- **Files:** `adventure_map_3d.gd` (terrain, nature scatter, river), new painted textures.
- **Expected improvement:** jungle reads lush; coastline reads tropical.
- **Dependencies:** M1–M2.
- **Technical risks:** medium-high (fill rate and draw calls on entry-level Android).
- **Gameplay regression risks:** landmark radii and path clearance must be preserved.
- **Verification:** desktop + mobile frame-time measurement; screenshot comparison.
- **Acceptance:** canopy coverage visibly continuous; ≥30 fps on target Android; landmarks still readable.

### M5 — Lighting and colour grade
- **Objective:** warm key, readable shadows on mobile, palette shift to reference.
- **Files:** `adventure_map_3d.gd` (`_build_environment`, `_build_lighting`, materials).
- **Expected improvement:** depth and warmth; removes flat washed look.
- **Dependencies:** M4 (materials must exist first).
- **Technical risks:** medium (mobile shadow cost).
- **Gameplay regression risks:** none.
- **Verification:** side-by-side screenshots; frame-time check.
- **Acceptance:** visible shadow definition on mobile; palette matches reference families.

### M6 — UI chrome and typography
- **Objective:** carved-wood top bar, single journey tracker, parchment panels, correct icon glyphs.
- **Files:** `world_map_screen.gd` (`_build_top_bar`, `_build_journey_tracker`, `_build_bottom_bar`), theme assets.
- **Expected improvement:** HUD stops reading as a prototype; removes duplicate tracker and `"$"` placeholders.
- **Dependencies:** M1.
- **Technical risks:** low-medium (layout at multiple aspect ratios).
- **Gameplay regression risks:** Bag/Badges/How-to-Play/Home/Settings routes must remain wired.
- **Verification:** screenshot review; navigation smoke test for every HUD button.
- **Acceptance:** single journey tracker; no placeholder glyphs; all HUD routes functional.

### M7 — Guide character presentation
- **Objective:** integrate the guide as an illustrated, expressive host.
- **Files:** `world_map_screen.gd` (`_build_guide_character`), character stage assets.
- **Expected improvement:** personality and warmth matching the reference explorer.
- **Dependencies:** M3, M6.
- **Technical risks:** medium (SubViewport compositing, animation).
- **Gameplay regression risks:** must remain non-interactive (mouse filter ignore) so map pan works.
- **Verification:** visual review; confirm input passthrough.
- **Acceptance:** guide reads as intentional character art; map drag still works over it.

### M8 — Android landscape validation
- **Objective:** confirm the finished map on device landscape.
- **Files:** none (validation only).
- **Expected improvement:** none; risk retirement.
- **Dependencies:** M1–M7.
- **Technical risks:** n/a.
- **Gameplay regression risks:** exposed here, not created here.
- **Verification:** device screenshots at 16:9 and 20:9; frame-time capture; touch-target check.
- **Acceptance:** stable frame rate, legible markers, no clipping, all routes working.

**Ordering rationale:** the parse blocker must go first, then framing (cheapest high-impact change), then the landmark identity pass (largest perceived-quality jump per asset), then environment/lighting (heaviest), then chrome, then character, then device validation.

---

## 14. RISKS AND DEPENDENCIES

| Risk | Impact | Mitigation |
|---|---|---|
| Parse regression persists | Nothing on the World Map can ship or be visually reviewed | Treat M1 as a gate; no art work merges until it passes |
| Unclear intended top-bar design (two competing layouts in the file) | Merge may pick the wrong design | Product decision required before M6 |
| Art-direction ambiguity (3D vs illustrated 2D) | Large rework risk if decided late | Decide at Gate 2 entry, before M4 |
| Mobile fill-rate with denser vegetation | Frame drops on entry-level Android | Cap instance counts, use LOD/billboards, measure at each milestone |
| Authored marker textures increase APK size | Minor | Use small compressed atlases |
| Existing working-tree modifications (7 files) interact with changes | Navigation regressions | Keep changes scoped per milestone; rerun flow/nav tests |
| No Android device available | Cannot verify real-device quality | Flag as an explicit limitation; use emulator capture if possible |
| Stale screenshot used as "current state" | Wrong conclusions | Recapture after M1 as the new baseline |

**Dependencies summary:** M1 → M2 → M3 → (M4 → M5) and M6 → M7 → M8. M3 and M6 can proceed in parallel once M1 and M2 land.

---

## 15. VISUAL ACCEPTANCE CRITERIA

The World Map is accepted when all of the following hold:

1. `world_map_screen.gd` compiles with 0 parse errors and the scene renders in a fresh capture.
2. The island occupies ≈85% of the safe area at 16:9, with no marker clipping at 20:9 or 4:3.
3. All six landmarks carry a distinct illustrated signboard recognisable at 960×540, with locked and complete states visually distinct.
4. Canopy coverage reads as continuous jungle; no bare green field larger than one landmark's footprint.
5. A visible coastline with a shallow turquoise shelf and surf band frames the island; a waterfall is present at the river source.
6. Shadows are visible on mobile (or blob-shadow equivalents under props) and the palette spans the reference families (wood, parchment, gold, turquoise, deep navy).
7. Exactly one "YOUR JOURNEY" tracker exists; no `"$"` placeholder glyphs anywhere.
8. Every HUD route (Bag, Badges, How to Play, Home, Settings) and every landmark route works.
9. All six landmark node names, the lock chain and `Flow` routing are unchanged.
10. Target Android device sustains ≥30 fps during pan/zoom.

---

## 16. FINAL AUDIT CLASSIFICATION

### **AUDIT COMPLETE — ADDITIONAL EVIDENCE REQUIRED**

**Why this classification:**
- The audit itself is complete: the architecture, active implementation, dependencies, reference image, technical art, Android configuration, contract preservation and a full evidence-cited gap analysis were all produced.
- Additional evidence is nonetheless required before art direction can be signed off, because:
  1. The active World Map screen **does not compile in the current working tree** (8 parse errors), so no fresh render of the intended current state can be captured.
  2. The only current-state image (`current_map.png`) is **stale** (2026-11-10 vs. script modified 2026-11-16), includes Godot editor chrome, and is 1911×988 rather than a clean landscape capture.
  3. No **Android landscape** capture exists, yet the approved target is Android landscape.
- The classification is not BLOCKED: the reference image was located and inspected, the active implementation is fully readable, and the 3D diorama script parses and can be reviewed. Only fresh visual evidence is missing, and its absence has a known, bounded cause.

**Immediate next step (required before Gate 2):** resolve the M1 parse regression, then capture fresh desktop and Android-landscape screenshots to re-baseline the audit.

---

## FINAL RESPONSE

### What was inspected
`project.godot`; both world-map scenes; `world_map_screen.gd` (947 lines) and `adventure_map_3d.gd` (1,518 lines) in full; `water_adventure.gdshader`; the 8-mesh FBX nature set; the client reference image (661×529) and the existing capture (1911×988); Godot 4.7.2 `--check-only` validation of both active scripts.

### Which map implementation is actually active
`scenes/world_map/world_map.tscn` → `scripts/screens/world_map_screen.gd`, which hosts `AdventureMap3D` (`scripts/world/adventure_map_3d.gd`) inside a `SubViewport` behind 2D markers and HUD. `world_map_2d.tscn` / `world_map_2d_screen.gd` are orphaned and unused.

### Biggest visual weaknesses, supported by evidence
1. The screen does not parse (8 errors) — hard blocker (Godot `--check-only`).
2. Four competing visual languages (low-poly 3D, glass HUD, circular pins, low-poly guide) versus one illustrated reference language.
3. Sparse vegetation on open, flat, three-tone green terrain with no textured detail.
4. Generic circular marker pins carry the landmark identity instead of illustrated signposts.
5. Missing hero water features (waterfall, layered coastline) and flat lighting with no mobile shadows.
6. Camera FOV silently overridden from 37 to 42, shrinking the diorama.
7. Prototype HUD artifacts: duplicate "YOUR JOURNEY" and three `"$"` placeholder icon glyphs.

### Was the client reference image located and inspected?
**Yes** — `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` (661×529), inspected directly.

### Most important recommended improvements
Restore renderability; fix camera framing; replace circular pins with illustrated landmark signboards; densify canopy and add a coastline/waterfall; warm the lighting and widen the palette; rebuild the HUD in carved-wood/parchment language; integrate the guide as intentional character art.

### Proposed first implementation milestone
**M1 — Restore a renderable World Map:** repair the top-bar merge regression (restore the `row` declaration, resolve `_logo_welcome_panel`, fix `UIkit`→`UIKit`) with no design change, then capture a fresh baseline screenshot.

### Files created or modified
- **Created:** `FIGULEXORA_PLANNING/WORLD_MAP_VISUAL_AUDIT_REPORT.md` (this report)
- **Modified:** none. No production script, scene, shader, asset or configuration was changed. All seven pre-existing working-tree modifications remain intact.

---

*Read-only audit. No visual changes implemented. Awaiting explicit authorization before Gate 2.*
