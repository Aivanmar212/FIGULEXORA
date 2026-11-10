# Screen-by-Screen Enhancement Report — Phase 2

**Method:** `screenshots/` (Phase 2, 26 captures) vs. `COMPLETE_REFERENCE_DRIVEN_REDESIGN/screenshots/` (Phase 1). All enhancements additive; node names, routes, content, progression untouched.

## 1. Splash (`01_splash_reference.png`) — ✅

- **Before:** checker 110 px hard, panel 1120 px small, icon 210 px, brand 64 px flat, `OK!` 300×84, faint tagline, no chips.
- **After:** `make_hero_backdrop` (96 px AA checker + sky wash + center glow) → panel 1320 px, softer inner highlight, brand **56 px + shadow + gold rule**, icon **152 px** gold 12 px r44, tagline navy 24 px, **feature chips** (SIMILE/METAPHOR/PERSONIFICATION, stat chips 16 px), **`OK! →` 280×72** sticker-outlined + pulsing, stickers 110/72/64/76 with shadows, panel pop-in (scale 0.95→1.0 back).
- **Fit:** icon 268→216→152 px after overflow fixes (chips added 50 px height); final: all elements visible, checker corners breathe, no clip. First impression now teaches the game (three figures) in the hero itself.

## 2. Welcome (`02_welcome_new.png`, `03_welcome_returning.png`) — ✅

- **Before:** checker + cream, icon 260/340 px, thin divider, 02 fit, 03 clipped `START ADVENTURE` (two 100 px CTAs).
- **After:** hero backdrop; panel 1450 px, icon **188 px** (returning) / 204 px (new — both centered), divider **gold 5 px**, brand 42 px + gold rule, body 20 px, **chips row** on both, `CONTINUE` blue / `START` yellow **68 px + pulse**, stickers 110/72 shadowed.
- **Fit:** spacer removed (was EXPAND VBox spacer), icon 232→188 px, buttons 88→68 px, separations 16→10→8 px. Final: new + returning both fully visible (verified by re-capture; earlier truncation was harness pipe-close, not Godot).

## 3. Home (`04_home.png`) — ✅

- **Before:** raw explorer full-height pixelated; mode cards flat; dock pale.
- **After:** radial glow disc behind explorer (white 42% bloom); mode header 38 px display; **SOLO/GROUP chips** (blue/pink); mode cards unchanged structure (tiles + chevron) but inherit deeper shadows/rims; dock/top inherit cream + sticker buttons. Explorer remains `ExplorerArt` (contract) and float loop retained — no empty pedestal (first attempt double-framed and was removed).
- Character still simple vector (identity locked) but now staged on light, not floating on busy art.

## 4. Solo/Group + Character (`05_survivor_solo.png`, `06_survivor_group.png`) — ✅

- Cream header now has **gold left bar** (all `build_page`). Cards inherit deeper `style_card`; preview white; `START` disabled grey-blue. No per-card rewrite — system lift. Group multi-select blue ring retained.

## 5. Name (`07_name.png`) — ✅

- White card + navy input + yellow `LET'S GO` inherit deeper card/rim/shadow. Scrim 0.62→0.40 brightens art behind card.

## 6. How to Play (`08_how_to.png`) — ✅

- **Tagline dark glass strip → cream hero panel** (wrap 8 px offset, navy 21 px text) — kills the dark-band mismatch flagged in Phase 1 QA. Number bubbles 84 px (was 76) + navy 4 px rim + shadow. Scrim 0.62→0.40.

## 7. Settings (`09_settings.png`) — ✅

- Rows inherit larger medallions (72 px), deeper cards; toggles/sliders/knobs/navy rims (see Design report). Section rules gold/sky/jungle 160×6. No layout change.

## 8. Badges / Progress / Bag (`10_badges.png`, `11_progress.png`, `12_bag.png`) — ✅

- Cream header with gold bar; lists brightened (scrim 0.40); pills/chips deeper; item medals solid + navy + outlined glyphs (where `make_item_card` is used). Empty-space below lists remains (art now visible) — intentional breathing room, not a defect.

## 9. Lessons (`13_lessons.png`) — ✅

- Inherit cream/glass mix + sticker NEXT/START; dots/indicator unchanged in structure, deeper chips.

## 10. World Map (`14_world_map.png`) — ✅

- **Pins:** texture now navy outer rim (72–80 px band) + white halo (64–72) + gloss face (was halo-only); shadows deeper (34%). **Labels:** white plates 3 px navy (was 2 px accent), 20/7 padding, (0,6) shadow. **Journey tracker:** gold bottom edge 6 px. **Dock/top** inherit glass/cream buttons. Hover scale (1.1→1.0) and next-pulse retained; final capture: navy rims clearly read, labels legible at 540 px.

## 11. Mission Map (`15_mission_simile.png`) — ✅

- `make_node_disc` navy rims + outlines + hover/press (was white-halo). Band/footer/dock inherit glass/cream. No node renames.

## 12. Session Hub (`16_session_hub.png`) — ✅

- **Stage medals:** 84 px (was 76), navy 4 px rims, glyph outlined, (0,6) accent shadow. **Titles:** 36 px (was 34), descs 20 px. Pills/chips/onboarding rhythm unchanged. Scrim 0.62→0.52 brightens diorama.

## 13. LEARN (`17_learn.png`) — ✅

- **Lesson canvas gold-rimmed** (was navy-neutral) — reading surface now announces itself. **Rail active:** white + gold 4 px + shadow (was translucent 2 px); inactive translucent; marks brighter. Dots/counter/footer inherit chips/buttons. Body still 60% white on briefing page (expected — content is 2 lines; frame differentiates it).

## 14. EXPLORE (`18_explore.png`), SIMULATE (`19_simulate.png`) — ✅

- Inherit HUD/question/rail lifts; `QuestionCard` MCQ per-choice hovers + MCQ accent cycle; feedback cards inherit modal entrance. No mode-logic edits.

## 15. PLAY (`20_play.png`) — ✅

- **Question panel gold-rimmed** (was neutral) matches Learn. **MCQ:** 108 px, 4 px navy + per-choice accent hover (Sky/Jungle/Pink/Orange/Blue), press + hover lift, (0,6) shadow. **HUD:** deeper glass, solid chips with shadows/label shadows. **Progress fill:** navy-rimmed bar. Side rail retains timer/tips. Capture shows gold card edge + sturdy choices + legible 9 s timer.

## 16. Story modals (`21_crash_modal.png`, `22_after_yes.png`) — ✅

- **Crash:** hero in **gold frame 240 px** (was raw 240 px TextureRect); banner **gold solid + navy 3 px + shadow + `★` + navy text** (was pale `#FFF3D0`/`#8A5A12`); title shadowed; `BACK` white / `YES!` yellow unchanged sizes. Overlay dim retained.

## 17. Session End + Transition (`23_session_end.png`, `24_transition_modal.png`) — ✅

- Transition art `FIGULEXORA` now 24 px navy display (was 22 px blue); panel cream + offset retained. Buttons inherit sticker outlines + pulse where hero.

## 18. Mastery (`25_mastery.png`) — ✅

- **Dual-yellow fixed:** unlocked `START · +25 ★` is now a **light accent chip** (green-tint) instead of yellow pill; `OPEN` stays yellow CTA. Locked pills grey; cleared jungle. Briefing/mission cards inherit deeper rims. Capture confirms single yellow CTA per card.

## 19. Finale (`26_finale.png`) — ✅

- Night celebration retained; `HOME` white / `NEXT` yellow inherit sticker depth; portrait frames unchanged. No dark-glass flattening.

## 20. Unchanged contracts (all screens)

Every screen keeps its scene paths, `change_scene` routes, `Flow`/`SaveService` calls, content/points/timers, and findable node names (`OkButton`, `BrandLabel`, `TaglineLabel`, `TapHint`, `SplashHero`, `ContinueButton`, `StartButton`, `WelcomeHero`, `SoloButton`, `GroupButton`, `SettingsButton`, `HowToButton`, `BadgesButton`, `ProgressButton`, `BagButton`, `BackButton`, `CloseButton`, `WorldMapButton`, `Marker_*`, `LandmarkCrash`, `Node1..10`, `Stage_*`, `PrincipalButton`/`PrimaryButton`, `MasteryCard*`, `OpenPiece*`, etc.). Verified by flow/M3/M4 (see QA report).
