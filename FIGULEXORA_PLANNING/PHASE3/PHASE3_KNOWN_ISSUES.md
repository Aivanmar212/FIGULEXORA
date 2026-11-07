# PHASE 3 — KNOWN ISSUES (M1 REGISTER)

Rolled forward from Phase 2 + new findings. Severity: 🔴 critical/blocks · 🟠 important · 🟡 cosmetic.

## 🔴
1. **Android runtime unverified to this day** — no device has installed the APK. All platform-dependent risk (renderer, perf, save-on-device, rotation) remains open. Mitigation: user device session before M2 acceptance; mandatory in M7 gate.
2. **Git still not installed** (`git` not on PATH). No version control exists; "Preserve Phase 2 baseline" currently depends on manual folder backups (`build/backup_phase2_baseline_20261107/`). One wrong command from losing history. Mitigation: install Git or authorize install; init before M2 code churn.
3. **32/36 screens missing** — the client app is architectural intent today, not an implementation.

## 🟠
4. **Audio = zero assets, zero engine hookup** in current build. Next deliverable with sound = Phase 6. Settings must include music/SFX/mute buses (client §11).
5. **Art pipeline untested end-to-end** — no Blender→GLB→Godot import has been executed on this machine for this project; first GLB export could surface scale/material problems. Run once in M3 with a single rock asset as smoke test.
6. **Font licensing gap** — no font file in repo; licensed OFL fonts required (Baloo 2/Nunito proposed); without them, either engine default ships (off-brand) or fonts get added ad hoc later.
7. **Home PoC shows reset/quit clutter** the client never drew; PoC-only affordances — must be cleaned in M2 rewrite (keep hidden debug gesture if needed for QA, off by default).
8. **Safe-area insets missing** — gear/X medallions can invade camera holes; add DisplayServer-based margins in M2.
9. **Timer ring → expiry path untested** (code reviewed only). Must be covered by timer_test in M4.
10. **Points-chip bug class** — any HUD chip updated on only some branches; QA grep + timer_test/reliability checks.
11. **World HUD vs client bottom bar** — current HOME/CTA layout not the client's plank bar (How to Play/Bag/Badges); M2/M3 rework decides final Home composition per PDF.
12. **SVG `<text>` dropped** — never bake text into SVGs; always engine-drawn text.
13. **export_filter maintenance** — every build must re-verify planning docs/source docs stay out (M7 audit step).

## 🟡
14. mastery arrange tiles stored in answer order in data (vs scatter elsewhere) — normalization proposal at content freeze; log if applied (manifest §Known anomalies).
15. PDF "Ok" button: rejected as deck artifact — revisit at M1 review with user if they want it as a retro easter egg.
16. Question header duplication on question screens — simplify in M4 UI pass.
17. Interstitial text ellipsis style "…" vs "..." — typography consistency in M6 pass.
18. Screenshot `.import` sidecars landed in planning folder (Godot auto-import) — harmless; excluded from APK; consider moving captures elsewhere later.
19. PoC word "tagongon" world spelling — correct client spelling for Philippines is "Tagongon" (as in source) — verified consistent; keep.

## Closures from Phase 2 (confirmed still closed)
Points chip not updating on correct answers (fixed & captured) · `.tscn` UTF-8 BOM parser failures (rewritten) · class_name/autoload hiding errors (renamed) · ETC2/ASTC missing for export (enabled) · splash auto-advance race in capture harness (autoload removed) · SVG text dropping brand (engine labels) · baseline APK preserved + releases copy hash-verified.
