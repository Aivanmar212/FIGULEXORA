# PHASE 1 — TECHNICAL ARCHITECTURE AND ADRs

Expands report 8 to implementation detail. **Nothing below is implemented yet; all items are proposals to ratify or amend** (§A ratification approved direction A1–A19; remaining specifics are 🔴 marked).

---

## ADR-001 — Engine: Godot 4.x (≥4.7) Mobile renderer
- Status: **proposed (approved direction §A.6–A.8) — ratification of this ADR = GO for Phase 2**
- Context: TAGORA_dev proves the engine path on Android (Mobile renderer, 4.7.2 installed). Unity 6 URP comparison **skipped per approved §C.4**.
- Consequences: Vulkan Mobile assumed; Compatibility fallback exists only if Phase-2 device test fails (🔴 D-20); shaders limited to Mobile-supported features; clustered lighting/windows-specific features avoided.
- Rejected: Unity (timeline, rewrite), Flutter/Vite/Three.js (no requirement), Godot Forward+ (desktop-only target mismatch).

## ADR-002 — Landscape-only 16:9 at 1920×1080; `canvas_items` + `expand`
- Status: ratified §A.3/A.4 + this spec. All screens anchor full-rect; safe-area insets `SAFE=40` minimum on short edges, wider on 21:9.
- Device coverage: 16:9 reference; 18.5–21:9 expands side margins with extended art; 16:10/4:3 tablets get vertical reflow; nothing may rely on portrait stacking.
- Rejected: `viewport` stretch (blurry text), fixed 1280×720 (small Android touch targets at 6–7″ phones).

## ADR-003 — Data-driven content (JSON) with source tagging
- Content lives in `data/*.json`; screens never carry question/answer literals.
- Every entry tagged `source: docx_verbatim | docx_derived | non_source` (see PHASE1_CONTENT_MIGRATION_VALIDATION.md §5–6).
- Content schema is versioned (`content_schema_version: 1`); migration rules live in `docs/adr/`.
- Freeze: hashed manifest at content freeze.

## ADR-004 — Scene routing (unchanged pattern)
- `main_bootstrap.gd` → `main.tscn`; `GameManager.SCREENS` registry maps string ids → PackedScene paths; `open_*` helpers encapsulate flow; no direct `get_tree().change_scene_to_file` calls in screens.
- New route: `S_SESSION_COMPLETE = "session_complete"` → `scenes/complete/session_complete.tscn` (§ADR-009).

## ADR-005 — Autoload singletons
| Singleton | Change from TAGORA_dev |
|-----------|------------------------|
| SaveManager | file → `user://figulexora.cfg`; schema v2 retained; `use_test_save/clear_test_save` mandatory in all harnesses |
| ProgressManager | none |
| QuestionManager | add timer-enforcement hook point (`enforce_time_limit`) consumed by HUD |
| AudioManager | none |
| NarrationManager | none (device QA required) |
| GameManager | add `open_session_complete(session_id)`; `to_home()` retained |
| WorldDirector | none |

## ADR-006 — UI layering
- `CanvasLayer` HUD (timer, buttons, scrim) above `SubViewportContainer(3D world)`; 2D-only screens (Home etc.) live in plain Control trees.
- Text rendering: bundled rounded-bold font + heavy display font; **never** engine default font in shipped builds.
- Widget library per report PHASE1-09 (component tree + theming).

## ADR-007 — Save & persistence
- `user://figulexora.cfg` ConfigFile; sections: `profile`, `progress`, `stars`, `badges`, `items`, `group`, `settings`, `meta` (schema_version=2).
- Atomic write: serialize to temp → rename; pre-migration backup written once per schema bump.
- No cloud sync; offline only; no PII beyond the player-entered first name (never displayed externally); `WRITE_BACKUP_ONCE` for migrations.

## ADR-008 — Hybrid 2D/3D rendering
- World map scenes: real-time low-poly 3D (jungle/river/repair/summit) + 2D parchment overlay UI; adventure map = stylized 2D illustrated parchment (not 3D).
- Mission scenes: 3D diorama behind 2D HUD; mission backgrounds in the PDF (blue SUV, river, car cockpit) are **2D painted or 3D dioramas? 🔴 D-21** — recommend: 3D dioramas for Jungle/River/Repair to reuse existing world work; 2D painted cockpit for Mastery (simpler, cockpit interiors in GLB are costly). User decision.

## ADR-009 — Session-complete interstitial
- New screen `session_complete.tscn`; reads `sessions.json → ending{title, lines, next_session, next_label}`; shows badge grant when session is S6/S9 (via `ProgressManager.grant_badge()`); routes to `next_session`'s hub, or to `S_MAP` for figures end, or `S_COMPLETE` for S10.
- Closes TAGORA_dev gap #1; new test `session_ending_test.tscn` asserts all 10 routes.

## ADR-010 — Timer honesty
- `top_bar` renders a countdown from per-question `time_limit`; on zero → treated as a wrong answer ("Try again!" + hint), level never auto-advances, no hearts, retry unlimited. SIMULATE: no timer widget.

## ADR-011 — Test strategy binding
- All harnesses run headless with isolated saves (`save_guard`); results reported as executed/passed, never self-certified — see PHASE1-10.
- New: `landscape_smoke_test`, `timer_test`, `session_ending_test`, `content_diff` (95-item), `save_migration_test`.

## ADR-012 — Android build
- Debug APK for dev; AAB for Play; keystore user-held; build outputs untracked; checksums logged at release.

## ADR-013 — Excluded from v1.0 (explicit)
- Cloud, accounts, leaderboards, ads, analytics, multiplayer/online group, iOS, desktop ports, difficulty system, hearts.

## Dependency graph (module level)
```
main.tscn → main_bootstrap → GameManager ─┬→ screens/* (data-driven via GameData)
                                          ├→ WorldDirector → SubViewport(3D: biomes, map, player)
                                          ├→ QuestionManager ← data/questions/*.json
                                          ├→ ProgressManager ← SaveManager ← user://figulexora.cfg
                                          └→ NarrationManager/AudioManager
```

## What must be true before Phase 2 starts
1. This report approved; ADRs 001–013 ratified or amended.
2. 🔴 D-01 (app id), D-03 (keystore custody), D-20 (Kompat fallback y/n), D-21 (diorama strategy) answered.
3. Empty skeleton on disk (done) + `.gitignore` + git init (Phase 2).
