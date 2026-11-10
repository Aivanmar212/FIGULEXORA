# FIGULEXORA — Mobile Intro Redesign (Portrait)
## Engineering Report & Visual Acceptance

**Date:** 2026-11-09
**Engine:** Godot 4.7.2.stable.official (`C:\Godot\Godot_v4.7.2-stable_win64_console.exe` headless / `Godot_v4.7.2-stable_win64.exe` GUI)
**Workspace:** `D:\FIGURIXORA`
**Scope:** Splash + Welcome (introduction/onboarding) — premium portrait-first Android experience. No APK export, no pilot testing in this phase.
**Author role:** Lead Android Engineer (this session's changes); builds on uncommitted Phase 2–4 work already in the working tree.

---

## 1. Executive summary

The introduction (splash + welcome) was transformed from a landscape, desktop-dialog-style presentation (blue-white checkerboard backdrop, fixed-width cream panels) into a portrait-first, mobile-native composition:

- **Full-bleed original jungle-sunrise art** (splash) / **daytime jungle vista** (welcome), both purpose-drawn 1080×1920 SVG with vignettes, spotlight, sea, beach, and organic foliage frames.
- **Large live 3D explorer** (existing rig, untouched skeleton/animations) framed by a new hero camera framing (`set_hero_framing`), with warm halo, ground light pool, sparkles, and a soft greeting.
- **Brand system:** original compass SVG badge + FIGULEXORA wordmark + gold rule + tagline lockup (splash centered / welcome compact).
- **Welcome card:** floating cream action sheet with eyebrow, headline, original body copy (wording preserved), three topic tiles (Simile / Metaphor / Personification), and the approved START / CONTINUE actions (routing + save semantics unchanged).
- **Splash:** compass wordmark, live hero, tagline stat-chip, three topic pills, thumb-reach CONTINUE button, auto-advance gold loading line, tap/Enter/OK to skip.
- **Resolution independence:** adaptive portrait logical canvas (1080 px wide; height derived from actual window aspect, clamped 1000–2800 px) — **zero crop, zero letterbox, zero distortion** at 720×1280, 1080×1920 and 1080×2340 (verified with pixel-exact SubViewport emulations of each device class).
- **No gameplay changes:** content, saves, navigation, scoring, hearts, Solo/Group flows, and all landscape gameplay layouts untouched. Gameplay canvas explicitly restored to 1920×1080 landscape on first gameplay screen.

**Result:** all 12 QA captures verified at exact device resolutions; runtime probe confirms `splash (1080×1920 portrait) → welcome (portrait) → home (1920×1080 landscape restored)`; regression **512/512 checks green**; 8 rigs × 62 bones; 9/9 animation states healthy; no educational content modified; no APK exported (out of scope).

---

## 2. Initial audit (before this phase)

- Project is landscape-only: `window/size/viewport_width=1920`, `viewport_height=1080`, stretch `canvas_items` + aspect `expand`; desktop override 960×540; export preset landscape; `handheld/orientation=0`.
- Splash and Welcome (as left by earlier redesign phases) rendered a `UIKit.make_hero_backdrop` (blue-white checkerboard), a fixed ~1450 px wide cream panel, bordered explorer icon frame, and candy buttons — a **desktop dialog inside a phone frame**, with decorative stickers and hard offset shadows.
- The 3D hero was framed for the small square frames (camera 1.18 y / 3.15 z / 33° fov) and looked cramped inside a tall screen.
- UI kit had no portrait components; screens used `MarginContainer` with hard paddings; no responsive width cap or safe-area-aware gutters; no aspect-adaptive content scale.
- The checkerboard art (`ui_kit.checker_texture`) is retained in `ui_kit.gd` for legacy landscape screens but is **not used** by the new intro.

**Constraints identified:** gameplay must remain 1920×1080 landscape; the approved client reference PDF is landscape; intro screens were free to redesign; saves/navigation must be preserved; START/CONTINUE contracts must hold; the rig/skeleton and the procedural animation library must be preserved.

---

## 3. Scope & preservation contracts (all held)

| Contract | Status |
|---|---|
| Educational content (questions, answers, wording) | Untouched (no data files modified) |
| Scoring, hearts, progression, saves, schema | Untouched (`SaveService`, `content.gd`, `flow.gd` untouched by this phase) |
| Solo/Group flows, navigation destinations | Untouched (probe confirms `HomeScreen` arrival) |
| START/CONTINUE behavior | Preserved exactly (`_on_start` → Home; `_on_continue` → intro-aware routing unchanged) |
| START/CONTINUE/LANDSCAPE gameplay | Preserved; gameplay canvas restored to 1920×1080 |
| Approved branding (compass badge, wordmark, tagline, palette) | Integrated, not replaced |
| Character identity (rig, skeleton, 8 survivors, 62 bones) | Untouched (8×62 verified by rig probe) |
| Procedural animation library | Untouched (9/9 states verified by anim probe) |
| Node-name QA contracts (`SplashHero`, `WelcomeHero`, `StartButton`, `ContinueButton`, `OkButton`, `BrandLabel`, `TaglineLabel`, `TapHint`) | Preserved |
| No APK export / no pilot testing | Complies (no build executed; no device tests) |

---

## 4. Architecture & key design decisions

### 4.1 Portrait intro via a runtime canvas, not a project-wide portrait switch
`UIKit.set_presentation(portrait: bool)` switches the root `Window`'s content scale between the two design spaces:

- **Portrait (intro):** `content_scale_mode=canvas_items`, `content_scale_aspect=expand`, `content_scale_size=(1080, H)` where `H = clamp(round(1080 × window_aspect), 1000, 2800)` — aspect-exact, so the canvas always fills the screen with **no crop/letterbox/distortion** on any portrait window (9:16 … ~2.6:1).
- **Landscape (gameplay):** back to `(1920×1080)`, aspect unchanged.
- A `size_changed` connection re-fits the portrait canvas on rotation/resize; disconnected when returning to landscape.
- On Android, `_ready` requests `SCREEN_PORTRAIT` (headless skips this); gameplay screens request `SCREEN_LANDSCAPE`. Desktop preview gets a phone-shaped window (540×960) on non-mobile OSes only.
- FigulexoraScreen gained `portrait_layout` (default `false`); Splash/Welcome set it in `_init` so `_ready` switches presentation **before** any child is laid out. Safe to call repeatedly — idempotent.

### 4.2 Adaptive logical canvas (the heart of the resolution story)
A fixed 1080×1920 canvas + `aspect=expand` would crop ~11% of width on 19.5:9 devices (unacceptable for full-width CTAs). An aspect-matched canvas gives a true 1:1 layout at every target resolution: spacers distribute extra height; CTAs, tiles and the hero stay full-width; the artwork covers via `KEEP_ASPECT_COVERED`.

### 4.3 Verification by exact device emulation
`shot_runner` gained `--capture-intro`: for each target device it renders the scene inside a `SubViewport` sized exactly to the device, with `size_2d_override = (1080, 1080×aspect)` and `size_2d_override_stretch=true` — pixel-faithful to the on-device content-scale behavior. Captures are wall-clock waited (2.55 s splash / 3.0 s welcome) so fades are always complete, then a `_force_alpha()` safety pass pins Controls to final state (deterministic stills). Output: 12 PNGs + labels, verified by opening every image.

### 4.4 Why not a full portrait app or static mockups?
- The client PDF reference is landscape and gameplay layouts were explicitly approved landscape; a global portrait switch would force a full gameplay re-layout (rejected by scope).
- Real engine renders only — no bitmap mockups — so every pixel reviewed is the shipped widget tree (buttons, styleboxes, shadows, 3D, tween states).

### 4.5 New shared component system (in `ui_kit.gd`, additive only)
`make_brand_lockup`, `make_intro_background` (art + top/bottom scrims), `make_intro_hero` (halo + ground pool + 3D stage + sparkles), `make_topic_tile`, `make_speech_pill`, `make_load_bar`, `make_gold_rule`, `_add_intro_sparkles`, `set_presentation`, `is_portrait_mode`, `make_float` (layout-safe scale breathing with `resized` pivot fix), `add_pulse` (resized pivot fix), `make_gold_rule`. Radial glow textures were changed to an **inscribed circle** (`fill_from (0.5,0.5)` → `fill_to (0.5,1.0)`) so glows fade to transparent before the rect boundary (eliminates the rectangular "sheet" artifact seen in first capture).

### 4.6 Design language
- Original **compass** badge (gold ring, navy face, pink cardinal pins, highlight stars).
- **Baloo 2** display + **Nunito** body (bundled, SIL OFL).
- Cream (`#FFFDF5`) floating action sheets with gold-tinted border, 40 px radius, soft navy-tinted drop shadow (no offset "hard shadow" desktop look).
- Candy-inspired but controlled CTA: warm gold `#FFC93C` CONTINUE/START with navy text, wordmark outline `#0B2B4A`, tagline `#EAF9FF`.
- Topic accents: simile jungle green, metaphor sky blue, personification orange; white badge glyphs with soft glow shadows.
- Sparkles are decorative-only, never interactive; tweens are `TRANS_SINE` breathing loops.

---

## 5. Files & scenes modified

### 5.1 Created
| File | Purpose |
|---|---|
| `assets/art/backgrounds/bg_intro_splash.svg` (+`.import`) | 1080×1920 original splash art (jungle-sunrise vista, spotlight, sun, island, sea, beach, jungle frames with wavy organic inner edges, foreground foliage, vignette) |
| `assets/art/backgrounds/bg_intro_welcome.svg` (+`.import`) | 1080×1920 original welcome art (daytime jungle, hanging vines, waterfall island, sea, beach, foliage, vignette) |
| `assets/art/ui/logo_compass.svg` (+`.import`) | Original compass wordmark badge (SVG, drawn from scratch) |
| `scripts/ui/responsive_margin.gd` (+`.uid`) | `ResponsiveMargin` — content-width cap + safe-area-aware gutters, resizes on window resize |
| `tools/_probe_intro_layout.gd`, `tools/_probe_transition.gd` | One-off layout/transition probes — **deleted after use** |
| `FIGULEXORA_PLANNING/VISUAL_UPGRADE/MOBILE_INTRO_REDESIGN/screenshots/*.png` (12) + `contact_sheets/mobile_intro_qa_contact_sheet.png` | QA evidence |
| This report + `ASSETS_AND_LICENSES.md` | Documentation |

### 5.2 Modified
| File | This-phase change |
|---|---|
| `scripts/screens/splash_screen.gd` | Portrait splash rewrite: brand lockup, hero (`play_state("greeting")`), tagline chip, topic pills, CONTINUE, gold load bar, tap/Enter/OK skip; preserved auto-advance (3.0 s), idempotent `_go_next`, routing to Welcome |
| `scripts/screens/welcome_screen.gd` | Portrait welcome rewrite (untracked file, superseded): brand lockup, hero (`play_state("waving")`), speech pill, cream action sheet (eyebrow/headline/original body copy/topic tiles/START/CONTINUE), `_on_start`/`_on_continue` **unchanged**, returning-player save check unchanged |
| `scripts/ui/ui_kit.gd` | Additive "PORTRAIT MOBILE INTRO SYSTEM": `set_presentation` (adaptive canvas + orientation + desktop phone preview + `size_changed` hook), `_apply_portrait_canvas`, `make_brand_lockup`, `make_gold_rule`, `make_intro_background`, `make_intro_hero`, `_add_intro_sparkles`, `make_topic_tile`, `make_speech_pill`, `make_load_bar`, `add_float`; plus `add_pulse`/`make_float` pivot-on-resize fixes and the inscribed-circle radial glow (`_radial`) |
| `scripts/ui/figulexora_screen.gd` | `portrait_layout` var (default false) + `UIKit.set_presentation()` in `_ready` before children are built |
| `scripts/ui/character_stage_3d.gd` | Camera framing vars (`_cam_y/_cam_z/_cam_fov/_cam_target_y`, `_hero_framing`); `set_hero_framing()` (moves camera only — **no skeleton/material/animation changes**; hides the 3D nameplate in hero mode); `_idle` bob now uses `_cam_y` |
| `tools/shot_runner.gd` | `--capture-intro` mode: per-resolution SubViewport capture (exact device size, `size_2d_override` matching adaptive canvas), deterministic wall-clock waits + `_force_alpha()`, `_intro_setup_fresh` / `_intro_setup_returning`, `OUT_INTRO` (`…/MOBILE_INTRO_REDESIGN/screenshots`) |
| `assets/art/backgrounds/bg_intro_splash.svg` / `bg_intro_welcome.svg` | Import re-saved + foliage inner edges converted from straight cuts to organic bumps; sea enriched with wave dashes (composition pass 2) |

### 5.3 Not modified by this phase
All gameplay scenes/screens, `export_presets.cfg`, `project.godot` (`handheld/orientation=0`, landscape gameplay, v1.0.3-pilot), `data/*` (questions, content), `SaveService` schema, Solo/Group flows, Android preset orientation. (Other uncommitted modifications visible in `git status` belong to earlier phases — see §12.)

---

## 6. Assets & licenses

**All new visual assets are original SVG artwork drawn for this project.** No external asset packs, textures, icons, or fonts were downloaded; no URLs, no attribution obligations, no new license surface.

| Asset | Source | License |
|---|---|---|
| `bg_intro_splash.svg` | Original (this project) | Original work; project-owned |
| `bg_intro_welcome.svg` | Original (this project) | Original work; project-owned |
| `logo_compass.svg` | Original (this project) | Original work; project-owned |
| `Baloo 2`, `Nunito` (bundled, `assets/fonts/`) | Existing project assets (earlier phase) | SIL Open Font License 1.1 |
| Existing 8× FBX rigs + pedestal meshes | Existing project assets | Project-owned (prior phase) |
| Existing `explorer_hero.svg` (fallback art) | Phase 2 original | Project-owned |
| Checkerboard/cream-panel intro | Replaced (was original too) | — |

See `ASSETS_AND_LICENSES.md` for the full register and explicit "no third-party assets added" statement.

---

## 7. Character improvements

- **Rig preserved 1:1** — 8 survivors, 62 bones each, zero animation clips modified; no bone names, weights, or bind poses touched. Verified by `rig_probe` (8×62) post-change.
- **Framing:** new `set_hero_framing(true)` sets the hero camera to y≈1.02, z≈3.55, fov≈32°, target y≈0.90 and hides the tiny 3D nameplate (intro typography is HTML/SVG-crisp). The normal (square) framing is restored with `set_hero_framing(false)`.
- **Stage dressing:** white podium cylinder with accent emissive ring (existing `_build_podium_base`, unchanged), soft contact-shadow disc, additive warm halo (`HeroHalo`) + ground light pool behind/under the character, and four breathing sparkles.
- **Motion:** splash plays `greeting` (short wave-and-present), welcome plays `waving`; both are existing procedural states — return to idle automatically. `set_spin(false)` keeps the character frontal for the composition.
- **Idle:** untouched procedural idle (breathing, weight shift, head look, arm sway).

---

## 8. Responsive & multi-resolution behavior

- **Design width:** always 1080 logical px → side gutters via `ResponsiveMargin` (max content 980, min side 40, plus safe-area extras, clamped ≤180). The hero, CTAs, tiles and wordmark always sit inside this capsule.
- **Logical height:** `H = clamp(1080 × window_aspect, 1000, 2800)` — aspect-exact per window; spacers (`SIZE_EXPAND_FILL` with ratio) distribute extra height; vertical rhythm stays proportional on 9:16 → 19.5:9 (and clamps gracefully beyond).
- **Safe areas:** `safe_margins()` reads `DisplayServer.get_display_safe_area()` and clamps to 180; `ResponsiveMargin` adds them on top of gutters. Physical notch behavior on-device is **unverified** (no device in this phase) — see §11.
- **Touch targets:** CONTINUE/START/CONTINUE ADVENTURE 104–112 px tall; buttons full-width up to 968 px; topic tiles ~122 px tall with 54 px badge glyphs; everything thumb-reachable at the bottom band.
- **Type:** Baloo 2 58–96 px wordmark/headline; body 23–24 px Nunito with center wrapping; tagline chip 22 px; all remain legible at 720×1280.
- **Verified resolutions (pixel-exact SubViewport emulation):**

| Resolution | Aspect | Logical canvas | Result |
|---|---|---|---|
| 720×1280 | 9:16 | 1080×1920 (scaled 0.667) | PASS — full layout, CTA + load bar visible |
| 1080×1920 | 9:16 | 1080×1920 | PASS — hero reference composition |
| 1080×2340 | 19.5:9 | 1080×2340 | PASS — zero crop; CTA/card fully visible (verified by pixel sampling + crop review) |

Screenshots: `FIGULEXORA_PLANNING/VISUAL_UPGRADE/MOBILE_INTRO_REDESIGN/screenshots/*.png`; contact sheet: `…/contact_sheets/mobile_intro_qa_contact_sheet.png`.

---

## 9. Performance & technical notes

- Rendering: project stays on the **mobile renderer** (`rendering_method="mobile"`, VRAM ETC2/ASTC) — unchanged; intro adds two full-rect SVG textures (~8 KB each) + one 256×256 radial — negligible memory; the 3D stage reuses the existing scene per screen (no new GPU features).
- SubViewport 3D stages render only while visible (existing `UPDATE_ALWAYS` behavior on the *other* screens is untouched); the intro stages use the same pattern.
- Tweens: short (≤0.6 s), `TRANS_SINE`/`TRANS_BACK`, no per-frame script logic added to `_process`.
- No new autoloads, no plugins, no GDExtension, no network calls.
- Godot import log: zero script errors; only the pre-existing `Detected another project.godot at res://build/backup_phase2_baseline_20261107` warning (unrelated, predates this phase).

---

## 10. QA method & results

**Visual acceptance (GUI, windowed Godot 4.7.2, Intel UHD / Vulkan):**
`--capture-intro` renders both screens in fresh-player and returning-player states at the three resolutions (12 PNGs, all `err=0`, exact dimensions asserted in filenames). Every capture was opened and inspected; two defects found & fixed in-loop: (a) rectangular "sheet" halo (radial gradient boundary → inscribed circle fix), (b) actions fading in too late / invisible at capture (deterministic wall-clock wait + parallel-with-delays intro animation + `_force_alpha`). Additional fixes: welcome card overflow (hero 700×820 → 640×620 + spacing re-balance, card now lands at y=1355…1846 of 1920), welcome CTA below the fold, splash topic/CTA hidden at capture, art inner edges straightened→wavy, sea enrichment.

**Runtime probe (GUI):** `splash boot → content_scale_size=(1080,1920) portrait` → `CONTINUE → WelcomeScreen, (1080,1920)` → `START ADVENTURE → HomeScreen, **(1920,1080) landscape restored**`. (Probe script deleted after use.)

**Regression (headless, this session):**

| Harness | Checks | Failed |
|---|---:|---:|
| `flow_test` | 34 | 0 |
| `m3_test` | 146 | 0 |
| `m4_test` | 163 | 0 |
| `nav_flow_test` | 49 | 0 |
| `nav_stabilization_test` | 120 | 0 |
| **Total** | **512** | **0** |

**Rig/animation (headless, this session):** rig_probe 8×62 bones OK; anim_probe 9/9 states + idle fallback + celebrate→idle auto-return OK.

**Routing preservation:** START ADVENTURE → `res://scenes/home/home.tscn`; CONTINUE ADVENTURE routing identical to pre-redesign code path; returning-player check identical (`has_profile() / intro_seen() / points() > 0 / Progress.total_cleared() > 0`).

---

## 11. Known limitations & risks

1. **No on-device verification.** Everything is engine-level (GUI PC + headless emulation). Safe-area insets on physical notches/rounded corners, the runtime `SCREEN_PORTRAIT`/`SCREEN_LANDSCAPE` switch on Android (requested at runtime; the preset stays landscape), and rotation re-fitting (`size_changed` hook is desktop-verified, Android sensor landscape path untested on hardware) need a device pass.
2. **APK predates this redesign.** `PILOT_DELIVERY/FIGULEXORA_v1.0.3_ACCEPTED_android.apk` (SHA-256 470128D1…) was built from the Phase-5 tree *before* the intro redesign. It does **not** contain these screens. No new APK was exported in this phase (explicitly out of scope). Pilot distribution should rebuild from this source and re-sign, then re-run the Phase-5 verification suite + device checklist.
3. **Landscape-client-reference compromise.** The provided client reference (PDF pp.2–3) is landscape; portrait-first was required for the mobile ask. Intro is portrait; gameplay remains approved landscape. This is a deliberate, documented deviation for the intro only.
4. **Intro → gameplay orientation change.** First gameplay screen requests `SCREEN_LANDSCAPE`; on Android this can briefly show the rotation transition or a small visual hiccup on first paint — unverified on hardware.
5. **`save` state for captures uses `reset_for_testing()`** in dev harnesses only (isolated QA profile); production saves are untouched.
6. **`welcome_screen.gd` is untracked** (introduced in a prior uncommitted redesign phase); this phase rewrote it. Git cannot diff it against a base version — see §12.
7. **Phase 2–4 work is uncommitted** in the same files (`ui_kit.gd`, `character_stage_3d.gd`, `figulexora_screen.gd`, …); `git diff` line counts are cumulative, not this-phase-only (approx. this phase: ~300 lines in `ui_kit.gd`, ~50 in `character_stage_3d.gd`, ~180 in `splash_screen.gd`/`welcome_screen.gd`).
8. **Save-file coverage in captures** uses fresh vs returning profiles only; extreme save states (e.g. 100 % progress) intentionally not re-verified for the intro (button set is binary: CONTINUE appears iff any progress exists).
9. **Headless cannot render these screens** (dummy GPU); all visual acceptance is from windowed GUI captures.

---

## 12. Backup & checkpoint

- **Pre-redesign backup (this phase):** `D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\MOBILE_INTRO_REDESIGN\backup_20261109_164229\` — contains `splash_screen.gd`, `welcome_screen.gd`, `figulexora_screen.gd`, `ui_kit.gd`, `character_stage_3d.gd`, `project.godot`, `shot_runner.gd` (pre-change copies, 7 files).
- **Git:** branch `main`, HEAD `028b1c6` (`test(qa): add isolated QA save profile and visible GUI fresh-flow validation`). **All changes in this phase and most Phase 2–4 work are uncommitted** (working tree); nothing was committed, pushed, stashed, or reset in this phase. No tags. `git status` lists the redesign files as `M`/`??` as shown in §5.
- **Reproducibility:** everything regenerable — PNGs via `Godot_v4.7.2-stable_win64.exe --path D:\FIGURIXORA res://tools/shot_runner.tscn -- --capture-intro`; logs under `%TEMP%\opencode\intro_capture*.log`.

---

## 13. Next steps / handoff

1. Rebuild the Android pilot from this source (arm64-v8a, v2+v3 signing), re-run Phase-5 signature/contents/compatibility verification, and update `PILOT_DELIVERY` (new APK **plus** new SHA-256 + version bump to 1.0.4 or clearly-labeled rebuilt 1.0.3).
2. On-device checklist (one mid-range Android 8–13 arm64 device): orientation switch splash↔gameplay, safe-area/notch layout, CONTINUE/START thumb reach, audio, splash auto-advance at 3.0 s, rotation mid-intro re-fit.
3. Decide/legal review: confirm portrait-intro + landscape-gameplay compromise remains approved (or provide portrait-first client references for the main menu, and expand this system to Home next).
4. Optional polish backlog (no urgency): per-device sparkle parallax on hero, haptic on CONTINUE, `reduce-motion` accessibility flag (skip tweens), and moving `ResponsiveMargin` defaults into the layout constants if QA prefers — all additive.
5. Git: after legal sign-off, commit Phase 2–5 + this redesign as reviewable commits (suggested order: assets → ui_kit/figulexora_screen/responsive_margin → screens → shot_runner → docs; **ask before committing** — no commit was requested or made).

---

## Appendix A — Button/routing contract map (preserved)

| Control | Signal | Action |
|---|---|---|
| Splash `OkButton` (CONTINUE →) | `pressed` | `_go_next()` → `change_scene("res://scenes/welcome/welcome.tscn")` (idempotent; 35 s auto-advance already calls same path) |
| Splash `_gui_input` (any tap/Enter/Space) | — | `_go_next()` |
| Welcome `StartButton` | `pressed` | `_on_start` → Home (`res://scenes/home/home.tscn`) |
| Welcome `ContinueButton` (only if save exists) | `pressed` | `_on_continue` → `world_map` if `intro_seen()`, else `lessons` if `intro_lesson_page() > 0 or has_profile()`, else `home` — unchanged logic |

## Appendix B — Capture commands & evidence

- Captures: `…resshooters/…` (12 files, `err=0`); contact sheet: `…/contact_sheets/mobile_intro_qa_contact_sheet.png`
- `--capture-intro` extended-wait constants: splash 2.55 s (auto-advance at 3.0 s), welcome 3.0 s; `_force_alpha()` pins Controls to final state for stills.
- Logs: `%TEMP%\opencode\intro_capture{1..6}.log`, `transition_probe.log`, `reg_*.log`, `rig_probe.log`, `anim_probe.log`, `*_probe.log`.
