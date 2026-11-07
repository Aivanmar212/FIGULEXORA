# Visual Design System — FIGULEXORA (Upgrade Target)

**Purpose:** a single, reusable visual language that preserves the client’s blue/yellow/Y2K + wooden/parchment adventure identity (PDF audit) while elevating execution to modern, readable, Android-landscape game quality. Apply consistently; do not restyle screens ad hoc.

## 1. Principles
- **Preserve identity, elevate craft.** Keep FIGULEXORA branding, palette family, 8 survivors, destinations/progression, and educational clarity.
- **Landscape-first (1920×1080 ref).** Responsive spacing/safe areas; no portrait assumptions; touch targets comfortable on phones/tablets.
- **Readability over decoration.** Questions, answers, hints, and feedback are primary; effects must never obscure learning.
- **Consistent states.** Every interactive element has normal/hover (where relevant)/pressed/disabled/locked/current/completed states.
- **Reuse components/themes.** Prefer shared Theme/StyleBox scenes/resources over per-screen one-offs.

## 2. Color tokens (aligned to existing `UIKit` + PDF)
| Token | Use | Value (current/target) |
|---|---|---|
| Cream / Parchment | panels, lesson cards | `#F7EED4` / `#EFE0B8` edge `#C9A85C` |
| Wood dark/mid/light | frames, planks, signs | `#4A2C14` / `#8A5A2B` / `#B07B3F` |
| Navy / Sky | brand text, info, metaphor accents | `#17357F` / `#2E8BD0` |
| Jungle green | success, simile/jungle, confirm | `#3FA34D` (deep `#237347`) |
| Orange | primary CTA, energy/warm action | `#F28C28` |
| Gold | highlights, stars, current/active | `#FFC93C` |
| Pink / Red | accents, wrong/close/destructive confirm | `#E2488C` / `#D93B32` |
| Ink / Muted | body text / secondary | `#2A2418` / `#6E5B3E` |
| Locked | disabled/locked | `#8D8D86` with reduced contrast/lock affordance |
| Text on dark | labels on wood/dark overlays | `#FFF7E6` / `#FFF3D6` with subtle outline for legibility |

**Rules:** maintain WCAG-minded contrast for body/question text; use green/red only with icons/text (not color alone); avoid random gradients.

## 3. Typography (modern, readable; OFL-licensed)
- **Display/branding:** bold friendly display for FIGULEXORA lockup and major headers (wood-sign feel). Keep outlines/shadows subtle and crisp.
- **UI/body:** rounded sans for body, questions, choices, labels (current bundled Baloo 2/Nunito OFL — keep licensed).
- **Scale guidance (1920×1080 ref):** hero 72–110, screen title 44–58, section 28–36, body/question 22–30, button 24–34, meta 16–20. Clamp/min sizes for smaller landscape heights; no clipping.

## 4. Core components (reusable)
| Component | Spec | States |
|---|---|---|
| Primary button (CTA) | rounded 16–20, 5–6px border, soft shadow, strong label | normal/pressed/disabled; clear focus/press feedback |
| Secondary/plank button | wood plank or outlined variant for nav bars | normal/pressed/disabled |
| Icon/medallion button | circular/rounded gear/back/close/compass | normal/pressed; min ~72–96px touch target |
| Parchment/wood panel | cream/wood StyleBox, border + subtle depth | default, highlighted |
| Character card | portrait, name, role/accent, selected ring/glow/check | default/selected/locked (if ever used) |
| Mission/map marker | numbered/icon disc or 3D marker + label plate | locked / available-next / current (pulse) / completed |
| Question card | high-contrast panel, generous padding, clear hierarchy (prompt → choices/input → feedback) | default/correct/wrong/timeout/disabled |
| Progress/badge/bag item | bar/chip + status pill | collected/earned, next/current, locked |
| Modal/confirm | dim scrim + centered parchment panel | open/close with short transition |

**Button feedback:** 0.08–0.16s press scale/tint or style swap + existing SFX; disabled = desaturated/no press.

## 5. Motion & feedback
- Short, purposeful: 120–220ms fades/slides, subtle scale pulses for “next/current”, reward/completion cues. Respect learning flow (no blocking flair during timed questions except necessary feedback).
- Reuse `FigulexoraScreen` transitions; keep animations skippable/non-blocking where appropriate.

## 6. 3D map visual rules (applies to Phase 4)
- Cohesive biomes (jungle/river/repair/home/mastery landmarks) with natural terrain, vegetation, rocks, water, paths, atmospheric lighting/shadows, quality materials — **mobile-optimized** (LOD/low poly counts, limited overdraw/draw calls, compressed textures).
- Markers: readable, stateful, touch-accurate, never debug-looking. Camera framed for landscape with clear route visibility.
- Must read/write **actual** progression/save/unlock/routing data.

## 7. Implementation approach
- Extend `scripts/ui/ui_kit.gd` / Theme resources into a consistent component set; refactor screens incrementally behind the same scene/script contracts used by tests.
- Capture before/after screenshots per screen; run M4/M3/flow regressions after major visual changes.
- Record asset sources/licenses for any new/imported media.
