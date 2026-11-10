# FIGULEXORA — Intro / 3D Avatar Design Audit

**Scope:** opening (splash) screen, character-selection preview, and the shipped 3D survivor assets.
**Engine:** Godot 4.7.2 · **Target:** Android landscape (1920×1080 design canvas).
**Date:** 2026-11-09 · **Author:** visual upgrade pass (Phase A for intro/avatar).

---

## 1. What the brief asks for

| Requirement | Source |
|---|---|
| Premium, immersive opening that feels like entering an adventure | brief §2 |
| High-quality 3D explorer/survivor avatar, rigged, natural idle, breathing, subtle gestures | brief §2, §3 |
| Attractive lighting, shadows, depth, logo, modern START/CONTINUE | brief §2 |
| No static 2D substitute for the 3D avatar | brief §2 (3D avatar requirements) |
| Local assets only, no runtime internet, no unclear licensing | brief §2, §9 |

## 2. Audited state before this phase

### 2.1 Splash screen (`scripts/screens/splash_screen.gd`)
- Full-bleed illustrated SVG backdrop, FIGULEXORA lockup, tagline, progress bar, yellow **CONTINUE** CTA.
- A **2D portrait** of the player's survivor was the hero element. It was visually flat against the sunset backdrop and did not read as a game intro.
- Layout had three stacked vertical spacers that pushed the hero low and let the loading bar sit on top of the illustration's sand band.

### 2.2 Character selection (`scripts/screens/survivor_screen.gd`)
- Large white "SURVIVOR PREVIEW" card on the left was **empty** until a survivor was tapped.
- Only after a tap did a preview node get configured, so the first frame of the screen — the one the player judges — showed a blank panel.
- The preview loader preferred `scenes/character/survivor_3d.tscn` (`Survivor3D`), which assumed a **Y-up GLB** with an `AnimationPlayer`. The shipped assets are Z-up FBX with no clips, so the legacy stage rendered the model out of frame inside a transparent SubViewport (visible as a plain white card).

### 2.3 Shipped 3D assets (`assets/characters/3d/*.fbx`)
Probed with a temporary headless tool (`tools/probe_characters.gd`, since removed):

| Property | Finding |
|---|---|
| Rig | **Skeletal**, 62 bones per survivor |
| Bone naming | Humanoid: `Root, Hips, Abdomen, Torso, Chest, Neck, Head, Shoulder/UpperArm/LowerArm/Hand .L/.R, UpperLeg/LowerLeg/Foot` |
| Rest pose | T-pose |
| Up axis | **Z-up** (depth is the longest axis) |
| Scale | ≈ **0.0186** units tall (centimetre-authored) |
| Materials | Coloured, untextured (`Skin` 0.808,0.678,0.526; `Green`; `Brown`; `Hat`) |
| Animation clips | **None** — no `AnimationPlayer`, no bundled `Idle` |
| Licence / provenance | **Not documented** — flagged as a commercial-release blocker in `OPEN_SOURCE_ASSET_LICENSE_REGISTER.md` |

**Conclusion:** the assets are genuinely rigged and animate-able. No download is required and no new licence risk is introduced by *using* them; the provenance gap is a documentation issue that stays open. Because there are no clips, "natural idle" has to be **driven on the skeleton from code** (breathing, weight shift, arm sway, head turn), which is real skeletal animation, not a billboard replacement.

### 2.4 Defects found (before)

| # | Defect | Severity |
|---|---|---|
| A1 | Splash hero is a flat 2D portrait, not a 3D avatar | High (brief violation) |
| A2 | Character preview blank on entry | High |
| A3 | Legacy `Survivor3D` cannot frame the shipped FBX (Y-up assumption) | High |
| A4 | Avatar in T-pose — reads as a bind-pose mannequin | High |
| A5 | 2D portrait fallback sits in a SubViewport with no lighting/shadow story | Medium |
| A6 | Loading bar overlaps the hero/podium band | Medium |
| A7 | No depth cues (contact shadow, podium, rim light) | Medium |

## 3. Design direction chosen

- **One shared stage** (`scripts/ui/character_stage_3d.gd`) used by both the splash and the survivor preview, so the intro and selection screens cannot drift apart.
- **Presence:** white podium + FIGULEXORA accent ring, soft contact shadow, key/fill/rim lighting, filmic tonemap, camera tuned for a head-to-toe hero shot.
- **Life:** procedurally animated idle at the bone level (breath, sway, head look, arm drift) plus a slow 0.28 rad/s turntable so the silhouette shows depth.
- **Honesty:** when no rig is present, the stage keeps a 2D portrait fallback rather than faking a 3D model.
- **Performance:** one avatar rendered at a time in a small SubViewport (640×522), shadow-casting disabled on the avatar, no post-processing beyond filmic tonemap.

## 4. Acceptance criteria for Phase B

1. Splash shows a real 3D explorer standing on the podium, arms relaxed, breathing.
2. Character selection shows a 3D preview immediately on entry and updates on tap.
3. Framing: head-to-toe visible, feet on the podium, no clipping at 960×540 and 1920×1080.
4. No 2D portrait in place of the 3D model on either screen.
5. 512-check regression suite still green.
6. Evidence: captured screenshots for both screens.
