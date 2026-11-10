# Android Export Audit — Phase 5

**Date:** 2026-11-09 · Project `D:\FIGURIXORA` · Godot 4.7.2-stable · Preset: `Android`

## 1. Export configuration (verified)

| Item | Value | Verdict |
| :--- | :--- | :--- |
| Command | `Godot_v4.7.2-stable_win64_console.exe --headless --path D:\FIGURIXORA --export-release "Android" PILOT_DELIVERY/FIGULEXORA_v1.0.3_ACCEPTED_android.apk` | ✅ ran (build-tools 35.0.1) |
| Preset path | `PILOT_DELIVERY/FIGULEXORA_v1.0.3_ACCEPTED_android.apk` (was `..._v1.0.2_UI_FINAL_…` — updated for new candidate, §3) | ✅ |
| Filter | `export_filter="all_resources"`, `exclude_filter="FIGULEXORA_PLANNING/*,docs/*,tools/*,*.md,*.pdf,TAGORA_10_SESSIONS-REVISED.docx"` — planning/tooling/docs excluded; everything else (inkl. `external_assets`) included by default | ✅ |
| Gradle | `gradle_build/use_gradle_build=false`, `export_format=0` (template APK path — no custom Gradle, no SDK fetch) | ✅ |
| Rendering | `renderer/rendering_method="mobile"`, `textures/vram_compression/import_etc2_astc=true` | ✅ Mobile ARM renderer, ETC2/ASTC |
| Orientation/display | 1920×1080, `canvas_items` + `expand`, `handheld/orientation=0`, preset `orientation="landscape"`, `immersive_mode=true`, `support_small/normal/large/xlarge=true` | ✅ Landscape Android |
| XR | `xr_features/xr_mode=0` | ✅ no XR |
| App ID/name/icon | `package/unique_name="ph.educ.figulexora"`, `package/name="FIGULEXORA"`, `config/icon="res://assets/ui/app_icon.svg"` (+ adaptive `res/mipmap-anydpi-v26/icon.xml`, `icon_foreground.webp` in APK) | ✅ |
| Versions | project `1.0.3-pilot` / preset `version/name="1.0.3-pilot"`, `version/code=6` (§3) | ✅ consistent |
| Architectures | `arm64-v8a=true`, others false; APK contains `lib/arm64-v8a/libgodot_android.so` + `libc++_shared.so` **only** | ✅ verified ARM64 |
| Permissions | `aapt dump permissions` → only `package: ph.educ.figulexora` line — **no `INTERNET`/dangerous permissions requested**; offline by design | ✅ |
| Autoloads/APIs | `SaveService`, `Content`, `ThemeBootstrap`, `AudioManager` — all local GDScript; no network calls in `scripts/` | ✅ no external API |
| Encryption | `encrypt_pck=false`, `encrypt_directory=false` | ✅ |
| Templates | `4.7.2.stable` installed (`android_debug.apk`, `android_release.apk`) | ✅ |

## 2. Prior APKs (context)

| File | Size | Built |
| :--- | :--- | :--- |
| `FIGULEXORA_v1.0.0_PILOT_android.apk` | 55,787,792 | 2026-11-09 01:55 |
| `FIGULEXORA_v1.0.1_VISUAL_PILOT_android.apk` | 55,804,176 | 2026-11-09 09:49 |
| `FIGULEXORA_v1.0.2_UI_FINAL_android.apk` | 53,997,361 | 2026-11-09 12:27 (pre-Phases 2–4) |
| **`FIGULEXORA_v1.0.3_ACCEPTED_android.apk`** | **54,017,841** | 2026-11-09 16:21 (this build — Phases 1–4) |

Size delta +20 KB vs v1.0.2 is the compiled new code (stages, states, helpers) — plausible, no asset bloat. Note: `external_assets/` (246 MB raw nature pack) is **not** ballooning the APK (Godot packages referenced/imported resources only).

## 3. Versioning decision (documented, no silent change)

- **Before:** `project.godot config/version="1.0.1-pilot"` vs preset `1.0.2-pilot / code 5` (skewed; last shipped `1.0.2` predated Phases 2–4).
- **After:** `project.godot="1.0.3-pilot"`, `preset version/name="1.0.3-pilot"`, `version/code=6`, `export_path="…_v1.0.3_ACCEPTED_…"`.
- **Rationale:** patch bump (Phases 2–4 are UI/animation/acceptance — no breaking change, same package) + monotonic code increment required for a distinct release. Package identity (`ph.educ.figulexora`) preserved — this is an update, not a migration.
