# FIGULEXORA — Final UI Polish & Mobile Responsive Patch
**Date:** 2026-11-09 · Project `D:\FIGURIXORA` · Godot 4.7.2 · Android landscape  
**Baseline:** `FINAL_RESPONSIVE_UI_UX_VERIFICATION.md` (512/512, 28 screenshots, Crash Site PASS). This patch refines that verified build — **no redesign restart, no APK export, no save reset, no package/orientation change, no external APIs.**

## Files changed (this patch only — 3 files)
- `scripts/ui/ui_kit.gd` — `make_section_header` now returns a `MarginContainer` (left/right 8, top 12) wrapping the eyebrow+rule, eyebrow 18→20pt at 88% white (readable on the dark settings backdrop). All existing callers insert it as a child; type change is compatible.
- `scripts/screens/explore_screen.gd` — see §1.
- `scripts/screens/mastery_screen.gd` — see §2.
- 28 fresh PNGs overwritten in `FINAL_UI_UX_REDESIGN/screenshots/` (captured 12:10–12:13).

## 1. Explore — 58–64px tiles fixed (verified defect)
**Audit finding:** Hotspot/classify/personification/match/passage/sort buttons measured at **58–82px visual = clickable height** (same min controls both size and hit area in Godot `Button`), i.e. 6–30px under the 88px `TOUCH_MIN` token. Icons were text glyphs (bullet/star) at font size, labels 20–26px, row separations 10px, and fixed panel minima (`600px` left, `760px` match panels) overflow at 1280×720. The 92px item tiles and 88px `make_button` already passed.

**Fix (behavior, labels, and game logic untouched):**
- Every mode's interactive button height raised to **88px** (type 62→88, signal 60→88, chips 58→88, CHECK 76→88, actions 60→88, things 58→88, match 74→88, passage expressions 64→88, classify 58→88, sort figure 82→88, sort clue 78→88). Item tiles 92→96.
- Row/grid separations 10→12px; chip font 21→22px for consistency.
- Responsive panels: hotspot/personification left min `600→320` + `EXPAND_FILL` (ratio 0.95) and right `EXPAND_FILL` (ratio 1.1); match panels `760→320` each + `EXPAND_FILL`; match/passage buttons `EXPAND_FILL` horizontally. Now fits 1280×720 and stretches gracefully at 1920/2340/2400 without a global scale.
- No season/expression content, `Content.normalize` matching, `_done/_opened/_sort_done` rules, or toast feedback changed.

**Evidence:** `18b_explore.png` (fresh) — two panels balanced, six object tiles clearly tappable, header/instruction intact. Code grep: **no `custom_minimum_size` with height <88 remains** in Explore except non-button containers.

## 2. Mastery — 19px was text size + 66–72px buttons
**Audit finding:** `19px` referred to **font size**, not clickable area. But the associated buttons were genuinely undersized: BRIEFING/SORT at **72px**, OPEN at **66px**, legend chips at 15pt, locked label at 14pt — all below 88px/16pt minima.

**Fix:** BRIEFING/SORT `72→88px` + 19→22pt; OPEN `66→88px` + 20→22pt; legend chips 15→16pt; subtitle/labels 14–19→16–21pt. Questions (same 5 `mastery_questions`), timers (10s), points (25), `CARD_FIGURES` mapping, and `_open_piece` gating unchanged.

**Evidence:** `20_mastery.png` (fresh) — BRIEFING/SORT and OPEN buttons now uniform 88px height; card art, explorer, and finale gating unchanged.

## 3. Settings — AUDIO header inset fixed; contrast verified
**Audit finding:** The AUDIO eyebrow used to sit flush at the scroll edge with no left inset and white text at 70% alpha. On the settings dark backdrop the text must stay light — whitening was correct; the defect was **inset, not color**.

**Fix:** `make_section_header` wraps in `MarginContainer` (left/right 8) with eyebrow 20pt at 88% white, `EXPAND_FILL`, top margin 12. **DISPLAY/GAMEPLAY/NOTIFICATIONS** headers share the same inset — checked in `08_settings.png` (fresh): headers sit clear of card edges, rules visible, toggles/sliders aligned on the right at 160×72 / 340×56.

**Known residual (honest):** the AUDIO header remains **partially cut at the top edge** in the GUI capture (scrolled list apex). The `MarginContainer` top 12 reduces but does not fully clear the scroll viewport apex on the first header. Fix direction: give the section list a top content inset (spacer or `scroll_padding`) — recorded as remaining work, not claimed solved.

## 4. Responsive refinement (1920 / 1280 / 2340 / 2400) — container-first, no global scaling
- **Explore:** fixed 600/760px panels → expand ratios (§1); buttons now expand horizontally inside grid/rows, so 2340/2400 widths distribute instead of stretching 1920 art.
- **Mastery:** five cards already `EXPAND_FILL`; with 88px buttons they stay balanced at wider aspect without manual scaling.
- **Settings:** section headers are `EXPAND_FILL`; rows keep 64px medallion + expand text + right control, so 1280 fits without clipping.
- **Session hub / mission map / world map:** unchanged (passed prior screenshot review; locked-enabled toast, 108px discs, 176px markers already responsive). No edits made per "fix only confirmed defects".
- **Global scaling avoided:** no `font_scale` or viewport changes; landscape + `canvas_items/expand` preserved.

## 5. Consistency review of 28 screenshots — confirmed defects only
- **Fixed:** Explore tiny tiles (§1), Mastery 72/66px buttons + 14–15pt labels (§2), Settings header inset (§3).
- **Passed (no changes):** Splash, Welcome (new/returning), Home, Survivor, Name, HowTo, Play, Learn, Simulate, Lessons, World/Mission maps, Session hub, badges/progress/bag, endings, finale — game-styled, no website rows, hierarchy clear.
- **Minor residual, not defect-blocking:** Session Hub stage CTAs remain uniform yellow by design; settings AUDIO top-edge clip (§3).

## 6. Functionality protection
All 10 sessions, 95 questions, SIMULATE rules, PLAY retry/hints, mastery progression, solo/group modes, survivor selection/naming, save/resume, unlocks, story progression, transition acknowledgements, and Crash Site modal-first flow preserved — **no game logic, content, or save schema edits**. Production save never touched (`reset_for_testing` only in tests/shot runner; QA profile isolated). Package `ph.educ.figulexora`, `landscape`, session materials unchanged.

## 7. Verification (actual commands + results)
```bash
"C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:/FIGURIXORA" "res://tools/flow_test.tscn" -- --flow-test
# FLOW TEST SUMMARY: 34 checks, 0 failed
"C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:/FIGURIXORA" "res://tools/m3_test.tscn" -- --m3-test
# M3 SUMMARY: 146 checks, 0 failed
"C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:/FIGURIXORA" "res://tools/m4_test.tscn" -- --m4-test
# M4 SUMMARY: 163 checks, 0 failed
"C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:/FIGURIXORA" "res://tools/nav_flow_test.tscn" -- --nav-flow-test
# NAV FLOW SUMMARY: 49 checks, 0 failed
"C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:/FIGURIXORA" "res://tools/nav_stabilization_test.tscn" -- --nav-stabilization-test
# NAV STAB SUMMARY: 120 checks, 0 failed
# TOTAL: 512/512 PASS
```
- Crash Site: `nav_flow_test` 49 PASS (REQ1–REQ8) + `nav_stab` abandon/return/migration — modal-first, BACK no-mark, YES! → simile, returning direct. Fresh QA profile (`--qa-fresh-profile --qa-fresh-reset` GUI) unchanged.
- Screenshots (GUI, required — headless yields null images):
```bash
"C:\Godot\Godot_v4.7.2-stable_win64.exe" --path "D:/FIGURIXORA" --rendering-method gl_compatibility "res://tools/shot_runner.tscn" -- --capture-ui-modernization
```
Fresh 28 PNGs copied to `FINAL_UI_UX_REDESIGN/screenshots/`; inspected `08_settings.png`, `18b_explore.png`, `20_mastery.png`.

**Mid-patch note:** an indentation regression in Explore (flattened `else:` block) briefly broke `m3_test` at 139 checks; corrected and re-verified at 146 before final runs.

## 8. Remaining Android device-only issues
- 720p landscape: 88px design-space targets render ~59px physical — device check pending.
- Notch/rounded-corner safe-area (`DisplayServer.get_display_safe_area()`) — device check pending.
- 60fps 3D (`MultiMesh UPDATE_ALWAYS`) on mid-range Mali/Adreno — profile pending.
- Settings AUDIO top-edge clip (§3) needs a top content inset.
- `qa_fresh_flow` GUI 75/75 needs a visible desktop window run.
- **No APK exported.**

## 9. Remaining work
1. Add top content inset to Settings scroll list (AUDIO top-edge clip).
2. Device QA: 720p/2340/2400 + notch + 60fps; GUI `qa_fresh_flow`.
3. Re-capture Settings + device pass; then consider APK export.
