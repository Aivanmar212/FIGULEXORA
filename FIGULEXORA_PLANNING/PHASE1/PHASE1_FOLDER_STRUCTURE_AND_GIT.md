# PHASE 1 — FOLDER STRUCTURE AND GIT STRATEGY

## 1. Target layout (skeleton already created in `D:\FIGURIXORA` — empty directories only, no files)

```
D:\FIGURIXORA\
  project.godot                  (Phase 1 output — after this report is approved)
  export_presets.cfg             (Phase 1 output)
  .gitignore
  .gitattributes                 (LFS rules, see §5)
  assets\  art\{characters,backgrounds,ui,badges,items,effects} audio\{sfx,music} fonts\
  data\    questions missions badges items lessons world characters.json sessions.json story.json
  scenes\  main session learn explore practice mission reward completion\ … (23+ screens)
  scripts\ managers ui\screens ui world data test-support\
  shaders\
  tools\   (headless harnesses only; no dev probes)
  docs\    adr\ art-provenance\
  FIGULEXORA_PLANNING\          (audit + Phase 1 docs — preserved; EXCLUDED from APK via export_filter)
  Blue Yellow Y2K Project Presentation.pdf   (untouched, export-excluded)
  TAGORA_10_SESSIONS-REVISED.docx            (untouched, export-excluded)
```

**Rule:** FIGULEXORA project files live directly in `D:\FIGURIXORA` (approved §A.17). No nested `figulexora\` app folder. Planning artifacts and source documents are excluded from export, never deleted.

## 2. What exists right now (verified)
- ✅ Empty directory skeleton (§1) created today
- ✅ FIGULEXORA_PLANNING\PHASE1\ with these documents
- ❌ No `project.godot`, no code, no assets, no git repo yet — Phase 2 will not begin before report approval

## 3. Git strategy (proposed 🟡 — execution in later phases)
| Element | Decision |
|---------|----------|
| Repo | single repo at `D:\FIGURIXORA`; `git init` at Phase 2 kickoff (after this report approved) |
| Default branch | `main`; protected by convention (no direct pushes; Phase gates = tags) |
| Workflow | trunk-based; short-lived branches `phase/<n>-<topic>`; squash-merge; tag `phase-1..phase-8`, `v1.0.0` |
| Remote | **user decision 🔴 D-24**: (a) GitHub private repo (b) local-only + USB backup (c) other. Recommend (a) private for off-machine history |
| `.gitignore` | `.godot/`, `build/`, `*.import` cache is fine to track (Godot tracks imported? — **no**: `.godot/imported/` ignored; `*.import` tracked), `*.log`, `user://*`, `android/.gradle`, keystores (`*.keystore`, `*.jks`), `*.apk`, `*.aab`, `FIGULEXORA_PLANNING/release/**` if any |
| `.gitattributes` | `*.png binary`, `*.glb binary`, `*.ogg binary`, `*.blend binary`; LFS only if repo bloats > 200 MB — then `git lfs track "*.png" "*.glb" "*.blend"`; decision deferred 🟡 |
| Commit style | Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`) |
| Signed commits | optional; user GPG not required |
| Hooks | pre-commit: run `compile_check_scene` (headless) — advisory only |
| Backup | TAGORA_dev is NOT in this repo; separate drive backup advised |
| Submodules | none |
| Secrets | zero secrets in repo — editor prefs, keystores, export passwords excluded |

## 4. Provenance & cleanliness invariants
- No `build/backup_*` parallel copies inside this project (TAGORA_dev's history stays there).
- `.uid` files (`.gd.uid`/`.tscn.uid`) ARE tracked (Godot 4 requirement for stable references).
- Export filter excludes: `FIGULEXORA_PLANNING/**`, `docs/**`, `tools/dev/**`, both source documents.

## 5. Build outputs
`build/android/` (git-ignored): `figulexora-debug.apk`, `figulexora-release.aab`, `figulexora-*.idsig`. Checksum log `docs/build_checksums.txt` at each tagged release (SHA-256).

## 6. Branch/tag map to phases
`phase-1` after this report approved → `phase-2-poc` → `phase-3-core` → `phase-4-content` → `phase-5-art` → `phase-6-integration` → `phase-7-android` → `v1.0.0`.
