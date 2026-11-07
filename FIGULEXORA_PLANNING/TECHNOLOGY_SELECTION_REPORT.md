# TECHNOLOGY SELECTION REPORT — FIGULEXORA

**Compare:** Primary candidate stack vs Unity 6 (URP) controlled-comparison alternative.
**Local evidence:** Godot 4.7.2 stable console build at `C:\Godot\Godot_v4.7.2-stable_win64_console.exe` (exists); a production-scale Godot project (`D:\TAGORA_dev`, portrait, Godot 4.7, Mobile renderer) with passing self-reported test harnesses — see report 1 §3.

> Note: live web verification of the newest Godot release line was not performed in this session; claims are grounded in the installed 4.7.2 and the project files. Technical-risk items are flagged for Phase-2 validation rather than asserted as absolute.

---

## 1. Candidate stack (proposed)

| Layer | Choice | Role |
|-------|--------|------|
| Engine | **Godot 4.x stable (≥4.7)** | Game/application engine |
| Language | **GDScript** | Primary programming (typed GDScript) |
| 3D production | **Blender** → **GLB/glTF** | Environments, characters, props, animations |
| 2D graphics | **Krita / SVG** | Key art, UI paint, icons, badges |
| Audio | WAV/OGG (existing) + Android TTS via `DisplayServer.tts_*` | Narration, SFX, music |
| Version control | **Git** | Source control (new repo in new project folder) |
| Packaging | **Android APK (debug/test) → AAB (release)** | Deployment via Godot Android export templates |
| AI-assisted dev | **OpenCode** | This agent |
| Fallback / comparison | **Unity 6 + URP** | Controlled prototype comparison only |

**Explicitly excluded from the main app:** Flutter, Vite, Three.js — no documented reason exists to introduce them; the presentation mockups are image references, not web artifacts. The PDF itself shows a self-contained illustrated game; offline-first Godot fits; nothing web-based is required. (If a companion marketing/study-web page is ever requested, it becomes a separate deliverable with its own justification — not this app.)

---

## 2. Godot Mobile vs Compatibility vs Forward+ (Android)

FIGULEXORA = hybrid 2D/3D landscape Android app with illustrated 3D terrain (jungle/river/repair/summit), many transparent 2D HUD sprites, shadows limited, no heavy shading.

| Dimension | Mobile renderer | Compatibility renderer | Forward+ |
|-----------|-----------------|------------------------|----------|
| API baseline | Vulkan (Mobile) — Godot 4 default for new mobile projects | OpenGL ES 3.0 | Vulkan (Desktop) |
| Target devices | Modern Android (Vulkan) | Very old/low-end Android only | Desktop-class GPUs |
| Features | SDFGI(no), SSAO(no in mobile), lightmaps, decals(limited), screen-space effects limited but many 3D features incl. clustered lighting | Full Godot 3-style GL ES3 subset; no clustered lighting/Forward+ features | Fullest quality set |
| Performance goal | ≈ Full quality 3D scenes at low overhead; what `D:\TAGORA_dev` uses (`renderer/rendering_method="mobile"`, `Mobile` feature tag) | Best raw compatibility/perf ceiling on ancient devices; weakest visuals | Not for Android target here |
| ASTC texture compression | yes (Mobile+) | ETC2 | n/a |
| Editor on Windows | full | full | full |
| Existing TAGORA_dev assets/shaders | authored/validated against `mobile` | would risk shader/light mismatches | n/a |

**Recommendation: Godot Mobile renderer** (continue from TAGORA_dev), with these gates:
1. Phase-2 proof of concept on a minimum-spec physical Android device (Vulkan support assumed; verify `DeviceCompatibility` logs on install).
2. If field testing shows Vulkan-incapable target devices, add a **Compatibility fallback export** rather than re-architecting; evaluate shader/material deltas then.
3. Keep Compatibility as the contingency, not the default.

---

## 3. Godot vs Unity 6 URP — decision matrix

| Criterion | Godot 4.7 (Mobile) | Unity 6 + URP | Weight | Winner |
|-----------|--------------------|---------------|--------|--------|
| Existing reusable production code (95 questions, 10-session engine, save system, 3D world, tests) | ✔ full reuse | ✘ rewrite | High | Godot |
| Renderer fit for illustrated stylized 3D + heavy 2D UI | Mobile Vulkan, cheap 2D canvas (`canvas_items` stretch) | URP capable but heavier pipeline | High | Godot |
| Landscape Android on a strict budget (capstone timeline) | export presets, small APKs, fast builds | heavier toolchain, licensing overhead | High | Godot |
| Team familiarity (existing workspace logs show Godot fluency) | ✔ | marginal | Medium | Godot |
| Asset interoperability (GLB) | native glTF import | glTF via importer/package | Medium | Godot (slight) |
| 2D authoring speed (SVG/Krita → in-engine) | excellent (SVG import) | fine but slower | Medium | Godot |
| Mobile perf headroom for text/quiz-heavy educational UI | proven in TAGORA_dev | fine | Medium | Godot |
| Long-term ecosystem / store tooling / leaderboard SDKs | fewer 3rd-party SDKs | richer asset store & services | Low | Unity |
| License/cost | MIT, free | free tier w/ conditions; Pro for scale | Medium | Godot |
| Verification velocity (headless tests already built) | ✔ harnesses exist | none yet | High | Godot |

**Decision (proposed, pending user approval): adopt Godot 4.x Mobile.** Unity 6 URP is retained **only** as a controlled comparison in Phase 2: one identical slice — landscape Home → one PLAY question screen with countdown, one illustrated 3D backdrop, and one save round-trip — implemented in Unity strictly to validate the Godot choice, not to extend. If the Unity slice cannot beat Godot on time-to-quality by a documented margin, Godot proceeds. **No production Unity work starts without explicit user approval.**

---

## 4. GDScript vs C#

GDScript (typed) stays: matches 86 existing scripts, faster iteration, no Mono/.NET packaging overhead on Android; performance is irrelevant to quiz logic. C# would be reconsidered only if profiling shows UI/scene hot spots (unlikely) or if shared C# libraries are mandated (not the case).

## 5. Android target configuration (to fix at migration)

| Item | Current TAGORA_dev | FIGULEXORA requirement |
|------|--------------------|-------------------------|
| viewport | 1080×1920 portrait | **1920×1080 landscape** |
| handheld orientation | 1 (portrait) | **landscape (verify value in export dialog; do not guess)** |
| export `screen/orientation` | "portrait" | **"landscape"** |
| package | com.tagora.tagora | new id e.g. `ph.educ.figulexora` (exact id = user decision, RPT-11 §A) |
| versionName/Code | 0.1.0 / 1 | 1.0.0 / 1 at first release |
| arm64-v8a only | ✔ | keep; add x86_64 only for emulator testing if needed |
| keystores | empty | user must supply release keystore (never commit) |
| immersive mode | ✔ true | keep |

## 6. Supporting tooling decisions

- **Blender**: author stylized low-poly environments matching the PDF art (flat-ish shading, saturated palettes); bake lightmaps; export GLB with +Y up preserved; one `.blend` per biome; textures ≤1K/2K.
- **Krita/SVG**: UI nine-patch parchment/wood panels, icons, badges, star/coin FX sprites; export SVG for crispness, PNG for painted art.
- **Git**: new repo under the new project root; `.gitignore` excludes `.godot/`, `build/`, keystores, `user://` saves. Git LFS only if GLB/PNG exceed ~5 MB thresholds collectively.
- **OpenCode**: planning + implementation assistance; no production code until audit approved.

## 7. Risks carried forward (see report 11)

R-04 renderer fallback on old devices; R-05 TTS voice availability per Android device; R-07 export-template/keystore setup undocumented for release; R-08 GLB art pipeline discipline (scale/origin/materials) needed to avoid the "SVG placeholder art vs PDF-grade illustration" gap.
