# PHASE 2 — ANDROID TEST REPORT

**Status: NOT VERIFIED ON A PHYSICAL DEVICE.** No Android device was connected to this machine during Phase 2 (`adb devices` → empty). Per the phase boundary, no device testing was simulated and no result is claimed. Everything below that says "PASS" is from binary analysis of the APK or from the Windows build; everything on-device is "PENDING USER".

---

## 1. Verified from the APK binary (executed, 2026-11-07)
| Check | Command/tool | Result |
|-------|--------------|--------|
| Package ID | aapt dump badging | `ph.educ.figulexora` ✅ |
| versionCode / versionName | same | 1 / 0.1.0 ✅ |
| minSdk / targetSdk | aapt xmltree | 24 / 36 ✅ (~99% device coverage) |
| **screenOrientation** | aapt xmltree | `android:screenOrientation=0` = **SCREEN_ORIENTATION_LANDSCAPE** ✅ (strict landscape as required; portrait impossible without re-flash) |
| Renderer | manifest meta-data | `org.godotengine.rendering.method = mobile` ✅ |
| Permissions | xmltree scan | **zero `<uses-permission>` entries** ✅ (offline app, as designed) |
| glEsVersion / Vulkan | xmltree | GLES 3.0 required; Vulkan level 1/version 4.1.0 required=**false** (Mobile renderer runs if Vulkan absent? — No: Mobile REQUIRES Vulkan; the required=false flag is the Android template default. Old devices may fail to launch → see Compatibility fallback, D-20) |
| Architecture | APK contents | `lib/arm64-v8a/*.so` only ✅ |
| Export filter | APK contents | excludes `FIGULEXORA_PLANNING/`, `docs/`, `tools/`, source PDF/DOCX, logs ✅ |
| Size | filesystem | 28,720,165 bytes (27.4 MiB) ✅ under 45 MB budget |
| Debug signature | preset + editor config | debug-keystore signed (C:\Users\aivan\AppData\Roaming\Godot\keystores\debug.keystore, editor-configured) — **not a release signature** ✅ expected for debug build |
| SHA-256 | Get-FileHash | 567A8A5DA66B35BFBACF4A53E3E66E935F42C3C68DC59987DB87144998D906B7 |

## 2. NOT executed — requires your device (~10 minutes)
1. Enable Developer Options + USB debugging on your phone; connect via USB; accept the RSA prompt.
2. Confirm detection: `C:\Android\Sdk\platform-tools\adb.exe devices` → device listed.
3. Install: `adb install -r D:\FIGURIXORA\build\android\figulexora-debug.apk`
4. Launch "FIGULEXORA" from the app drawer.
5. Checklist (record pass/fail + phone model + Android version here):
   - [ ] Installs and launches without crash
   - [ ] Splash shows; tap advances; auto-advance ~3.5 s works
   - [ ] Home shows points chip (starts at 0 on fresh install)
   - [ ] START THE ADVENTURE → 3D crash site renders (Vulkan works?)
   - [ ] Drag camera orbit; wheel/pinch zoom
   - [ ] START SIMILE MISSION → question screen; timer counts from 10
   - [ ] Tap A (correct) → "Correct! +10 ☆"; CONTINUE → world screen; points chip now 10
   - [ ] Answer B or C → "Try again!" + hint; retry unlimited; no hearts anywhere
   - [ ] Let timer expire → "Time's up! Try again!"
   - [ ] Kill app (force stop) → relaunch → points persist (local save)
   - [ ] Rotate phone 8× → screen stays landscape
   - [ ] Background → foreground (Home button) → resumes without data loss
   - [ ] Uninstall → reinstall → fresh save (0 points)
6. Collect evidence: `adb exec-out screencap -p > %TEMP%\figulexora_splash.png` (and one per screen).
7. Performance: `adb shell dumpsys meminfo ph.educ.figulexora | findstr TOTAL` ; `adb shell gfxinfo ph.educ.figulexora framestats`
8. Log scan: `adb logcat -d | findstr -i "crash\|fatal\|ANR"` → should be empty.
9. If launch fails on an older device (Vulkan missing): report back — Compatibility-renderer debug build will be produced per decision D-20 (separate preset; not automatic).

## 3. Risks flagged for the device test
- **Vulkan availability.** Intel UHD on Windows ran Forward Mobile fine; Android budget GPUs vary. This is the single biggest open risk to the chosen renderer.
- **ETC2/ASTC** compression is required and enabled; some devices only support ETC2 — acceptable (ASTC optional).
- **arm64 only** — a 32-bit-only legacy device cannot install (accepted; D-01-adjacent scope decision).
- **Font rendering variance** across OEM skins (Samsung/Xiaomi) — layout checks needed on at least one non-AOSP skin.

## 4. Verdict
APK artifact: **verified by binary inspection**. Android runtime behavior: **UNVERIFIED**. Do not treat Phase 2 as device-signed-off until §2 passes.
