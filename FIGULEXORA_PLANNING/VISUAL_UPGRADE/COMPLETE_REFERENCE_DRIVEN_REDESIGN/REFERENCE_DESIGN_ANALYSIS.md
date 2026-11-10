# Reference Design Analysis — Supplied FIGULEXORA Intro/Dialog Screenshot

**Source:** Client-supplied screenshot in the brief (labeled “Image 1”) + `Blue Yellow Y2K Project Presentation.pdf` (branding) + `TAGORA_10_SESSIONS-REVISED.docx` (content).
**Date:** 2026-11-09

## 1. Reference composition (pixel-observed)

The reference is a **landscape dialog card** (~16:9 framing) with this stack, top to bottom:

1. **Background:** blue-and-white checkerboard, warped/perspective (checker size grows toward edges; slightly wavy). Blue ≈ `#7AB0D8`–`#6FA8DC`; white = `#FFFFFF`. Checkers are ~1/10 of the short edge.
2. **Hero panel:** large **warm-cream** rounded rectangle (≈ `#FFF0B8`–`#FFF6D0`), filling ~85 % of width and ~75 % of height, centered. Corner radius ≈ 28–36 px at 1920 ref. **Thin, near-invisible edge** — the panel is defined by its **hard offset shadow**: a dark slate-navy silhouette (≈ `#2A3B52`) offset down-right (~14–18 px) behind the cream, same radius. No soft blur halo.
3. **Branding:** `FIGULEXORA` arched (letters rotate on a gentle arc, center high, edges low), **bold rounded sans** (Baloo-like), **deep navy** (`#1E3A5F`–`#24405E`), large (≈ 1/12 of panel width per letter), centered, occupying the panel’s top whitespace. No outline, no fill gradient.
4. **Icon:** centered, **rounded-square with thick gold border** (≈ 10–12 px `#FFC53D`), containing illustrated art: a boy explorer (straw hat, backpack, pointing) in a jungle with a wooden `FIGULEXORA` sign below. Icon ≈ 30 % of panel width, slightly overlapping the branding whitespace. The gold frame + cream matte is the single most “game icon” cue.
5. **Decorative stickers:** pink **star** top-left (large, 4-point sparkle + 5-point star, pink `#FF7AB6`, dark outline), smaller pink star, blue-grey **pixel plus / gear** top-right, chrome **heart** bottom-left (silver-grey `#D9DEE6`, soft bevel). Stickers sit **on the panel edge**, overlapping cream and checkerboard, rotated 15–30°. They are flat, bold, sticker-sheet style — not photoreal.
6. **Confirmation button:** bottom-center, **overlapping the panel’s bottom edge** (half on cream, half on checkerboard). Classic game button: **light-grey face** with **dark border** and **pixel/bevel stepped edges**, label `Ok` in a serif/pixel style, black text. Size ≈ 240×56 at 1920 ref (compact, not a full-width CTA). The *treatment* (dark border + beveled depth + small palette) matters more than the grey fill — in FIGULEXORA it translates to a **chunky candy button** (yellow primary, navy frame, hard lip) sized to role.
7. **Whitespace & hierarchy:** generous cream padding above the icon, balanced margins left/right, no other UI chrome (no HUD, no tabs). One primary action only. The eye path is branding → icon → button.

## 2. Visual-language extraction (what to reuse, what to adapt)

| Reference trait | FIGULEXORA translation | Where applied |
| :--- | :--- | :--- |
| Blue-white checkerboard (warped) | **Flat** checkerboard `#6FA8DC` / `#FFFFFF`, 110 px cell (procedural 1920×1080 texture, cached) | Splash, Welcome (hero screens). Not used as a body background for scroll-heavy screens — structure, not wallpaper |
| Warm cream panel + hard navy offset shadow | `UIKit.style_cream` + `UIKit.make_cream_panel` (shadow card 16–18 px behind, same radius) | Splash, Welcome, Home mode panel + dock, `AdventureTransitionModal`, `CrashStoryModal`, `build_page` headers |
| Arched navy branding | **Straight** large Baloo 2 navy wordmark (`UIKit.make_arch_title`, 42–76 px). Per-letter arc was prototyped and **rejected** (see §4): it fragments at 960×540 override | Splash (76 px), Welcome (42 px), Home top bar (44 px), all headers inherit navy display |
| Gold-framed rounded icon | `UIKit.make_icon_frame` (10 px gold, 36 px radius, cream matte, soft lift) containing **approved `explorer_hero.svg`** | Splash (210 px), Welcome (260 px) |
| Pink star / sparkle / heart stickers | `UIKit.make_sticker` (glyph `✦ ★ ✚ ❤`, pink/sky, navy outline, rotation) overlapping panel edges | Splash (4 stickers), Welcome (2), modals inherit via cream panels |
| Chunky confirmation button | **Candy family**: full navy outline (3 px), 10 px bottom lip, 24 px radius, hard offset shadow, Baloo 2 bold | `OK!` (Splash), `START ADVENTURE` / `CONTINUE` (Welcome/Home), `YES!` (Crash), `NEXT` (Lesson/Transition), all `make_button` kinds |
| Single-action hierarchy | One yellow primary per hero; blue/green/white secondaries; 88 px minimum touch | Splash `OK!`, Welcome stacked `CONTINUE` (blue) + `START` (yellow), Home `SOLO/GROUP` white cards + yellow `CONTINUE` |
| Balanced centered composition | `CenterContainer` + `VBox` separation 6–14, safe margins ≥ 40 px, no stretched reference image | All heroes built from nodes/textures, never the screenshot PNG |

**What was deliberately not copied:** the warped perspective on the checkerboard (flat reads cleaner at small sizes and tiles without seams); the grey pixel `Ok` fill (grey fails FIGULEXORA’s yellow/blue brand and reads disabled; yellow is the client’s primary CTA per PDF p2–p6); the pixel font (Baloo 2 is the bundled OFL display face and matches the rounded intent); the illustrated boy (our approved `explorer_hero.svg` is the same identity — straw hat, backpack — and is licensed/local; no new character was introduced).

## 3. Blueprint: splash dialog (highest priority)

```
Checkerboard (110 px, full-bleed)
└─ CenterContainer
   └─ CreamPanelWrap (1120 px wide, shadow 16 px)
      └─ CreamPanel (#FFF3C0, radius 40)
         ├─ Sticker ✦ (pink, 100 px, rotated, top-left, overlapping)
         ├─ Sticker ★ (pink, 64 px, top-left inset)
         ├─ Sticker ✚ (sky, 56 px, top-right)
         ├─ Sticker ❤ (pink, 64 px, bottom-left)
         └─ VBox (center, sep 6)
            ├─ FIGULEXORA 76 px navy (BrandLabel)
            ├─ Gold frame 210 px + explorer_hero (SplashHero)
            ├─ THE GREAT LANGUAGE ADVENTURE 24 px navy (TaglineLabel)
            ├─ OK! yellow candy 300×84 (OkButton)
            └─ (TapHint hidden — tap-anywhere preserved via _gui_input)
```

**Sizing driver:** window override 960×540. Panel content height ≈ 76 (brand) + 210 (icon) + 30 (tagline) + 84 (button) + separations/margins ≈ 470 px < 540 px. The earlier 400 px icon + 92 px brand + 104 px button overflowed (OK! half-clipped) and was reduced in two QA passes (see `SCREEN_BY_SCREEN_VISUAL_QA.md`). Welcome returning (two buttons) fits at 260 px icon + 88 px buttons.

**Behavior preserved:** `_gui_input` tap/touch/Enter → `_go_next` (idempotent), 2.6 s auto-advance → `welcome.tscn`, `_go_identity` alias, intro tween (brand/hero scale-back). No gameplay, save, or routing change.

## 4. Arch decision (documented tradeoff)

A per-letter arched title (`make_arch_title` v1: 10 labels, `t ∈ [-0.5, 0.5]`, `rotation = t × 0.42`, `y = 0.35·font + 46·(1−4t²)`) was implemented and captured. At 960×540 the letters rendered **small and scattered** (each `Label` shrinks to its glyph box; absolute `position` in a 900 px holder collapses under `CenterContainer` at 960 px width, and the gold icon overlapped the middle letters). The fix — a single centered `Label` — is less literal but **faithfully conveys** the reference’s scale, color, weight, and centrality, and passes capture on all three heroes. This is recorded as an intentional simplification, not a defect.

## 5. Navigation and content contracts preserved (non-negotiable)

Visual redesign only. Every contract below was verified by `flow_test` (34/34), `m3_test` (146/146), `m4_test` (163/163) after the change:

- **Scenes & routing:** splash → welcome → home → survivor → name → lessons → world_map → mission_map → session_hub → learn/explore/simulate/play → session_end → finale; settings/how_to/badges/progress/bag round-trips via `Flow.return_scene`.
- **Node names:** `OkButton`, `BrandLabel`, `TaglineLabel`, `TapHint`, `SplashHero`, `ContinueButton`, `StartButton`, `WelcomeHero`, `SoloButton`, `GroupButton`, `SettingsButton`, `HowToButton`, `BadgesButton`, `ProgressButton`, `BagButton`, `BackButton`, `CloseButton`, `SkipButton`, `NextButton`, `YesButton`, `SurvivorCard_*`, `SurvivorGrid`, `StartButton`, `Marker_*`, `LandmarkCrash`, `Node1..10`, `Band1..3`, `Stage_*`, `PracticeCard`, `QuestionCard`, `FeedbackButton`, `PrimaryButton`, `SecondaryButton`, `MasteryCard1..5`, `OpenPiece1..5`, `HomeButton`, `FinaleButton`, etc.
- **Content:** 95 questions (30/30/30/5), 10 sessions, DOCX copy verbatim, timer rules (MCQ 10 s / typed+arrange 30 s / mastery 10 s), first-try points (+10/+25, no deduction, unlimited retries).
- **Save:** schema v3, profile/levels/flags, `reset_for_testing`, group roster/leaderboard — untouched.
- **Orientation/platform:** landscape 1920×1080, `canvas_items`, `expand`, Android (Godot mobile renderer), offline assets only. No APK, no pilot.

## 6. Blueprint for the rest of the app (how the reference scales)

The reference is a **hero treatment**, not a full-screen wallpaper. The system therefore has two registers:

- **Hero register (reference-literal):** checkerboard + cream panel + offset shadow + stickers + gold frame. Splash, Welcome only.
- **Play register (reference-inspired):** white cards + navy rims + candy buttons + cream headers on scenic art / 3D dioramas. Every other screen. The checkerboard does **not** tile behind scroll content — the cream header, candy controls, and navy display type carry the identity.

This prevents “checkerboard everywhere” while keeping every screen unmistakably FIGULEXORA. Full tokens are in `UNIFIED_GAME_DESIGN_SYSTEM.md`.
