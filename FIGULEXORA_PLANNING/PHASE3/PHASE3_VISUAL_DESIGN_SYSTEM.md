# PHASE 3 — VISUAL DESIGN SYSTEM (MILESTONE 1 — specification)

Binding for all redesigned screens. Sourced from the PDF (pages 1–7) and the Phase-2 PoC kit (`ui_kit.gd`). **Y2K Blue-Yellow is mandatory; no generic template is acceptable.**

## 1. Brand architecture
- **FIGULEXORA** — carved gold letters w/ navy outline (splash/Home wordmark); navy arch serif (Splash variant); wooden sign lockups (scene headers).
- Subtitle: "THE GREAT LANGUAGE ADVENTURE" — spaced caps, cream on navy/wood.
- Fictional title: "The Great Tagongon Language Adventure" (in-fiction copy only).

## 2. Color tokens (measured from PDF crops, refined)
| Role | Token | Hex | Usage |
|------|-------|-----|-------|
| Paper | `--paper` | `#F5E9C8` | panels |
| Paper deep | `--paper-deep` | `#E8D5A3` | panel inner shadow |
| Wood dark | `--wood-dark` | `#5C3A1E` | frame/border |
| Wood mid | `--wood-mid` | `#8A5A2B` | plank bars |
| Wood light | `--wood-light` | `#B07B3F` | highlights |
| Navy | `--navy` | `#1F3A93` | headings, outline |
| Sky | `--sky` | `#2E8BD0` | secondary CTA, Metaphor track |
| Baby blue | `--baby-blue` | `#9CC4E4` | water/checker |
| Jungle | `--jungle` | `#3FA34D` | Simile track, correct |
| Magic orange | `--orange` | `#F28C28` | primary CTA, Personification track |
| Gold | `--gold` | `#FFC93C` | stars, badges, points |
| Danger | `--red` | `#E2483C` | wrong/red-X |
| Purple | `--purple` | `#8B5CC7` | Mastery accent |
| Ink | `--ink` | `#2A2418` | body text on paper |
| Night | `--night` | `#123F2A` | fullscreen dark scenes / PLAY backdrop |

Contrast: body text = navy-on-paper (≈10:1 ✔) or cream-on-navy (≥7:1 ✔); gold-on-wood (≥4.5 ✔ for 34+ px display text).

## 3. Typography
| Role | Face (proposed) | Fallback | Sizes @1080p |
|------|------------------|----------|--------------|
| Brand arch | carved display (commission or licensed e.g. a western display serif) | Godot fallback export | 96–150 px |
| Sign headers | heavy casual display ("Luckiest Guy"-style OFL candidate) | Baloo 2 ExtraBold (OFL) | 44–72 px |
| Body/questions | rounded bold sans ("Nunito" ExtraBold / "Baloo 2", OFL) | system rounded | 26–40 px |
| Numbers/timers | same rounded bold, tabular | — | 40–96 px |
| Capitals tracking | +6..+10 | — | — |

**Rule:** no default engine font in the shipped APK. Font files live in `assets/fonts/` with license records. Until licensed faces land, PoC uses engine default (debug only).

## 4. Shape & shadow
Radius: panels 22–26; buttons 16–18; pills 999; medallions 50%. Border: 5–10 px wood/navy; ink outlines 4–6 px on light text over art. Shadow: `(0, 8..14, 12..28) α0.35–0.55`. Glow (correct/success only): gold α≤0.8. Density cap: one focal action per screen.

## 5. Component library (target set)
WoodSignHeader · ParchmentPanel · MedallionButton (gear/X/back/compass) · PlankBar (bottom nav) · PrimaryButton (orange/blue/green, S/M/L) · AnswerButton · TileButton · LockPill (Collected/Next/Locked) · SegmentedBar (30/5) · LevelTracker · TimerRing (keep PoC component) · ReminderCard · QuestionCard · FeedbackPanel · BadgeCard · ItemCard · SessionCard · MissionCard · JourneyTracker · SpeechBubble · Toast · Modal · LoadingIndicator · PauseMenu (v0.2) · (PoC: UIKit statics — refactor to Theme resources).

States: normal/hover/pressed/disabled/locked/earned; every button = pressed feedback ≤120 ms; focus ring invisible to touch but present for D-pad testing on Android TV? (out of scope v1)

## 6. Screen layout recipes (landscape)
- **S02 Home:** art left 40% (explorer), right stack: wordmark top / SOLO+GROUP planks center / nothing else; bottom plank bar full width; gear+X medallions over art corners.
- **S08 My Progress:** left column bars+improvement; right column summary/feedback; bottom table (5 cols); header WoodSign.
- **S27 Session Hub:** backdrop dim + centered parchment: horizontal band tabs (Simile/Metaphor/Personification/Mastery) + 4 activity cards in a row + progress strip.
- **Mission HUDs:** left ReminderCard (340 px) | center QuestionCard | right answers; timer ring overlaps question card top-right corner; speaker + hint medallions adjacent.
- **Interstitials:** full-bleed art + centered parchment + one CTA; max 60 words; NEXT/FINISH button ≥ 360×110.
- **World map:** full-bleed illustrated island; nodes via Button overlays (accessible + animatable); tracker ribbon bottom-left; bottom bar bottom edge.

## 7. Motion spec
Transitions: 220 ms fade/slide (screen change); button press 120 ms scale 0.96; correct: green flash + chime + 300 ms pop; wrong: 240 ms shake + red flash; badge unlock: 400 ms star burst + sound; star stagger 120 ms; map node unlock: pop-in; camera: 300 ms ease-out pan between map nodes; water/vegetation shader idle ≤ subtle 1.2 s loops; everything ≤ 60 ms start latency vs touch. Reduced motion optional toggle — deferred to v1.1 (not in v1.0 scope).

## 8. Accessibility
Body ≥ 26 px; questions ≥ 34 px; touch ≥ 84²; contrast AA for body (navy/paper; cream/navy ✔); max line measure 68 ch; TTS always available; captions always visible alongside TTS; no color-only states; unlimited retries in SIMULATE; no hearts; independent volume controls for music/SFX (D-08-style Settings but already requested by client §11).

## 9. Do-not list (design)
No portrait layouts; no cropped client screenshots as UI; no drifted hues (e.g., teal ≠ sky); no shadows heavier than paper; no neon gradients; no unverified fonts; no icons below 72 px; no text over busy art without scrim.
