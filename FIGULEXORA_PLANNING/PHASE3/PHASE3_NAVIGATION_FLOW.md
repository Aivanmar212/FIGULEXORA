# PHASE 3 — NAVIGATION FLOW (MILESTONE 1)

**Client authority:** PDF pages 2–6 (screen flow with printed arrows) + DOCX session structure. **Current PoC flow:** Splash → Home → World → Play → World.
**Rule:** every control routes; no dead ends; FINISH/X always lands somewhere safe (Home or prior screen); progress loss is impossible from Back/X.

---

## 1. Client flow (target state)

```
SPLASH (tap) ─→ HOME
HOME ─┬─► SETTINGS (gear)          ─► X/Back → HOME
      ├─► HOW TO PLAY               ─► Back → HOME
      ├─► MY BADGES                 ─► X/Back → HOME
      ├─► MY PROGRESS               ─► X/Back → HOME
      ├─► EXPLORER BAG              ─► X/Back → HOME
      ├─► SOLO  ─► SURVIVOR (pick 1 of 8) ─► NAME ─► STORY INTRO ─► MINI LESSONS ─► WORLD MAP(crash)
      ├─► GROUP ─► SURVIVOR (pick + name roster, pass-and-play) ─► same chain
      └─► (red X → exit confirm → OS quit)

WORLD MAP (parchment island)
  Crash Site → STORY INTRO (if new game) → JUNGLE MISSION MAP (S1–S3 nodes)
      node 1..10 ─► SESSION HUB(S1) ─► LEARN → EXPLORE → SIMULATE → PLAY ─► S1 ending
      ... S2, S3 ─► SIMILE MISSION COMPLETE (S19) ─► unlock RIVER
  River Hunt (S4–S6; fish) ─► S6 ending ─► unlock REPAIR (+Metaphor badge)
  Repair Mission (S7–S9; car parts) ─► S9 ending ─► unlock MASTERY (+Personification badge)
  Mastery Cockpit (S10; 5 map pieces) ─► NEXT → FINALE → FINISH → HOME (badges/progress/bag updated)

EVERY SESSION HUB also links to: MY PROGRESS (view), EXPLORER BAG, MY BADGES, world map via top-left Back.
Session-complete interstitials (10 total) fire exactly once, after PLAY requirement met, after app restart included.
```

## 2. Screen inventory & action map (target)
| Screen | Entry | Exits / actions | Notes |
|--------|-------|-----------------|-------|
| S01 Splash | app start | tap/auto → Home | keep |
| S02 Home | splash, many exits | 6 buttons + gear + X | §4 of UI audit |
| S03 Settings | gear | X → Home; rows persist | D-07/08/09 rulings pending |
| S04/S05 Survivor SOLO/GROUP | Solo/Group CTA | back arrow → Home; START → Name(setup) | 8 characters; GROUP = names roster (D-19) |
| — Mode pre-screen (Solo/Group) | Home | CONFIRM | optional: direct CTAs preferred (PDF) |
| S06 How to Play | Home | Back → Home | 7 steps |
| S07 My Badges | Home, world, endings | X → Home; tap badge → detail popup | 0/5 start |
| S08 My Progress | Home, world | X → Home | real metrics |
| S09 Explorer Bag | Home, world | X → Home | 15 items |
| S10 Story Intro | Survivor→Name | YES! → S11 | verbatim DOCX/PDF copy |
| S11 Transition | story | START → S12 chain | — |
| S12/S13/S14 Mini Lessons | chain | NEXT chain; last START → S15 | verbatim content |
| S15 Final Intro | chain | START → S16 | — |
| S16 World Map | START | node tap → mission maps/story replay | YOUR JOURNEY tracker |
| S17 Crash-site story | map | YES! → hub or first mission | once per new game |
| S18 Jungle Mission map | map | node select → S27(S1–S3) | 10 nodes, dotted path |
| S20 River Hunt | map | fish node → S4–S6 hubs | fish numbered 1–10 |
| S22 Repair Yard | map | part tap → S7–S9 hubs | 10 parts |
| S24 Mastery cockpit | map | card 1–5 → S10 hub | locked sequence |
| S27 Session Hub | mission maps | LEARN/EXPLORE/SIMULATE/PLAY cards; band tabs | per DOCX |
| S28 Learn / S29–32 Explore / S33 Simulate / S34 Play | hub | completion → interstitial; Back → hub/world | verbatim |
| S35 Session End ×10 | PLAY done | NEXT/CONTINUE/START X → next hub/map | once-only, badges S6/S9 |
| S19/S21/S23 Mission completes | S3/S6/S9 ends | CTA → next mission hub or map | PDF copy |
| S25/S26 Finale NEXT/FINISH | S10 end | FINISH → Home | PDF copy |
| S36 Reward/item unlock | S3/S6/S9/S10 | view item → Bag | item unlock pipeline |

## 3. PoC flow (current) vs target — deltas
Splash→Home kept (community edit: title of START button; add plank bar). Home→World kept as *temporary* shortcut to Scene until island map exists. World→Play kept. Missing: all session/hub/ending navigation; Home menus; name/survivor; world-map gate; Mastery chain.

## 4. Dead-end/trap audit (current)
- Home → HOW TO PLAY: works (overlay) but traps text (no scroll on small heights) → make scroll view (class B rework) 🟠
- World → START MISSION works; no way to Home? yes there is (HOME button) ✔
- Play → CONTINUE → world ✔; Back → world ✔
- PLAY "Back to the map" → world ✔
- No crash screens; no soft-locks found in PoC

## 5. Navigation acceptance tests (Phase 4)
Solo path solo-only; group path pass-and-play roster persisted; endings fire once (even after restart mid-PLAY); Back/X never strands; bagged items persist; replay of completed session doesn't re-award badges (idempotent or once-flag).
