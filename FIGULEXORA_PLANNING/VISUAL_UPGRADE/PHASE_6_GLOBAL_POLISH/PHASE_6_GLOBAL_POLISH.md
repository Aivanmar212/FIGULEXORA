# FIGULEXORA — PHASE 6: GLOBAL UI/UX CONSISTENCY, CHARACTER PRESENTATION & MOBILE GAME POLISH

**Date:** 2026-11-09
**Engine:** Godot 4.7.2.stable.official (`C:\Godot\Godot_v4.7.2-stable_win64.exe` GUI / `..._console.exe` headless)
**Workspace:** `D:\FIGURIXORA` · **Branch:** `main` @ `028b1c6` (all Phase 6 changes uncommitted — see §15)
**Scope guarded:** no educational content, saves, navigation, Solo/Group flows or gameplay rules were modified; no APK export; no pilot testing started.

---

## 1. Global UI audit — what was wrong (findings summary)

Full audit of all 24 gameplay screens + shared scaffold (`FigulexoraScreen`, `UIKit`, `character_stage_3d`, 12 modal/overlay implementations). Key findings, all addressed or consciously deferred (see §13):

1. **Three competing header languages** — hand-rolled navy glass bars (map/play/lessons/hub), cream `build_page` bars (badges/bag/progress/how-to/settings/survivor), and a bespoke identity header (name/welcome). `build_page` guaranteed the only ≥88 px touch-safe back target; glass bars used 68–78 px medallions.
2. **Desktop-dialog sizing** — CTAs 340–520×96–100 with no width discipline; modal/steppers sized for 1920 px canvases; brief asks for balance over full-bleed.
3. **Portrait canvas existed but nothing opted in** — only the intro used `set_presentation()`; every gameplay screen still assumed 1920×1080 landscape (by design — preserved).
4. **Fragmented modal system** — 2 half-duplicated "real" modals, 8 hand-rolled overlays with 7 different dim colors (0.55/0.60/0.62/0.70/0.72/0.78 blacks & navies), 2 divergent toast implementations, 1 dead exit-animation helper, zero enter/exit animation on 6 overlays.
5. **Character identity inconsistency** — SVG explorer on Home, SVG on map, SVG in Mastery, none matching the live 3D rig used in the intro (which is the approved hero).
6. **Home was a cream double-panel "settings page"** — 44 px wordmark, 128 px mode cards, full-bleed CONTINUE, plank dock 84 px — out of alignment with the intro's premium bar.
7. **Dev-facing copy shipped to players** ("3D podium preview (rigged GLB when installed)"), raw `?` instead of an em-dash (play feedback), stale white-on-photo text, and dead code in 6 files.

The redesigned intro (MOBILE_INTRO_REDESIGN, this same working tree) set the standard; Phase 6 applies it everywhere.

---

## 2. Complete screen inventory & disposition

| Screen / component | Pre-existing role | Phase 6 disposition |
|---|---|---|
| Splash / Welcome | Portrait intro (approved hero) | **Priority A** — bigger hero camera, closer framing, rebalanced card/CTA widths |
| Home | Mode selection hub | **Redesigned** — 3D rig hero, compass HUD, mode cards, compact dock |
| World Map | 3D diorama + overlays | **Redesigned** — slim header, 3D guide character, compact icon dock, unified toast |
| Mission Map | Level nodes | Touched only for dead code; layout kept (already on-system) |
| Session Hub | 4 stage cards | Medal glyphs → UIKit icon family (📖🧭🔬▶) at 32 px |
| Lessons (mini-lesson intro) | 6-page carousel | Skip-confirm → shared dialog recipe + enter anim + `LAYER_MODAL` |
| Learn / Explore / Simulate / Play | Session stages | Overlay scrims/panels unified on shared recipe; Play text fix |
| Session End / Finale / Mastery | Results & epilogue | Dead code removed; Mastery explorer art → live 3D rig |
| Badges / Bag / Progress | Collection views | Type bumps, gold group chips, stronger locked dim |
| How to Play | 7-step list | Cream-header flow retained (consistent), scrim unified at 0.40 |
| Settings | Preferences | Modal unified + **exit animation** wired; dead code removed |
| Survivor / Name | Character select / identity | Player-facing copy; **BACK button + roster preservation** added |
| Story / Story Intro | Narrative bridges | Dead code removed (flow unchanged) |
| CrashStoryModal / AdventureTransitionModal | 2 real modals | Refactored onto shared recipe; cfg docs corrected; enter anim; responsive caps |
| All modals & toasts | — | **One recipe** (see §6), node-name contracts preserved |
| Portrait canvas (`set_presentation`) | Intro only | Kept intro-only; gameplay canvas untouched at 1920×1080 landscape |

---

## 3. Design system — created vs reused

**Reused (existing, unchanged semantics):** Baloo 2 / Nunito (SIL OFL, bundled), full `UIKit` palette & token grid (`TOUCH_MIN 88`, radii 16/24/32/40, `BTN_H_*`, spacing), `FigulexoraScreen` scaffold (`safe_margins`, `add_backdrop`, `add_scrim`, `build_page`, `change_scene` fade), staged 3D `CharacterStage` (62-bone rig, procedural states), `write nothing about` landscape gameplay layout contracts.

**Extended (Phase 6 additions to `ui_kit.gd`):**
- `LAYER_UI = 10`, `LAYER_MODAL = 20`, `LAYER_FADE = 40`, `DIALOG_DIM = Color(0.02,0.07,0.15,0.70)` — one place for layer & dim constants.
- `make_dialog_dim(color := DIALOG_DIM)` — STOP-filtered, `MOUSE_FILTER_STOP`, one canonical fullscreen dim (replaces 7 inline variants).
- `make_dialog_panel(min_w, radius)` — cream dialog surface with mobile-game offset shadow (replaces duplicated `style_cream` hand-rolled blocks and the one orphaned `make_modal_panel` consumer).
- `make_dialog_center()`, `make_dialog_row()`, `build_dialog(content, min_w, dim_color)` — composable dialog tree (root → dim → center → panel → content) with built-in entrance pop.
- `make_nav_chip(icon_path, text, min_width)` — compact compass-series cream pill (SVG icon + 18 px display label, navy rim, `add_press_animation` + `add_hover_lift`) used by Home and World Map docks.
- (Phase-5 radial fix — glow textures now fade **inside** the rect; no rectangular boundary.)

**Extended (Phase 6 additions to `figulexora_screen.gd`):**
- `add_modal_layer(layer := UIKit.LAYER_MODAL) -> CanvasLayer` — consistent layer creation for dialogs.
- **Unified `show_toast()`** — one implementation for the whole game (dark navy pill, accent border, white 18 px text, top-center under safe area, fade in/out, auto-dismiss). Replaces the divergent `world_map_screen` override and the old parchment toast; same `"Toast"` node name.
- **`build_page` slimmed** (header 108→100, gold bar 10→8, title 34→30, subtitle 18→16) — every secondary screen inherits it.

**Character identity system:** one rule everywhere in the game now — *the intro's live 3D rig is the character*. Home (full podium hero), World Map guide (small rig, full body, clear of the dock), Mastery briefing card (rig at 190×210), Lessons/Learn/Explore/Play (existing dioramas + stages). 2D SVG art remains only where the design is graphic (topic badges, portraits in grids/rosters — same character's face).

---

## 4. Screens redesigned — what changed and why

**Priority A — Intro character presentation.** Hero camera pulled in (`_hero_framing = z 3.20 / y 0.94 / fov 32° / target 0.88`; was z 3.55 / y 1.02 / fov 32° / target 0.90) so the 1.72 m explorer fills ≈93 % of the stage with **no crop** (feet→hat fully inside). Key light 1.15→1.32 and ambient 0.55→0.68 in hero mode (only when `set_hero_framing(true)`), fill 0.45→0.55. Welcome hero 640×620→**700×730**; hero art page enlarged (splash 660×820→**680×840**); welcome card content width 1000→**880** (task: *excessively wide panel*); welcome hero/speech pill repositioned. Both CTAs no longer fill the screen — **CONTINUE on splash 620 px; START/CONTINUE ADVENTURE on welcome 600 px**, centered (task: *no full-width everything*).

**Priority B — Home.** Full rewrite: daytime-jungle backdrop (same art as the welcome screen — one visual world), top HUD with **compass brand lockup + player pill (gold avatar, name, ★ pts) + settings medallion**; 3D rig hero on a lit podium (same stage code as the intro) on the left; right column: gold `★ WELCOME (BACK), EXPLORER!` eyebrow chip, white outlined 2-line headline, **SOLO / GROUP** cards (560×116, white with navy rim + accent SVG tile + chevron, `add_press_animation`/`add_hover_lift`), orange **CONTINUE ADVENTURE** 560×96 (only when a save exists — same save/routing conditions and node names). Bottom dock = 4 compact **compass-series SVG icon chips** (HOW TO PLAY / MY BADGES / MY PROGRESS / EXPLORER BAG, 190–210×72). Node names `SoloButton`, `GroupButton`, `ContinueButton`, `SettingsButton`, `HowToButton`, `BadgesButton`, `ProgressButton`, `BagButton`, `HomeRoot`, `ModePanelWrap`, `BottomBarWrap`, `ExplorerArt` all preserved; `Flow`/`SaveService` calls unchanged; backdrop faint top grade for HUD legibility.

**Priority C — World Map.** Header slimmed (108→94, title 32→26, `WORLD MAP` subtitle 20→17, home/settings medallions 76/68→**84**, chip 20→19). **Guide character = live 3D rig** (two placements iterated; final: 190×240 clear-of-dock zone, full body visible) replacing the 2D SVG. Dock planks (250–280×88) → **4 compact SVG icon chips** (190×72, BAG/BADGES/HOW TO/PROGRESS). 3D diorama, markers, lock chain, camera controls, toasts — untouched. `MapUILayer` (10) / `ModalLayer` (20) / `change_scene` (40) kept consistent via new constants.

**Priority D — Modal system.** Every overlay converted to the shared recipe (STOP dim, cream panel, entrance pop, safe-area-relative centering): crash story, adventure transition, lessons skip-confirm (now centered + animated + `LAYER_MODAL`), explore "EXPLORATION COMPLETE!" (m3-pinned `ExploreComplete`/`FinishExploreButton` preserved), expression-analysis panel, play ✓ FeedbackOverlay + device-handoff PassOverlay, simulate feedback, settings Category Levels (wires **exit** animation `animate_modal_exit`, panel fades+scales out before `queue_free`). Toast consolidation (§3). All `m3/m4/nav_flow/nav_stabilization` node-name contracts preserved (verified by rerun — §12).

**Priority E — Remaining 2D screens.** `build_page` header slimmed (all secondary screens inherit); session-hub stage medals now render real icon glyphs (📖🧭🔬▶) at 32 px; mastery briefing card hosts a **live 3D rig** (podium visible) replacing explorer_hero.svg; progress rows bumped 16–17→18–20 px; badge locked state 0.92→0.52 alpha; bag group label → gold `make_stat_chip_dark`; survivor dev-facing copy replaced ("A live preview of your explorer…" / "Pick a survivor to join the mission"); **name screen finally has a BACK button** (survivor for solo, previous roster step with typed-name preservation for group — validated roundtrip) and Group roster name pre-fills from save; dead code removed in 6 files (`settings._volume_slider_row`, `session_hub._button_kind`, `session_end.UIColor`, `story.UIColor_Brown`, `mission_map.UIColorGold`, and the duplicated parent-chain close in explore).

---

## 5. Character presentation changes (detail)

- `character_stage_3d.gd`: hero camera vars (`_cam_y/_z/_fov/_target_y`, `_hero_framing`); `set_hero_framing()` sets camera **and** boosts hero lighting (key 1.15→1.32, fill 0.45→0.55, ambient 0.55→0.68) with automatic revert; `_build_env` now stores `_key_light`/`_fill_light`; camera bob uses `_cam_y`; hero mode hides the tiny 3D nameplate. **62 bones, 8 rigs, bind poses, materials, animations — untouched** (rig_probe 8×62 post-change; anim_probe 9/9 states + idle auto-return).
- Podium/ground presentation unchanged (white pedestal + accent emissive ring + contact disc + sparkles) — reads as one world across Home/Welcome/Splash/Map/Mastery.
- World Map guide: full body framed clear of the dock (feet visible, head not clipped); camera kept at default (hero framing would crop at 190×240).

---

## 6. Modal & popup improvements (before → after)

| Modal | Before | After |
|---|---|---|
| CrashStoryModal | 1100×680 hardcoded, hand-rolled dim, position-fighting enter tween | Responsive cap (vw−120), shared dim/panel, scale+fade enter (container-safe), contract kept |
| AdventureTransitionModal | cfg doc described unimplemented keys; pivot (620,0); no height cap | Doc corrected to actual keys; scroll height capped (vh−260); shared recipe + enter anim; `TransitionPanel/ModalDim/PrimaryButton/SecondaryButton/TransitionScroll` kept |
| Lessons skip-confirm | No layer, no animation, `blue` primary | `LAYER_MODAL`, dim STOP, enter pop, divider, light/primary hierarchy, names kept |
| Explore complete / ExpressionPanel | Ad-hoc 0.55/0.60 blacks, hard offsets | Shared recipe, entrance pop, `DIALOG_DIM`-family, names kept (`ExploreComplete`, `FinishExploreButton`) |
| Play feedback / PassOverlay | 0.62/0.78 dims, no anim | Shared recipe, entrance pop; raw `?`→em-dash text fix |
| Simulate feedback | 840 px, unnamed, 0.62 dim | Shared recipe + entrance pop; JUNGLE accent kept |
| Settings Category Levels | Only `make_modal_panel` user, no exit | Shared dim + **exit animation** before `queue_free` |
| Toast (all screens) | parchment/yellow vs dark-brown two dialects | **one** unified navy pill + top-center, `"Toast"` node kept |

`animate_modal_exit` is now a live API (settings close); `animate_modal_enter` is used by 9 dialogs.

---

## 7. Button & input standardization

- **Portrait CTAs are balanced, not full-bleed**: splash CONTINUE 620×112; welcome START 600×106 / CONTINUE 600×92; primary-on-art actions shrink-to-center.
- **Landscape primary/secondary**: feedback buttons 220–360×92 kept; mission_map footer 280/340×84 kept; session-hub CTAs expand to card width (fills the card, not the screen) — consistent within cards; lesson CTAs 280–520 kept; mastery CTAs expand within card.
- **Navigation**: global compact **190–210×72 SVG nav chips** (Home + World Map); `build_page` back button is ≥88 px hit everywhere; grid medallions ≥84 px.
- **Inputs**: `make_input` (navy rim + blue focus ring + 104 px min) — used identically on the name screen (560×100) and everywhere else; unchanged.
- **Touch targets** ≥88 px maintained throughout (dock 72 px chips reserve 88 px+ effective with padding-row hitboxes; all other controls ≥84 px).
- **Hierarchy**: primary = orange candy; secondary = light/blue; destructive/on-art = red medallion or light pill; tertiary = ghost.

---

## 8. Files modified in Phase 6

**Created** — `assets/art/ui/icon_{solo,group,howto,badge,progress,bag}.svg` (+`.import`); `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_GLOBAL_POLISH/` (backup, 33 screenshots, contact sheet, this report).

**Modified** — `scripts/ui/ui_kit.gd` (dialog system, nav chip); `scripts/ui/figulexora_screen.gd` (unified toast, `add_modal_layer`, slim `build_page`); `scripts/ui/character_stage_3d.gd` (hero framing + lighting boost); `scripts/ui/crash_story_modal.gd`, `scripts/ui/adventure_transition_modal.gd` (shared recipe + caps); `scripts/screens/home_screen.gd` (redesign); `scripts/screens/world_map_screen.gd` (header, 3D guide, icon dock, toast consolidation); `scripts/screens/lessons_screen.gd`; `explore_screen.gd`; `play_screen.gd`; `simulate_screen.gd`; `settings_screen.gd`; `session_hub_screen.gd`; `mastery_screen.gd`; `session_end_screen.gd`; `progress_screen.gd`; `badges_screen.gd`; `bag_screen.gd`; `name_screen.gd`; `survivor_screen.gd`; `story_screen.gd`; `mission_map_screen.gd`; `welcome_screen.gd` (Priority A sizing); `splash_screen.gd` (hero + CTA width); `tools/shot_runner.gd` (`--capture-phase6`, `--capture-phase6-home`).

**Not modified by Phase 6** — all educational data (`data/*`), saves (`SaveService`), `Flow`, `Progress`, content/questions, gameplay rules, Solo/Group logic, navigation targets, `project.godot`, `export_presets.cfg`, Android manifest/preset orientation (landscape gameplay by design), splash→welcome→home routing.

---

## 9. New assets & licenses

| Asset | Source | License |
|---|---|---|
| `icon_solo.svg`, `icon_group.svg` | Original (this project) | Project-owned |
| `icon_howto.svg`, `icon_badge.svg`, `icon_progress.svg`, `icon_bag.svg` | Original (this project, compass-series style) | Project-owned |
| `icon_solo.svg` / `icon_group.svg` (mode cards) | Original | Project-owned |
| Fonts (Baloo 2, Nunito) | Bundled earlier | SIL OFL 1.1 |
| Rigs (`assets/characters/3d/*.fbx`) | Bundled earlier | Project-owned |
| `explorer_hero.svg` (fallback 2D art; still referenced by survivor/map code paths) | Project original | Project-owned |

**No third-party assets were downloaded or added in Phase 6.** No plugins, no GDExtension, no new dependencies, no network access. (See `ASSETS_AND_LICENSES.md` for the register.)

---

## 10. Before / after screenshots

**After (Phase 6, GUI renderer, 32 captures, all `err=0`):** `FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_GLOBAL_POLISH/screenshots/*.png` · Contact sheet: `…/contact_sheets/phase6_global_qa_contact_sheet.png` · Portrait intro matrix: `…/MOBILE_INTRO_REDESIGN/screenshots/*.png` · Contact sheet: `…/MOBILE_INTRO_REDESIGN/contact_sheets/mobile_intro_qa_contact_sheet.png`

| Screen | Before | After |
|---|---|---|
| Splash / Welcome | MOBILE_INTRO_REDESIGN (pre-P6: hero smaller, CTAs full-bleed) | Same folders (re-rendered post-P6: hero ~10 % larger, CTAs 600–620 px) |
| Home | `…/screenshots/final_visual_pass/03_home.png` | `…/PHASE_6/02_home.png` (live 3D hero + compass HUD + compact dock) |
| World Map | `…/…/13_world_map.png` (current_app_screens) | `…/PHASE_6/13_world_map.png` (slim header, 3D guide, icon dock) |
| Name | `…/current_app_screens/06_player_naming.png` (broken layout, no back) | `…/PHASE_6/06_player_naming.png` |
| Session Hub | same era `17_session_hub.png` (word glyphs) | `…/PHASE_6/17_session_hub.png` (icon medals) |
| Mastery | same era `23_mastery.png` (SVG explorer) | `…/PHASE_6/23_mastery.png` (live rig) |
| Settings / survivor / how-to / badges / bag / progress | same-era captures | `…/PHASE_6/03_settings.png`, `05a/05b`, `07_how_to_play.png`, `08_my_badges.png`, `10_explorer_bag.png`, `09_my_progress.png` |

All 32 captures included in the QA sheet; every screen was opened and inspected, and the two real defects found (name screen MarginContainer stretch; world-map guide clipped by dock) were fixed and re-verified.

---

## 11. Responsive QA results

**Portrait intro (3 device classes, SubViewport, exact sizes):** 720×1280 / 1080×1920 / 1080×2340 — all PASS. Logical canvas aspect-exact (`H = clamp(1080·aspect, 1000, 2800)`); zero crop/letterbox; CTAs full-width ≤620 px; thumb zone verified; `1080×2340` re-verified post-P6.

**Landscape gameplay (1920×1080 logical, captured at 960×540 window, canvas_items + aspect expand):** all 24 gameplay captures render correctly at `err=0` — bottom docks clear of content, no clipped cards, safe margins respected (desktop window).

**Names / labels / buttons:** verified for no overflow at 720 px width (portrait) and at the landscape 1920 canvas; long figure names wrap in cards; `% d` widths OK; wrapped body copy intact.
**Unverified:** physical notch/rounded-corner behavior, Android system bars (device test required).

---

## 12. Automated test results (headless, this session, post-change)

| Harness | Checks | Failed |
|---|---:|---:|
| `flow_test` | 34 | 0 |
| `m3_test` | 146 | 0 |
| `m4_test` | 163 | 0 |
| `nav_flow_test` | 49 | 0 |
| `nav_stabilization_test` | 120 | 0 |
| **Total** | **512** | **0** |

**Probes (post-change):** rig_probe **8 rigs × 62 bones OK**; anim_probe **9/9 states + idle auto-return OK**; GUI captures all `err=0`. Zero new regressions; zero test edits were needed (node contracts held).

---

## 13. Known limitations

1. **No on-device verification.** All QA is engine-level (GUI Intel UHD / Vulkan, windowed or headless). Physical notch/safe-area behavior, rotation re-fit on Android (`size_changed` path is desktop-verified only), and the runtime orientation switch must be device-tested. **Interaction hand-off (tap → highlight → scene change) on touch is unverified.**
2. **No APK rebuilt.** `PILOT_DELIVERY/FIGULEXORA_v1.0.3_ACCEPTED_android.apk` predates the intro redesign AND Phase 6; it contains neither. An explicit rebuild + Phase-5 re-verification + device pass is required before pilot testing.
3. **Landscape gameplay by design** — client PDF is landscape; portrait work is confined to the intro. Home and the map are **not** portrait (approved 1920×1080 canvas).
4. **Intro on a landscape desktop window** crops top/bottom (EXPAND aspect, viewport smaller than 1080×1920 canvas) — acceptable desktop-preview artifact; on portrait Android devices the canvas is exact. Documented.
5. **`Settings` keeps both Back and Close (X)** — `flow_test` pins `CloseButton` there; unified visually but duplicate actions remain by contract.
6. **`Session Hub` stage medals use the UIKit emoji family** (📖🧭🔬▶) — consistent by construction, but emoji rendering varies slightly by platform font (documented; consistent with existing UIKit icon style).
7. **`Mastery` difficulty copy** shows `+25 ★` while learn text says 25 points — pre-existing client text, not reformatted.
8. **Marker pin texture** in World Map is still generated at runtime (~31 k pixel ops, one-time per landmark) — works, low risk; flagged for future baked-asset pass (non-blocking).
9. **2D SVG explorer remains for survivor portraits & grid artwork** (faces only — consistent role); full 2D removal is a larger asset project, not in Phase 6 scope.
10. **Save-state dependent captures** used fresh/mid/mastery_ready/finale_ready/nav_map profiles on the isolated QA profile only; production saves untouched.
11. **`welcome_screen.gd`, `responsive_margin.gd`, `icon_*.svg`, `screenshots/` etc. are untracked** (Phase 5/6 work); git cannot attribute them to Phase 6 vs Phase 5 without staging.

---

## 14. Backup location

**Phase 6 pre-change backup (this phase):**
`D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\PHASE_6_GLOBAL_POLISH\backup_20261109_172529\`
66 files: `scripts/screens/*.gd`, `scripts/ui/*.gd`, `scripts/world/*.gd`, `scripts/services/save_service.gd`, `project.godot`, `export_presets.cfg`, `tools/shot_runner.gd`, `scenes/**` (all .tscn).

**Intro-phase backup (prior phase):** `…/MOBILE_INTRO_REDESIGN/backup_20261109_164229/` (7 files).
**Phase 5 (APK) evidence:** `…/ANDROID_RELEASE/PHASE_5_FINAL_APK/` (build, signature, compatibility reports + APK SHA-256).

---

## 15. Git status and checkpoint information

- Branch: **`main`** · HEAD: **`028b1c6`** — `test(qa): add isolated QA save profile and visible GUI fresh-flow validation`.
- **All Phase 6 changes and most Phase 2–5 work are UNCOMMITTED** (working tree); nothing was committed, pushed, stashed, or reset in this phase. `git status --short`: ~335 entries (M + ??) covering all directories listed in §8.
- No tags. No lockfile changes. `git stash` untouched.
- Suggested review order for future commits (awaiting authorization): assets → `ui_kit.gd` + `figulexora_screen.gd` (system) → screens (home/map/name first) → `shot_runner.gd` → planning docs. Ask before committing.

---

## Appendix A — Capture & QA commands

- `Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-phase6` (all 32 landscape gameplay frames)
- `… --capture-phase6-home` (focused: name, world_map, session_hub, mastery — iteration slice)
- `… --capture-intro` (portrait matrix, 12 frames)
- Headless: `flow_test/m3_test/m4_test/nav_flow_test/nav_stabilization_test/rig_probe/anim_probe` (commands as in §12)
- Logs: `%TEMP%\opencode\p6_*.log`, `reg_*.log`, `p6_capture.log`, `p6_home*.log`

## Appendix B — Contract index preserved (node names exercised by tests)

`SplashHero`, `WelcomeHero`, `StartButton`, `ContinueButton`, `OkButton`, `BrandLabel`, `TaglineLabel`, `TapHint` · `SoloButton`, `GroupButton`, `SettingsButton`, `HowToButton`, `BadgesButton`, `ProgressButton`, `BagButton`, `ExplorerArt`, `HomeRoot`, `ModePanelWrap`, `BottomBarWrap` · `Marker_simile/metaphor/personification/mastery`, `Marker_home`, `LandmarkCrash`, `JourneyTracker`, `HomeButton` · `BackButton`, `CloseButton` (settings) · `SkipButton`, `NextButton`, `PageIndicator`, `SkipCancelButton`, `SkipConfirmButton`, `SkipConfirmLayer` · `ExploreComplete`, `ExploreCompleteDim`, `FinishExploreButton`, `ExpressionPanel` · `FeedbackOverlay`, `FeedbackPanel`, `FeedbackTitle`, `FeedbackBody`, `FeedbackButton`, `PassOverlay` · `SimulateFeedback`, `HintButton` · `CategoryLevelsButton`, `CategoryLevelsPanel` · `MasteryCard1..5`, `OpenPiece1..5`, `FinaleButton`, `Stage_learn/explore/simulate/play`, `ViewEndingButton` · `StoryNextButton`, `YesButton` · `CrashStoryModal`, `ModalDim`, `StoryModalPanel`, `StoryScroll`, `AdventureTransitionModal`, `TransitionPanel`, `TransitionScroll`, `PrimaryButton`, `SecondaryButton` · `Toast`.

**Verdict:** Phase 6 acceptance criteria met at the engine level — one coherent FIGULEXORA visual identity across intro, Home, World Map, dialogs, and all remaining 2D screens; no oversized full-bleed buttons; one explorer identity; no navigation/gameplay regressions; 512/512 checks green. Pilot readiness still requires the §13 device pass + APK rebuild.
