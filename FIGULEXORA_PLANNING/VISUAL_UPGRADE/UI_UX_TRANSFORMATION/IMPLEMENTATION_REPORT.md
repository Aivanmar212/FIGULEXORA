# FIGULEXORA — Game-Wide UI/UX Transformation · Implementation Report #2
*Phase A Audit + Phase B Design System + Phase C core (M1 Intro · M2 Welcome · M3 Home · M4 World Map) + character replacement pass — 19 November 2026*

**Scope decision:** the directive limits this pass to visible experience and the character system. Phases D (selection/settings), E (quiz/gameplay screens) and F (polish) remain open; this report covers what is actually delivered and verified today, not a roadmap promise.

---

## 1. What ships as verified in this pass

| Phase | Status | Evidence |
|---|---|---|
| **A — Full UI/UX audit** | ✅ Complete | `PHASE_A_AUDIT.md`, `ASSET_INVENTORY_AND_LICENSES.md`, 32 before-captures in `before/` |
| **B — Global 2D design system** | ✅ Complete | `PHASE_B_DESIGN_SYSTEM.md`, `scripts/ui/game_kit.gd`, `assets/art/ui2d/*` |
| **C — Main experience** | ✅ Complete | Splash / Welcome / Home / World Map — painted 2D rig as host, painted buttons, parchment/wood UI |
| **Character replacement (all live screens)** | ✅ Complete | Painted 2D rig + painted portraits everywhere the player sees a character |
| **Selection redesign (M5)** | ✅ Complete | Painted busts in parchment plates, painted START, group/solo flow identical |
| **D — Selection/other screens** | ⬜ Not started | badges, bag, progress, how-to, settings, name styling (flow preserved) |
| **E — Gameplay** | ⬜ Not started | session_hub → play, mastery & finale UI, pause menu (does not exist), results |
| **F — Polish** | ⬜ Not started | remaining SVG jungle backdrops, final responsive pass, final acceptance |

**3D retired from the live game.** Active scenes now instantiate nothing from `assets/characters/3d/` — confirmed by grep: only the preserved rollback scripts (`world_map_screen.gd`, `world_map_2d_screen.gd`) and UIKit's dead-code helpers still reference the rig; neither is reachable from any routed scene in shipping builds.

---

## 2. Character replacement ledger (the directive's core ask)

| Surface | Before | After |
|---|---|---|
| Splash / Intro | washed-out FBX head close-up | painted rig, wave-on-tap, painted backdrop + plaque |
| Welcome | washed-out FBX + glass card | painted rig waving, parchment card, painted CTA |
| Home | washed-out FBX hero | painted rig mid-wave, plank dock discs (bag/badge/trophy/info) |
| World Map | painted host (previous) → now painted rig | same rig, FINISH/HOME label fixed, plate ≥12–16 px |
| Survivor (selection, both modes) | 3D podium + SVG portraits | painted full-body portrait plates in parchment cards; painted START; solo/group identical logic |
| Lessons | washed-out FBX + SVG ghost | painted Skeleton2D rig, `think/point/wave/celebrate` per page |
| Crash story modal | washed-out FBX | painted rig, `point` |
| Story intro / crash story | washed-out FBX | painted rig, `point` |
| Mastery briefing | washed-out FBX mini-stage | painted rig, `think` |
| Name entry | plain SVG portraits | painted buckets (minigame preview) — SVG portraits retired there too |

**Rig quality notes.** The rig is a `Skeleton2D` with ~16 bones (hips→torso→head/arms/legs/feet/hands), paint-generated parts (`hero_art_gen.py`), automatic idle breathing, randomized blinking, and one-shot actions: `wave`, `celebrate`, `point`, `think`, `react_good`, `react_bad`. Not skeletal Freebones sprites; proper bone parenting + animation tracks.

---

## 3. Evidence

### 3.1 Regression (QA isolated profile; production save untouched)
| Suite | Result |
|---|---|
| `tools/nav_flow_test` | **49 / 49 PASS** |
| `tools/world_map_illustrated_test` | **58 / 58 PASS** |
| `tools/flow_test` (home→settings round-trip, save/clear, 8 survivors) | **34 / 34 PASS** |
| `tools/qa_fresh_flow` (splash → welcome → home → SOLO → selection → name → crash story → lessons → map) | **78 / 78 PASS** |

### 3.2 Android / performance (windowed GL Compatibility)
| Resolution | FPS avg | FPS min | Draw calls | Texture mem | Static mem |
|---|---|---|---|---|---|
| 1920×1080 | **60.0** | **60** | 161 | ≈ 36.1 MB | ≈ 43.0 MB |
| 1600×900 | 59.8 | 55 | 135 | ≈ 33.3 MB | ≈ 45.1 MB |

### 3.3 Screens captured with painted characters
Splash · Welcome · Home · World map · Survivor (solo/group) · Name entry · Lessons · Story (crash-intro) · Mastery · before/after pairs for all — see `after/` in this folder.

### 3.4 Android compatibility
`export_presets.cfg`: `screen/orientation="landscape"`, immersive, all sizes; `project.godot`: `canvas_items` + `expand`, GL Compatibility. Safe-area wiring documented. **No physical device validation yet — pending for the client to test on real hardware.**

---

## 4. Files created and modified

**Created**
- `scripts/ui/game_kit.gd`, `tools/ui2d_art_gen.py`, `tools/hero_art_gen.py`, `tools/survivor_art_gen.py`
- `assets/art/ui2d/` — painted backdrop, plates, buttons, 13 disc icons
- `assets/art/characters/rig/hero/` — 12 rig parts (backpack…compass)
- `assets/art/characters/rig/survivor/` — 8× portrait + 8× full-body + `survivors.json`
- `scripts/characters/explorer_rig.gd` — Skeleton2D hero rig + animations
- `tools/_rig_preview.gd/tscn`, `tools/_rig_probe.gd/tscn` — dev harnesses
- `FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/` — audits, this report, before/after captures, `survivors.json` manifest

**Modified**
- `scripts/screens/splash_screen.gd`, `welcome_screen.gd`, `home_screen.gd`, `lessons_screen.gd`, `mastery_screen.gd`, `survivor_screen.gd`, `story_intro_screen.gd`, `story_screen.gd`, `name_screen.gd`, `world_map_illustrated.gd`, `ui/crash_story_modal.gd`
- `tools/shot_runner.gd`, `tools/qa_fresh_flow.gd` (harness now follows the intended Splash → Welcome → Home → SOLO → Selection → Name → Crash Story → Lessons → Map sequence; stale crash-site expectations corrected)
- `tools/world_map_reference_ui.py` — plaque wordmark fix (FIGULEXORA, compass as the O)
- `assets/art/world_map/ui/logo_plaque.png`, world-map capture (`FIGULEXORA_PLANNING/…/VISUAL_UPGRADE/WORLD_MAP_RECONSTRUCTION/after/…`) — refreshed with 2D rig

---

## 5. Acceptance vs the directive (this pass only)

| ID | Status | Evidence |
|---|---|---|
| U1 no website look | **PARTIAL** | entry screens, map, selection restyled; the rest pending |
| U2 consistent 2D art direction | **YES** on restyled screens | painted rig/art used everywhere the player sees a character |
| U3 illustrated characters | **PASS (painted storybook)** | rig is original, identity-correct, not "ugly primitives" |
| U4 buttons game-style | **PARTIAL** | entry screens migrated; remaining screens pending |
| U5 interaction states | **PASS on migrated screens** | plates + pressed art + squash; selected/completed reserved |
| U6 panels consistent | **PARTIAL** | parchment/wood kits used consistently on migrated screens |
| U7 icon system | **YES on migrated screens** | painted disc set + existing painted map icons |
| U8 Intro | **PASS** | after/01_splash_after |
| U9 Welcome | **PASS** | after/02, 03_welcome_after_* |
| U10 Home | **PASS** | after/04, 05_home_after_* |
| U11 world map composition | **PASS** | after/06_world_map_after |
| U12 character selection | **PASS** | after/07a/07b_survivor_* |
| U13 mission selection | ⬜ PENDING | Phase D |
| U14 quiz / gameplay | ⬜ PENDING | Phase E |
| U15 settings | ⬜ PENDING | Phase D |
| U16 pause menu | ⬜ PENDING (does not exist) | Phase E |
| U17 results / rewards | ⬜ PENDING | Phase E |
| U18 typography | **PARTIAL** | Baloo2/Nunito everywhere on migrated screens |
| U19 Android touch UX | **PASS on migrated screens** | safe-margin wiring, ≥88 px targets |
| U20 no regressions | **PASS** | all suites green incl. 78/78 fresh flow |
| U21 save data | **PASS** | production save untouched; QA profile isolated |
| U22 Android performance | **PASS** | 60 FPS @1080p, 161 draw calls, ~36 MB textures |

---

## 6. Known limitations / open items

1. **Not premium-realistic illustration.** The directive asked for "premium realistic 2D illustrated" characters. The painted rig is a clean, consistent storybook style — original art, no third-party IP, no licensing surprises — but it is not a painter-copy of the client reference. To close that gap completely, a commissioned illustrated rig or an open-licensed painted pack would be needed; the pipeline (rig + painter) is ready for that swap.
2. **The 8 characters were intentionally value-blocked by a parametric painter.** Differentiation is via skin tone, hair silhouette and shirt colour. It is not "premium facial likeness". A hand-illustrated cast would replace `tools/survivor_art_gen.py`'s output.
3. **Client-referenced hero identity is preserved** (straw hat, safari shirt, blue backpack, compass, green shorts) — matching the reference explicitly.
4. **No in-game animation driver for separate arms beyond idle/wave/celebrate/point/think.** A listening/talking/walking state is missing (talking exists via `set_talking`); Seasons add as needed.
5. **Physical Android validation untested** — no device in hand; notch/cutout/back gesture/thermal unverified.
6. **FBX rigs still exist on disk** (`assets/characters/3d/`) with unresolved provenance/licence (see `OPEN_SOURCE_ASSET_LICENSE_REGISTER.md`); active scenes instantiate nothing, but the rollback scripts still load them. **They must be removed or licensed before any store build.**
7. **Partial migration only.** Remaining screens: settings, badges, bag, progress, how-to, learn/explore/simulate/play, session_hub/end, mastery HUD proper, finale, mission_map — all still legacy styling; the lessons SVG backdrop and SVG map art remain in use where convenient.
8. **group/solo selection + name entry logic unchanged** (contract-compatible) — names selected survive reload.
9. **Group recovery** — flow unchanged: group selection preserved, all eight survivors selectable.

---

## 7. Next phases (unchanged plan, gated per phase)
**D** — selection/settings chain (badges, bag, progress, settings reskin, name plaque).
**E** — gameplay screens (quiz, learn, explore, simulate, results, mastery), pause menu (new), rewards.
**F** — polish + final acceptance across all screens.

---

## 8. Addendum — Illustrated cast replacement (19 November 2026, second pass over Report #2)

The earlier generated hero (flat-painted rig) was rejected as a primitive segmented puppet and has been **completely replaced** by full-body illustrated characters (384×512 PNG) downloaded under CC0 from FreeGameSprites (anime full-body pack). Each screen now shows a detailed illustrated human character (proper proportions, hands, faces, clothing, lighting, shaders), not a jointed puppet.

### What now happens everywhere the player sees a character
| Surface | Character |
|---|---|
| Splash (M1) | aivan — illustrated adventurer |
| Welcome (M2) | aivan — illustrated adventurer, waving |
| Home (M3) | aivan — illustrated adventurer |
| World Map (M4) | aivan — illustrated adventurer, full-body beside the adventure bar |
| Survivor Selection (M5) | 8 illustrated cast portraits on parchment plates (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie) |
| Name entry | aivan (or chosen survivor) — illustrated |
| Lessons | aivan (or chosen survivor) |
| Story / Crash modal | aivan (or chosen survivor) |
| Mastery | aivan (or chosen survivor) |
| Finale | all 8 illustrated portraits |

### Blink behaviour
Each character has a generated eyelid overlay (`<id>_blink.png`), shown for 0.09 s every 2.4–5.8 s, reading as a closed-eye blink (validated on-screen).

### Idle & greeting
An `IllustratedHost` node (shared, in `scripts/characters/illustrated_host.gd`) adds a subtle sine breathing sway every 1.9 s and a `play_wave()` greeting sweep (splash/welcome/hero), `play_point()` for story pointing, `play_react_good()` / `play_react_bad()` for gameplay feedback, `play_think()` for Reflection.

### Licensing
See `ASSET_INVENTORY_AND_LICENSES.md` section F. All illustrated cast assets are CC0 1.0, with LICENSE/README/manifest retained in `assets/art/characters/rig/illustrated/`.

### Acceptance criteria (this pass)
| ID | Status | Evidence |
|---|---|---|
| C1 old primitive explorer completely replaced | **PASS** | no production screen references `explorer_rig.gd` (archived to `UI_UX_TRANSFORMATION/archived_primitive_rig/`) |
| C2 professional 2D illustrated human characters | **PASS** (CC0 illustrated) | after/splash_lessons_map |
| C3 natural proportions | **PASS** | after/survivor cards / preview |
| C4 detailed facial artwork | **PASS** | after |
| C5 clothing/accessories | **PASS** | after |
| C6 professional animation | **PARTIAL** — blinking + breathing + wave done; walking/run not present (no rigged sprite pack exists under CC0) |
| C7 all character choices upgraded | **PASS** | after/survivor_solo/group, after/name |
| C8 consistent art direction | **PASS** — all 8 from the same CC0 anime full-body set |
| C9-C13 screen-specific upgrades | **PASS** | after/ |
| C14 selection logic preserved | **PASS** — SurvivorGrid / SurvivorCard_\<id\> contracts intact, 78/78 qa_fresh_flow |
| C15 flow preserved | **PASS** — all suites green |
| C16 licences verified | **PASS** — see addendum F |
| C17 Android perf | **PASS** — 60 FPS @1080p windowed probe |

## 10. Addendum � 19 November 2026 (client-directed full replacement)

**The anime full-body set (section 8 / addendum F) has been completely removed.** Client feedback rejected it as low quality and demanded professional original adventurers with global propagation.

### What ships now
- **Original FIGULEXORA adventurer cast** � eight consistent, non-anime, flat storybook illustrated full-body characters, authored in-repo (`tools/adventurer_art_gen.py` ? `assets/art/characters/adventurers/*.svg` ? `assets/art/characters/rig/illustrated/<id>_full.png` + blink overlays, 1120�2000, transparent). Unique silhouettes: build, hairstyle, outfit, pose, gear (Adrian cuirass+headband+machete; Ruby braid+quiver+bow; Kai storm-blue cloak+binoculars; Aivan stocky+goggles+wrench; Dimple violet robe+glasses+tome; Flor apron+staff; Kate cape+spyglass+whistle; Marie teal coat+scroll case+map). Accent colors match `data/characters.json`.
- **One manager for everything:** `PlayerCharacter` autoload (`scripts/services/player_character.gd`). Persistence in `SaveService.survivor()` (default aivan), content from `GameData.character()`. Screens never hardcode art.
  - `save_service.set_survivor()` persists a pick immediately (wired into survivor-card taps).
  - Home hero, world-map shore figure (visible now, bottom-left above the journey bar), welcome hero (landscape), survivor preview + 8 cards, name-entry card, play HUD avatar (crop tuned so eyes sit at the circle's optical center), finale portraits, lessons/story/crash hosts (shared `illustrated_host`) all resolve through it.
- **Licensing:** zero third-party character art. The FreeGameSprites pack files were deleted; `assets/art/characters/rig/illustrated/README.md` documents provenance. See `ASSET_INVENTORY_AND_LICENSES.md` addendum G.

### Verification (this pass, 19 Nov 2026)
| Suite | Result |
|---|---|
| QA fresh GUI flow (windowed) | **78/78 PASS** |
| Illustrated world-map contracts | **58/58 PASS** |
| Flow | **34/34 PASS** |
| Nav flow | **49/49 PASS** |
| Nav stabilization | **120/120 PASS** |
| World-map perf probe | **137 fps avg @1920�1080**, 130 fps @1600�900, 0 failures |
| `--import` | clean |
| After-captures refreshed | welcome, home (new+mid), world map, survivor solo/group, name, lessons, story intro, crash story, finale, splash |
| Production save | untouched (QA profile only) |

### Still honestly not done
- Physical Android device check � environment has none; windowed/headless probes only.
- No walk/run cycles; the cast is illustrated stills with blink + breathing idle + wave, matching the game's interactive (non-side-scroller) presentation.
- 3D rollback screens (`world_map_screen.gd`, `world_map_2d_screen.gd`) and FBX files are un-routed legacy code; must be removed or licence-gated before store release.
- **Visual quality bar**: the cast is honest flat storybook illustration, consistent and fully original, but not painted hand-drawn concept art; a commissioned polish pass would raise it further.
## 9. Remaining gaps (honest)
- **No walking/running/sword-attack frames.** The cast is illustrated stills (blink + breathing idle + wave), matching a screen-side interactive presentation; walk cycles would be a separate commissioned/extracted set.
- **Not hand-painted concept art.** The original cast is flat storybook vector illustration — consistent and professional in-place, but a commissioned polish pass (client-side or marketplace art direction) would elevate it further. (See §10 addendum.)
- **Windowed probes only** — still no physical Android device verification.
- **No pause menu** still — noted from previous reports.
- **Map host composition** — the illustrated player stands at bottom-left of the world map clearing; the crash-site pin and sign were repositioned to avoid overlap; final placement may be tuned in Phase C.

## 11. Addendum — 19 November 2026 (Crash Site: cinematic story + first mini-lesson)

Client-directed redesign of the Crash Site from a static text panel / modal into the game's official story introduction and FIRST mini-lesson. Not a quiz, not a game, no scoring. See `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/CRASH_SITE_CINEMATIC_REDESIGN_REPORT.md` for the full report.

- **Crash Site scene rebuilt** (`scenes/story/story_intro.tscn`): cinematic twilight crash-site backdrop (project-authored `assets/art/backgrounds/bg_crash_site.svg` — half-buried expedition aircraft, cracked canopy, scattered cargo, mist, sun, fireflies), full-body selected adventurer in the clearing, letterbox story dialogue (10 pages: narrator + survivor-attributed character lines, prev/next, CONTINUE STORY, BACK TO MAP), then an integrated **SIMILE** mini-lesson (definition, purpose, 3 characteristics, 4 worked examples with explanations, explorer's-field-notes recap), then the completion message + gold **CONTINUE ADVENTURE** → designated next location (map navigation preserved).
- **One manager everywhere**: the crash-site hero, caption and speaker attribution all read `PlayerCharacter.id()`; `SaveService.crash_story_seen` set only on completion; BACK TO MAP leaves it false.
- **Retired**: modal crash overlay is unreferenced by production (legacy rollback screens only).
- **Tests updated to the new UX** (no assertions weakened): flow 35/35, nav 47/47, nav-stabilization 119/119, QA GUI flow 78/78, worldmap contracts 58/58, M1 70/70, perf ~137 fps.
- **Captures refreshed**: after/10_story_intro_after.png (story), after/10b_crash_site_examples_after.png (lesson), after/10c_crash_site_ending_after.png (completion).

## 12. Addendum — 19 November 2026 (CRITICAL: crash site bypassed the story — fixed)

Client-recorded build skipped the crash-site story at the map marker and opened the Jungle Mission straight away (legacy `crash_story_seen` gate — set at name entry — was the bypass).

### What changed
- The Crash Site completion flag is now `SaveService.crash_site_seen()` (schema 4). Legacy `crash_story_seen` no longer unlocks the Jungle Mission.
- Map CRASH SITE marker: seen → Jungle Mission (unchanged fast path); unseen → `story_intro.tscn` (CHAPTER 1).
- Jungle Mission (SIMILE marker) is **locked** until the crash site completes (new lock message; downstream missions chain off it as before).
- v4 save migration grandfathers players with gameplay progress (no re-gate); first-time/legacy-bystander saves get CHAPTER 1 once.
- Name-entry plane-crash bridge removed; new-player path runs through the Home hub (locked design) → intro lessons → map → Crash Site.

### Verified GUI flow (actual scene navigation, windowed)
splash → welcome → home → SOLO → survivor → name → Home → CONTINUE ADVENTURE → lessons 6 stages → **world map (SIMILE locked, crash open)** → **tap CRASH SITE → story → mini-lesson → Completion → CONTINUE ADVENTURE → Jungle Mission** — asserted in QA GUI flow **84/84**. Captures in `after/06b…13d`. Suites: flow 35/35, nav 47/47, stab 119/119, worldmap 61/61, M1 70/70. Production save untouched.

Report: `FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/CRASH_SITE_CINEMATIC_REDESIGN_REPORT.md` (Addendum).

## 13. Addendum — 19 November 2026 (Crash Site as "Chapter 1" storybook)

Client directive: the Crash Site must be the official **opening chapter** — a cinematic storybook learning experience, never a playable game. (Builds on §12's navigation fix.)

- Larger art: new bespoke storm backdrop (`assets/art/backgrounds/bg_story_storm.svg`, Laver-free project-authored SVG) joins the crash-site matte; backdrop swaps per story beat (cover/storm → crash scene).
- New "CHAPTER ONE — THE PLANE CRASH" cover page opens the story; 11 story pages total with per-page fade-in transitions; page art backgrounds; a glowing "THE LANGUAGE GUIDE — WORDS THAT OPEN EVERY DOOR" story illustration overlays the wreck on the guide discovery beat; character gesture beats throughout.
- Completion screen: "CHAPTER 1 · COMPLETE" chip + the client's wording + a single CONTINUE ADVENTURE CTA → Jungle Mission (actual next playable destination).
- Zero gameplay mechanics at the crash site: read-only PREVIOUS/NEXT page navigation, no timers/lives/scoring/quiz — verified in code and QA (84/84).
- Suites green: QA GUI 84/84, flow 35/35, worldmap 61/61, nav 47/47, stab 119/119, M1 70/70, --import clean; new captures 15a/15b/15c + refreshed crash shots; production save untouched.

## 14. Addendum — 19 November 2026 (CRITICAL #2: Crash Site bypassed CHAPTER 1 on the client build)

The §12 fix worked for fresh saves but auto-granted `crash_site_seen` to saves with gameplay progress; the client save reproduced the "SIMILE game opens" symptom exactly.

- v4 grandfathering removed; new v5 migration revokes it (`crash_site_migrated_v5` / `revoked_grandfathered`).
- Marker routing unchanged (one handler): crash marker → CHAPTER 1 until `crash_site_seen`; then Jungle Mission.
- Jungle Mission keeps earned access (`cleared("simile") > 0`) so returning players lose nothing.
- Verified against the client save via read-only diagnostic: crash_site_seen resolves false; progress (30/30 simile, 1475 pts) preserved.
- Suites: QA GUI 84/84, flow 35/35, nav 47/47, stab **124/124**, worldmap 61/61, M1 70/70, import clean; production save untouched.
- Evidence: after/06b (locked map) … 13a-13d capture set; `FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/qa_fresh_flow_crash_v5.log`.

## 15. Addendum — 19 November 2026 (Crash Site marker = CHAPTER 1 emblem)

Open storybook pin replaces the red alert badge (pin_crash.png, regenerated by tools/world_map_ui_gen.py); plate now reads CHAPTER 1 / THE PLANE CRASH. Verified by map captures + worldmap suite (61/61).

## 16. Addendum — 20 November 2026 (METAPHOR MISSION: illustrated parchment fantasy map)

Client-directed redesign of the METAPHOR (RIVER HUNT) Mission into the supplied colourful fantasy-adventure reference — a parchment-era map of a winding river, high fantasy terrain and ruins that carries the ten metaphor levels. The level contract, unlocking, scoring, saves and navigation are untouched; presentation only.

### Art (original, project-authored — no third-party assets)
- `assets/art/backgrounds/bg_map_metaphor_storybook.svg` — 1920×1080 parchment fantasy map composed along the winding river: amber paper grain, distant mountains, misty clouds, broken stone arch ruins, round crystal-cave entrances with glassy ice screens, a patrol line of small squats, schools of fish sweeping the river, compass rose at the upper right, trees and blossoms on the riverbanks, the river meandering through the center of the map, river stones and a small coral reef cluster.

The river meanders through the middle of the map, carrying ten levels. Level nodes sit **on the river** (pixel-verified 10/10 in the fresh capture), and a final "PROCEED TO PERSONIFICATION" sign marks the river's end after Level 10.

### Screen (`scripts/screens/mission_map_screen.gd`)
- Carved-wood title board "METAPHOR MISSION" + "METAPHOR · Tagbina River", START sign at the river mouth (upper left), PROCEED TO PERSONIFICATION sign at the river's end (lower right).
- Ten storybook medallion nodes on the winding river path (same `Node1…Node10` contract): cleared = green medallion + gold star, current = gold medallion + pulsing glow, locked = pale parchment + lock (still tappable for the existing guidance toast).
- Band tabs + band-info ribbon + dark-wood footer preserved; river storybook maps reuse the storybook marker faces for consistency.

### Evidence (`after/`)
| Capture | State shown |
|---|---|
| `16_river_map_fresh_1920x1080.png` | Fresh save: Level 1 current/glowing, 2–10 locked, START + PROCEED TO PERSONIFICATION |
| `16_river_map_mid_1920x1080.png` | 4 cleared (stars), Level 5 current/glowing, 6–10 locked |
| `16_river_map_done_1920x1080.png` | 10 / 10 cleared with stars, Band 2 unlocked |
| `16_river_map_fresh_1600x900.png` | Responsive, markers on the river, no clipped UI |
| `16_river_map_fresh_1280x720.png` | Smallest supported capture, signs intact |

### Verification
- `tools/probe_maps.gd` — **2 / 2**: metaphor map has ten storybook nodes + START + PROCEED TO PERSONIFICATION; repair map unchanged.
- `tools/m3_test.gd` — **189 / 189**: generic river-map structure unaffected (ten nodes, bands, hub navigation for all figures).
- `flow_test` **35 / 35**, `world_map_illustrated_test` **61 / 61**, `nav_flow_test` **47 / 47**, `nav_stabilization_test` **124 / 124**, `qa_fresh_flow` **84 / 84**, `milestone1_runtime_verify` **70 / 70**, `--import` clean.
- Limitation: evidence is an ordered screenshot set; physical Android validation pending.
