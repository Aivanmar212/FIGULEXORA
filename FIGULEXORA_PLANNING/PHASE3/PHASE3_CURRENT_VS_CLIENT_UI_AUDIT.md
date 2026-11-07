# PHASE 3 — CURRENT vs CLIENT UI AUDIT (MILESTONE 1)

Detailed per-screen comparison of the Phase 2 build against the PDF reference. Only four surfaces exist today; the rest are architectural proposals (Phase 1/2 docs).

## 1. Screens that exist in the PoC

### 1.1 SPLASH — PoC vs PDF p1
| Aspect | PoC | Client (p1) | Verdict |
|--------|-----|-------------|---------|
| Layout | Full-bleed SVG landscape w/ checkerboard top/bottom | Full-bleed checkerboard-framed Y2K scene; giant arched FIGULEXORA; cream panel; key art; Ok button | 🔶 Direction kept; composition differs (no arch lockup, no cream panel, SVG text dropped → Godot wordmark used) |
| Branding | FIGULEXORA wordmark gold/navy on sign art | Arched navy letters on cream panel with chrome heart | ❌ Client lockup not reproduced |
| CTA | "TAP TO BEGIN" pulsing + auto 3.5 s | Retro pixel "Ok" | ❌ Ok rejected (deck artifact) — document, keep tap |
| Assets | original SVG (mine) | AI-looking client art | ours is original (correct policy) |

### 1.2 HOME — PoC vs PDF p2/p3
| Aspect | PoC | Client | Verdict |
|--------|-----|--------|---------|
| Backdrop | Cove SVG (mine) | Cove (client art direction) | 🔶 close direction; client art richer (helicopter, pier, falls) |
| Logo | gold wordmark top-center | big 3D wooden sign (client) | ❌ client sign not reproduced |
| Character | none (stats panel instead) | explorer illustration left | ❌ explorer missing |
| CTAs | START THE ADVENTURE + HOW TO PLAY | SOLO / GROUP planks + bottom plank bar (4 items) + gear + red X | ❌ client structure missing; PoC has reset/quit clutter client doesn't show |
| Data | points chip | none shown (implicit save) | ours richer — keep, hidden in-session |

### 1.3 WORLD (3D crash site) — PoC vs PDF p5
| Aspect | PoC | Client | Verdict |
|--------|-----|--------|---------|
| Role | single diorama | island world map (parchment) + 4 mission dioramas + cockpit | ❌ client has 2 navigation surfaces; PoC conflates them (PoC world = both map and mission) |
| HUD | banner + journey panel + START MISSION | world bottom bar (Bag/Badges/HowTo) + 3/5 medallion + YOUR JOURNEY | ❌ client HUD missing |
| 3D quality | primitive | realistic dioramas (client) | ❌ D-21 gap |
| Interaction | camera orbit + START | same intent (zoom nodes) | 🔶 keep orbit, gate CTA by progress |

### 1.4 PLAY (Question) — PoC vs DOCX/p5
| Aspect | PoC | Client | Verdict |
|--------|-----|--------|---------|
| Content | verbatim DOCX S1 L1 | 95 questions | 🔶 one of 95 |
| HUD | header, timer ring, answer buttons, points chip, back, hint bar | directions card, speaker/hint, tracker per mission, answer zone by type | ❌ partial; typed/arrange inputs missing entirely |
| Feedback | Correct overlay w/ explanation + CONTINUE | wrong overlay + "Try again!" + hint | 🔶 wrong path untested visually |
| Scoring | first-try 10 else 0 | 3/2/1 star quality; practice isolation | ❌ simplified (documented) |

## 2. Screens MISSING entirely (32 of 36)
Settings · Survivor SOLO · Survivor GROUP · Mode (solo/group) · How to Play (journal) · My Badges · My Progress · Explorer Bag · Story Intro · "Great! Let's start" + 3 Mini Lessons + final "Now that you know…" · World Map (island) · Jungle Mission · River Hunt · Repair Mission · Mastery cockpit · 6 mission/ending interstitials + final completion · Session hub · LEARN · EXPLORE (4 modes) · SIMULATE · reward/item unlock · name entry.
(Exact inventory & status: PHASE3_CLIENT_REQUIREMENTS_TRACEABILITY.md; screen list: Phase-0 COMPLETE_SCREEN_INVENTORY.md.)

## 3. Layout/landscape audit of PoC (reference for the redesign)
- 21:9 ultrawide: banner/buttons fixed-ish; acceptable but untested; Reminder: center-anchored controls may separate from edges on >21:9; art cover-cropped; check.
- 16:10 / 4:3 tablets: CTA rows may exceed height — verify; vertical stacks are flex-based so likely fine; untested.
- Safe areas: no explicit insets — gear/X will collide with camera cutouts on some phones; add safe-area margins via DisplayServer.
- Touch targets ≥ 84 px ✔ most PoC buttons; plank spacing consistent.
- Font pooling: default engine font — needs licensed display fonts (Phase 5/6).

## 4. Findings carried into the redesign (do-not-lose list)
1. TimerRing drew correctly and counted down — keep component.
2. HudLayer/CanvasLayer approach validated — keep.
3. SaveService works through restarts — fold into ported SaveManager.
4. Points chip pattern (top-left, gold) — keep as HUD element.
5. Camera orbit code (drag + zoom) — reuse for mission dioramas.
6. Bug class: any chip/label updated only on some paths — lint check in QA.
7. SVG `<text>` dropped by importer — all text must be engine-drawn.
8. VRAM ETC2/ASTC flag required for Android export — keep.
9. Export filter excludes planning docs — keep at every build.
10. Phase-2 APK remains untouched; all changes land in new work, baseline backed up.
