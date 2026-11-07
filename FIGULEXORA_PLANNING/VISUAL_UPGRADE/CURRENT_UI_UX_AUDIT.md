# Current UI/UX Audit (Baseline for Visual Upgrade)

**Baseline:** post-M7 pilot build state on `main` (`fc6a5b7` at start; fix `faf4332` applied) with M5 screenshots in `FIGULEXORA_PLANNING/PHASE3/screenshots/m5/` and M3 screenshots in `screenshots/m3/`. Functional systems verified by automated suites (**M4 155/155, M3 146/146, M2 flow 25/25**).  
**Method:** code/scene audit (`scenes/*`, `scripts/screens/*`, `ui/ui_kit.gd`, `world/diorama.gd`) + comparison against `PDF_VISUAL_REFERENCE_AUDIT.md` / client traceability. *Visual pixel review limited in this environment; screenshot sets and running scenes are the evidence base.*

## Screen-by-screen audit

| Screen | Looks good / reusable | Gaps vs client PDF / quality | Action (preserve functionality) |
|---|---|---|---|
| Splash (`scenes/splash`, `splash_screen.gd`) | Branded backdrop, FIGULEXORA wordmark, OK/TAP affordance, auto/tap advance, transition | Can feel “prototype label” energy; key art/composition less cinematic than p1 | Elevate composition/brand polish, stronger first impression, keep tap/auto flow and scene route |
| Intro/Story/Lessons (`story`, `lessons`) | Story/lesson flow exists; content structure present | Presentation can be more polished/consistent with p4 lesson cards | Apply design system cards/typography/transitions; keep text/flow/routing intact |
| Home (`home_screen.gd`) | Core client composition: logo sign, SOLO/GROUP planks, bottom plank bar (How to Play/Badges/Progress/Bag), gear, exit confirm, CONTINUE resume | Needs higher-end finish (depth, spacing, art integration, button craft) | Modernize buttons/panels/spacing; keep all navigation and save/resume behavior |
| Survivor selection (`survivor_screen.gd`, 8 SVGs) | All **8 survivors** present, solo/group selection, roster flow, data-driven | Cards/portraits read as functional SVG placeholders; selected states can feel cleaner/modern | Polish card layout, selection feedback, typography, portrait framing; **keep 8 identities/names and selection logic** |
| World map (`world_map_screen.gd`) | Interactive markers, lock chain, progress, journey ribbon, nav, real save integration | Map presentation is styled/UI-composited rather than a rich 3D game world; p5 expects a beautiful adventure map | **Highest priority (Phase 4):** build cohesive 3D adventure environment + stateful interactive markers/camera/touch; preserve unlock/progress/routing |
| Mission map (`mission_map_screen.gd`) | 10 numbered nodes/band, dotted paths, 3 bands, locks/current/completed, band tabs, OPEN SESSION HUB, real data | Visuals functional but can better evoke jungle/river/repair themes and PDF mission-map charm | Thematic polish, marker/path/button quality, readability; keep node states, session routing, band logic |
| Session hub (`session_hub_screen.gd`) | LEARN/EXPLORE/SIMULATE/PLAY stages, gating (PLAY after LEARN+EXPLORE), clear status | Can use more premium card hierarchy/feedback | Design-system cards/buttons; preserve gating and routes |
| LEARN / EXPLORE / SIMULATE / PLAY | All modes implemented; `QuestionCard` handles MCQ/typed/typed2/arrange; timers/scoring/retry rules verified (M4) | Question UI prioritizes function; needs cleaner hierarchy/contrast/feedback polish without clutter | Modern question panels, answer controls, timer/feedback states; **do not alter rules, content, or answer checking** |
| Mastery (`mastery_screen.gd`) | 5-piece cockpit flow, 10s/25pts, routing to finale; verified | Presentation can be clearer/more polished vs p6 | Improve cards/progress/readability; keep 5-item logic and completion |
| Session endings / Finale | Ending-once logic, correct routing incl. session 10→finale, 2-stage finale; verified | Text presentation can feel more cinematic/legible | Polish layout/typography/transitions; **preserve exact routing and ending-once/save behavior** |
| Settings (`settings_screen.gd`) | Music/SFX toggles/volume persist, category/rank controls, real values | Layout can align more cleanly to design system (avoid PDF’s conflicting 3-attempt/heart concepts) | Consistent controls/states; keep persistence and applied audio |
| How to Play | 7 steps + tagline, working nav | Journal/panel polish opportunity | Apply parchment/card system; keep steps/content intent |
| My Progress | Real ledgers/bands/answer record/streak summary | Dense; can improve table/card readability and visual hierarchy | Clear data viz/cards; **real data only, unlimited-retry semantics** |
| My Badges / Explorer Bag | Real badge states and derived bag statuses | Grid/cards/status pills can be more premium/consistent | Consistent status pills/cards; keep award/derivation logic |

## Cross-cutting technical notes
- **Strengths to keep:** `Content`/DOCX-derived JSON, `SaveService` v2, `Progress`/`Flow`, `QuestionCard`, `AudioManager`, scene-swap-safe harnesses, all gameplay rules verified by tests.
- **UI foundation:** `ui_kit.gd` + `theme_bootstrap.gd` + `figulexora_screen.gd` (safe margins, transitions, toasts) — extend into a fuller component/theme layer.
- **3D:** `world/diorama.gd` is the current hook for environment composition; 3D scenes exist (e.g., `scenes/world`). Needs mobile-optimized art/lighting/material/camera upgrade without breaking data-driven flow.
- **Assets:** original SVGs/audio/fonts in repo (OFL fonts). New assets must be original or properly licensed and credited.
- **Risk controls:** no gameplay/content/routing/save semantic changes during visual work; run M4/M3/flow after each major batch; never overwrite v1.0.0 APK.

## Implementation order (approved direction)
1. Design system/components (buttons, cards, panels, markers, typography helpers) — shared foundation.
2. **3D adventure map upgrade** (highest priority) — landscape camera/touch, stateful markers tied to real progress.
3. Characters, splash/intro/home polish.
4. Remaining screens (hub/learn/explore/simulate/play/mastery/endings/supporting) with readability-first QA.
5. Performance + visual QA + regression tests + docs/screenshots. New APK only as a **new versioned** file.
