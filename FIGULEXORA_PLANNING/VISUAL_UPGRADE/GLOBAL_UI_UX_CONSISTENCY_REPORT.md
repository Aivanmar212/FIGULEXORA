# FIGULEXORA — Global UI/UX Consistency Report

**Phase:** D (global consistency) of the post-pilot visual upgrade.
**Date:** 2026-11-09 · **Engine:** Godot 4.7.2 · landscape 1920×1080 design canvas.

---

## 1. Method

The full screen set was captured with the existing harness (`tools/shot_runner.tscn --capture-ui-modernization`, 24 images at 960×540 from a 1920×1080 canvas) and reviewed screen by screen against the design system established in the previous phase.

Reviewed screens: splash, welcome (new/returning), home, character selection, player naming, how-to-play, settings, badges, progress, explorer bag, world map, simile mission map, metaphor mission map, session hub, LEARN, EXPLORE, LESSONS, SIMULATE, PLAY, transition modal, session end, mastery, finale.

## 2. Design system in use

| Token | Value / rule |
|---|---|
| Canvas | 1920×1080 landscape, safe-area aware |
| HUD header | Navy glass bar, white title, muted subtitle, circular back/close on the left, status pills on the right |
| Cards | White, `RADIUS_LG`, soft navy shadow, 24–32 px internal padding |
| Primary CTA | Yellow with a darker bottom "lip", navy text |
| Secondary CTA | Blue or green matching the stage colour |
| Pills | Rounded, colour-coded by state: `next`, `collected`, `locked` |
| Type | Baloo 2 display, Nunito body (both OFL) |
| Icons | Emoji-glyph medallions inside rounded squares |
| Motion | 0.25–0.45 s ease-out, scene fades, button press dip |

## 3. What changed in this phase

| Change | Reason |
|---|---|
| Splash hero rebuilt around the 3D stage; spacers rebalanced | Intro must not look like a different app from Home/Map |
| Character selection now shows the 3D preview on entry | Blank panel read as a broken screen |
| World map river, terrain bands, bridge, vegetation and camera gestures | Map was the visual weak point of an otherwise modern UI |
| Locked landmarks greyed without transparency | Translucent grey read as glass, not "locked" |
| Locked PLAY card button switched from yellow to the light/muted style | The pill said LOCKED while the button looked like the most important action on the screen |
| Map FOV ownership fixed | `focus_figure()` zoom was being overwritten every frame, causing inconsistent framing between landmarks |

## 4. Screen-by-screen notes (current build)

- **Splash** — logo, tagline, 3D hero on podium, progress bar, yellow CONTINUE. Consistent with the Home palette.
- **Welcome** — same navy header, white card, yellow primary; no change needed.
- **Home** — 2D survivor portrait beside a navy card with SOLO/GROUP and CONTINUE. The 2D portrait is intentional here (identity card), while the intro uses 3D; see limitation 1.
- **Character selection** — 8 white survivor cards in a 4×2 grid, 3D preview on the left, START gated until selection. Now populated on entry.
- **Player naming / how-to / settings / badges / progress / bag** — header + white cards + pill rows; consistent.
- **World map** — glass header, marker pills, journey tracker, 3D diorama with river and bridge.
- **Mission map** — progress bands, numbered level nodes on the trail; unchanged behaviour.
- **Session hub** — 2×2 card grid, colour-coded stages, START medallions, LOCKED/OPTIONAL/count pills.
- **LEARN / EXPLORE / LESSONS / SIMULATE / PLAY** — question cards on white, timer ring, session progress bar, hint rows; unchanged.
- **Mastery / finale / session end / transition modal** — same card language and CTA hierarchy.

## 5. Remaining inconsistencies (documented, not silently ignored)

1. **Home portrait is 2D, intro is 3D.** A 3D home portrait would need a second live viewport on the busiest screen; deferred for performance and because the brief's 3D requirement targets the intro/character presentation.
2. **Mission map is a 2D stylised trail**, while the world map is 3D. They read as two layers of the same adventure (overview vs. route), which is a deliberate hierarchy, but the visual jump is noticeable.
3. **Emoji glyphs** are used as icons. They render differently per Android font version; a vector icon set would be more consistent, but the current set is stable on the target device family tested so far.
4. **Some secondary screens keep older heading sizes** (settings, how-to) relative to the new display type scale. They are readable and on-system, but not pixel-identical.
5. **No device-level touch test** was possible in this environment; all interaction checks were code paths and desktop equivalents.

## 6. Verification

- 512/512 regression checks pass after the changes.
- Screenshots regenerated after every layout change and visually inspected; the intro, character selection, world map and session hub captures were compared directly.
- No APK export performed.
