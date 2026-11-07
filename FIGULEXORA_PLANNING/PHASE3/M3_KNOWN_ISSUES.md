# M3 — Known Issues

**Date:** 2026-11-08 (post M3 implementation + automated verification)  
Severity: 🔴 blocks release / 🔶 important / 🟡 minor or deferred.

## 🔴 Release blockers (deferred to M7/pilot)
1. **Android device runtime unverified for M3.** No install/render/touch/perf/safe-area test in this session. v0.2.0 (M2) was the last built APK; M3 changes are **not** shipped to a device yet. *Mitigation:* build + validate the pilot APK in M7 (the planned device session).
2. **No v0.3.x pilot APK built from M3.** *Mitigation:* M7 build/sign/release pipeline.

## 🔶 Important (M4–M6 / hardening)
3. **Windows screenshots not human-reviewed here.** 16 captures saved (engine output) but pixel/layout review was not possible in this environment. *Mitigation:* human QA pass over `PHASE3/screenshots/m3/`; fix any layout/font regressions found.
4. **Per-session ending matrix not exhaustively exercised.** Automated: session 1 ending-once + finale. Other figure/session endings and every mission-complete banner path rely on shared logic but aren’t individually asserted. *Mitigation:* M4 matrix tests.
5. **No row-by-row `content_diff` (95 Q + sessions) vs DOCX.** Structural/behavioral validation passed; a verbatim row diff is still valuable. *Mitigation:* M4/M7 content diff report.
6. **`typed2`/free-text acceptance breadth.** Normalized matching covers stored variants and sampled cases; uncommon learner phrasings may be rejected. *Mitigation:* expand accepted variants from observed play data; keep scoring fair.
7. **3D diorama performance on Android unknown.** Mobile renderer chosen; real-device FPS/memory not measured. *Mitigation:* M7 perf pass; simplify assets if needed.
8. **Audio is architecture-level, not production-complete.** Buses/persistence/SFX hooks exist; original/licensed music/ambience polish is M6. *Mitigation:* M6.
9. **Harness exit leak warnings.** M3/M2 harnesses quit mid-transition and can emit benign ObjectDB/resource warnings; pass/fail remains reliable via summary/exit code. *Mitigation:* optional graceful teardown (low priority).

## 🟡 Minor / known by design
10. **Shared-lives group rule unresolved — not implemented.** Group mode keeps unlimited retries/no hearts and per-player `earned[]` scoring. *By decision; do not implement until resolved.*
11. **Mastery L4 figure label vs PDF mockup.** Card/logic follows DOCX content (personification); PDF mockup shows a different color/label. *Documented; content authority wins.*
12. **Group first-clear / progress is shared.** Progress/clears are shared across the local group; points are per named player via `earned[]`. Solo uses genuine first-clear awarding. *Intentional; verify UX messaging in M5.*
13. **Screenshot set is synthetic-state, not full manual playthrough.** Mid-animation/feedback states not captured. *Automated harness covers logic; manual UX pass still needed.*
14. **Private GitHub remote unauthenticated.** Local Git is fine; push requires user `gh auth login` / remote setup. *Non-blocking.*

## Resolved in M3 (from earlier register context)
- **PLAY not gated by LEARN/EXPLORE:** fixed (`play_screen` redirects to hub unless learned+explored; Mastery exempt).
- **Crash-site/story routing dead-end into old flow:** rewired to mission briefing → world map; Home CONTINUE added; `intro_seen` vs `story_complete` separated.
- **QuestionCard stale-widget crash on reconfigure/retry:** fixed (clears `_field/_bank/_tray/_check` refs and child list on `configure`).
- **Arrange order-comparison fragility:** addressed by normalized order checking + solvability validation; display tiles shuffled separately.
- **Save duplicate-award risk:** schema v2 guards (cleared replay 0, group `earned[]`, genuine first-clear rule).
- **Flow/M3 test harness dying on scene swaps:** fixed via deferred anchor bootstrap (also applied to M2 `flow_test`).
