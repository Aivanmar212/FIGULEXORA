# FIGULEXORA — HUD VISUAL BLUEPRINT

**Milestone:** M3.0 · **Type:** Read-only HUD visual specification · **Classification:** CONDITIONALLY COMPLETE

## Design Principle

**The environment must remain the main attraction.** The HUD is a subtle, informative overlay — not the focal point. Wood, parchment, illustrated icons, coherent typography, balanced spacing, and readable contrast.

## HUD Element Specifications

### Top Information Panel

| Property | Value |
|---|---|
| Background | Parchment texture (#F5F5DC), 80% opacity |
| Typography | Serif heading (#2C3E50), sans-serif body (#5D6D7E) |
| Internal padding | 12px |
| Between elements | 4px |
| Size | 200×60px |
| Position | Top-center, 20px from screen top edge |
| Shape | Soft-rectangle, 2px rounded corners |

**Elements:** Current level indicator, progress count ("3/5 Challenges Completed")

### Level Indicator

| Property | Value |
|---|---|
| Style | Wooden texture (#D79B11) with laser-etched number |
| Position | Top-right, 20px from top and right edges |
| Size | 50×30px |

### Navigation Controls

| Property | Value |
|---|---|
| Style | Wooden button with etched icon |
| Color | Natural wood (#D79B11), hover (#C9A90F) |
| Icons | Compass, map, settings (line icons) |
| Position | Top-right, below level indicator, 10px spacing |
| Size | 40×40px each |

### Settings and Utility Buttons

| Property | Value |
|---|---|
| Style | Same as navigation controls |
| Icons | Gear, menu, help |
| Position | Top-right cluster, 5px between buttons |
| Total width | Not exceeding 60% of screen width |

### Landmark Labels

| Property | Value |
|---|---|
| Below each marker on 2D map | |
| Typography | Serif/sans-serif combination, smaller scale |
| Color | #2C3E50 for readable contrast |
| Size | 12–14pt equivalent at gameplay scale |
| Background | Semi-transparent parchment (#FFFFFF, 70% opacity) if needed |

### Progress Indicator

| Property | Value |
|---|---|
| Horizontal bar at bottom | |
| Background | Parchment (#F5F5DC), thin border (#8D6E63) |
| Fill color | #FFB74D (warm accent) |
| Text | "3 / 5 Challenges Completed" centered |
| Position | Bottom-center, 20px from bottom edge, 100×30px |
| Optional | Individual challenge icons along bar |

### Bottom Navigation

| Property | Value |
|---|---|
| Background | Wood plank texture (#8D6E63), subtle grain |
| Buttons | Bag, Badges, How To Play — same wood style |
| Labels | Text labels below icons |
| Spacing | 12px between buttons |
| Position | Bottom center, full width, 10px margins sides |
| Height | 80px |

## Existing Overlaps and Clipped Text Identification

**Current issues (from code analysis):**
- Top bar may overlap island depending on viewport resize
- Level indicator may clip at small viewport sizes
- Bottom navigation may obscure coastline depending on aspect ratio
- Landmark labels may overlap markers if too close

**Specific overlaps:**
- Top bar at narrow viewports — covers island horizon
- Bottom navigation at wide viewports — covers significant island area
- Long landmark label names — may overlap neighbor markers

## HUD Redesign Solutions (Without M7 Scope)

| Solution | Description |
|---|---|
| Auto-hide | HUD auto-hides during exploration, reappears on pause/menu |
| Scale adjustment | HUD scales down at smaller viewports |
| Position memory | HUD position saved per resolution |
| Transparency increase | HUD backgrounds more transparent (90% → 70% opacity) |
| Text truncation | Shorten labels ("Bag" vs. "EXPLORER BAG") |

**M7-related HUD redesign:** Incorporated into roadmap for future milestone — M3.0 documents findings but does not implement M7 HUD changes.

## Do Not

- Modify production scripts, scenes, shaders, or materials
- Import assets, download assets, replace textures
- Change camera values, landmark positions, navigation, or gameplay
- Begin any implementation phase
- Implement M7 HUD redesign scope in M3.0

## Classification

**CONDITIONALLY COMPLETE** — HUD visual direction is documented; implementation requires explicit approval.