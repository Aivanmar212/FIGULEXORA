# PHASE 3 — TEST RESULTS (MILESTONE 1)

**Honesty rule:** only executed checks are marked PASS with evidence; everything else is NOT RUN.

## 1. Executed this session
| # | Check | Command/tool | Result |
|---|-------|--------------|--------|
| T-01 | Path resolution (11 paths) | PowerShell Test-Path | ✅ all True |
| T-02 | Headless boot of unmodified project | `godot --headless --quit-after 300` | ✅ ran; zero script errors |
| T-03 | Phase-2 APK unchanged | `Get-FileHash` SHA-256 vs Phase-2 release record `567A8A…D906B7` | ✅ identical |
| T-04 | Content manifest generation | python row-gen: 95 rows emitted | ✅ 95/95 records; timers/types match Phase-1 verified matrix |
| T-05 | Mastery S10 L2 mapping documented (D-16) | manual review of rows | ✅ designation preserved; mapping documented in manifest |
| T-06 | Baseline backup integrity | file count + size | ✅ 35 files ≈ 62 KB copy in build/ |

## 2. NOT RUN / NOT POSSIBLE this session (explicit)
| # | Check | Why |
|---|-------|-----|
| T-10 | Any on-screen redesign | no UI code written yet |
| T-11 | Any 3D Blender export | pipeline not started |
| T-12 | Any audio playback | no audio assets yet |
| T-13 | Android install/runtime | no device connected (as before) |
| T-14 | Performance measurement | no runtime change since Phase-2 PoC |
| T-15 | Save migration v1→v2 | no port applied yet |
| T-16 | content_diff (95 verbatim CI) | validator spec'd; implementation in Phase 4 |
| T-17 | End-to-end playthrough | impossible (content unported) |
| T-18 | Accessibility audit | post-UI implementation |
| T-19 | Editor/APK rebuild after doc edits | docs don't affect the build |

## 3. Baseline freeze evidence (for the record)
- Backup: `D:\FIGURIXORA\build\backup_phase2_baseline_20261107\` (project.godot, export_presets.cfg, .gitignore, .gitattributes, assets/, scenes/, scripts/, shaders/, tools/, docs/, data/)
- Releases copy: `D:\FIGURIXORA\FIGULEXORA_RELEASES\FIGULEXORA_v0.1.0_android.apk` (untouched, hash-verified T-03)
- Build copy: `D:\FIGURIXORA\build\android\figulexora-debug.apk` (untouched)
- TAGORA_dev: read-only throughout; no file modified (no write operation was issued against it)
- Source documents: unmodified (no tool wrote to them)

## 4. What each future milestone must test (preview)
M2: navigation screenshots + boot + no dead buttons (manual checklist) · M3: map node gating, 10+10+10+5 nodes states, scene FPS on device · M4: content_diff 95/95, endings fire once incl. after restart, reliability/session-flow suites, timer expiry paths · M5: progress math, bag pipeline, badge awards · M6: audio prefs persist, loops gapless, mix audit · M7: device matrix, soak, migration, perf budgets, release APK/AAB.
