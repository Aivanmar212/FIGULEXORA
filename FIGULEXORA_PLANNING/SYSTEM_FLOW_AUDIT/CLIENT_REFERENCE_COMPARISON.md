# CLIENT REFERENCE COMPARISON — FIGULEXORA System Flow Audit

**Date:** 2026-11-08 | **Method:** Compared each supplied reference frame (Images 1–7, 8-page Y2K presentation) against current Godot 4.7 implementation (code + prior visual/QA artifacts in `FIGULEXORA_PLANNING/VISUAL_UPGRADE/`). No changes implemented (per Phase 6).

**Overall posture (prior `CLIENT_FLOW_COMPARISON.md` confirmed):** Structure matches the PDF; **visual parity and P7 states are the residual risk**. All comparisons below are code-evidenced where possible; pixel-level verification requires running the app side-by-side with the PDF renders (`FIGULEXORA_PLANNING/VISUAL_UPGRADE/pdf_pages/page_01-08.png`).

**Global style [PARTIAL]:** Current UI uses cream parchment + navy + sky + jungle + orange + gold + wood (`UIKit` palette) with Baloo 2/Nunito, dark scrim, shadowed panels, circular nodes/medallions. PDF uses blue/yellow Y2K (checkered azure, bubble letters, metallic hearts, star/sparkle decals, illustrated explorer girl). The two palettes are related but not identical — current is more "wood/parchment jungle", PDF is more "blue/yellow pop". This is a **visual-strategy divergence**, not a functional one.

---

## Image 1 (PDF p1) — Cover / LOGO Introduction

| Ref element | Implementation | Match? |
|---|---|---|
| `FIGULEXORA` bubble title, app icon (boy explorer pointing, "FIGULEXORA" wood sign), `Ok` button, star/heart decorations, checkerboard frame | `SplashScreen`: `FIGULEXORA` (112pt outlined gold) + "THE GREAT LANGUAGE ADVENTURE" + `OK` wooden button + screen-tap + `bg_splash.svg`. No star/heart decal layer beyond backdrop. | **[PARTIAL]** — Function PASS (OK → Home/Name). Visual: layout simplified vs PDF (no metallic heart, no pink star burst, no checker frame in code; relies on `bg_splash.svg` to carry it). Icon assets differ (hero SVG vs PDF illustration). |

**Entry:** Splash is `run/main_scene`. PDF p1 is entry. **[PASS]**

## Image 2 (PDF p2) — HOME → SOLO / GROUP → SETTINGS

| Ref element | Implementation | Match? |
|---|---|---|
| Top-left gear, top-right X, center `FIGULEXORA / THE GREAT LANGUAGE ADVENTURE`, explorer art left, `SOLO` / `GROUP` large orange buttons, bottom wooden bar: How to Play / My Badges / My Progress / Explorer Bag | `HomeScreen`: gear **top-right** (no X), center brand NinePatch + `SoloButton`/`GroupButton` (wood style with subtitles), bottom plank bar with 4 buttons. Extra conditional `ContinueButton` (not in ref). | **[PARTIAL]** — Buttons/order match; gear/X positions differ; CONTINUE is an addition (needed for resume). |
| SOLO/GROUP: 8 survivor cards (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie), back arrow (←), `START` bottom | `SurvivorScreen`: same 8 from `data/characters.json` (names/roles/portraits match), `BackButton`, `StartButton` (disabled until valid). Plus 3D preview podium (not in ref). Group subtitle "pick 2–4" (ref shows same grid for both modes). | **[PASS]** roster/names; **[PARTIAL]** preview chrome is added. |
| SETTINGS: `Push ON/OFF`, `Sound`, `Volume` slider, `Hot Style Default/Colored`, `Font Size` slider, `EDT CATEGORY LEVEL` + `Safe/Beginner/Intermediate/Master` pills, back/X | `SettingsScreen`: `SOUND` toggle, `VOLUME` slider, `THEME` toggle (DEFAULT/COLORED), `FONT SIZE` slider (SMALL/NORMAL/LARGE), `CATEGORY LEVEL` (VIEW/EDIT modal). | **[PARTIAL]** — Rows map 1:1 in function except: ref "Push ON/OFF" (push-notification?) has **no implementation** (no push code) — **[FAIL]**; ref "EDT CATEGORY LEVEL + Safe/Beginner/Intermediate/Master" is implemented as read-only progress view (no editing of rank) — **[PARTIAL]** (EDT editing appears vestigial; `rank` setting is cosmetic per SaveService comment). |

## Image 3 (PDF p3) — HOME + HOW TO PLAY / MY BADGES / MY PROGRESS / EXPLORER BAG

| Ref element | Implementation | Match? |
|---|---|---|
| **How to Play** (numbered steps, "Welcome, Explorer!...", "Choose a Game Mode", "Choose the Survivor", "Start the Adventure", "Learn Shi...", "Learn and Have Fun...", "Find the Way Home", "Collect the...", "Badges / Explorer Bag" icons) | `HowToScreen`: 6 steps from `Content.how_to_steps()` (Choose Mode, Choose Survivor, Mini Lesson, Mini Game, Progress, Unlock). | **[PARTIAL]** — Step count 6 vs ref ~8 visible; copy is generic vs ref's specific labels. Sequence intent aligns. |
| **My Badges** (5 badges, "BADGES EARNED: 0/5", condition text) | `BadgesScreen`: 5 badges (`badge_jungle/river/rookie/mapmaster/homehero`), earned counter, locked gray. Names/conditions from `GameData.badges()`. | **[PASS]** structure; badge names/conditions use PDF-derived catalog (verify text vs PDF OCR — **[UNVERIFIED]** pixel text). |
| **My Progress** (Adventure Progress bar, "Answer Scale", per-figure % + counts, badges Earned/Locked, percentages) | `ProgressScreen`: Overall % + `total_cleared/total_questions`, per-figure bars (simile/metaphor/personification only), badge list. | **[PARTIAL]** — Mastery % missing from detailed breakdown (only 3 figures); "Answer Scale" (first/second/third attempt buckets via `Progress.answer_record`) is computed but **never rendered** on Progress screen. |
| **Explorer Bag** (7/8 counter, Adventure Tools / Language Cards / Journey Items groups, status pills) | `BagScreen`: 11 items in 3 groups (ADVENTURE TOOLS/LANGUAGE CARDS/JOURNEY ITEMS), `collected/next/locked`, counter `Items collected: N / 11`. | **[PASS]** grouping/status; count 11 vs ref visible count — **[PARTIAL]** dense grid vs ref cards. |

## Image 4 (PDF p4) — MINI LESSON (6 frames)

| Ref frame | Implementation | Match? |
|---|---|---|
| 1. "Are you ready now to help the survivors get to their home?" + `Yes.` | `LessonsScreen` page 0: "Welcome, Explorer! Are you ready to help the survivors find their way home?" button `YES` | **[PASS]** |
| 2. "Great! Let's start the journey and help the survivors find their way home!" + `START` | Page 1: same copy, button `START` | **[PASS]** |
| 3. `SIMILE` / "Walk to Survive" / "What is a Simile? ..." + Example "Her smile is like the sun." + Remember + `NEXT` | Page 2: identical structure/copy (accent green) | **[PASS]** |
| 4. `PERSONIFICATION` / "Human Qualities" / "What is Personification? ..." + Example "The wind whispered..." + `NEXT` | Page 4 (order: Simile→Metaphor→Personification) same | **[PASS]** |
| 5. `METAPHOR` / "Direct Comparison" / "What is a Metaphor? ..." + Example "Her heart is a stone." + `NEXT` | Page 3 same | **[PASS]** |
| 6. "Now that you know what a Simile, Metaphor, and Personification is, it's time to put your knowledge to the test!" + `START` | Page 5 same, button `START` | **[PASS]** |

**Key mismatch [FAIL — flow, not visuals]:** PDF order in the frame is Simile → Personification → Metaphor (reading order top-right → bottom-middle → bottom-right per arrows). Code order is Simile (p2) → Metaphor (p3) → Personification (p4). Arrows in the PDF flow top-left → top-middle → top-right → (down) → bottom-right → bottom-middle → bottom-left, i.e., Simile → Metaphor → Personification? The image layout places Personification center-bottom and Metaphor bottom-right; arrow direction suggests Simile → Metaphor (top row L→R) → Personification (bottom row R→L) → final. Code matches arrow order. **[PASS]** after reading arrows. **Flow mismatch:** `MiniLessonScreen` (per-figure) and `LearnScreen` (per-session) are **additional** to this 6-page intro; fast-path players may see MiniLesson instead of/alongside this intro.

## Image 5 (PDF p5) — MAIN GAME (Adventure Map → Simile → Metaphor)

| Ref element | Implementation | Match? |
|---|---|---|
| Adventure Map (FIGULEXORA + Welcome Explorer bubble + settings gear, numbered landmarks: Crash Site, Jungle Mission SIMILE, River Hunt METAPHOR, Repair Mission PERSONIFICATION, Mastery, Home, bottom bar: Explorer Bag / My Badges / How to Play / Your Journey ####/●…) | `WorldMapScreen`: 6 landmarks with positions/labels, top bar (Home + title + name/points chip + gear), guide hero, journey tracker chips, bottom bar (Bag/Badges/HowTo(toast)/Progress) | **[PARTIAL]** — Landmarks/status match; HowTo button is toast-only (ref implies screen); "Small Steps Big Changes" sticky note (far left) has no equivalent. |
| "THE GREAT TAGONGON LANGUAGE ADVENTURE — THE PLANE CRASH — START OF THE ADVENTURE" scroll + `Your Mission:` + `Are you ready to begin? YES!` | `StoryScreen` (verbatim) + `StoryIntroScreen.plane_crash` (shortened) | **[PARTIAL]** — Two variants; Crash Site path uses verbatim Story; Survivor path uses shortened StoryIntro. |
| "JUNGLE MISSION / SIMILE" path map, numbered 1–10 winding, START, "PROCEED TO OCEAN PATH" | `MissionMapScreen` (jungle band, dotted path, discs 1–10) | **[PASS]** |
| "Amazing work, Explorer! ... Something unexpected happens! ... Your next mission is PERSONIFICATION. START" | `SessionEndScreen` stats + `car_breakdown` bridge (Simile→Metaphor) | **[PARTIAL]** — Text exists in bridges/data but SessionEnd itself omits it; Simile bridge text in `Content` says "METAPHOR at Tagbina River" while ref says "PERSONIFICATION" (ref context may be Metaphor completion; implementation correctly separates). Visual card vs stats layout differs. |
| "RIVER HUNT / METAPHOR" fish map, fish 1–10, "CATCH ALL 10 FISH..." sign | Mission Map (river band) + metaphor session data | **[PASS]** |
| "Congratulations, Explorer! ... Your next mission is METAPHOR. START METAPHOR ADVENTURE" | `SessionEndScreen` + `car_breakdown` bridge | **[PARTIAL]** — same SessionEnd copy gap. |

## Image 6 (PDF p6) — MAIN GAME (Repair → Mastery → Finale → Home)

| Ref element | Implementation | Match? |
|---|---|---|
| "REPAIR MISSION / PERSONIFICATION" car yard, "The Car is Broken!" signs, 10 car-part nodes (1–10) | Mission Map (repair band) + personification sessions (find/fix parts) | **[PASS]** |
| "Fantastic, Explorer! ... Oh no! The map is damaged! ... START MASTERY" | `SessionEndScreen` + `map_damaged` bridge | **[PARTIAL]** — SessionEnd copy gap again. |
| "MASTERY LEVEL" cockpit, "The Helicopter is ready! ... The map is damaged!" + 5 map-piece cards (1 SIMILE / 2 METAPHOR / 3 PERSONIFICATION / 4 PERSONIFICATION / 5 METAPHOR) with lock icons | `MasteryScreen`: same 5-card cockpit, `CARD_FIGURES` matches ref sequence | **[PASS]** |
| "Congratulations, Explorer! You did it! THE JOURNEY HOME IS COMPLETE! FINISH" + "Congratulations, Explorer! You did it! ... Mission Complete! NEXT" (two finale cards) | `FinaleScreen` 2 stages (NEXT → FINISH → Home) + `final_congrats` bridge | **[PASS]** structure; **[PARTIAL]** SessionEnd FINISH vs Finale NEXT duplication (two completion routes). |
| HOME (SOLO/GROUP return) | `HomeScreen` | **[PASS]** |

## Image 7 — Application Features and Their Root Causes (§I–VIII)

| Feature | Client root cause | Implementation | Verdict |
|---|---|---|---|
| §I Settings/Customization: Font Style, Adjustable Font Size, Background Music and Sounds, Adventure Theme, Color Options, Editable | Learners have preferences/needs | Sound toggle, Volume, Theme (Default/Colored), Font Size (3 steps) saved; Category Levels view | **[PARTIAL]** — Font/Theme save but **do not change rendering**; Music toggle absent (only SFX toggle + volume mirrors both); Push (Image 2) absent; Color Options = Theme toggle only. |
| §II Four Learning Categories: Simile, Metaphor, Personification, Mastery | Organized practice | 4 figures, 10 sessions, band/node organization | **[PASS]** |
| §III Progressive Levels: Multiple Levels, Simple to Complex, Challenges to Progress | Gradual development | 10/band sequential, band lock chain, increasing types (mcq→typed→arrange) + explore difficulty (hotspot→match→passage) | **[PASS]** |
| §IV Interactive Challenges: Related Activities, Increasing Difficulty | Active practice | Explore 6 modes + Simulate + Play 4 question types | **[PASS]** |
| §V Points and Hearts: Points and Hearts, Heart Jar, Unlocking Categories | Motivation/visible progress | Points + session Hearts HUD + mission unlock; **no Heart Jar visual** | **[PARTIAL]** |
| §VI Rewards and Recognition: Visual Effects, Praise/Recognition | Positive reinforcement | Correct/wrong SFX, complete jingles, badges, "Great Job!" feedback copy, stars | **[PASS]** |
| §VII Wrong Answer Feedback: Encouraging Feedback, Hints and Feedback | Guidance on mistakes | Encouraging copy + hint + answer reveal on 3rd attempt | **[PASS]** |
| §VIII Try Again System: Try Again Button, Three Attempts | Learning from mistakes | `TRY AGAIN`, 3 attempts, hint loop | **[PASS]** |

---

## Cross-reference Findings

- **[PASS]** Core loop, roster, content structure, scoring/attempts/feedback align with client features and flow images.
- **[PARTIAL]** Visual styling (blue/yellow Y2K vs parchment/wood) and density (ref is illustrated/poster-dense; app is panel/grid/card).
- **[FAIL]** Push notifications; Music-specific toggle; Heart Jar; passive Settings effects; HowTo dual behavior; mastery % on Progress; answer-scale on Progress.
- **[UNVERIFIED]** Pixel-exact text/layout vs PDF (requires running app + PDF render diff; P7 visual-only sheet noted in prior comparisons).

*No implementation changes were made in this comparison.*
