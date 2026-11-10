# Final Remaining Issues — Phase 4

**Date:** 2026-11-09
**Rule (per brief):** no redesign, no new features. Only small evidence-based corrections — **none were required** (all probes pass; see `REGRESSION_TEST_REPORT.md`).

## Blocking issues

**None.** All screens, animations, interactions, and regressions pass.

## Non-blocking follow-ups (anytime, not required for APK)

1. **Sticker glyph font dependency** (`✦★✚❤` via Baloo/emoji fallback). Decorative-only, mouse-ignored. Fix if desired: bundled OFL SVG sticker pack under `assets/art/stickers/`.
2. **Play scrollbar** thin grey `ScrollContainer` bar on the question-card right edge (pre-existing, visible in `20_play.png`). Theming it recessed would be a cosmetic one-liner.
3. **arm64-only export** (`armeabi-v7a=false`): pilot on 32-bit legacy hardware would miss the APK. Flip at export if needed.
4. **Version skew:** `project.godot 1.0.1-pilot` vs `PILOT_DELIVERY/FIGULEXORA_v1.0.2_UI_FINAL_android.apk` / preset `1.0.2-pilot`. Bump at export time.
5. **Armada confirms:** physical-device FPS, notch, and font-scale confirmations still need the pilot hardware pass (this harness proves desktop captures + headless logic only).

## Corrections implemented in Phase 4

- `tools/shot_runner.gd`: added `OUT_PHASE4` + `--capture-phase4` (screenshots to `PHASE_4_VISUAL_ACCEPTANCE/screenshots/`). Nothing else touched.
