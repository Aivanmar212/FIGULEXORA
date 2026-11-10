# MAP INTERACTION AUDIT — FIGULEXORA System Flow Audit

**Date:** 2026-11-08 | **Scope:** World Map, Mission Map, Mastery (map-piece) interaction, 3D camera/touch, return navigation.

**Method:** Traced `TextureButton`/`Button` construction + `pressed.connect` in `world_map_screen.gd`, `mission_map_screen.gd`, `mastery_screen.gd`, `adventure_map_3d.gd`, `diorama.gd`. No engine execution; handler existence = code-presence + signal binding.

---

## 1. System overview

| Map | Scene / Script | Background | Interactive elements | Handler |
|---|---|---|---|---|
| World Map | `world_map.tscn` / `world_map_screen.gd` | `SubViewport` + `AdventureMap3D` (`scripts/world/adventure_map_3d.gd`) + 2D markers | 6 landmarks (`LandmarkCrash`, `Marker_simile/metaphor/personification/mastery/home`) | `_on_landmark(id)` → `_on_marker_pressed(id)` — **all 6 bound** via `btn.pressed.connect(_on_landmark.bind(id))` |
| Mission Map | `mission_map.tscn` / `mission_map_screen.gd` | `bg_map_{jungle,river,repair}.svg` + dotted path + discs | 3 `Band1–3` tabs, 10 `Node1–10` discs/band, `WorldMapButton`, `OpenHubButton` | `BAND → _on_band`, `DISC → _on_node`, both bound |
| Mastery | `mastery.tscn` / `mastery_screen.gd` | `bg_mastery.svg` | 5 `MasteryCard1–5` / `OpenPiece1–5` | `tap.pressed → _open_piece` (gated) |
| Orphan PoC | `world.tscn` / `world_screen.gd` | Straight 3D (orbit camera) | `HomeButton`, `StartMissionButton` | Bound, but **scene is never entered** (no caller) |

**[PASS] No dead markers:** Every visually clickable landmark/node/card has a corresponding `pressed.connect` + routing logic. No marker is decoration-only with a missing handler.

---

## 2. World Map — landmark-by-landmark verification

Construction: `_build_markers()` → `_add_landmark(stage, id, unlocked, complete, always_open)` ×6. `TextureButton.disabled = false` always; lock is enforced in handler (toast + shake), not by disabling. This preserves hover/tween affordances but means locked markers remain focusable/clickable (intentional feedback).

| Landmark | Node name | 2D position (normalized) | Unlock rule | Handler behavior | Verdict |
|---|---|---|---|---|---|
| Crash Site | `LandmarkCrash` | (0.14, 0.42), "CRASH SITE" | Always open (`_is_landmark_open` → true) | `focus_figure("crash")`, pulse, then: if `crash_story_seen()` → `mission_map` (simile, session 1); else `begin_crash_intro()` → `story.tscn`. | **[PASS]** — Correctly resumes (no repeat story) after first view. |
| Jungle Mission (Simile) | `Marker_simile` | (0.28, 0.56) | `region_unlocked("simile")` (true) OR `intro_seen()` | Pulse → `figure=simile`, `story_intro_id="simile_intro"`, `story_next_scene=mini_lesson` → `story_intro.tscn` | **[PARTIAL]** — Opens via `*_intro` bridge + MiniLesson force-gate (bypasses Hub). Destination is functional but wrong sequence vs approved Hub flow. |
| River Hunt (Metaphor) | `Marker_metaphor` | (0.46, 0.62) | `mission_complete("simile")` (30/30) | Same bridge pattern (`metaphor_intro` → `mini_lesson`) | **[PARTIAL]** — Lock correct; routing bypasses Hub. |
| Repair Mission (Personification) | `Marker_personification` | (0.64, 0.52) | `mission_complete("metaphor")` | Same bridge pattern | **[PARTIAL]** — same. |
| Mastery Level | `Marker_mastery` | (0.78, 0.34) | `mission_complete("personification")` | Same bridge (`mastery_intro` → `mini_lesson` → `mastery.tscn`) | **[PARTIAL]** — same. Note: label says "RIVER HOME" for metaphor in `UI_LABELS` (typo/mismatch vs client "River Hunt") — visual copy FAIL. |
| Home | `Marker_home` | (0.88, 0.58), "HOME" | `mission_complete("mastery")` | → `finale.tscn` (else toast). | **[PASS]** |

**Lock feedback:** Locked tap → `play_wrong()` + `show_toast(Progress.prereq_text(id))` + `_shake_marker()`. Complete → `✓` overlay. Next mission → pulsing tween (`Progress.next_region()`). Status line shows `LOCKED` / `COMPLETE ✓` / `cleared/total`. 3D lock sync via `_sync_3d_lock_states()` → `set_landmark_unlocked()`.

**Top/bottom bars:** `HomeButton` → Home (clears crash flags), `SettingsButton` → Settings, `BagButton/BadgesButton/ProgressButton` → utility scenes, `HowToPlayButton` → **toast only** ("Follow the path: Crash Site → ...") — inconsistent with Home's HowTo scene. **[FAIL]** (see Nav Matrix).

### Camera and 3D interaction (World Map)
- 3D diorama runs in `SubViewport` (1920×1080, always-update) behind `CanvasLayer` (layer 10). `mouse_filter=IGNORE` on viewport → **no pan/zoom/pinch on the 3D layer** from World Map; interaction is fixed isometric view. `_map3d.focus_figure(id)` is called pre-route (camera focus animation only).
- Orbit + wheel/pinch zoom exists **only in orphaned `WorldScreen`** (`_unhandled_input`: drag orbit, wheel 14–40 radius). It is **not** present on World Map. Mission Map is flat 2D (no camera). Dioramas in Learn/Explore/Play are `Diorama` with optional orbit (`play` sets `orbit=true`), but no user drag is exposed there beyond the diorama's own behavior.
- **Finding [PARTIAL]:** "Map camera and touch interactions" requirement is only partially met. World Map has no user camera control; Mission Map has no camera; only the unreachable PoC has full orbit/zoom. If client expects draggable/zoomable maps, this is a gap. If client expects tap-only markers (as PDF suggests), current fixed view is **[PASS]** for tap, **[FAIL]** for camera.

---

## 3. Mission Map — bands and nodes

Layout: `NODE_LAYOUT` per environment (`jungle`/`river`/`repair`) — 10 `Vector2` positions per band, dotted path (6 intermediate dots/segment), discs 92px.

| Element | Unlock rule | Handler | Verdict |
|---|---|---|---|
| `Band1–3` tabs | `Progress.session_unlocked(sess)` (first session always open; new figure's first session open; otherwise previous session in same figure must be `session_complete`) | Locked → `play_wrong()` + toast; unlocked → switch band + `_refresh()` | **[PASS]** |
| `Node1–10` discs | `Progress.node_state(q)`: `cleared` if `is_cleared(qid)`; `next` if `level == next_level(figure)` AND `region_unlocked`; else `locked`. Locked → toast `Clear earlier levels first`. | `set_session(q.session)`, `entry_level=q.level` → `session_hub` | **[PASS]** — Sequential leveling enforced; `next` pulses. |
| `OpenHubButton` | Current band session | `set_session(band.number)`, `entry_level=0` → Hub | **[PASS]** |
| `WorldMapButton` / Back | — | → WorldMap | **[PASS]** |

**Important nuance [PASS]:** Mission Map nodes open the **Session Hub** (LEARN→EXPLORE→SIMULATE→PLAY), **not** Play directly. This is the correct gated path. It is the **only** map path that respects the Hub gate. World Map's direct `mini_lesson → play` bypass is therefore a parallel non-conforming path (see Gameplay audit).

**Layout limitation [PARTIAL]:** `_refresh()` uses `questions.size()` (10) with `points[i % points.size()]`. If a band ever had ≠10 questions, nodes would wrap/overlap. Current data is exactly 10/band → safe today, fragile for content changes.

---

## 4. Mastery — map pieces

5 cards (`MasteryCard1–5`) driven by `Content.mastery_questions()` (5 items, `CARD_FIGURES=[simile,metaphor,personification,personification,metaphor]`).

| Condition | UI | Handler | Verdict |
|---|---|---|---|
| `cleared` | "REPAIRED" (green) | `OPEN` (replay) → Play at that level | **[PASS]** (replay awards 0 — correct) |
| `unlocked` (prev cleared) | "START · +25 ★" + pulse | `OPEN` → Play | **[PASS]** |
| `locked` | "LOCKED" + hint | No OPEN button; overlay `Button` has `mouse_filter=IGNORE` (non-blocking) | **[PASS]** — Full-card overlay is inert, so locked cards are not clickable (no dead handler). |
| 5/5 cleared | `FinaleButton` appears | → Finale | **[PASS]** |

**Note [PARTIAL]:** Card numerals (1–5) are the question `level` (or fallback `index+1`), not the `questions` array order after sorting. `Content.mastery_questions()` sorts by level, and `SaveService.level_unlocked("mastery", level)` checks `level-1` cleared — sequential, consistent. However `CARD_FIGURES` is **hardcoded** and does not read `figure` from `mastery.json` (which is `"mastery"` for all 5). Visual figure labels therefore cannot be verified against question payloads without opening `mastery.json` rows. In-code comment claims L4 personification per DOCX even though PDF paints L4 green. **[UNVERIFIED]** against DOCX binary; **[PARTIAL]** for maintainability (hardcode drift risk).

---

## 5. Return navigation

| From → To | Expected | Actual | Verdict |
|---|---|---|---|
| Mission Map → World Map | World Map | `world_map` | **[PASS]** |
| Session Hub (Back) → Mission Map | Mission Map | `mission_map` | **[PASS]** |
| Session Hub (✕) → World Map | World Map | `world_map` | **[PASS]** |
| Learn/Explore/Simulate (Back) → Session Hub | Session Hub | `session_hub` | **[PASS]** — except Mastery Briefing/Sort (session 10) also → Hub, stranding the player away from Mastery cockpit **[FAIL]**. |
| Play (Leave) → Session Hub | Session Hub | `world_map` | **[FAIL]** — asymmetric vs entry from Hub. |
| Mastery (✕) → World Map | World Map | `world_map` | **[PASS]** |
| World Map → Home | Home | `home` | **[PASS]** |

---

## 6. Map Audit Findings

- **[PASS]** All map markers/nodes/cards have live handlers; lock chain (Simile→Metaphor→Personification→Mastery→Home) enforced consistently via `Progress.region_unlocked` + `mission_complete`.
- **[FAIL]** Dual routing: World Map bypasses Mission Map/Hub; Mission Map respects Hub. Learner experience depends on which doorway they use.
- **[FAIL]** Copy typo: `UI_LABELS["metaphor"]="RIVER HOME\nMETAPHOR"` vs client "RIVER HUNT". Verify against PDF (image shows "RIVER HUNT"? — PDF P5 center panel "RIVER HUNT / METAPHOR"; world-map sign in image shows "River Home / METAPHOR" + "Jungle Mission / SIMILE" — ambiguous. Flag as **[PARTIAL]** pending visual sign-off).
- **[PARTIAL]** No user camera pan/zoom on playable maps (fixed views). Orphaned PoC proves capability exists but is unused.
