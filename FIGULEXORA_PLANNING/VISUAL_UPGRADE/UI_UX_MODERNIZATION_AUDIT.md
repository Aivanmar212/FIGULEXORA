# UI_UX_MODERNIZATION_AUDIT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2, `config/name=FIGULEXORA`)  
**Client:** `TAGORA_10_SESSIONS-REVISED.docx` (content/gameplay authority), `Blue Yellow Y2K Project Presentation.pdf` (visual reference)  
**Baseline before this pass:** 512 automated checks passing (QA-isolated). **Baseline preserved: 512/0.**

## 1. Scope and preservation (non-negotiable)
**Preserved (no changes):** educational content/95 questions/correct answers, gameplay rules, solo/group mechanics, session progression/unlock/mission completion conditions, save/resume, story transitions and modal behavior logic (extended, not broken), character identity/player data, client-required adventure sequence. No external APIs. Production saves not modified during tests/captures.

## 2. Current UI architecture (inspected)
- **Base:** `scripts/ui/figulexora_screen.gd` (`class_name FigulexoraScreen`) — full-rect anchoring, `add_backdrop`, `add_scrim`, `safe_margins()` (display safe area, clamped), `change_scene` fade transition, `show_toast`.
- **Design system:** `scripts/ui/ui_kit.gd` (`class_name UIKit`) — Blue/Yellow Y2K + adventure parchment/wood palette, typography (`ThemeBootstrap` Baloo 2 display + Nunito body), StyleBox builders, buttons/chips/cards/panels/progress/medallions/node discs, touch constants (`TOUCH_MIN/TOUCH_COMFORT`).
- **Theme:** `scripts/ui/theme_bootstrap.gd` autoload sets default font/theme and `UIKit.apply_settings()`.
- **Scenes/screens:** 24+ screen scenes under `scenes/` with corresponding `scripts/screens/*.gd` (splash, home, survivor, name, how_to, settings, lessons, story, world_map, mission_map, session_hub, learn, explore, simulate, play, session_end, mastery, finale, badges, bag, progress, etc.) plus shared/story intro/modal components.

## 3. UI/UX issues addressed
| Area | Audit finding | Modernization action |
|---|---|---|
| Visual consistency | Mixed border/shadow treatment; some heavy outlines/panels | Refined `UIKit.style_parchment`, `style_primary`, `make_chip` (softer premium depth, cleaner radii, consistent hierarchy) — **global benefit across all UIKit-using screens**. |
| App introduction | Splash routed directly to home/name; no premium welcome experience | New **Splash** polish (branding, hero, subtle entrance animation, auto-advance + tap/continue, Y2K accents) → **Welcome** screen (`WelcomeScreen`): “Welcome, Explorer!”, FIGULEXORA/tagline, **Start Adventure**, **Continue Adventure** when saved progress exists; returning players not forced through full intro. |
| Mobile/touch foundations | Touch constants existed; not uniformly enforced in every custom control | Preserved/enforced via UIKit tokens and safe margins; documented device validation required. |
| Adventure transitions | Full-screen story bridges could feel abrupt (prior to modal pass) | **Preserved/extended** reusable modal system: `CrashStoryModal` + `AdventureTransitionModal` (dim overlay blocks background, scrollable, Android-safe layout). |
| Screen composition | Some screens desktop/web-like density | Targeted polish on intro/home flow and global UIKit improvements; remaining screens benefit from shared components. Full per-screen bespoke redesign not completed for every gameplay screen in this pass (see limitations). |

## 4. Screen inventory (modernization coverage)

| Screen/area | Status | Notes |
|---|---|---|
| Splash | **Modernized** | New branded animation, hero, Continue/tap/auto-advance → Welcome. |
| Welcome (new) | **Added** | Required intro experience; Continue for saved progress. |
| Home | **Improved** | Benefits from global UIKit; existing SOLO/GROUP/continue/utility structure preserved (node names/contracts intact). |
| Solo/Group selection | **Preserved** | Via Home/Survivor flow; no mechanic change. |
| Character selection (Survivor) | **Design-system benefit** | Uses existing structure; global UIKit polish applies. |
| Player naming | **Design-system benefit** | Preserved flow/contracts. |
| How to Play | **Design-system benefit** | Content preserved (DOCX/PDF-aligned). |
| Settings | **Design-system benefit** | Functionality preserved (local UI states; no external APIs). |
| World Map | **Preserved + modal UX** | Crash-site modal overlay preserved; 3D/UI composition preserved. |
| Adventure/Mission maps | **Design-system benefit** | Progression/routing preserved. |
| Session Hub / LEARN / EXPLORE / SIMULATE / PLAY | **Design-system benefit** | Gameplay/content/timers/scoring preserved. |
| Mission completion / Session End | **Enhanced** | Figure-complete transition modals (genuine completion only) integrated; stats/ending content preserved. |
| Adventure transition modals | **Implemented/modernized** | Reusable, consistent, dim/blocked, scrollable. |
| Mastery | **Preserved** | Mastery completion modal added at genuine completion handoff. |
| Finale | **Preserved** | Existing two-stage completion experience captured as final completion evidence. |
| Explorer Bag / Badges / My Progress | **Design-system benefit** | Data/progression preserved. |

## 5. Android/mobile audit (desktop evidence != device proof)
- **Safe areas:** `FigulexoraScreen.safe_margins()` uses `DisplayServer` safe area; caps extreme values. **Physical notch/cutout/rounded-corner validation required.**
- **Touch targets:** UIKit touch constants exist; buttons generally sized for comfort, but **not every custom gameplay control audited on-device**.
- **Scaling:** Project 1920×1080, `canvas_items`, `stretch/aspect=expand` (landscape). **Portrait reflow not implemented** (major product/design change); client orientation requirement must be confirmed manually.
- **Keyboard overlap, modal scrolling, 3D performance, audio/animation on Android:** **not device-validated** in this pass. GUI captures are desktop renders.
- **Risk:** desktop GUI captures can miss Android input, performance, font rasterization, and safe-area issues.

## 6. Artwork and asset policy
- Reused approved project assets (`assets/art/backgrounds/*`, `assets/art/characters/explorer_hero.svg`, existing UI/data assets). **No arbitrary stock illustrations added.**
- New screens (Welcome) use existing approved hero/background assets.
- Missing PDF-specific illustration variants (if not present as separate assets) remain **manual art integration items**; do not substitute with unrelated stock.

## 7. Recommended next iteration (post-audit)
1. Full bespoke visual pass for gameplay screens (Learn/Explore/Simulate/Play/Mastery) with designer-approved art layouts and on-device QA.
2. Physical Android matrix (small/large phones, tablets if in scope, notches, gestures).
3. Portrait/landscape decision and implementation if required by client.
4. Accessibility: text scaling verification, contrast spot checks on final art backgrounds.
5. Performance profiling on target Android hardware (especially 3D World Map and transitions).