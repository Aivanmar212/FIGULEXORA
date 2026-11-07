# WORKSPACE AND FILE AUDIT — FIGULEXORA

**Date:** 2026-11-07
**Scope:** Read-only audit of the FIGURIXORA workspace and all known existing project locations. No files were modified, moved, renamed, or deleted.
**Mode:** PLAN / READ-ONLY

---

## 1. Workspace root determination

| Item | Value |
|------|-------|
| Workspace root (absolute) | `D:\FIGURIXORA` |
| Determined from | Current working directory of the OpenCode session (`D:\FIGURIXORA`) |
| Workspace folder name | `FIGURIXORA` (intentionally different from the application name `FIGULEXORA`) |
| Is git repository | **No** |
| Existing `project.godot` | **None** at workspace root |
| Existing source code | **None** at workspace root |
| Existing assets | **None** at workspace root |
| Existing Android config | **None** at workspace root |

**Conclusion:** the FIGURIXORA workspace is a fresh document container, not an existing application. All application code and assets are candidates for reuse only from `D:\TAGORA_dev` (see §5), not from this workspace.

The workspace folder was NOT renamed (and must not be).

---

## 2. Source documents — existence, size, timestamps

Both expected files exist at the expected relative paths inside `D:\FIGURIXORA`. No substitutions were made.

| # | File | Relative path | Absolute path | Size (bytes) | Modified |
|---|------|---------------|---------------|--------------|----------|
| 1 | Blue Yellow Y2K Project Presentation.pdf | `./Blue Yellow Y2K Project Presentation.pdf` | `D:\FIGURIXORA\Blue Yellow Y2K Project Presentation.pdf` | 40,273,764 (≈40.3 MB) | 2026-11-07 9:48:23 PM |
| 2 | TAGORA_10_SESSIONS-REVISED.docx | `./TAGORA_10_SESSIONS-REVISED.docx` | `D:\FIGURIXORA\TAGORA_10_SESSIONS-REVISED.docx` | 3,237,888 (≈3.2 MB) | 2026-10-25 9:23:06 PM |

### File integrity notes

**PDF (Source 1):** opens and parses cleanly with PyMuPDF. 8 pages, all exactly 1440×810 pt (i.e., 16:9 landscape). Text extraction succeeded on all 8 pages (most content is inside rendered images, not text). Page renders were inspected visually at high DPI.

**DOCX (Source 2):** `word/document.xml` parses cleanly; full text was extracted (926 non-empty lines / ≈78.9 K chars). However, **all three embedded media files have unrecoverable CRC-32 checksums** (`word/media/image1.png`, `image2.png`, `image3.png`). The images are referenced from a header (`word/header1.xml`, a centered picture ≈690640×684000 EMU, `behindDoc`) and possibly body anchors, but they cannot be decoded as-is. **No image content from the DOCX could be recovered.** Text content is complete and is the authoritative educational source.

DOCX metadata (from `docProps/core.xml` / `app.xml`):

| Field | Value |
|-------|-------|
| Creator | Dean Marcho Rosal |
| Last modified by | Infinix X6528 |
| Created | 2026-10-16T14:47:00Z |
| Modified | 2026-10-25T03:24:50Z |
| Application | WPS Office 16.0 |
| Pages / Words | 32 pages / 13,273 words |
| Title/subject | (none set) |

**Neither source document was modified.** Both were read only.

---

## 3. Historical project location: `D:\TAGORA_dev` (inspected, NOT modified)

`D:\TAGORA_dev` exists and is accessible. It is an existing Godot application — the historical development environment for this project. It was inspected read-only (top-level listing, `project.godot`, `export_presets.cfg`, `IMPLEMENTATION_REPORT.md`, scene/script/data inventories). Nothing was written, renamed, or deleted there.

### 3.1 What it is

- Godot 4.7 project, `config/name = "TAGORA"`, version 0.1.0
- Description: "TAGORA - The Great Language Adventure. Learn Simile, Metaphor and Personification through a jungle adventure."
- Features: `PackedStringArray("4.7", "Mobile")`
- Renderer: `rendering/renderer/rendering_method="mobile"`
- **Viewport 1080×1920 (portrait)**, stretch mode `canvas_items`, aspect `expand`
- `display/window/handheld/orientation = 1` (portrait)
- Android export preset exists: `export_presets.cfg`, `platform="Android"`, `export_path="build/android/tagora-debug.apk"`, arm64-v8a only, package `com.tagora.tagora`, **`screen/orientation="portrait"`**, debug keystore empty
- `boot_splash/show_image=false`

### 3.2 Structure and scale (excluding `build\` backup snapshots and `.godot\` cache)

- 23 `.tscn` scenes under `scenes/` (main, home, map, mission, session, learn, explore, practice, reward, completion, badges, bag, progress, settings, story, how_to, mode, name, survivor, adventure, lessons)
- ≈86 GDScript files under `scripts/` (autoload managers, UI screens, 3D world: terrain/biomes/map/player)
- Data-driven JSON under `data/`: `sessions.json` (10 sessions), `questions/{simile,metaphor,personification,mastery}.json` (95 PLAY questions: 30/30/30/5), `missions/missions.json`, `badges/badges.json` (5 badges), `items/items.json`, `characters.json` (**only 3 characters: explorer/scientist/medic**), `story.json`, `lessons/lessons.json`, `world/*.json`
- Assets: SVG characters/badges/icons/items/backgrounds/audio (≈12 audio files), `map.png`
- `tools/`: headless test harnesses — `compile_check_scene.tscn`, `reliability_test.tscn`, `boot_test.tscn`, `session_flow_test.tscn` (per `IMPLEMENTATION_REPORT.md`, self-reported: 86 scripts compile clean, 27 reliability checks pass, 79 boot checks pass, 33 session-flow checks pass — **these were NOT re-executed or independently verified by this audit**)
- Multiple `build\backup_*` snapshot directories from prior migration passes

### 3.3 Real player save (observed by prior work, not modified now)

`%APPDATA%\Godot\app_userdata\TAGORA\tagora.cfg` — prior report records a real save (name "Aivan", survivor "scientist", 235 points, Simile 10/30 + Metaphor 10/30 complete, badges jungle+river, 4 items). **Not opened, copied, hashed, or altered in this audit.**

### 3.4 Reusability verdict (preview — details in reports 7, 8 and 10)

- Reusable with adaptation: data model (sessions.json, questions/*.json, missions, save schema), QuizPanel + screen framework (`tagora_screen` base, `wood_button`, `ui_theme`, `palette`), 3D world (terrain, biomes: jungle/river/repair/summit, map, level markers), autoload managers (Save/Progress/Question/Audio/Narration/Game/WorldDirector), headless test harnesses.
- NOT directly reusable as-is: **entire project is portrait** (viewport, handheld orientation, Android preset `screen/orientation="portrait"`) vs. the strict FIGULEXORA landscape requirement; branding is "TAGORA" (must become FIGULEXORA for the final build); assets are SVG/placeholder-grade vs. the rich illustrated Y2K art shown in the PDF.
- **Instruction: never overwrite or delete `D:\TAGORA_dev`.** Any reuse must be via deliberate copy into the new project structure, not in-place edits, and only after user approval of this audit.

---

## 4. New project inventory (`D:\FIGURIXORA`)

| Kind | Present? |
|------|----------|
| Source documents (2) | ✔ |
| `FIGULEXORA_PLANNING/` (this audit output) | ✔ (created by this audit) |
| `project.godot` | ✘ |
| Scene files | ✘ |
| GDScript | ✘ |
| Art/audio assets | ✘ |
| Android config / keystores | ✘ |
| Version control | ✘ (folder is not a git repo) |

---

## 5. Environment verification (evidence collected)

| Item | Evidence |
|------|----------|
| Godot 4.7.2 stable console build | `C:\Godot\Godot_v4.7.2-stable_win64_console.exe` — **exists** (file probe returned True) |
| Python | 3.12.2 available; PyMuPDF (pymupdf 2.1) installed to a **temporary isolated folder** (`%TEMP%\opencode\pylibs`) solely to inspect the PDF; not added to the system Python |
| PDF page geometry | 8 pages × 1440×810 pt = 16:9 landscape |
| DOCX integrity | text OK; 3/3 embedded media CRC failures |

---

## 6. Audit status summary

| Audit item | Status |
|------------|--------|
| Workspace root confirmed | ✔ `D:\FIGURIXORA` |
| Both source files found at expected relative paths | ✔ |
| Absolute paths recorded | ✔ (§2) |
| File sizes / modification dates recorded | ✔ (§2) |
| All 8 PDF pages inspected (text + rendered images) | ✔ |
| Complete DOCX text extracted and inspected | ✔ (images unrecoverable, §2) |
| Existing project located and inventoried | ✔ `D:\TAGORA_dev` (portrait, Godot 4.7) |
| FIGURIXORA workspace = new project | ✔ |

**No test suites were executed. No production code was written. Nothing outside this `FIGULEXORA_PLANNING/` directory was created.**
