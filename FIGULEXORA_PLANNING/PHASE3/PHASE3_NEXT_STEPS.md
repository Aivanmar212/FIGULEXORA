# PHASE 3 — NEXT STEPS

## 1. Gate: your M1 review
This milestone is documentation and verification only. Before M2 I need your review of:
1. Traceability matrix — particularly rows marked 🔴 (D-07 "EDT CATEGORY LEVEL", D-08 "Hot Style", D-09 difficulty pills, D-23 icon art, D-19 group scope, D-21 diorama strategy, mastery-05 tile normalization).
2. The design system proposal (fonts, composition recipes).
3. The acceptance of "PoC screens are references, not deliverables."

## 2. Missing-feature master list (raw; M2–M7 draws from this)
**Educational engine:** content JSONs port + schema tagging · PLAY engine ×4 types + timer rules (10/30/10) + unlimited retry + first-try scoring · practice engine (5-draw pools, star isolation) · EXPLORE ×4 modes · LEARN engine + TTS · 10 ending interstitials + routing + once-only + badge hooks (S6/S9) · question bank verbatim diff (95) after port · save schema migration (PoC → v2) · i18n-ready string table (en only per D-14).
**UI components:** sign header, plank bar, medallions, modal, loading indicator, pause menu (v0.2), all HUD components per PHASE3_VISUAL_DESIGN_SYSTEM §5.
**Screens (32 missing):** Settings · Survivor ×2 (8 portraits) · How to Play · My Badges · My Progress · Explorer Bag · Name · Story Intro ×2 · Mini Lessons ×4 · World Map (island) · Jungle/River/Repair/Mastery mission screens + 10 endings + finale · Session Hub · Learn/Explore/Practice/Mission HUDs · reward/item unlock · (Mode pre-screen optional).
**3D/art:** 4 biomes (or 3 + cockpit), hero character, props kit, island map painting, badges ×5, items ×15, UI texture set, icon, splash art — final licensed/original quality.
**Audio:** 1 main-menu loop, 1 world/adventure loop, mission ambience(s), jungle/river/car-SFX set, UI SFX set (click/correct/wrong/unlock/transition/complete), mix + prefs.
**Infra/QA:** git install decision · device matrix bookings · content_diff tool · end-to-end scripted playthrough · release APK→AAB path (keystore = your custody, Phase 8).

## 3. Proposed M2 work plan (for approval)
1. Install/verify Git → init repo → first commit (tag `phase-2-baseline`) — **needs your authorization to install Git**.
2. Port autoloads with renames + PoC SaveService absorbed; project boots identical to PoC.
3. Rebuild Home to client composition (plank bar; gear/X; wordmark sign; explorer art placeholder) + landscape safe-area helper.
4. Splash v2 (arched lockup wordmark, sign art, tap; auto-advance retained; Ok omitted unless you want it).
5. Settings screen with working: Sound on/off, Music volume, SFX volume, Font size 3 steps, (Push row dropped or merged per your ruling), mute buttons; persisted.
6. Survivor selection (8 data-driven slots; placeholder portraits clearly labeled; 3 role portraits temporarily as stand-ins? — better: abstract silhouette cards + names until portraits land; decision 🔴).
7. Story/intro chain renders verbatim text; mini-lesson template shows 3 figures' content (from DOCX) with Next chain.
8. Mode flow (SOLO/GROUP) wired end-to-end to the story chain; NAME entry for group roster stored pass-and-play.
9. Navigation audit: zero dead buttons; every screen reachable; screenshots captured as evidence.
10. Boot/compile/navigation smoke suites run + logged; no regressions to PoC behaviors; baseline remains restorable.
Estimated: 2–4 working sessions depending on artability of placeholders (all placeholder art clearly labeled; final art in Phase 5).

## 4. Immediate actions you can take NOW
- Tell me: install Git (winget install Git.Git) yes/no?
- Rulings: D-07/D-08/D-09 (drop vs keep), D-19 (group pass-and-play names confirmed?), D-21 confirm mix, mastery_05 tile normalization (approve silent scatter?), any M1 doc corrections.
- Provide or schedule a physical Android device session (I can guide commands; you execute) before M3 ends at the latest — needed for M7 and for renderer sign-off.

## 5. Risk watch
- M2 scope discipline: no mission/3D/endings work slips into M2 (those are M3/M4) — call it out early if you want reprioritization.
- Art dependency creep: without portraits (8) and island map painting, M2 survivor/map screens stay placeholder; decide whether portraits are M2 blockers or M5-style art (recommend: silhouettes + names in M2; final portraits Phase 5).
- Audio: current silence is a documented client-expectation gap; earliest risk-free integration point is M6.
