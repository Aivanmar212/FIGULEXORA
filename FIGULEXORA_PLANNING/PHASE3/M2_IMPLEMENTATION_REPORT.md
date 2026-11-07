# MILESTONE 2 — IMPLEMENTATION REPORT (FIGULEXORA)

**Date:** 2026-11-07 · **Result:** Competed and verified on desktop (Vulkan, Intel UHD). On-device Android verification still pending (no phone connected).
**Git:** installed (2.56.0.4 via winget) · repo initialized at `D:\FIGURIXORA` · baseline commit `cd7a4bb` · M2 commit `886e241` · **no remote configured** (gh CLI not installed; authentication step reported at the end).

## Scope delivered (exactly the M2 authorization)
| Area | Result |
|------|--------|
| Git + repo + .gitignore | ✅ Git 2.56.0.4 installed; `.gitignore` excludes builds, releases, keystores, source documents, prototype saves; baseline snapshot committed **before** M2 changes |
| Splash v2 | ✅ tap-to-begin + 3.5 s auto-advance; client-style sign composition; engine-drawn wordmark (SVG `<text>` is dropped by the importer) |
| Home (client composition) | ✅ explorer art (original), FIGULEXORA sign wordmark, SOLO / GROUP plank CTAs (left→right per client), bottom plank bar: HOW TO PLAY · MY BADGES · MY PROGRESS · EXPLORER BAG, gear (Settings) top-left, red ✕ (exit confirm) top-right |
| Settings (PDF rows + decisions) | ✅ MUSIC on/off + volume, SOUND FX on/off + volume (runtime Music/SFX buses), HOT STYLE (DEFAULT/COLORED — D-08 kept per PDF), FONT SIZE (Small/Normal/Large — 3 steps, persisted), EDT CATEGORY LEVEL (VIEW panel: per-category progress; honest 0/30 until Phase-4 ledgers — D-07 kept per PDF), ADVENTURER RANK (Safe/Beginner/Intermediate/Mastery — **cosmetic title only; zero gameplay effect**, captioned on-screen — D-09) |
| Survivor selection — 8 client survivors (PDF) | ✅ data-driven `characters.json` (Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate, Marie), 8 original stylized SVG portraits; SOLO single-select; GROUP multi-select 2–4 (D-19); selection persists |
| Name entry | ✅ solo single name (validated ≥2 chars, ≤24); GROUP: sequential per player "PLAYER k OF N — Name for <Survivor>?" — individual names + scores from zero (D-19) |
| Story presentation | ✅ verbatim client copy (DOCX §S1 / PDF p5): title, plane-crash banner, mission, "Are you ready to begin?", YES! → lessons |
| Mini lessons chain | ✅ BEGIN intro → SIMILE → METAPHOR → PERSONIFICATION → final "put your knowledge to the test!" START → world. Copy verbatim from DOCX/PDF. Progress dots, NEXT/START navigation |
| HOW TO PLAY | ✅ journal with the client's 7 steps; Back |
| MY BADGES | ✅ 5 badges (PDF names), earned states from save (Rookie Helper real at 15 correct; figure badges wired to show locked + condition until Phase-4 ledgers) |
| MY PROGRESS | ✅ landscape 2-column; per-figure bars (honest 0/30 display until Phase-4 ledgers); live points/correct/wrong/accuracy/best-streak |
| EXPLORER BAG | ✅ 12 items visible in the PDF (4 tools + 3 cards + 5 journey items… rendered; collected/next/locked pills) |
| Audio architecture | ✅ `AudioManager` autoload; runtime Music/SFX buses; SaveService-backed settings; **10 original synthesized SFX** (tools/audio_gen); called from screens |
| Navigation & transitions | ✅ fade transitions on all navigation (`FigulexoraScreen.change_scene`); safe-area margin helper; **flow test 25/25 PASS** (tools/flow_test) |
| APK | ✅ rebuilt earlier flow still intact (Phase 2 APK preserved in FIGULEXORA_RELEASES) — M2 build not yet packaged (see next steps) |

## Engineering notes
- Original art only: SVG backgrounds, explorer hero, 8 portraits, procedural 3D — no client art copied; no external assets downloaded this milestone (licensing doc maintained).
- Encoding class-of-bug found & fixed: the dev machine's PowerShell `Get-Content` misread UTF-8 as ANSI in two files, double-encoding display strings; both files rewritten correctly; **all project text verified clean of mojibake patterns**; rule adopted: UTF-8 explicitly everywhere.
- Two bugs found by the capture run (settings type inference; GridContainer alignment) — fixed and re-verified.
- Group flow: mode → survivor(2–4) → sequential names → roster {name, survivor, points, correct, wrong, answered} + active index; pass-and-play turn chip appears on world HUD; individual scores route through `SaveService.record_answer` (group branch).
- "shared-lives" phrasing in the M2 authorization was **not** implemented as a lives/hearts system — hearts are banned by the ratified content rules (B); group is pass-and-play names + individual scores (D-19). Flagged here per the honesty rule.

## Known limitations (M2 scope-faithful)
No mission content/endings (M4), no real per-figure save ledgers (M4), no device validation yet, no music tracks (M6), 500-line question bank not wired into gameplay (M4), arrows/pulse animations are minimal (M6), iOS/other platforms out of scope.

## Test record (this milestone)
- Headless boot: clean · Editor import scan: 18 global classes registered · Capture harness: 13/13 screenshots · **Flow test: 25 checks, 0 failed** (story→lessons→world, home plank ×4, gear→settings→X, 8 survivor cards, save round trip) · Save persistence: verified across process restarts (probe + screenshots).
- Not executed: on-device tests, long sessions, memory/FPS, APK repackaging with M2 changes (queued for M7 per milestone order).
