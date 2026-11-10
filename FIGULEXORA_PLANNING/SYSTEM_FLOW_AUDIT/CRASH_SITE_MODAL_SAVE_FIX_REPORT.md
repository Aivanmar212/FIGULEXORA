# CRASH_SITE_MODAL_SAVE_FIX_REPORT

**Date:** 2026-11-08  
**Project:** `D:\FIGURIXORA` (Godot 4.7.2, `config/name=FIGULEXORA`)  
**Scope:** Correct CRASH SITE first-time UX to a **Plane Crash story modal overlay on the World Map** (not an immediate Jungle Mission scene change) and apply a **versioned, backward-compatible, controlled save migration** for affected legacy profiles.  
**Safety:** Production saves **not modified** during diagnosis/tests/captures. QA-isolated tests used `--qa-fresh-profile --qa-fresh-reset` (QA save path `user://figulexora_qa_fresh.cfg`). No unrelated gameplay, educational content, scoring, progression, or other adventure mission logic changed.

## 1. Read-only production diagnosis (actual runtime state)

Inspected **read-only** (no writes):

| Path | Size | Last write | Loaded by app |
|---|---:|---|---|
| `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.cfg` | 434 B | 2026-11-08 10:29:04 PM (local) | Yes (project `config/name=FIGULEXORA` → `user://` under `FIGULEXORA`) |
| `%APPDATA%\Godot\app_userdata\FIGULEXORA\figulexora.v1.bak.cfg` | 314 B | 2026-11-08 12:11:43 AM | backup |
| `%APPDATA%\Godot\app_userdata\Figulexora\figulexora.cfg` | 434 B | present (separate path) | not the canonical project path |

**Production profile (`FIGULEXORA\figulexora.cfg`) observed values:**
- `meta.schema = 2`
- `profile.name = "sd"`, `profile.survivor = "dimple"`, `profile.mode = "solo"`, `profile.has_profile = true`
- `profile.intro_seen = true`
- `profile.crash_story_seen = true` (**field exists/persisted**)
- `profile.intro_lesson_page = 0`, `profile.story_complete = false`
- **No gameplay progress evidence:** `progress.points/correct/wrong/answered/best_streak/streak = 0`; no `[levels]`, `[sessions]`, `[badges]` activity sections with progress; `[group] players=[]`

**Conclusion:** The affected profile has `crash_story_seen` **already persisted as `true`** (legacy schema 2) alongside `intro_seen=true` and **no mission gameplay progress**. This is consistent with the previously incorrect migration/state path persisting `crash_story_seen=true` before the UX/state separation was fully corrected. A prior code-only fix that only handled *missing-key* inference cannot repair this already-persisted value; therefore the first-time CRASH SITE tap could still follow the “already seen” branch and open the Jungle Mission (Simile) map directly. The running app loads the `FIGULEXORA` `user://` profile above.

## 2. Root cause / legacy persisted flag

1. **Legacy persisted state:** `crash_story_seen=true` was written into existing saves (schema 2) in the ambiguous/broken case where intro lessons had completed (`intro_seen=true`) but the Plane Crash story had not been legitimately confirmed in the intended client flow, and no gameplay progress existed.
2. **UX regression risk:** World Map routed CRASH SITE by `SaveService.crash_story_seen()`; a persisted `true` caused an immediate route to the Simile mission map (no story modal).
3. **Required UX:** Client flow requires the Plane Crash story as a **modal overlay on the visible World Map** before Jungle Mission for first-time interaction; the story must not initially navigate to a separate Jungle Mission screen.

## 3. v3 migration strategy (controlled, backward-compatible)

**File:** `scripts/services/save_service.gd` — schema bumped **v2 → v3** (`SCHEMA_VERSION=3`, marker `crash_story_migrated_v3`).

**On load (`_load`):** if stored schema `< 3`, make a one-time `.bak` (existing behavior), run `_migrate_to_latest(from_schema)`, set schema to 3, ensure defaults, flush. `_migrate_to_latest` runs once per profile (guarded by `crash_story_migrated_v3`).

**Controlled recovery rule (v3):**
- If `crash_story_seen == true` **and** `intro_seen == true` **and** there is **no gameplay-progress evidence**, set `crash_story_seen = false` and record `meta.crash_story_v3_action = "cleared_no_progress"`. This repairs the ambiguous/affected legacy case (including the observed production profile shape) so the player sees the required Plane Crash modal once.
- Otherwise **preserve** `crash_story_seen` and record `meta.crash_story_v3_action = "preserved"`.

**Progress evidence (raw-config, safe during load, no `Content` dependency):** `progress.answered/correct/wrong/points > 0`; any `[levels]` entry with `cleared/attempts/wrong`; any `[sessions]` entry with `learn/explore/simulate/ending_seen/practice_stars`; any earned `[badges]`; any `[group].players` entry with `answered/points/correct/earned`.

**Non-goals / guarantees:**
- Does **not** infer story completion from `intro_seen`.
- Does **not** blindly reset all returning players.
- Does **not** modify unrelated progress, scores, names, survivors, mode, badges, mission completion, group data, or settings (verified by tests).
- Missing-key default remains `crash_story_seen=false` (states independent).

**Ambiguity (documented):** Historical saves cannot perfectly distinguish “story legitimately confirmed then quit before any recorded gameplay” from the corrupted persisted-true case. The chosen controlled recovery clears `crash_story_seen` **only** when there is no gameplay-progress evidence; a legitimately story-confirmed player who made **zero** recorded gameplay progress may be asked to view the modal again once. This is an acceptable, conservative recovery to restore the required client flow for affected profiles.

## 4. Modal implementation

**New reusable component:** `scripts/ui/crash_story_modal.gd` (`class_name CrashStoryModal`, `extends Control`)
- Full-rect control, `mouse_filter = STOP`; **dim overlay** `ModalDim` (`MOUSE_FILTER_STOP`, blocks map input) keeps World Map visible underneath.
- Centered parchment panel with approved DOCX/PDF story hierarchy: FIGULEXORA title/subtitle, “THE PLANE CRASH — START OF THE ADVENTURE” banner, **verbatim approved story text** (DOCX §S1/PDF p5 wording already used by `story_screen.gd`), mission line, “Are you ready to begin?”, prominent **`YES!`** (`YesButton`) and **`BACK`** (`BackButton`).
- `ScrollContainer` (`StoryScroll`) for readability/Android fit; optional existing `explorer_hero.svg` artwork reused if present.
- Signals: `confirmed`, `closed`. Confirmation sets `crash_story_seen=true` **only** on `YES!` and prepares Flow for Simile mission map; `BACK` emits `closed` without marking story complete. **No duplicate story content path**; `scenes/story/story.tscn` + `story_screen.gd` remain functional/compatible.

**World Map integration:** `scripts/screens/world_map_screen.gd`
- Adds `ModalLayer` (layer 20). First-time CRASH SITE (`!SaveService.crash_story_seen()`): calls `_show_crash_story_modal()` (shows modal overlay, keeps World Map/current scene). Does **not** `change_scene` to Jungle Mission/story.
- `BACK/close`: removes modal, remains on World Map, `crash_story_seen` unchanged.
- `YES/confirm`: removes modal, persists confirmation (via modal), opens `res://scenes/mission_map/mission_map.tscn` for `simile` session 1.
- Returning player with `crash_story_seen==true`: CRASH SITE opens Simile mission map directly (no unnecessary repeat). Other markers/mission routing unchanged.

## 5. Before-and-after navigation

| Scenario | Before (observed risk) | After (corrected) |
|---|---|---|
| First-time CRASH SITE tap (`intro_seen=true`, `crash_story_seen=false`, including recovered affected legacy) | Could immediately open Jungle Mission/Simile map (persisted/misrouted state) | **World Map stays visible → Plane Crash story modal overlay opens**. Jungle Mission **not** opened. |
| Modal `BACK`/close before confirm | N/A / depended on path | Modal closes, **remain on World Map**, `crash_story_seen=false`; reopening CRASH SITE shows modal again. |
| Modal `YES!`/CONTINUE | N/A / separate scene path | Modal closes → **Jungle Mission — Simile map** (`MissionMapScreen`, `Flow.figure=simile`, session 1), `crash_story_seen=true`. |
| Returning player with genuinely completed story/progress evidence | Direct to Simile map (intended) or affected by bad persist | **CRASH SITE → Simile mission map** directly (no unnecessary repeat); v3 preserves progressed states. |
| Affected legacy schema 2 profile, `intro_seen=true`, `crash_story_seen=true`, no gameplay progress | Persisted true could skip story | **v3 controlled recovery** sets `crash_story_seen=false` on load (one-time marker), enabling modal once; identity/profile data preserved. |
| Other mission/adventure markers | — | **Unaffected** (verified). |

## 6. Visual evidence (actual GUI captures)

Captured with **GUI** `Godot_v4.7.2-stable_win64.exe`, QA-isolated setup (`--qa-fresh-profile --qa-fresh-reset`), no production saves modified (`err=0`):

- `SYSTEM_FLOW_AUDIT\screenshots\crash_site_modal\01_world_map_before_crash_site.png` — World Map before tapping CRASH SITE (crash story required).
- `SYSTEM_FLOW_AUDIT\screenshots\crash_site_modal\02_world_map_plane_crash_modal_open.png` — **World Map with Plane Crash modal open** (overlay; dim background; modal blocks input).
- `SYSTEM_FLOW_AUDIT\screenshots\crash_site_modal\03_modal_scrolled_bottom.png` — Modal after scrolling to bottom (scroll container exercised).
- `SYSTEM_FLOW_AUDIT\screenshots\crash_site_modal\04_world_map_after_close_no_confirm.png` — World Map after closing without confirmation.
- `SYSTEM_FLOW_AUDIT\screenshots\crash_site_modal\05_jungle_mission_after_yes.png` — Jungle Mission (Simile) after `YES!` confirmation.

## 7. Test results (QA-isolated, all pass)

**Suites executed (headless, `--qa-fresh-profile --qa-fresh-reset`):**

| Suite | Checks | Failed | Exit |
|---|---:|---:|---:|
| `flow_test` | 34 | 0 | 0 |
| `m3_test` | 146 | 0 | 0 |
| `m4_test` | 163 | 0 | 0 |
| `nav_flow_test` | 49 | 0 | 0 |
| `nav_stabilization_test` | 86 | 0 | 0 |
| **Total** | **478** | **0** | **0** |

**Baseline:** preserves existing 450-check baseline intent and adds assertions (net +28 across nav suites for modal UX + schema v3 migration/affected-profile coverage). `m4_test` schema assertion updated to **v3** to reflect the intentional, documented migration bump.

**New/updated coverage (required cases):** first-time CRASH SITE opens **modal over World Map** (not Jungle Mission); World Map remains underneath; modal dim `MOUSE_FILTER_STOP` blocks background interaction; `YES` closes modal and opens Simile map; `BACK` closes modal without completing story; reopening after `BACK` shows modal again; intro lessons do not complete crash story; **legacy affected save migration** (v3a: `crash_story_seen=true,intro_seen=true,no progress` → cleared; v3b–d: legitimate/progress-evidence cases preserved; identity/progress/badges/group preserved); legitimately completed returning players do not unnecessarily repeat; other adventure markers/mission routing remain functional.

## 8. Confirmation: other mission flows remain intact

- `nav_flow_test` REQ8 + marker routing checks: Simile/Metaphor/Personification (and related mission path routing) unaffected by modal/migration changes.
- Session progression, mastery/finale routing, SIMULATE/PLAY rules, scoring, and educational content unchanged.
- `flow_test`, `m3_test`, and full `m4_test` (including all 95 PLAY items automated path) remain **100% passing**.
- Production save data was **not modified** by this work; v3 migration is applied only by the app load path (controlled, one-time marker, conservative).

## Files changed (this fix)

| File | Purpose |
|---|---|
| `scripts/ui/crash_story_modal.gd` | New reusable Plane Crash story modal overlay (dim blocks input, scrollable, approved story, `YES!`/`BACK`, signals). |
| `scripts/screens/world_map_screen.gd` | CRASH SITE opens modal overlay on World Map for first-time; completed path direct to Simile mission map; modal handlers. |
| `scripts/services/save_service.gd` | Schema **v3**; `_migrate_to_latest`/`_has_any_gameplay_progress` controlled legacy recovery; preserves legitimate progressed players/identity/progress. |
| `tools/nav_flow_test.gd` | Modal-over-World-Map assertions (REQ1–REQ8 modal UX, background-blocking, resume). |
| `tools/nav_stabilization_test.gd` | Modal crash-flow updates + schema v3 migration tests (affected/recovery, preserved progress, identity/badges/group). |
| `tools/m4_test.gd` | Schema assertion updated to v3 (intentional). |
| `tools/shot_runner.gd` | `--capture-crash-site-modal` GUI evidence capture (QA-isolated, dev-only). |