# PHASE 2 — KNOWN ISSUES

Severity: 🔴 blocks Android sign-off · 🟠 should fix in Phase 3 · 🟡 cosmetic/backlog

## 🔴 Open
1. **Physical Android validation missing entirely.** APK built and binary-verified, but no phone has run it. Renderer risk (Vulkan on budget GPUs) unproven. → User device session (PHASE2_ANDROID_TEST_REPORT.md §2).
2. **Timer expiry & wrong-answer paths not exercised in UI captures.** Code paths reviewed (`_on_time_up`, unlimited-retry reset) but never run. First device session must hit B/C and let the timer lapse.
3. **Git not installed on the dev machine.** D-24's private-repo plan is unexecuted; `.gitignore`/`.gitattributes` prepared. No commits exist. → Install Git (or authorize me to), then init repo.

## 🟠 Phase 3 items
4. **Temporary art.** All shipped art is original but PoC-grade (flat SVG dioramas, untextured 3D primitives, default engine font). Fine for motion, not for release; Phase 5 replaces.
5. **SVG `<text>` silently dropped** by the importer — brand text must stay in Godot Labels/NinePatch (splash, home, and any future SVG-with-text). Watch for this in badges/icons.
6. **Save probe side effects.** `tools/save_probe.tscn` mutates the local prototype save when run (used to verify persistence + then reset to zero). Keep out of CI or isolate with `use_test_save`-style override in future.
7. **No FPS/memory overlay.** `Performance.monitor` not surfaced; measurement plan in PHASE2_PERFORMANCE_REPORT.md §4. Add a Settings toggle in Phase 3+.
8. **World scene polish:** "JUNGLE MISSION 1–10" Label3D renders small; frond shadows alias into star patterns (reduce shadow bias / shrink fronds); camera orbit lacks inertia; no collision; full route to the gate not walkable (by design — scope).
9. **Brand wordmark positioning is absolute** (55–175 px top strip). On ultra-wide (>21:9) the sign art and text stay centered but sign is fixed width — check alignment on 21:9 tablet landscape; may need anchor-centering rework.
10. **Export `exclude_filter` uses globs** (`FIGULEXORA_PLANNING/*`, `docs/*`, `tools/*`, `*.md`, source docs). Verified none of those got into the APK today — but every new top-level file must be re-audited at Phase 7.
11. **shot_runner.gd remains in the tree** — inert without `-- --capture` and without a temporary autoload entry; documented here so it is never copied into release tooling by accident. It creates `FIGULEXORA_PLANNING/PHASE2/screenshots` if invoked.
12. **Debug build is 27.4 MiB** — mostly Godot engine + Vulkan libs; fine for PoC; release stripping in Phase 7 may reduce.

## 🟡 Cosmetic/backlog
13. Crashed-plane readability; coin spin easing; home points chip glyph alignment (baseline) at small font; splash auto-advance vs tap race is safe but tap-during-fade should fade faster; best-streak stat only counts first-try streaks (by design, undocumented in-UI).
14. Question header duplicates the question text ("WHAT TWO THINGS ARE COMPARED?" + question) — simplify in Phase 4 UI pass.
15. No sound effects at all yet (AudioManager not ported) — out of PoC scope, but "answer correct/wrong" lacks feedback audio.
16. Windows 10 Defender SmartScreen may flag unsigned debug APK installs on some phones; harmless; release signing solves.

## Fixed this phase (for the record)
- Points chip never updated on a correct answer (it only updated on wrong answers) — fixed; verified via capture (chip shows 10/20 across runs).
- Splash auto-advance ran during capture loop — ShotRunner autoload removed post-capture; project.godot contains only SaveService.
- Splash/home SVG `<text>` dropped by importer — brand wordmarks re-implemented as engine Labels; splash re-captured showing FIGULEXORA on the sign.
- `.tscn` files written with UTF-8 BOM broke parser — rewritten BOM-free.
- `class_name` hides autoload singleton errors — removed `class_name` from autoload scripts.
- Variant-inference parse error in SaveService — typed locals.
- ETC2/ASTC VRAM compression missing for Android export — enabled; export then succeeded.
