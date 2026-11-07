# PHASE 3 — CLIENT REQUIREMENTS TRACEABILITY (MILESTONE 1)

**Scope:** full client requirements from the PDF (visual/UI authority, 8 pages) and the DOCX (educational authority, 10 sessions) vs. the Phase 2 implementation.
**Method:** PDF pages re-verified against Phase-0 analysis (rendered crops); DOCX extracted and cross-checked (95 items); current PoC = 4 screens + 1 question + save. Nothing else is implemented.
**Status codes:** ✅ implemented & verified · 🔶 partially implemented · ❌ missing · 🔴 client decision required

---

## A. VISUAL/UI — PDF (Blue Yellow Y2K Project Presentation.pdf)

| ID | Source | Requirement (client, verbatim-ish) | Current (Phase 2) | Gap | Proposed correction | Acceptance test |
|----|--------|------------------------------------|-------------------|-----|---------------------|-----------------|
| V-01 | p1 | Y2K blue/yellow identity; arched FIGULEXORA lockup; explorer key art; Ok/tap control | Original SVG splash + Godot wordmark — inspired, not client art | Splash exists but not client composition; "Ok" control undecided | Rebuild splash with arched wordmark, checkerboard, key-art composition; keep tap-to-continue; "Ok" → 🔴 not reproduced (deck artifact) | Side-by-side review vs p1; user sign-off |
| V-02 | p2 | App LOGO key art (wooden sign + compass + FIGULEXORA) | SVG icon placeholder (compass + plank, text dropped) | No client-grade logo | Commission/create original icon per D-23 | Icon at 192/432 px; user sign-off |
| V-03 | p2/p3 | HOME: cove scene, explorer left, logo top-center, SOLO/GROUP planks, bottom plank bar (How to Play/My Badges/My Progress/Explorer Bag), gear + red X | Home: cove art, wordmark, welcome panel, START + HOW TO PLAY, points/reset/quit — NO SOLO/GROUP, NO plank bar, NO badges/progress/bag entries, X missing | Major client composition missing | New Home per reference: plank buttons (How to Play/Badges/Progress/Bag), SOLO/GROUP CTAs, gear+X medallions | Home screenshot review vs p2–3; user sign-off |
| V-04 | p2 | SETTINGS: rows (Push, Sound, Volume, Hot Style, Font Size, EDT CATEGORY LEVEL) + Safe/Beginner/Intermediate/Mastery pills | ❌ not implemented | All | Per ratified decisions D-07/D-08/D-09 (recommended: drop pills/Hot Style; rename or drop EDT; merge Push+Sound) — 🔴 pending final ruling | If implemented: rows work; preferences persist |
| V-05 | p2 | SURVIVOR SELECT (SOLO & GROUP): 8 characters (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie), START | ❌ not implemented | Whole screen; roster data exists as 3 roles | Data-driven 8-entry roster per D-10; 8 portraits; GROUP pass-and-play names (D-19) | 8 cards render; selection persists; restart keeps choice |
| V-06 | p3 | HOW TO PLAY journal: 7 steps + tagline + Back | 🔶 minimal PoC overlay with 4 bullet lines | Rebuild as journal page with 7 steps (art-led) | Art-framed steps; correct order: Game Mode → Survivor → Adventure → Walk Paths → Complete Mission → Learn & Have Fun → Find the Way Home | Steps match p3; Back returns Home |
| V-07 | p3 | MY BADGES: 0/5 medallion, 5 badges (Jungle Trail Explorer/River Routine Explorer/Rookie Helper/Map Master/Journey Home Hero) w/ Earned/Locked pills | ❌ | Whole screen; badge set conflicts with TAGORA_dev names | 5-badge merged set per D-11; grid with earned/locked states; real data from save | 0/5 initial; S6→Metaphor/River badge; S9→Repair; S10→Language+Mastery (award mapping documented) |
| V-08 | p3 | MY PROGRESS: bars/Table/Trends/Summary/Detailed feedback (24/30 mock; inconsistent) | ❌ | Whole screen | Re-compose landscape 2-column (PHASE3_VISUAL_DESIGN_SYSTEM §6); real metrics from save (30/30/30/5 model) | After playing S1: bars show 10/30 Simile; table updates; no crash |
| V-09 | p3 | EXPLORER BAG: 7/15 mock; sections Adventure Tools/Language Cards/Journey Items; Collected/Next/Locked | ❌ | Whole screen | 15 items data-driven; status pipeline from progress; art-led cards | Item statuses change with progress; persistence |
| V-10 | p4 | MINI LESSONS ×3 (Simile/Metaphor/Personification) + final "Now that you know…" | ❌ | Whole flow | Lesson template per DOCX LEARN; Next/Start chain; verbatim example sentences | S12–S15 screenshots; text verbatim from DOCX |
| V-11 | p5 | WORLD MAP parchment island: Crash Site → Jungle(Simile) → River(Metaphor) → Repair(Personification) → Mastery → Home; YOUR JOURNEY tracker; bottom bar | 🔶 3D diorama exists (crash site) but NO island map, no node routing, no tracker | Different navigation surface than client intent | Illustrated parchment world map (art-led) + tracker; nodes unlock by figure | Node gating works; tracker matches progress |
| V-12 | p5 | JUNGLE MISSION SIMILE map: 10 nodes, dotted path, PROCEED signpost, duplicate-"3" defect noted | ❌ | Scene + nodes | Mission-map scene per figure (jungle/river/repair/cockpit); nodes 1–10 (or 5 for Mastery); state locked/current/complete | Node states reflect progress; S10 has 5 nodes |
| V-13 | p5 | RIVER HUNT METAPHOR: boat + 10 numbered locked fish, catch-all-to-unlock banner | ❌ | Scene + interaction | River mission scene (3D diorama per D-21), fish-catch PLAY presentation | S4 plays with fish motif; progress 10/30 |
| V-14 | p6 | REPAIR MISSION PERSONIFICATION: blue SUV, 10 parts (tire/battery/toolbox/engine/mirror/headlight/door/windshield/wiper/bumper), YOUR MISSION/REMEMBER | ❌ | Scene + parts + panels | Repair diorama; part = level; tap-to-repair loop (DOCX); REMEMBER card verbatim | Parts 1–10 map to L1–10; HUD matches DOCX |
| V-15 | p6 | MASTERY LEVEL cockpit: 5 locked cards (Sim/Met/Per/Sim/Met) "Choose the correct answer" | ❌ | Scene + cards + flow | 2D cockpit (D-21); card unlock 1→5; DOCX S10 rules incl. 10 s timers & L4=MCQ, L2=A. mirror | S10 completes; map fixed; NEXT/FINISH |
| V-16 | p5/p6 | Mission-complete interstitials ×4 (Simile/Metaphor/Personification starters; Final completion ×2) | ❌ (Phase-2 PoC: none) | 6 screens | Session-complete interstitial framework (ADR-009) handles all endings incl. mission-complete variants | Each ending fires exactly once; after restart too |
| V-17 | p2–6 | Global Y2K UI: wooden sign headers, plank bars, medallions (gear/X/compass/back), gold/navy, checkerboard frames | 🔶 PoC kit implements parchment panels, chips, primary buttons, timer ring; partial | Kit exists but incomplete (no medallions, no planks, no sign header component) | Component library per PHASE3_VISUAL_DESIGN_SYSTEM §5 | Component gallery scene passes review |
| V-18 | p7 | PDF feature list: Settings/Customization; Four Categories; Progressive Levels; Interactive Challenges; Points&Hearts; Rewards; Wrong Answer Feedback; Try Again | ❌ (as spec; hearts rejected per ratified §B) | — | DOCX-wins resolution already ratified; PDF p7 recorded as superseded | No hearts UI anywhere; points exist |
| V-19 | p8 | RRL references | n/a | — | Documentation only | not implemented in app (by design) |
| V-20 | all | Landscape 1920×1080 everywhere | ✅ PoC boots landscape; renderer Mobile | 3D scene has no safe-area QA; 21:9/4:3 untested | landscape_smoke suite; device matrix | rotation lock; layout checks |

## B. EDUCATIONAL — DOCX (TAGORA_10_SESSIONS-REVISED.docx)

| ID | Source | Requirement | Current | Gap | Proposed correction | Acceptance test |
|----|--------|-------------|---------|-----|---------------------|-----------------|
| E-01 | All sessions | LLC EN5LR-I-1; 10 sessions; competency banner | ❌ no content engine | Everything | Port QuestionManager/sessions data (copy-not-move) | Compiles; data loads headless |
| E-02 | §S1–S10 | Structure LEARN→EXPLORE→SIMULATE→PLAY per session | ❌ | Everything | Session hub + 4 activity screens per DOCX | session_flow test green |
| E-03 | §S1–S10 | All 95 PLAY questions verbatim + keys + explanations | ❌ (1 question embeds in PoC only) | 95 questions | Port JSONs + verbatim diff in CI (content_diff) | 95/95 conform; hash manifest |
| E-04 | §S1,S4,S7,S9,S10 | LEARN blocks: story scenes, examples, reminder cards, revealed Q&A | ❌ | Learn engine + content | Data-driven learn renderer; verbatim text | spot checks; TTS plays |
| E-05 | §S1,S4,S7 | EXPLORE hotspot interactions (bamboo/river/battery etc.) | ❌ | Explore engine + content | Hotspot implementation per DOCX | tap→card→feedback works |
| E-06 | §S2,S5,S8 | EXPLORE match boards (meaning/action match) | ❌ | | Match mode data-driven | pairs connect correctly |
| E-07 | §S3,S6,S9 | EXPLORE passages scroll + "…or Not?" toggle + three-step pop-ups | ❌ | | Passage mode | toggle + popup correct |
| E-08 | §S10 | EXPLORE Sort the Map Pieces (3 bins + clue taps) | ❌ | | Sort mode | correct→snap; wrong→return+hint |
| E-09 | §S1–S10 | SIMULATE: 5-item untimed practice, pool→level mapping, first-try stars 0–5, isolated from mission progress | ❌ | | Port practice engine verbatim semantics | unit tests: pool, stars, isolation |
| E-10 | §S1–S10 | PLAY: timed (MCQ 10 s; typed/arrange 30 s; mastery 10 s — approved), unlimited retries, wrong="Try again!"+hint | 🔶 one question with 10 s timer + retry works | Engine for 95 + typed/arrange inputs | Port HUD: timer per type; QuizPanel inputs; feedback | reliability suite; timer suite |
| E-11 | §S1–S10 | Points on correct; no points on wrong; star quality 3/2/1 first-try; "Go to PLAY" CTA | 🔶 points exist (+10 PoC) | Scoring semantics port | Port QuestionManager.submit contract | unit tests: scoring |
| E-12 | §S1–S10 | Session endings ×10 verbatim + next-session routing; badge hooks (S6, S9) | ❌ | Whole flow | session_complete.tscn + routing; award Metaphor (S6) / Personification (S9) badges | session_ending_test: all 10 routes + awards + once-only |
| E-13 | §S10 | S10 specifics: L2 answer designation "A. mirror"; L4 = MCQ; five locked map-piece cards; FINISH→Home; badges/bag/home update | ❌ | Mastery scene + rules | mastery scene + flagged normalization in manifest; D-16 | end-to-end: S10→NEXT→FINISH→Home; maps stamp |
| E-14 | §S1–S10 | Hints & TTS (speaker icon) — content present, tags required | ❌ | Narration | Port NarrationManager; tag non_source; captions visible | TTS speaks; visible text always |
| E-15 | §S1–S10 | S5 narration anomaly ("3/10 fish caught" narration), typos (S3 "21/30", S6 "20/30") | ⚪ documented | — | Preserve source wording; app copy corrected only where marked (D-25); compensation noted in manifest | content audit list exists |
| E-16 | D-17, D-16 | non_source content separation (hints, S10 explanations, points values, S10 L2 mapping) | ❌ tracked via manifest tags | Manifest tags | Manifest has columns: source_ref, verbatim/non_source | spot audit passes |
| E-17 | DOCX PLAY directions | Directions text per level-band (e.g., "Read the questions carefully…") shown on screen | ❌ | | Add directions card per DOCX band | shows before each PLAY band |
| E-18 | DOCX story text | Plane-crash story verbatim (tagable: in-fiction copy) | ❌ | Story scene | Verbatim copy with attribution tags | screen text matches |

## C. PLATFORM / DELIVERY (user instructions & decisions)

| ID | Source | Requirement | Current | Gap | Correction | Acceptance |
|----|--------|-------------|---------|-----|-------------|------------|
| P-01 | Phase 3 brief §5 | Landscape redesign, no portrait stretches, 1920×1080 | 🔶 PoC is native landscape | All new screens | class A–E redesign | QA in landscape only |
| P-02 | Phase 3 brief §6 | Premium blue/yellow Y2K design system | 🔶 kit started | Full system | PHASE3_VISUAL_DESIGN_SYSTEM.md + component gallery | review sign-off |
| P-03 | Phase 3 brief §7 | 3D realistic dioramas + GLB + Blender | 🔶 primitive diorama | Real environments | Blender pipeline; GLB per biome | Blender exports load; FPS budget |
| P-04 | Phase 3 brief §8 | 8 survivors | ❌ zero portraits | 8 | D-10 roster; portraits (D-23-style commission) | selection screen with 8 |
| P-05 | Phase 3 brief §11 | Audio: music + SFX + mute/volume prefs | ❌ no audio | Audio stack | AudioManager + OFL assets; settings volume buses | prefs persist; mute works |
| P-06 | Phase 3 brief §12 | Asset credits file | ❌ (assets are original) | | PHASE3_ASSET_CREDITS_AND_LICENSES.md maintained | every asset listed |
| P-07 | Phase 3 brief §13 | Animation polish (press, transitions, world) | 🔶 some tweens (PoC) | transition system | fade/slide transitions; press feedback | consistent 120–160 ms press |
| P-08 | Phase 3 brief §15 | On-device Android perf | ❌ unmeasured | device test | device matrix; budgets | see budgets in report |

## D. SUMMARY OF GAPS
- **Missing client-required screens:** 32 of 36 (only splash/home/world/question exist, simplified)
- **Missing educational engine:** all content loading, all question types, timers per-type, endings, badges, achievements, bag pipeline, progress/metrics, TTS
- **Missing art:** everything at release quality
- **Complete work inventory (missing-feature list):** see PHASE3_NEXT_STEPS.md §2

## E. DO-NOT-TOUCH REMINDERS
TAGORA_dev read-only · source PDF/DOCX unmodified · FIGULEXORA_RELEASES preserved · Phase 2 APK is immutable baseline (`build/backup_phase2_baseline_20261107/` + releases copy) · no keystore · no git unless authorized · answer keys/timers per approved decisions.
