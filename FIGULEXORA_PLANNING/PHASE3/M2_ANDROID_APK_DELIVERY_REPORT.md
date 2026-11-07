# M2 — ANDROID APK DELIVERY REPORT

**Delivered:** `D:\FIGURIXORA\FIGULEXORA_RELEASES\FIGULEXORA_v0.2.0_M2_android.apk`
**Companion guide:** `D:\FIGURIXORA\FIGULEXORA_RELEASES\FIGULEXORA_v0.2.0_M2_INSTALLATION_GUIDE.txt`
**Phase 2 release untouched:** `FIGULEXORA_v0.1.0_android.apk` + its guide · `build/android/figulexora-debug.apk` rebuilt for this delivery (step history: fresh export at 11/8/2026 00:00, 28,998,364 bytes). Both copies are **byte-identical** (hash equality below).

## Verification (all on the delivered file)
| Check | Result |
|-------|--------|
| File exists / readable | ✅ |
| File size | 28,998,364 bytes (~27.7 MB) |
| SHA-256 | `20A15EECF428917BCF4363A1676D3182C3C0D07607BBB873130063D52642D2B0` |
| Matches build output | ✅ `build/android/figulexora-debug.apk` SHA-256 identical |
| Package ID | ✅ `ph.educ.figulexora` |
| versionName / versionCode | ✅ 0.2.0 / **2** |
| minSdk / targetSdk | ✅ 24 / 36 |
| Orientation | ✅ `android:screenOrientation=0` (LANDSCAPE) |
| ABI | ✅ arm64-v8a only (`lib/arm64-v8a/*.so`) |
| Permissions | ✅ none (`<uses-permission>` — zero entries) |
| Renderer metadata | ✅ `org.godotengine.rendering.method = mobile` |
| Zip integrity | ✅ 213 entries, zero bad CRC |
| Source-doc / planning-doc leakage | ✅ none found in APK listing |
| Signature | ✅ apksigner: v2 + v3 valid, signer CN=Godot (engine debug cert), RSA 2048 — self-signed **debug** key, not a release key |
| Export log | ✅ `ERROR`-free (`--export-debug`, DONE at all stages) |

## Not done (by design)
- No physical device run — see M2_DEVICE_TEST_CHECKLIST.md. **No claim of device success is made.**
- No release keystore (never created; not in this milestone).
- Nothing uploaded anywhere; Google Drive step is yours.
- No PNG/screenshots embedded in this APK beyond what's shipped in the app (splash/home/… SVGs) — verified via listing.

## Storage layout (post-delivery)
```
FIGULEXORA_RELEASES\
  FIGULEXORA_v0.1.0_android.apk            (Phase 2, untouched — SHA-256 567A8A…D906B7)
  FIGULEXORA_v0.1.0_M2? no — replaced by:
  FIGULEXORA_v0.2.0_M2_android.apk         (this delivery, SHA-256 20A15E…642D2B0)
  FIGULEXORA_v0.2.0_M2_INSTALLATION_GUIDE.txt
build\android\figulexora-debug.apk         (identical copy of this delivery)
```

## Install path (Drive, no cable)
Upload `FIGULEXORA_v0.2.0_M2_android.apk` to Drive → open Drive on phone → download → open file → allow install from source → Install. The guide file explains each step and lists what's new in M2 and known limitations (single question wired, flat PoC art, device unverified).
