# PHASE 1 — UI COMPONENT ARCHITECTURE (LANDSCAPE)

Binding design detail for Phase 2 implementation. Everything here is **proposed** — art direction ratified via Phase 5 gates; structure ratified by this document.

---

## 1. Component tree (new UI kit, Y2K "Blue Yellow")

```
FigulexoraScreen (extends Control)                  — replaces TagoraScreen
 ├─ BackdropLayer (TextureRect full-rect, KEEP_ASPECT_COVERED)
 ├─ Scrim (ColorRect, alpha 0.35–0.62 by screen)
 ├─ SafeMargin (MarginContainer, anchors full-rect)
 │    └─ Screen body (type-specific)
 ├─ HudLayer (CanvasLayer — timers, toasts, pause)
 └─ DebugOverlay (hidden in release)

Components
 ├─ WoodSignHeader   — title plank; optional left/right medallions (gear/X/back)
 ├─ ParchmentPanel   — nine-patch cream panel w/ wood frame + shadow
 ├─ MedallionButton  — 96–128 px circle, icon + states {normal,hover,pressed,disabled}
 ├─ PlankBar         — bottom navigation (3–4 slots, icon+label, selected glow)
 ├─ PrimaryButton    — large CTA (orange/blue), sizes S/M/L (min 360×110 L)
 ├─ AnswerButton     — disc letter + label; states {idle, chosen, correct, wrong}
 ├─ TileButton       — word-tile chip; drag or tap; used by arrange mode
 ├─ LockPill         — Collected/Next/Locked (icon+label, never color-only)
 ├─ StarRow          — 0–5 star display (first-try quality)
 ├─ SegmentedBar     — 30-seg figure progress (10-seg per band highlight)
 ├─ LevelTracker     — 1..n discs; current pulse
 ├─ TimerRing        — 10/30 s arc + number; pulses under 3 s
 ├─ ReminderCard     — persistent hint card (left column)
 ├─ QuestionCard     — prompt + input zone (mcq/typed/typed2/arrange)
 ├─ FeedbackCard     — correct/wrong overlay + explanation + NEXT
 ├─ SpeechBubble     — character line ("Let's fix it, team!")
 └─ JourneyTracker   — YOUR JOURNEY dots (Home hub world map only)
```

## 2. Theming (tokens — extends TAGORA_dev `ui_theme.gd`)
Required variations: `V_WOOD` (sign planks) · `V_PARCHMENT` · `V_PRIMARY` (orange CTA) · `V_SECONDARY` (blue CTA) · `V_GHOST` (outline) · `InkHeading` (display, navy 48–64) · `InkBody` (rounded bold 28–34) · `InkSmall` (22–26) · `InkNumber` (tabular).
Sizing scale (at 1920×1080): icon 72/96/128; button heights 84/96/110; panel radius 22–26; spacing 8/16/24/40.
Colors: per PHASE1 asset pipeline + report 9 tokens (cream #F5E9C8, navy #1F3A93, sky #2E8BD0, jungle #3FA34D, orange #F28C28, gold #FFC93C, red #E2483C, purple #8B5CC7).

## 3. Layout system (landscape rules)
| Rule | Detail |
|------|--------|
| Anchors | PRESET_FULL_RECT only; NO fixed absolute positions |
| Safe area | 40 px short edges / 72 px on ≥21:9; camera-hole margins via DisplayServer |
| Grid zones | "art left / content right" (60/40) for story screens; "left rail 25% / center 75%" for mission HUDs; single-column only for interstitials |
| Typography scale | body ≥ 28 px; question ≥ 34 px; buttons 32 px; captions 22 px |
| Density caps | ≤ 9 interactive elements per zone per view |
| Touch targets | ≥ 84×84 px (buttons), ≥ 96×96 (medallions) |
| Z-order | backdrop < scrim < body < HUD < debug |
| Small screens | 16:9 phone is the stress case; test at 1280×720 logical scale |

## 4. Screen compositions (key ones)
- **Home (S02):** backdrop cove; logo lockup upper-center; explorer art left; SOLO/GROUP plank CTAs right-center; PlankBar bottom; gear/X medallions top corners.
- **Progress (S08):** two-column: left = ADVENTURE PROGRESS (4 segmented bars) + LEARNING IMPROVEMENT rows; right = QUICK SUMMARY/OVERALL PROGRESS cards; full-width bottom = ANSWER RECORD table (5 cols); go back via medallion top-left; export as scroll view on 16:10/4:3.
- **Mission HUD (S34):** ReminderCard fixed left (300 px); QuestionCard center; AnswerButtons stacked right-lower; TimerRing top-right of card; speaker medallion beside; SUBMIT/CHECK/NEXT PrimaryButton lower-right; progress dots under top bar.
- **Session hub (S27):** world-map backdrop dimmed; center parchment with 4 activity cards (LEARN/EXPLORE/SIMULATE/PLAY) + session band tabs (1–10/11–20/21–30/Mastery); session progress stars.
- **Ends (S35/S25/S26):** full-bleed art + single centered panel + one PrimaryButton; no other interactive elements.

## 5. States & feedback (all screens)
- Button press: scale 0.96/80 ms; correct: green flash + chime + 1.08 pop; wrong: 240 ms shake + red flash + "Try again!".
- Locked: greyscale + padlock, tap → tooltip ("Complete the previous mission first").
- Loading: scenes are pre-instanced; no async loads mid-gameplay; "…" only on boot.
- TTS: speaker medallion pulses while speaking; tap to stop; captions always present (accessibility).

## 6. Accessibility commitments (interface-level)
- 3 font-size steps in Settings; contrast ≥ 4.5:1 body; icons never color-only; TTS for directions/questions; unlimited retries; SIMULATE untimed; reduced-outline mode if OS exposes reduced motion (optional toggle in Settings — 🔴 not committed v1.0).

## 7. Anti-patterns (reject in review)
- Portrait-column stacking in landscape; text < 22 px; color-only state; X/gear overlapping content on 19.5:9; stretched textures; hard-coded 1080×1920 backdrops shipped as "landscape"; icon-only CTAs without labels for primary actions.
