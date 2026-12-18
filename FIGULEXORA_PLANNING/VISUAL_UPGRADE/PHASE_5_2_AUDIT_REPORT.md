# FIGULEXORA — Phase 5.2
## Client Reference-Based Interactive 2D Map Feasibility Audit

**Classification:** READ-ONLY ARCHITECTURE AUDIT
**Project:** FIGULEXORA
**Engine:** Godot 4.7.2
**Branch:** `wip/pre-world-map-transform`
**Target Platform:** Android
**Target Orientation:** LANDSCAPE
**Renderer:** gl_compatibility
**Date:** November 11, 2026

---

## 1. Executive Summary

This audit investigates whether FIGULEXORA's current 3D World Map can be replaced or transitioned into a fully functional, landscape-oriented 2D interactive map based on the client's original reference artwork (`target_reference.png`).

**Key Findings:**

1. **The existing 3D World Map is deeply integrated** with mission routing, progression, save/load, and camera interaction. All systems are decoupled from rendering — Progress, SaveService, Flow, Content, and AudioManager are all rendering-agnostic.

2. **The client reference artwork is portrait-oriented** (661×529, ~1.25:1 aspect ratio), while the target platform is landscape (16:9). Direct use as a full-screen background would require cropping, letterboxing, or stretching — none ideal.

3. **All interactive elements already have functional implementations** — mission destinations, navigation buttons, journey progress, and lock states all work through the existing WorldMapScreen. A 2D map would reuse these same routing calls, not replace them.

4. **The 2D approach is FEASIBLE** but requires a responsive layout strategy (not a direct image overlay) to handle the aspect ratio mismatch. The reference artwork should serve as a visual design guide, not a static background.

5. **No production files were modified** during this audit. All findings are based on read-only inspection.

**Classification: CONDITIONALLY FEASIBLE** — The 2D approach is technically viable and better serves the client's visual identity requirement, but the reference artwork's portrait orientation requires a responsive layout strategy rather than direct image overlay. Specific technical dependencies (aspect ratio adaptation, touch target validation, and artwork decomposition) must be addressed before implementation.

---

## 2. Current World Map Architecture

### 2.1 Scene and Script Inventory

| Component | Path | Role |
|-----------|------|------|
| World Map Scene | `scenes/world_map/world_map.tscn` | Root Control node with script attachment |
| World Map Screen | `scripts/screens/world_map_screen.gd` | Full implementation (extends FigulexoraScreen) |
| 3D Map Script | `scripts/world/adventure_map_3d.gd` | Procedural 3D terrain, vegetation, landmarks, camera |
| 3D Diorama | `scripts/world/diorama.gd` | Alternate 3D scene (unused in current flow) |
| Base Screen | `scripts/ui/figulexora_screen.gd` | Full-rect anchoring, backdrop, safe margins, fade transitions |

### 2.2 World Map Screen Architecture

The World Map Screen is a hybrid 3D/2D system:

**3D Layer (SubViewport):**
- `SubViewportContainer` (full-rect, stretch=true, mouse_filter=IGNORE)
- `SubViewport` (960×540 on mobile, 1920×1080 on desktop; own_world_3d=true)
- `AdventureMap3D` (Node3D with procedural terrain, vegetation, rivers, bridges, landmarks, camera)
- Camera: isometric/top-down view, FOV 37°, pan/zoom via touch gestures

**2D Overlay Layer (CanvasLayer, layer=10):**
- Top bar: Home button, title, stat chip, settings button
- Guide character (3D hero in SubViewport stage)
- Speech bubble
- 6 mission markers (projected from 3D world positions)
- Journey tracker (bottom-center)
- Bottom bar: Bag, Badges, How To, Progress buttons

**Modal Layer (CanvasLayer, layer=20):**
- Crash story modal overlay

### 2.3 Marker Projection System

Markers are projected from 3D world positions to 2D screen coordinates every frame via `_process()`:

```
3D Landmark Position → Camera.unproject_position() → SubViewport coords → Normalized (0-1) → place_at() → Screen position
```

6 landmarks with world positions:
| ID | World Position | Lock State |
|----|---------------|------------|
| crash | (-7.4, h, -3.2) | Always open |
| simile | (-3.8, h, 1.1) | Unlocked by default |
| metaphor | (2.0, h, 2.8) | Unlocked after simile complete |
| personification | (5.2, h, 5.8) | Unlocked after metaphor complete |
| mastery | (6.8, h, -4.0) | Unlocked after personification complete |
| home | (9.6, h, 5.9) | Unlocked after mastery complete |

### 2.4 Entry and Exit Flow

**Entry points to World Map:**
- Home Screen → "CONTINUE ADVENTURE" button (if intro_seen) → World Map
- Lessons Screen → (after intro lessons) → World Map
- Settings Screen → back button (Flow.return_scene) → World Map
- Bag/Badges/How To/Progress → back button → World Map
- Mission Map → "WORLD MAP" button → World Map
- Session End → (after session) → World Map (via Flow.return_scene)

**Exit points from World Map:**
- Landmark tap → Mission Map (for simile/metaphor/personification) or Mastery Screen or Finale
- Crash Site tap → Crash Story Modal → then Mission Map (simile)
- Home button → Home Screen
- Settings button → Settings Screen
- Bag/Badges/How To/Progress → respective screens

### 2.5 3D Map Features

The AdventureMap3D provides:
- Procedural terrain (height-based island with beaches)
- River with water shader
- 2 bridges (river crossings)
- Vegetation (MultiMesh trees, bushes, rocks, palms)
- 6 landmark 3D meshes (crash site, simile, metaphor, personification, mastery, home)
- Camera with pan/zoom/reset
- Touch gesture handling (drag, pinch, pan)
- Landmark unlock visual states

**Performance optimizations:**
- SubViewport at 960×540 on mobile (quarter fill-rate)
- MSAA disabled, TAA disabled, screen-space AA disabled
- Vegetation via MultiMesh (instanced rendering)
- gl_compatibility renderer

---

## 3. Client Reference Artwork Evaluation

### 3.1 Technical Properties

| Property | Value |
|----------|-------|
| File | `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` |
| Dimensions | 661 × 529 pixels |
| Aspect Ratio | 1.25:1 (~5:4) |
| Color Mode | RGBA (transparent-capable) |
| File Size | 743 KB |
| Format | PNG |

### 3.2 Visual Composition (from vision analysis)

**Layout Structure (top to bottom):**
1. **Top Left:** Title logo ("FIGULEXORA" on wooden sign with "THE GREAT LANGUAGE ADVENTURE" ribbon)
2. **Top Center/Right:** Welcome scroll dialog, settings gear button, compass icon
3. **Center Map Area:** Winding path over blue river and green islands, 4 mission nodes (Crash Site, Jungle Mission/SIMILE, River Home/METAPHOR, Repair Mission/PERSONIFICATION & MASTERY), character avatar (bottom-left), "Small Steps... Big Dreams!" sign
4. **Bottom Bar:** Wooden container with 3 nav buttons (Explorer Bag, My Badges, How to Play) + "YOUR JOURNEY" progress panel (5 milestone icons, progress bar, "3/5 Challenges Completed")

### 3.3 Suitability for Landscape Android

**Critical Finding: Aspect Ratio Mismatch**

| Property | Reference | Target Platform | Mismatch |
|----------|-----------|----------------|----------|
| Aspect Ratio | 1.25:1 (5:4) | 1.78:1 (16:9) | ~30% narrower |
| Orientation | Portrait-ish | Landscape | Fundamental mismatch |

**Impact Analysis:**

If used as a full-screen background image on a 16:9 landscape device:

| Strategy | Effect | Acceptability |
|----------|--------|---------------|
| **Crop (STRETCH_KEEP_ASPECT_COVERED)** | ~31% of horizontal content lost; mission nodes at edges may be cut off | ❌ Poor |
| **Letterbox (STRETCH_KEEP_ASPECT_CENTERED)** | Black bars on left/right (~15% each side); wasted screen space | ❌ Poor |
| **Stretch (STRETCH_SCALE)** | Artwork distorted; unprofessional appearance | ❌ Poor |
| **Responsive layout** | Rebuild 2D layout using reference as design guide; elements positioned proportionally | ✅ Recommended |

**Additional Concerns:**
- The reference's bottom bar layout assumes a wider-than-tall canvas; on 16:9 landscape, the bottom bar would need horizontal redistribution
- Touch targets in the reference appear to be designed for a taller canvas; on landscape, vertical space is limited
- The welcome scroll dialog occupies significant vertical space; on landscape, this may obscure map content

### 3.4 Recommended Artwork Usage

**Approach B: Layered 2D Composition (RECOMMENDED)**

Instead of using the reference as a single full-screen background:
1. Decompose the reference into individual visual elements (title, map background, mission nodes, character, bottom bar)
2. Rebuild as a responsive Godot Control-based layout
3. Position elements using anchors and percentages that adapt to 16:9
4. Use the reference's colors, style, and approximate positions as a design guide
5. Maintain interactive overlays (buttons, progress) as separate Godot UI elements

This approach:
- Preserves the visual identity of the reference
- Adapts to any landscape aspect ratio (16:9, 18:9, 19.5:9, 21:9)
- Allows dynamic content (progress, lock states) to update
- Avoids image cropping/distortion issues
- Enables touch interaction on individual elements

**Alternative Approach A (single full-screen image):** Not recommended due to aspect ratio mismatch and lack of dynamic content capability.

**Alternative Approach C (hybrid):** Could use the reference as a design reference while creating new 2D artwork assets in the same style but optimized for 16:9. This requires new art creation (out of scope for this audit).

---

## 4. Existing Systems and Reusable Components

### 4.1 Rendering-Agnostic Systems (Fully Reusable)

| System | File | Role | Reusable? |
|--------|------|------|-----------|
| Progress | `scripts/data/progress.gd` | Mission unlock/completion states, lock chain | ✅ Yes |
| SaveService | `scripts/services/save_service.gd` | Player data, save/load, badges, settings | ✅ Yes |
| Flow | `scripts/data/flow.gd` | Cross-scene navigation state | ✅ Yes |
| Content | `scripts/data/content.gd` | Questions, sessions, figure metadata | ✅ Yes |
| AudioManager | `scripts/services/audio_manager.gd` | Sound effects and music | ✅ Yes |
| GameData | `scripts/data/game_data.gd` | Bag items, badges catalog | ✅ Yes |

### 4.2 UI Framework (Fully Reusable)

| Component | File | Role | Reusable? |
|-----------|------|------|-----------|
| FigulexoraScreen | `scripts/ui/figulexora_screen.gd` | Base screen: anchoring, backdrop, safe margins, fade transitions, place_at | ✅ Yes |
| UIKit | `scripts/ui/ui_kit.gd` | UI component library (buttons, panels, labels, chips, cards) | ✅ Yes |
| ThemeBootstrap | `scripts/ui/theme_bootstrap.gd` | Theme initialization | ✅ Yes |
| ResponsiveMargin | `scripts/ui/responsive_margin.gd` | Responsive margin handling | ✅ Yes |

### 4.3 Navigation Infrastructure (Fully Reusable)

| Pattern | Usage | Reusable? |
|---------|-------|-----------|
| `change_scene(path)` | Scene transitions with fade | ✅ Yes |
| `Flow.return_scene` | Return navigation target | ✅ Yes |
| `Flow.figure`, `Flow.session_index` | Mission context | ✅ Yes |
| `show_toast(text, accent)` | Toast notifications | ✅ Yes |

### 4.4 World Map-Specific Code (Needs Adaptation)

| Component | Current Implementation | 2D Adaptation Needed |
|-----------|----------------------|---------------------|
| Marker projection | 3D→2D projection via camera.unproject_position() | Replace with static 2D positions (anchors/percentages) |
| Camera pan/zoom | 3D camera manipulation | Remove (or replace with 2D scroll/zoom) |
| Landmark 3D meshes | Procedural 3D geometry | Replace with 2D icons/sprites |
| Vegetation | 3D MultiMesh instances | Replace with 2D background art |
| Bridge/terrain | 3D procedural geometry | Replace with 2D background art |
| Guide character | 3D hero in SubViewport | Can reuse UIKit.make_intro_hero (already 2D-hosted 3D) |
| Lock state sync | `_sync_3d_lock_states()` calls 3D mesh gray-out | Replace with 2D visual state (modulate, icon swap) |

### 4.5 Existing 2D Screens (Pattern Reference)

All secondary screens (Bag, Badges, How To, Progress) follow the same pattern:
- Extend FigulexoraScreen
- Add backdrop + scrim
- Use build_page() for scaffold
- Navigate back via Flow.return_scene

A 2D World Map would follow the same pattern but with a custom layout (not build_page, which is for secondary screens).

---

## 5. Interactive Element Mapping

### 5.1 Mission Destinations

| Reference Element | Expected Behavior | Existing Script/Function | Status | New UI Layer Needed? |
|---|---|---|---|---|
| Crash Site | Open crash story modal or simile mission map | `WorldMapScreen._on_landmark("crash")` | ✅ Functional | Yes (2D marker) |
| Jungle Mission (SIMILE) | Route to mission map (simile) | `WorldMapScreen._on_landmark("simile")` | ✅ Functional | Yes (2D marker) |
| River Home (METAPHOR) | Route to mission map (metaphor) | `WorldMapScreen._on_landmark("metaphor")` | ✅ Functional | Yes (2D marker) |
| Repair Mission (PERSONIFICATION) | Route to mission map (personification) | `WorldMapScreen._on_landmark("personification")` | ✅ Functional | Yes (2D marker) |
| MASTERY | Route to mastery screen | `WorldMapScreen._on_landmark("mastery")` | ✅ Functional | Yes (2D marker) |
| Home | Route to finale screen | `WorldMapScreen._on_landmark("home")` | ✅ Functional | Yes (2D marker) |

### 5.2 Navigation Elements

| Reference Element | Expected Behavior | Existing Script/Function | Status | New UI Layer Needed? |
|---|---|---|---|---|
| Explorer Bag | Open bag screen | `change_scene("bag.tscn")` | ✅ Functional | Yes (2D button) |
| My Badges | Open badges screen | `change_scene("badges.tscn")` | ✅ Functional | Yes (2D button) |
| How to Play | Open how-to screen | `change_scene("how_to.tscn")` | ✅ Functional | Yes (2D button) |
| Settings (gear) | Open settings screen | `change_scene("settings.tscn")` | ✅ Functional | Yes (2D button) |
| Home (title area) | Navigate to home screen | `change_scene("home.tscn")` | ✅ Functional | Yes (2D button) |

### 5.3 Progress Elements

| Reference Element | Expected Behavior | Existing System | Status | New UI Layer Needed? |
|---|---|---|---|---|
| Journey Progress (5 milestones) | Display actual saved progress | `Progress.region_unlocked()`, `Progress.mission_complete()` | ✅ Functional | Yes (2D chips/bar) |
| Progress text ("3/5 Challenges") | Dynamic count from save | `Progress.chapter_stars()`, `Progress.total_cleared()` | ✅ Functional | Yes (2D label) |
| Lock icons on destinations | Show locked state | `Progress.region_unlocked()` | ✅ Functional | Yes (2D overlay) |
| Checkmarks on completed | Show completed state | `Progress.mission_complete()` | ✅ Functional | Yes (2D overlay) |
| Pulse on next mission | Animate next unlocked | `Progress.next_region()` | ✅ Functional | Yes (2D animation) |

### 5.4 Missing Dependencies

None identified. All required systems (Progress, SaveService, Flow, Content, AudioManager, UIKit) are autoloads or static classes available to any scene. No new backend implementation is needed for a 2D map.

---

## 6. Mission Progression and Save Compatibility

### 6.1 Preservation Analysis

| System | Current Storage | 2D Map Impact | Risk |
|--------|----------------|---------------|------|
| Mission IDs | Hardcoded in Progress/Content ("simile", "metaphor", "personification", "mastery", "crash", "home") | No change needed — 2D map reads same IDs | None |
| Unlock conditions | `Progress.region_unlocked()` — sequential lock chain | No change needed — 2D map calls same function | None |
| Completion states | `Progress.mission_complete()` — based on cleared count | No change needed — 2D map calls same function | None |
| Cleared counts | `SaveService.figure_cleared_count()` — per-question cleared flags | No change needed — 2D map reads same data | None |
| Save schema | ConfigFile v3, atomic writes | No change needed — 2D map doesn't modify save format | None |
| Player progression | Points, streaks, badges in SaveService | No change needed — 2D map reads same data | None |
| Session state | `SaveService.session_complete()`, `session_learned()`, etc. | No change needed — 2D map doesn't modify session logic | None |
| Badge evaluation | `SaveService._evaluate_badges()` | No change needed — triggered by level completion, not map | None |

### 6.2 Dynamic Progress Indicators

The 2D map must display dynamic progress rather than static artwork:

**Current implementation (3D map):**
- Journey tracker shows 5 chips (Simile, Metaphor, Personify, Mastery, Home) with reached/done states
- Status labels show "LOCKED", "X/Y", "DONE ✓"
- Next mission pulses with scaling animation
- 3D landmark meshes gray out when locked

**2D equivalent:**
- Journey progress panel with 5 milestone icons (same as reference)
- Dynamic icon states: locked (gray + padlock), open (colored), complete (checkmark)
- Progress bar reflecting `Progress.total_cleared() / Progress.total_questions()`
- Progress text: `"%d / %d Challenges Completed"` from `Progress.chapter_stars()` and total
- Next mission chip pulses with Tween animation
- Destination markers show lock overlay or checkmark based on state

**Data flow (unchanged):**
```
SaveService (levels, sessions, badges) → Progress (region_unlocked, mission_complete, cleared, total) → WorldMapScreen (UI state) → Visual update
```

### 6.3 Compatibility Risks

| Risk | Severity | Mitigation |
|------|----------|------------|
| Marker position accuracy | Low | Use percentage-based anchors; test on multiple resolutions |
| Touch target size on landscape | Medium | Minimum 48dp (96px at 2x density); current markers are 176px |
| Safe area on notched devices | Medium | Use FigulexoraScreen.safe_margins() (already implemented) |
| Performance of 2D animations | Low | Godot's 2D rendering is lighter than 3D SubViewport |
| Backward compatibility with tests | Medium | Tests reference "Marker_simile" etc. node names; must preserve contract names |

---

## 7. Android Landscape Feasibility

### 7.1 Current Configuration

| Setting | Value | Source |
|---------|-------|--------|
| Viewport | 1920 × 1080 | project.godot |
| Stretch mode | canvas_items | project.godot |
| Stretch aspect | expand | project.godot |
| Renderer | gl_compatibility | project.godot |
| Android orientation | landscape | export_presets.cfg |
| Mobile compression | ETC2 ASTC | project.godot |
| Immersive mode | true | export_presets.cfg |
| Screen support | small, normal, large, xlarge | export_presets.cfg |

### 7.2 Landscape Aspect Ratio Considerations

Common Android landscape aspect ratios:
| Ratio | Example Devices | Width:Height |
|-------|----------------|--------------|
| 16:9 | Most phones/tablets | 1.78:1 |
| 18:9 | Modern phones | 2.0:1 |
| 19.5:9 | iPhone X-style | 2.17:1 |
| 4:3 | Older tablets | 1.33:1 |
| 21:9 | Ultra-wide | 2.33:1 |

The `expand` stretch aspect handles these by expanding the viewport to fill, which means:
- UI elements anchored to edges stay at edges
- Centered elements remain centered
- Fixed-size elements may need adjustment for very wide screens

### 7.3 Recommended Scaling Strategy

**Aspect-preserving with safe margins:**

1. **Background:** Use `STRETCH_KEEP_ASPECT_COVERED` for any background image, with a solid color fallback for areas beyond the image
2. **UI elements:** Use percentage-based anchors (via `place_at()`) for mission markers and progress elements
3. **Touch targets:** Minimum 96px (48dp × 2) for all interactive elements; current implementation uses 176px markers
4. **Safe margins:** Use `FigulexoraScreen.safe_margins()` for notch/cutout handling
5. **Text:** Use Godot's font scaling (font_step setting) for accessibility
6. **Bottom bar:** Distribute horizontally with `HBoxContainer` and `SIZE_EXPAND_FILL`

### 7.4 Performance Implications

| Aspect | 3D Map (Current) | 2D Map (Proposed) | Impact |
|--------|-----------------|-------------------|--------|
| Rendering | SubViewport (960×540) + 3D scene + MultiMesh vegetation | 2D Control nodes + TextureRect backgrounds | 2D is significantly lighter |
| Fill rate | 3D scene at half resolution | 2D at full resolution (but simpler) | Net improvement |
| Draw calls | 3D meshes + MultiMesh buckets | 2D sprites + UI elements | Fewer draw calls |
| Memory | 3D meshes, textures, materials | 2D textures, UI styles | Lower memory |
| CPU | Marker projection every frame, camera updates | Static layout, animation tweens | Lower CPU |
| Battery | Higher (3D rendering) | Lower (2D rendering) | Better battery life |

**Conclusion:** A 2D map would improve performance on Android, particularly on low-end devices.

### 7.5 gl_compatibility Compatibility

The gl_compatibility renderer fully supports:
- 2D rendering (TextureRect, Control nodes, CanvasItem)
- Tween animations
- StyleBoxFlat (rounded corners, shadows, borders)
- SVG textures (via Godot's SVG import)
- CanvasLayer overlays
- SubViewport (if needed for 3D elements within 2D)

No renderer changes needed for a 2D map.

---

## 8. 2D vs 3D Architecture Comparison

| Criterion | 3D Map (Current) | 2D Map (Proposed) | Winner |
|-----------|-----------------|-------------------|--------|
| **Visual fidelity to client reference** | Moderate — 3D diorama doesn't match illustrated style | High — can match reference artwork style exactly | 2D |
| **Implementation complexity** | High — 3D terrain, vegetation, camera, projection | Moderate — 2D layout, static positions, simple animations | 2D |
| **Android compatibility** | Moderate — SubViewport, 3D rendering, fill-rate concerns | High — standard 2D rendering, lower resource usage | 2D |
| **Performance** | Moderate — 3D scene + MultiMesh + camera updates | High — lightweight 2D rendering | 2D |
| **Interaction reliability** | Moderate — 3D→2D projection can have edge cases | High — direct 2D hit testing, no projection | 2D |
| **Maintenance complexity** | High — 3D codebase (1500+ lines), vegetation, camera | Moderate — 2D UI code, simpler to modify | 2D |
| **Mission progression integration** | ✅ Fully integrated (reads Progress/SaveService) | ✅ Fully integrated (same APIs) | Tie |
| **Save/load preservation** | ✅ No save changes needed | ✅ No save changes needed | Tie |
| **Future visual customization** | Moderate — 3D assets harder to modify | High — 2D art easily replaceable | 2D |
| **Risk of regression** | Low — already working, tests pass | Medium — new implementation needs testing | 3D |
| **Client visual requirement** | Moderate — 3D doesn't match reference | High — can match reference exactly | 2D |
| **Camera engagement (pan/zoom)** | High — interactive camera | Low — static or simple scroll | 3D |

**Summary:** The 2D approach wins on 9 of 12 criteria, ties on 2, and loses on 1 (regression risk, which is inherent to any new implementation). The 3D approach's advantage in camera engagement is offset by the client's explicit requirement for the reference artwork's visual identity.

**Recommendation:** The 2D approach better satisfies the client's stated visual requirements while preserving all existing game functionality, progression, and player data. The regression risk can be mitigated by thorough testing (Phase 5.2.6).

---

## 9. Technical Risks and Limitations

### 9.1 Identified Risks

| Risk | Severity | Description | Mitigation |
|------|----------|-------------|------------|
| Aspect ratio mismatch | High | Reference is 5:4, target is 16:9 | Responsive layout, not direct image overlay |
| Artwork decomposition | Medium | Need to extract/replicate individual elements from reference | Use reference as design guide; create 2D assets in same style |
| Node name contracts | Medium | Tests expect "Marker_simile" etc. | Preserve node names in 2D implementation |
| Touch target validation | Medium | Need to validate on actual Android devices | Test on multiple devices during 5.2.5 |
| Safe area handling | Medium | Notch/cutout on various devices | Use FigulexoraScreen.safe_margins() |
| Guide character | Low | 3D hero may not fit 2D layout | Reuse UIKit.make_intro_hero (already 2D-hosted) |
| Animation parity | Low | 3D camera animations don't translate to 2D | Simplify to 2D tweens (pulse, fade) |
| Performance on very wide screens | Low | 21:9 may stretch layout | Test and adjust anchors |

### 9.2 Assumptions

1. The client's reference artwork represents the desired visual identity, not exact pixel positions
2. New 2D artwork assets (in the reference's style) will be created or the reference will be decomposed
3. The existing mission routing, progression, and save systems remain unchanged
4. The 2D map replaces the 3D map as the primary world map screen (3D map code preserved but unused)
5. All 5 regression test suites must pass after implementation

### 9.3 What Is NOT in Scope

- Redrawing or editing the reference artwork
- Creating new 2D art assets (art creation is a separate task)
- Modifying mission IDs, progression logic, or save format
- Building an APK
- Changing project settings or export configuration

---

## 10. Recommended Architecture

### 10.1 Proposed 2D World Map Structure

```
WorldMap2DScreen (Control, extends FigulexoraScreen)
├── BackgroundLayer (CanvasLayer, layer=0)
│   └── Background (TextureRect, STRETCH_KEEP_ASPECT_COVERED)
├── MapLayer (Control, full-rect)
│   ├── MapArt (TextureRect or composed 2D elements)
│   ├── MissionMarkers (Control, full-rect, mouse_filter=IGNORE)
│   │   ├── Marker_crash (TextureButton)
│   │   ├── Marker_simile (TextureButton)
│   │   ├── Marker_metaphor (TextureButton)
│   │   ├── Marker_personification (TextureButton)
│   │   ├── Marker_mastery (TextureButton)
│   │   └── Marker_home (TextureButton)
│   └── GuideCharacter (Control, 2D-hosted 3D hero)
├── UILayer (CanvasLayer, layer=10)
│   ├── TopBar (PanelContainer)
│   │   ├── HomeButton
│   │   ├── Title
│   │   └── SettingsButton
│   ├── JourneyTracker (PanelContainer)
│   │   └── 5 milestone chips + progress bar + text
│   └── BottomBar (PanelContainer)
│       ├── BagButton
│       ├── BadgesButton
│       ├── HowToPlayButton
│       └── ProgressButton
└── ModalLayer (CanvasLayer, layer=20)
    └── CrashStoryModal (optional)
```

### 10.2 Key Design Decisions

1. **No SubViewport needed** — all 2D, no 3D rendering in the map screen
2. **Static marker positions** — use percentage-based anchors instead of 3D projection
3. **Preserve node names** — "Marker_simile", "Marker_metaphor", etc. for test compatibility
4. **Reuse existing routing** — `_on_landmark()` logic moves to new screen unchanged
5. **Reuse existing UI components** — UIKit, FigulexoraScreen, safe_margins
6. **Responsive layout** — anchors and percentages adapt to any landscape aspect ratio

### 10.3 Migration Strategy

- Create new files: `world_map_2d.tscn`, `world_map_2d_screen.gd`
- Do NOT delete existing 3D map files (preserve for rollback)
- Update entry points (Home, Settings, etc.) to route to new 2D map
- Keep 3D map files as fallback (accessible via debug flag)
- Gradual migration: implement 2D map alongside 3D, switch when validated

---

## 11. Phased Implementation Roadmap

### Phase 5.2.1 — Interactive 2D Map Foundation

**Scope:** Create the 2D map screen with responsive layout, background layer, and basic structure.

**Tasks:**
1. Create `scenes/world_map/world_map_2d.tscn` and `scripts/screens/world_map_2d_screen.gd`
2. Implement responsive 2D layout using reference as design guide
3. Add background layer (adapted from reference or solid color + 2D art)
4. Add top bar with Home, title, settings
5. Add bottom bar with Bag, Badges, How To, Progress
6. Add journey tracker with dynamic progress
7. Add guide character (reuse UIKit.make_intro_hero)

**Dependencies:** None (foundation phase)
**Estimated complexity:** Medium

### Phase 5.2.2 — Mission Marker and Destination Interactions

**Scope:** Add mission destination markers and wire to existing routing.

**Tasks:**
1. Add 6 mission markers at reference positions (percentage-based)
2. Wire marker taps to existing `_on_landmark()` routing
3. Implement lock/unlock visual states (modulate, overlay icons)
4. Implement completion checkmarks
5. Add pulse animation for next mission
6. Preserve node names ("Marker_simile", etc.) for test compatibility

**Dependencies:** Phase 5.2.1
**Estimated complexity:** Medium

### Phase 5.2.3 — Existing Navigation and Menu Integration

**Scope:** Wire all navigation and menu elements.

**Tasks:**
1. Wire Explorer Bag → bag.tscn
2. Wire My Badges → badges.tscn
3. Wire How to Play → how_to.tscn
4. Wire Progress → progress.tscn
5. Wire Settings → settings.tscn
6. Wire Home → home.tscn
7. Wire crash story modal (if needed)
8. Preserve Flow.return_scene navigation pattern

**Dependencies:** Phase 5.2.1
**Estimated complexity:** Low

### Phase 5.2.4 — Dynamic Journey Progress and Unlock States

**Scope:** Connect journey progress to live save data.

**Tasks:**
1. Journey tracker reads Progress.region_unlocked() for each milestone
2. Progress bar reflects Progress.total_cleared() / Progress.total_questions()
3. Progress text shows actual "X / Y Challenges Completed"
4. Lock overlay on destinations based on Progress.region_unlocked()
5. Checkmark overlay on completed destinations
6. Pulse animation on next unlocked mission (Progress.next_region())

**Dependencies:** Phase 5.2.2
**Estimated complexity:** Low

### Phase 5.2.5 — Landscape Android Layout and Touch Optimization

**Scope:** Optimize for Android landscape devices.

**Tasks:**
1. Test on multiple aspect ratios (16:9, 18:9, 19.5:9, 4:3, 21:9)
2. Validate touch targets (minimum 96px)
3. Validate safe area handling on notched devices
4. Optimize text sizes for readability
5. Validate bottom bar distribution on narrow screens
6. Performance testing on low-end Android

**Dependencies:** Phase 5.2.1-5.2.4
**Estimated complexity:** Medium

### Phase 5.2.6 — Full Regression and Visual Acceptance

**Scope:** Final validation.

**Tasks:**
1. Run all 5 regression suites (512 baseline)
2. Visual comparison with reference artwork
3. Update test expectations if node names changed
4. Performance benchmarking
5. Create acceptance report

**Dependencies:** Phase 5.2.1-5.2.5
**Estimated complexity:** Medium

### Implementation Order

```
5.2.1 (Foundation)
  ├── 5.2.2 (Markers) ──→ 5.2.4 (Progress)
  └── 5.2.3 (Navigation)
        ↓
  5.2.5 (Android Optimization)
        ↓
  5.2.6 (Regression & Acceptance)
```

5.2.2 and 5.2.3 can be developed in parallel after 5.2.1.
5.2.4 depends on 5.2.2 (needs markers for progress display).
5.2.5 depends on all previous phases.
5.2.6 is the final validation gate.

---

## 12. Files and Scenes Inspected

### Scenes Inspected
| Scene | Path | Relevance |
|-------|------|-----------|
| World Map | `scenes/world_map/world_map.tscn` | Primary audit target |
| Mission Map | `scenes/mission_map/mission_map.tscn` | Downstream navigation |
| Home | `scenes/home/home.tscn` | Entry point |
| Settings | `scenes/settings/settings.tscn` | Navigation target |
| Bag | `scenes/bag/bag.tscn` | Navigation target |
| Badges | `scenes/badges/badges.tscn` | Navigation target |
| How To | `scenes/how_to/how_to.tscn` | Navigation target |
| Progress | `scenes/progress/progress.tscn` | Navigation target |
| Splash | `scenes/splash/splash.tscn` | App entry |
| Welcome | `scenes/welcome/welcome.tscn` | Onboarding |
| Finale | `scenes/finale/finale.tscn` | End state |

### Scripts Inspected
| Script | Path | Relevance |
|--------|------|-----------|
| World Map Screen | `scripts/screens/world_map_screen.gd` | Primary audit target (738 lines) |
| Adventure Map 3D | `scripts/world/adventure_map_3d.gd` | 3D map implementation (1518 lines) |
| Progress | `scripts/data/progress.gd` | Mission state helpers |
| Flow | `scripts/data/flow.gd` | Cross-scene navigation |
| SaveService | `scripts/services/save_service.gd` | Player data persistence |
| Content | `scripts/data/content.gd` | Questions, sessions, figures |
| GameData | `scripts/data/game_data.gd` | Bag items, badges catalog |
| FigulexoraScreen | `scripts/ui/figulexora_screen.gd` | Base screen class |
| Bag Screen | `scripts/screens/bag_screen.gd` | Pattern reference |
| Badges Screen | `scripts/screens/badges_screen.gd` | Pattern reference |
| How To Screen | `scripts/screens/how_to_screen.gd` | Pattern reference |
| Progress Screen | `scripts/screens/progress_screen.gd` | Pattern reference |
| Home Screen | `scripts/screens/home_screen.gd` | Entry point pattern |
| Splash Screen | `scripts/screens/splash_screen.gd` | App entry pattern |
| Mission Map Screen | `scripts/screens/mission_map_screen.gd` | Downstream navigation |

### Configuration Inspected
| File | Relevance |
|------|-----------|
| `project.godot` | Viewport, stretch, renderer, autoloads |
| `export_presets.cfg` | Android orientation, screen support |

### Assets Inspected
| Asset | Path | Relevance |
|-------|------|-----------|
| Target Reference | `FIGULEXORA_PLANNING/VISUAL_UPGRADE/world_map_refs/target_reference.png` | Client's desired visual identity (661×529, 5:4) |
| World Map Background | `assets/art/backgrounds/bg_world_map.svg` | Existing 2D fallback (1920×1080, 16:9) |
| UI Icons | `assets/art/ui/icon_*.svg` | Navigation button icons |

---

## 13. Read-Only Verification Evidence

### Verification Performed

1. **No production files modified** — Git status confirms only planning documents and backups exist as changes
2. **No scene modifications** — All .tscn files untouched
3. **No project setting changes** — project.godot and export_presets.cfg untouched
4. **No asset imports** — No new files in assets/ directory
5. **No branch operations** — Remained on `wip/pre-world-map-transform`
6. **No APK build** — No build commands executed
7. **No destructive Git commands** — No reset, clean, or destructive checkout

### Git State at Audit Completion

- **Branch:** `wip/pre-world-map-transform`
- **HEAD:** `24253d2` (unchanged)
- **Modified files:** 3 (from Phase 5.0.x, pre-existing)
- **Untracked files:** 64+ (planning docs, screenshots, backups — pre-existing)

### Regression Baseline (Pre-Audit)

All 5 test suites pass against current source (verified before audit):
| Suite | Checks | Failures |
|-------|--------|----------|
| flow_test | 34 | 0 |
| m3_test | 146 | 0 |
| m4_test | 163 | 0 |
| nav_flow_test | 49 | 0 |
| nav_stabilization_test | 120 | 0 |
| **Total** | **512** | **0** |

---

## 14. Final Classification

### CONDITIONALLY FEASIBLE

**Reasoning:**

The 2D interactive map approach is technically feasible and better serves the client's stated visual identity requirement. All existing game systems (mission routing, progression, save/load, navigation) are rendering-agnostic and can be reused without modification. The UI framework (FigulexoraScreen, UIKit, safe_margins) provides a solid foundation for a responsive 2D layout.

However, three specific technical dependencies must be addressed before implementation:

1. **Aspect ratio adaptation:** The client reference artwork (661×529, 5:4) cannot be used directly as a full-screen background on landscape Android (16:9). A responsive 2D layout strategy must be implemented, using the reference as a design guide rather than a static overlay.

2. **Artwork decomposition:** The reference must be decomposed into individual visual elements or recreated as 2D assets optimized for 16:9 landscape. This is an art production task, not a code task.

3. **Touch target validation:** While the current 176px markers exceed Android minimums, validation on actual devices with various aspect ratios is required.

**Recommendation:** Proceed with Phase 5.2.1 (Interactive 2D Map Foundation) only after:
- Client confirms the responsive layout approach (not direct image overlay)
- Art assets are available or a plan for creating them is established
- All 5 regression suites continue to pass

---

**STOP:** Phase 5.2 audit complete. Do not begin Phase 5.2.1. Wait for explicit approval.