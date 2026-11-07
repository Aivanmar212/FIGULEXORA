# APPLICATION FLOW DIAGRAM — FIGULEXORA

Derived from PDF arrow connectors (pages 2–6) and the DOCX session flow. Two diagrams:
**A. Screen-to-screen flow (menu/meta level)** and **B. Session-in-figure flow (game flow)**.
Orientation-agnostic logic; all screens landscape (reports 9–10).

Legend: `[Screen]` · `-->` tap/nav · `==>` completion transition · `(decision)` · `{data}`

---

## A. Meta flow (application level)

```
        [S01 Splash / LOGO]
                |
                v
        [S02 Home] ----------------------------------+---------------------------+------------------+-------------------+
           |        |         |          |           |                           |                  |                   |
        gear X   (HowTo) (Badges)   (Progress)   (ExplorerBag)              (SOLO)               (GROUP)           (red X)
           |        |         |          |           |                           |                  |                   |
           v        v         v          v           v                           v                  v                   v
     [S03 Settings] (S06)   (S07)      (S08)       (S09)                [S04 Survivor-Solo]  [S05 Survivor-Group]  exit?
           |                                                                                          |
        X / ← Back to Home (all)                                                                     v
                                                                                          (name entry for roster)
                                                                                                     |
                                                                                                     v
                                                                                        [S10 Story Intro "Are you
                                                                                          ready?"] → [S11 "Great!
                                                                                          Let's start!" START]
                                                                                                     |
                                                                                                     v
                                                            +------------------------------------------------+
                                                            |  [S12 Mini Lesson Simile] → [S13 Metaphor]      |
                                                            |  → [S14 Personification] → [S15 START]           |
                                                            +------------------------------------------------+
                                                                                                     |
                                                                                                     v
                                                               [S16 World Map / Adventure Hub @ Crash Site]
                                                                                                     |
                                                                                  (START adventure beat — S17)
                                                                                                     v
   +---------------------------+---------------------------------------------+-------------------------------+---------------------------+
   | FIGURE 1: SIMILE          | FIGURE 2: METAPHOR          | FIGURE 3: PERSONIFICATION  | FIGURE 4: MASTERY            |                         |
   v                           v                             v                           v                             |
[S18 Jungle Simile map]  [S20 River Hunt Metaphor]   [S22 Repair Mission]       [S24 Mastery Cockpit]            |
 10 node discs (S1–S3)    10 fish (S4–S6)            10 parts (S7–S9)           5 map pieces (S10)               |
   | mission complete          | mission complete              | mission complete            | mission complete                 |
   v                           v                             v                           v                             |
[S19 "Congratulations…    [S21 "Amazing work…    [S23 "Fantastic…        [S25 "Congratulations…NEXT"]           |
 START METAPHOR           START" Personification]  START MASTERY]          [S26 "…JOURNEY HOME IS                   |
 ADVENTURE"]                                                            COMPLETE!" FINISH]                       |
   |                           ^                             ^                           |                             |
   +--- returns to World Map --+                             |                           v                             |
                                                            |                    [S02 Home]                         |
                        My Badges (S07) / My Progress (S08) / Explorer Bag (S09) updated at each milestone (S6→Metaphor badge S9→Personification badge; S10→language badges)
```

---

## B. Session-in-figure flow (within any of the 10 sessions, e.g. Session 1)

```
[S16 World Map] click mission node / session band
        |
        v
[S27 Session Hub: LEARN | EXPLORE | SIMULATE | PLAY]  <--------+
   |            |              |              |                |
   v            v              v              v                |
[S28 LEARN]  [S29–S32      [S33 SIMULATE]  [S34 PLAY]         |
 data-driven   EXPLORE     untimed, 5-pool  timed 10/30 s     |
 lesson+TTS    hotspots /  first-try stars  unlimited retries |
 revealed Q    match /
             scroll / sort
   |            |              |              |                |
   +------------+--------------+--------------+                |
                  learn→explore→simulate→play handoff          |
                                  |                            |
                                  v                            |
                    (session complete?) ──no───────────────────+
                                  |yes
                                  v
                    [S35 interstitial] e.g. "Great job…"
                                  |
             +--------------------+-------------------+
             |                                        |
        last session of figure?                       +  figure complete → S19/S21/S23 interstitial → S16 World Map
             | yes
             v
        next figure unlocked (Jungle → River → Repair → Mastery)
```

---

## C. Detailed Session 1 sequence (canonical example)

```
YES! (S10) → START (S11) → Mini Lesson SIMILE (S12) → "Great!" → Mini Lessons → START (S15)
  → S17 crash-site story (YES!) → S16 crash site node → S27 session 1 hub
  → S28 LEARN (story, 3 examples, YES→Q&A reveal, reminder card) → "BEGIN EXPLORATION"
  → S29 EXPLORE hotspots ("Welcome to Tagongon" bamboo sign; find 10 similes)
  → S33 SIMULATE (5 untimed MCQ from L1–10; 0–5 stars) → "Go to PLAY"
  → S34 PLAY Levels 1–10 (10 s each; unlimited retries; trail progress 10/30)
  → S35 "Great job, Explorer! The trail continues…" → S27 session 2 hub (or S16 world map)
```

## D. Mastery flow (S10)

```
S23 START MASTERY → S24 Mastery cockpit: 5 locked map-piece cards (1 Simile, 2 Metaphor,
  3 Personification, 4 Simile, 5 Metaphor) → Quick Review cards → START
  → S27 hub (custom mastery tracker) → S28 quick review LEARN → S32 EXPLORE "Sort the Map Pieces"
  → S33 SIMULATE (5 random: 4 arrange + 1 MCQ from combined pool) → S34 PLAY
    L1 arrange "The trees are as tall as towers." · L2 arrange "The Tagongon river is a mirror."
    L3 arrange "The wind whispered through the trees." · L4 MCQ "Plants are moving gently…" → C
    L5 arrange "The man is a giant."
  → map fixed → S25 "Congratulations… NEXT" → S26 "THE JOURNEY HOME IS COMPLETE! FINISH"
  → S02 Home (Solo/Group) + badges/progress/bag updated
```

## E. Navigation rules (normative, from sources)

1. Bottom plank bar (S02) always returns to Home-equivalents without losing save.
2. All X / ← Back controls return one level (PDF panels repeatedly show gear↔X and ← Back pairs); double-tap protection required (TAGORA_dev reliability suite covers Back-taps).
3. Figure order is gated: Simile → Metaphor → Personification → Mastery; each figure unlocks after the previous figure's PLAY progress (TAGORA_dev authorisation model).
4. SIMULATE never writes mission progress; PLAY writes mission progress.
5. Badges/rewards land at: end of S6 (Metaphor badge), end of S9 (Personification badge), S10 completion (Language Explorer + Mastery/Tagora class badges). (Exact badge set = report 11 §F.)
6. FINISH in S26 returns to Home; save persists points/stars/badges/items and group roster state.
7. No network destinations exist anywhere in the flow — offline only (report 8/11).
