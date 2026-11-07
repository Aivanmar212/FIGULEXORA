# PHASE 1 — DECISION REGISTER UPDATE (appends to RISKS_AND_UNRESOLVED_DECISIONS.md)

**Rule:** decisions are never deleted, only superseded. Existing D-01…D-24 references are retained; new IDs start at D-25. Ratified items recorded with date 2026-11-07.

## Ratified by user (Phase 1 approval message)
| Date | ID | Decision | Source |
|------|----|----------|--------|
| 2026-11-07 | A-* | All §A approved direction items (name FIGULEXORA; Android; landscape-only; 1920×1080; hybrid art direction; Godot 4.x + GDScript; Mobile renderer pending device validation; Blender; Krita/SVG; GLB/glTF; Git; OpenCode; offline-first; no Flutter/Vite/Three.js; TAGORA_dev untouched; new project in D:\FIGURIXORA; PDF=visual ref; DOCX=educational authority) | user Phase-1 message §A |
| 2026-11-07 | B-* | All §B content rules (10 sessions; 95 questions verbatim incl. answer keys/explanations; LEARN/EXPLORE/SIMULATE/PLAY; SIMULATE untimed, isolated; PLAY unlimited retry; no hearts; progression Simile→Metaphor→Personification→Mastery; all session-ending interstitials; no invented questions) | user §B |
| 2026-11-07 | D-05 | Unity comparison SKIPPED for now | user §C.4 |
| 2026-11-07 | D-02 | New FIGULEXORA save namespace; no automatic TAGORA import | user §C.2 |
| 2026-11-07 | D-10 | 8 named survivors directed (PDF roster) — architecture confirmed feasible ✅; art cost + save-compat noted | user §C.5 |
| 2026-11-07 | D-11 | Five-badge system retained; exact names/award conditions to reconcile | user §C.6 |
| 2026-11-07 | D-13 | Session hub retained if needed for documented flow | user §C.7 |
| 2026-11-07 | D-09 | No difficulty system affecting educational rules | user §C.9 |
| 2026-11-07 | D-14 | English UI for initial release | user §C.10 |

## Still open (🔴 require user ratification)
| ID | Question | Recommendation |
|----|----------|----------------|
| D-01 | Android application ID | `ph.educ.figulexora` (§C.1 lean-approve — please confirm) |
| D-03 | Release keystore custody & alias | User generates & holds offline; never committed; never shared with OpenCode |
| D-04 | Orientation lock strength | Strict landscape (§A.3/§C.3 lean) — confirm `sensorLandscape` rejected |
| D-06 | Play AAB vs internal-share APK | Play requires $25 account + AAB; else internal APK |
| D-07 | "EDT CATEGORY LEVEL" row — meaning/drop | Drop or rename to "Category Level" w/ real function |
| D-08 | "Hot Style" theme toggle keep/drop | Drop for v1.0 (cost, low value) |
| D-09 | Difficulty pills Safe/Beginner/Intermediate/Mastery — keep as cosmetic profile tag or drop | Drop for v1.0 |
| D-12 | Mastery timer: DOCX says 10 s for all items incl. arrange | Keep 10 s (DOCX-faithful) **or** unify arrange=30 s — pick one |
| D-16 | Mastery S10 L2 accepted answer = full sentence (not "A. mirror") | Ratify TAGORA_dev accepted answer |
| D-17 | Hints / points / mastery explanations are `non_source` (author-added, not in DOCX) — keep tagged vs strip | Keep, tagged `non_source` (recommended) |
| D-18 | Splash retro "Ok" button — in-game control or deck artifact | Deck artifact; not in-game (recommended) |
| D-19 | GROUP mode scope: names-only pass-and-play (current architecture) vs multi-avatar team selection | Names-only for v1.0 (recommended) |
| D-20 | Mobile renderer device gate + Compatibility fallback trigger | Fallback only if Phase-2 device test fails (recommended) |
| D-21 | Mission scene strategy: 3D dioramas (Jungle/River/Repair) + 2D Mastery cockpit | Recommended mix |
| D-22 | Background art strategy: all backdrops repainted landscape (none "ported") | Required (portrait SVGs unusable) |
| D-23 | Adaptive icon source: derive from PDF key art vs new commission | New art w/ user sign-off; no direct PDF crops |
| D-24 | Git remote: GitHub private / local-only / other | GitHub private (recommended) |
| D-25 | NEW: copy language for correction of DOCX typos in app (e.g., "METHAPOR"→"Metaphor") | Correct silently in app copy; log each change in content audit list |
| D-26 | NEW: asset AI-assistance provenance policy (§R-01) | AI as reference only; human-authored finals + PROVENANCE.md |

## Superseded / closed
- R-01/R-02 partially superseded by D-26 (policy proposed, pending ratification)
- G-1 phase gate rule remains in force; this Phase 1 approval covers Phase 1 only
