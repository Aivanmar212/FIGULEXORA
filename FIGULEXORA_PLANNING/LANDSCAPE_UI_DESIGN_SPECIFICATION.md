# LANDSCAPE UI DESIGN SPECIFICATION — FIGULEXORA

**Reference resolution:** 1440×810 design units ← **logical viewport 1920×1080** (16:9). All layouts must additionally adapt to 18:9–21:9 phone landscape and 16:10 / 4:3 tablet landscape via `canvas_items` stretch + `expand` aspect, with anchors (no fixed absolute positions) and safe-area insets.

**Status: specification — binding for all new UI work after audit approval.**

---

## 1. Design tokens

### 1.1 Color palette (sampled from PDF pages)
| Token | Hex (approx.) | Used for |
|-------|---------------|----------|
| `--cream-parchment` | `#F5E9C8` | Panel fills, journal pages |
| `--parchment-dark` | `#E8D5A3` | Panel shading/borders inside |
| `--wood-dark` | `#5C3A1E` | Sign frames, outlines |
| `--wood-mid` | `#8A5A2B` | Plank bars, buttons |
| `--wood-light` | `#B07B3F` | Highlights on wood |
| `--sky-blue` | `#2E8BD0` | Primary accent (Metaphor track, YES/NEXT buttons) |
| `--baby-blue` | `#9CC4E4` | Water, frames, checkerboard |
| `--navy` | `#1F3A93` | Arched brand text, headings |
| `--jungle-green` | `#3FA34D` | Simile track, correct states, Safe pill |
| `--locked-grey` | `#8E8E8E` | Locked pills/badges |
| `--metaphor-orange` | `#F28C28` | Personification track, START buttons, Beginner/Mastery pills |
| `--pink` | `#E2488C` | Star accents, Beginner pill |
| `--gold` | `#FFC93C` | Badges, coins, compass |
| `--danger-red` | `#E2483C` | Red-X close, wrong answers |
| `--purple` | `#8B5CC7` | Intermediate pill, Mastery accents |

Exact hex values must be re-sampled from the PDF-rendered crops at implementation time; above values are working approximations.

### 1.2 Typography
| Role | Face (proposal) | Fallback | Notes |
|------|-----------------|----------|-------|
| Brand arch (FIGULEXORA) | Chunky display serif with thick outline (e.g., a carved/western display) | bundled TTF; licensed or custom | outlined navy on yellow |
| Screen headers (wood signs) | Heavy casual display | same | white w/ navy outline |
| Body / questions | Rounded bold sans (e.g., Nunito ExtraBold/Baloo-style) | bundled TTF | child-readable ≥ 28 px at 1080p |
| Numerals/timers | same bold sans | — | tabular numerals |
| Retro accent (optional) | Pixel font — splash only | — | ties to page-1 "Ok" button |

**Accessibility:** minimum body 28 px, question text ≥ 34 px @1080p; slider/pill hit areas ≥ 96×96 px; contrast ≥ 4.5:1 for body text on parchment (navy passes; white-on-gold fails — use navy on gold). PDF feature card I (14): Font Size adjustment + Font Style — settings exports 3 size steps.

### 1.3 Shape language
Rounded corners everywhere (panels radius ≥ 24 px), wooden "sign" headers with leaf/vine overgrowth corners, medallions (circles) for icons, plank (horizontal-cut) bottom bars, drop shadows under parchment panels, chrome/gradient stars as Y2K accents (moderate use).

---

## 2. Common components (inventory → spec)

| Component | Spec | Source |
|-----------|------|--------|
| **WoodSignHeader** | Full-width plank sign, centered title (white, navy outline), optional left gear/right X (96 px), leaves at corners | PDF p2–6 |
| **ParchmentPanel** | Cream fill, wood frame 12 px, inner highlight, soft shadow; nine-patch texture | p2–6 |
| **IconMedallion** | 96–128 px circle: wooden ring + blue disc + white glyph; states: normal/hover/pressed/disabled | p2–5 |
| **PlankBar (bottom nav)** | Horizontal wood bar; 3–4 labeled slots (icon 72 px + label 30 px); selected slot glows | p2/p3/p5 |
| **LockPill** | rounded pill; states Collected(green check)/Next(amber star)/Locked(grey padlock) | p3/p5/p6 |
| **ProgressBar** | segmented (10 or 5 segments), colored per figure (green/blue/orange/gold) | p3/p5/p6 |
| **LevelTracker** | horizontal 1→2→3…→10 discs; current highlighted + trail positions | DOCX |
| **TimerRing** | 10/30 s circular countdown around a number; pulses < 3 s | DOCX |
| **AnswerButton** | A/B/C letter disc + label; correct→green flash, wrong→shake + red flash | DOCX/p5 |
| **TileButton** | word-tile chip (arrange mode); drag or tap-to-place; RESET/CHECK | DOCX |
| **FeedbackOverlay** | "Try again!" + hint card / correct card with explanation + NEXT | DOCX |
| **ReminderCard** | persistent side card ("like/as" … "is" … "human qualities") | DOCX |
| **SpeechBubble** | character line ("Let's fix it, team!") | p6 |
| **Toast/Hint** | bottom-center parchment strip | implicit |

---

## 3. Screen layout rules (landscape)

### 3.1 Safe area & insets
Design inside 90 px horizontal / 54 px vertical safe margin (generic landscape phones); interactive elements never in the outer 40 px; camera hole / gesture bar zones avoided via `DisplayServer` safe-area query where available.

### 3.2 Home (S02) — landscape composition
```
+--------------------------------------------------------------+
| [gear]                       (red X)                         |
|            [3D wooden FIGULEXORA — THE GREAT LANGUAGE         |
|                        ADVENTURE]                            |
|   (explorer art)        ( SOLO )   ( GROUP )                  |
|                                                              |
| ======== plank bar =====================================     |
|  [How to Play] [My Badges] [My Progress] [Explorer Bag]      |
+--------------------------------------------------------------+
```
SOLO/GROUP medallions centered right-of-character; logo upper-center; plank bar full-width bottom. On 21:9: side gutters filled with extended cove art (keep composition centered); on 16:10/4:3: scale to fit width, art crops top/bottom.

### 3.3 Dense screens (My Progress S08)
Two-column landscape layout: left column = ADVENTURE PROGRESS bars + LEARNING IMPROVEMENT; right column = QUICK SUMMARY + DETAILED PROGRESS & FEEDBACK; bottom strip = ANSWER RECORD table full-width. Font sizes ≥ 26 px. This is the single most information-dense screen; portrait mockup must be re-composed, not merely scaled.

### 3.4 Mission HUD (S34) — shared across Simile/Metaphor/Personification/Mastery
```
+---------------------------------------------------------------+
| [Mission title + Level n/total]      [timer ring]  [speaker]  |
|                                                               |
| [Reminder card]   [ QUESTION CARD ]                           |
|                   [ A / B / C ] or [ typed box(es) ]          |
|                   [ ARRANGE TILES + LINE ]                    |
|                                                               |
| [Hint]   [RESET]                          [SUBMIT/CHECK/NEXT] |
+---------------------------------------------------------------+
```
Reminder card fixed left column; question card center; answer zone center-bottom; actions right; HUD elements are CanvasLayer over (optional) dimmed 3D scene.

### 3.5 EXPLORE scenes
Full-bleed illustrated backgrounds with 6–10 tap hotspots, each with subtle glow pulse (≤0.6 opacity, 1.2 s loop) to signal tappability; found-counter top-right; BACK bottom-left.

### 3.6 Interstitials (S35)
Full-screen art + one centered parchment panel (headline + body + primary CTA). Text ≤ 60 words. CTA ≥ 360×110 px.

---

## 4. Orientation & device matrix

| Form factor | Aspect | Layout behaviour |
|-------------|--------|------------------|
| Phone 16:9 (reference) | 1920×1080 logical | native layout |
| Phone 18.5:9 / 19.5:9 / 20:9 / 21:9 | e.g., 2400×1080 | expand: safe margins grow; art fills (cover); nothing clipped |
| Tablet 16:10 | 1920×1200 | height grows; vertical stacks loosen; plank bar anchored bottom |
| Tablet 4:3 | 2048×1536 | largest deviation; verify no single-column overflow; font scale ×1.1 |
| Foldable cover display (external, landscape) | ~16:10 | same as tablet |

**Orientation lock:** `orientation = landscape` (sensorLandscape optional — decide RPT-11 §A). All Activity screen configs exclude portrait.

---

## 5. Imagery & asset specs (from PDF art direction)

- Key art/splash: painted 2D (Krita) + optional parallax layers; ≥ 2× logical resolution for sharpness.
- In-world 3D: stylized low-poly with hemisphere+directional lighting, warm saturated albedo, AO baked; GLB; ≤ 60 k tri per scene, ≤ 2K textures.
- UI sprites: SVG for glyphs/nine-patches; PNG (premultiplied) for painted panels.
- Audio: OGG Vorbis, mono SFX ≤ 44 Hz 16-bit; optional BGM loop ≤ 2 MB.
- Icon: adaptive icon + legacy 192 px from PDF key art (user final approval of icon art required).

---

## 6. Motion & feedback
- Button press: scale 0.96 + 80 ms ease-out. Correct answer: green flash + chime + character hop. Wrong: horizontal shake 240 ms + red flash + "Try again!". Map node unlock: pop-in + sparkle particles. Star awards: 3-star stagger 120 ms. All animations honour reduced-motion (if OS exposes; else in-game "Reduce Effects" toggle — optional feature, not committed).

## 7. Accessibility & inclusivity (aligns PDF feature cards I–VIII + RRL readability citations)
- Font-size setting (3 steps), recolor-safe icons (never color-only state), TTS narration of instructions/questions, unlimited retries, no time pressure in SIMULATE, hints always available, dyslexia-considerate spacing (≥1.4 line height, letter-spacing +2%), readable measure ≤ 70 chars.

## 8. DO-NOT list
- No portrait layouts anywhere (except none — zero portrait screens).
- No unlabeled icon-only buttons without tooltip/label.
- No text smaller than 24 px at 1080p.
- No raw unformatted JSON strings in UI.
- No TAGORA strings/logos in shipped APK.
- No hearts/lives UI anywhere (report 11 §C) unless user overrules with documented rationale.
