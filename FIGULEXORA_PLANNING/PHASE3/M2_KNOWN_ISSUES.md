# M2 — KNOWN ISSUES

Rolled forward + new from M2. 🔴 blocks next gate · 🟠 plan-for-it · 🟡 cosmetic

## 🔴
1. **On-device Android validation still zero.** Everything renders on Windows Vulkan; Android (Vulkan Mobile) behavior, touch, rotation lock on device, save-on-device, APK install — all unverified. **Exit M2 does not imply the app works on your phone.** Required before M7 sign-off; mapping to exact human steps in PHASE2_ANDROID_TEST_REPORT.md remains valid.
2. **No remote repository; gh CLI absent.** Local git only (commits cd7a4bb, 886e241). Pushing FIGULEXORA private repo requires: install GitHub CLI (`winget install GitHub.cli`) and `gh auth login` (browser, you), then `gh repo create FIGULEXORA --private --source=. --remote=origin --push`. I will not do auth without you.

## 🟠
3. **Group pass-and-play turn rotation was never device-tested visually** — data path implemented + exercised via probe, but a human 3-player session is pending (M4/M7). The "shared-lives" phrase from the M2 authorization was deliberately NOT implemented (hearts are banned by ratified rules); if you actually want a shared-lives variant, that's a design decision needing explicit sign-off.
4. **ADVENTURER RANK (Safe/Beginner/Intermediate/Mastery)** is a cosmetic title only — captioned on-screen to that effect. If you'd rather drop it entirely (D-09 strict reading), it's one function to delete.
5. **EDT CATEGORY LEVEL** kept per the PDF; implemented as an honest viewer ("per-category totals sync in Phase 4") — shows 0/30 until the Phase-4 save schema lands.
6. **HOT STYLE (Default/Colored)** kept per the PDF; "Colored" persists but has minimal visual effect today (panels keep palette); real category-accented theming lands with M5 art pass.
7. **Font step setting persists but nothing rescales yet** — UI consumes it when font sizes are refactored to scaled tokens (M5). Currently a stored preference with no visible effect; flagged, not hidden.
8. **SFX volume changes apply live**; Music slider has nothing to play (no music assets yet) — audible check deferred to M6.
9. **Save v1 schema carries figure/level fields** but per-figure 0–30 ledgers don't exist yet — Progress screen and Category Levels show honest zeros until Phase 4 (save migration will add `ledger:*` keys; backup-then-migrate in place).
10. **Lessons pages 2–5 verified by flow test, not screenshots**; capture 1 page only.
11. **Knowledge-base duplication:** story text exists in code (story_screen.gd) and again in DOCX — canonical stays DOCX; code comment marks it verbatim.
12. **Name entry (group) roster order** follows pick order; no reorder UI (fine for pass-and-play; reordering adds no value vs. cost).
13. **Interstitials/endings (M4)** not wired; no session-complete screens exist yet — mission CTAs still jump world→play directly.
14. **APK not rebuilt with M2** — deliberate; rebuild scheduled as M7 gate artifact.
15. **Dev harnesses in-repo** (`tools/shot_runner.gd`, `tools/flow_test.gd`, `tools/save_probe.*`) — inert without flags; must never ship autoloads; export filter excludes `tools/*` — re-verify at APK builds (known-issues watch).

## 🟡
16. Portrait quality is flat-PoC (intentional); splash sign text placement shifts slightly by aspect; home points chip intentionally absent (client-clean) — points visible in My Progress; bottom plank bar labels use glyph + text (rendering of ♪-class glyphs depends on device font — check on Android); GDScript uses two `change_scene_to_file` call sites not yet unified through `change_scene()` fade (world scene's direct `change_scene_to_file` skips the fade).
17. `figulexora.cfg` in %APPDATA% retains player-entered names on this dev machine — irrelevant for release, noted for privacy hygiene.

## Process note (new rule adopted)
All PowerShell-side file I/O must specify UTF-8 explicitly (or bypass PS via .NET with UTF8Encoding(false)). Two mojibake incidents traced to PS default encoding — zero recurrences expected after this milestone's fixes.
