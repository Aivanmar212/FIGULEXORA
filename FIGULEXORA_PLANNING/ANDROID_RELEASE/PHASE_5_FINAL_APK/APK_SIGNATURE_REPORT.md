# APK Signature Report — Phase 5

**Command** (with `JAVA_HOME=C:\Program Files\Java\jdk-22`; `JAVA_HOME` env var pointed at invalid `C:\JAVA\bin` by default — corrected for verification only):

```
C:\Android\Sdk\build-tools\35.0.1\apksigner.bat verify --verbose --print-certs
  D:\FIGURIXORA\PILOT_DELIVERY\FIGULEXORA_v1.0.3_ACCEPTED_android.apk
```

## Result: signature valid

```
Verified using v1 (JAR signing): false
Verified using v2 (APK Signature Scheme v2): true
Verified using v3 (APK Signature Scheme v3): true
Verified using v3.1: false
Verified using v4: false
Verified for SourceStamp: false
Number of signers: 1
Signer #1 certificate DN: CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL
Signer #1 certificate SHA-256: 617be2eeee142cdd110df6d480e134dde0d5f999498ef191c2896a83a22f4869
Signer #1 public key SHA-256: b60c5f67d6bf2a18d6ddcd1e3378fa11c54108ae8efd0e8cfa3711453ece6899
Key: RSA 2048-bit
```

- Signer is the **Godot default debug certificate** (`keystore/release="C:/Users/aivan/AppData/Roaming/Godot/keystores/debug.keystore"`, alias `androiddebugkey`) — correct for pilot distribution (not Play Store production).
- v2+v3 verification means the APK installs on stock Android (6+ path; v3/rotation-safe).
- The `idsig` sidecar (431,585 bytes) ships alongside for IDE/Play tooling.
