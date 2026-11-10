# CRASH_SITE_STORY_FLOW_FIX_REPORT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2)  
**Task:** Correct CRASH SITE routing so the Plane Crash opening story appears before the Jungle Mission (Simile) map, per client PDF/DOCX flow.  
**Safety:** QA-isolated tests (`--qa-fresh-profile --qa-fresh-reset`). **No production saves modified.** No unrelated gameplay/educational content/scoring/progression changes.

## 1. Root cause
**Primary cause:** `SaveService._ensure_defaults()` migration conflated **Introductory Mini Lessons** (`intro_seen`) with **Plane Crash Story** (`crash_story_seen`). For legacy profiles where `crash_story_seen` key was missing, it set `crash_story_seen = true` whenever `intro_seen == true`.

**Effect:** A player who completed/skipped introductory lessons (setting `intro_seen=true`) could be treated as having completed the Crash Site story on load/default-ensure, so tapping **CRASH SITE** on the World Map followed the "already seen" branch in `world_map_screen.gd` and opened the **Jungle Mission (Simile) map** directly, skipping the required Plane Crash story.

**Secondary/related:** Existing tests (`nav_flow_test`, `nav_stabilization_test`) encoded the old migration assumption ("no forced repeat" by inferring story completion from intro completion). These assertions were updated to match the corrected, requirements-compliant separation.

## 2. Files modified
| File | Change |
|---|---|
| `scripts/services/save_service.gd` | `_ensure_defaults()`: **do not infer** `crash_story_seen` from `intro_seen`. Missing `crash_story_seen` now defaults to `false` (independent state), ensuring CRASH SITE shows the Plane Crash story before Jungle Mission. Progress/profile defaults otherwise preserved. |
| `scripts/screens/story_screen.gd` | Added `BACK` button (visible in crash-intro context) to return to World Map **without** marking `crash_story_seen`. Keeps `YES!` confirmation flow and existing crash-intro state handling intact. |
| `tools/nav_flow_test.gd` | Updated back-compat check 15 to corrected behavior; added explicit REQ1–REQ8 assertions covering required crash-site flow cases; total nav_flow checks now 42, all passing. |
| `tools/nav_stabilization_test.gd` | Updated migration 2 and migration 7 expectations to reflect independent `intro_seen`/`crash_story_seen` states; preserved progress-preservation assertions. 65 checks, all passing. |
| `tools/shot_runner.gd` | Added `--capture-crash-site-fix` mode and `nav_map_crash_pending` setup for corrected-flow screenshots (dev tooling only; QA resets). |

**Inspected (no logic changes required):** `scripts/screens/world_map_screen.gd` crash marker handler already routed to `story/story.tscn` when `!crash_story_seen()` and to Simile mission map after confirmation/when already seen; `lessons_screen.gd` already did not set `crash_story_seen`; `scripts/data/flow.gd` crash-intro state helpers already appropriate.

## 3. Before-and-after navigation

| Scenario | Before (bug) | After (corrected) |
|---|---|---|
| First-time/post-lessons player taps **CRASH SITE** (`intro_seen=true`, `crash_story_seen=false`) | Could skip to Jungle Mission/Simile map if migration conflated states; handler intended story but state could be wrong | **WORLD MAP → Plane Crash story** (`story/story.tscn`) |
| Player reads story, taps **YES!** | (when reached) set `crash_story_seen=true`, open Simile mission map | **Plane Crash story → Jungle Mission — Simile map** (`mission_map/mission_map.tscn`, `Flow.figure=simile`, session 1) |
| Player leaves story before **YES!** / taps **BACK** | Leaving without confirm did not mark seen (tests simulated by navigation) | **Story → World Map** via BACK/gated return; `crash_story_seen` remains false; can re-enter CRASH SITE and see story again |
| Returning player, `crash_story_seen=true` | Direct to Simile mission map (intended) | **CRASH SITE → Simile mission map** directly (no unnecessary repeat) |
| Legacy profile missing `crash_story_seen` key, `intro_seen=true` | Migration set `crash_story_seen=true` (skipped story) | Defaults `crash_story_seen=false` (**story required once**), preserves `intro_seen` and other progress/data |

**Required sequence implemented/verified:** `WORLD MAP → TAP CRASH SITE → PLANE CRASH INTRODUCTION/STORY SCREEN → PLAYER TAPS YES!/CONTINUE → JUNGLE MISSION — SIMILE MAP` (then existing session hub/gameplay flow from mission map/level selection).

## 4. Story-state behavior
| State | Meaning | Set by | Not set by |
|---|---|---|---|
| `intro_seen` / `intro_lesson_page` | Introductory mini-lessons progress/completion | `lessons_screen.gd` final START or confirmed SKIP (as existing) | Crash story confirmation, migration inference |
| `crash_story_seen` | Plane Crash opening story completed | `story_screen.gd` `_on_yes()` in crash-intro context (`Flow.from_crash_site`/`crash_intro_pending`) | Completing introductory lessons, `intro_seen` migration, mission completion, opening story without confirmation |
| `Flow.from_crash_site` / `crash_intro_pending` | Transient crash-site intro routing | `Flow.begin_crash_intro()` from World Map CRASH SITE | — (cleared/consumed appropriately; stale pending cleared by mission navigation paths as covered by existing tests) |

**Guarantees:** First-time post-lessons CRASH SITE tap shows story; story not marked complete until YES!/confirmation; lessons do not mark story complete; returning completed players can proceed; alternate CRASH SITE entry uses same handler/state checks.

## 5. Screenshots of the corrected flow
Captured with GUI `Godot_v4.7.2-stable_win64.exe`, `--capture-crash-site-fix`, QA-safe setups, **no production saves modified** (`err=0`):

| File | State |
|---|---|
| `SYSTEM_FLOW_AUDIT\screenshots\crash_site_story_fix\01_world_map_crash_story_required.png` | World Map with crash story required (`intro_seen=true`, `crash_story_seen=false`) |
| `SYSTEM_FLOW_AUDIT\screenshots\crash_site_story_fix\02_plane_crash_story.png` | Plane Crash story screen (YES!/BACK, client-aligned story content) |
| `SYSTEM_FLOW_AUDIT\screenshots\crash_site_story_fix\03_jungle_mission_simile_after_confirm.png` | Jungle Mission — Simile map (destination after confirmation) |
| `SYSTEM_FLOW_AUDIT\screenshots\crash_site_story_fix\04_world_map_after_crash_story_seen.png` | World Map after crash story completed (returning/resume context) |

*Note: Static captures show key states; the interactive tap→transition is verified by automated nav tests.*

## 6. Test results
QA-isolated full regression after fix:

| Suite | Checks | Failed | Exit |
|---|---:|---:|---:|
| `flow_test` | 34 | 0 | 0 |
| `m3_test` | 146 | 0 | 0 |
| `m4_test` | 163 | 0 | 0 |
| `nav_flow_test` | 42 | 0 | 0 |
| `nav_stabilization_test` | 65 | 0 | 0 |
| **Total** | **450** | **0** | **0** |

**New/updated coverage (required cases):** REQ1 first-time CRASH SITE opens Plane Crash story; REQ2 Jungle Mission not opened before confirmation; REQ3 YES!/CONTINUE opens correct Jungle Mission (simile); REQ4 intro lessons do not mark `crash_story_seen`; REQ5 returning completed player proceeds correctly; REQ6 BACK navigation works and does not mark complete; REQ7 save/state retains correct story state; REQ8 other missions/adventure maps unaffected. Migration assertions corrected to keep intro/story states separate while preserving progress/data.

## 7. Confirmation other mission flows remain intact
- Metaphor/Personification/Mastery/Simile marker routing unaffected (REQ8 + existing nav tests pass).
- Mission progression, session hub/gameplay, SIMULATE/PLAY rules, scoring, content, save schema semantics unchanged.
- `m3_test`/`m4_test`/`flow_test` remain fully passing (450/450 total). No production saves modified.