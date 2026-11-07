# PHASE 3 — TEST RESULTS (through M3)

**Honesty rule:** only executed checks are marked with evidence. Windows engine output ≠ Android device proof.

## 1. Executed (M1–M2 baseline, still relevant)
| # | Check | Result | Evidence |
|---|-------|--------|----------|
| T-01 | Path resolution (key paths) | ✅ | M1 session |
| T-02 | Headless boot (project loads) | ✅ | Godot 4.7.2 console; clean boot/import |
| T-03 | Phase-2 APK hash unchanged (when checked earlier) | ✅ | M1 record (SHA-256 matched Phase-2 release) |
| T-04 | Content manifest rows generated | ✅ | 95/95 records (M1) |
| T-M2 | M2 navigation/flow harness | ✅ **25 pass / 0 fail** | `tools/flow_test.gd` (re-run after M3; scene-swap safe) |
| T-M2S | M2 screenshots | ✅ 13 captures | `PHASE3/screenshots/m2/` |

## 2. Executed this M3 session
| # | Check | Command / method | Result | Evidence |
|---|-------|------------------|--------|----------|
| T-M3-01 | Headless import | `Godot ... --headless --path D:\FIGURIXORA --import` | ✅ | exit 0; benign build-tools Target SDK notice only |
| T-M3-02 | Headless boot | `... --headless --quit-after 240` | ✅ | exit 0, clean console |
| T-M3-03 | M3 automated harness (full) | `... --headless --path D:\FIGURIXORA res://tools/m3_test.tscn -- --m3-test` | ✅ **146 checks, 0 failed** | `C:\Users\aivan\AppData\Local\Temp\opencode\m3_test.log` |
| T-M3-04 | M2 regression harness | `... res://tools/flow_test.tscn -- --flow-test` | ✅ **25 checks, 0 failed** | `C:\Users\aivan\AppData\Local\Temp\opencode\flow_test.log` |
| T-M3-05 | M3 windowed screenshots | `... --resolution 1600x900 res://tools/shot_runner.tscn -- --capture-m3` | ✅ 16/16 `err=0` | `PHASE3/screenshots/m3/`, `m3_shots.log` |

### T-M3-03 coverage (automated, 146 checks)
- Content DB: loads without errors; 30/30/30 simile/metaphor/personification + 5 mastery; 10 sessions.
- Answer checking: normalize; MCQ correct/wrong; typed accepted; `typed2` accepts both things / rejects nonsense.
- Arrange: every arrange item solvable; `display_tiles()` shuffles (never stored order, same tiles).
- Timers: MCQ 10s, typed 30s, all Mastery 10s.
- Save/awards: first clear awards; replay awards 0; no duplicate; cleared/5★ first-try; wrong before clear → 0 award, not first-try; session complete; ending flag; reset clears points/badges.
- Group: 3 players persist; each earns same question once; cannot farm; pass-and-play advances.
- Lock chain: jungle open, river locked → unlocks after 30 simile clears; next region/badges/answer record.
- Screens load: world map markers, mission nodes/bands, session hub stages, learn (paged → marks read), all 10 explore modes build, simulate (hint, no points).
- Gameplay edges: Home CONTINUE hidden/shown/routes; crash-site CTA routes to world map; progress/badges/bag/settings load; settings category panel opens; PLAY gated → hub until LEARN+EXPLORE; hotspot correct pick recorded; explore completion panel + marks explored; simulate whole session (10 qs) awards 0 points, clears no level, records simulated.
- Full PLAY run: 10 session-1 challenges answered via the real `QuestionCard` (incl. typed `Coconut palm and hills` case), feedback shown, session cleared, 100 pts, ending shown once + flag recorded; replay awards 0 and does not re-fire ending.
- Mastery + finale: cockpit loads (5 cards, piece 1 open/5 locked); 5 clears complete mastery, unlock home; finale stage 1 NEXT → stage 2 FINISH (copy swaps) → marks story complete, awards Journey Home Hero, returns Home.

## 3. NOT RUN / UNVERIFIED (explicit)
| # | Check | Why / status |
|---|-------|--------------|
| T-A1 | Android install/runtime/render/input | **No device test this session** — deferred to final pilot build. |
| T-A2 | On-device performance (3D dioramas, transitions, low-end) | Unverified. |
| T-A3 | Touch safe-area / camera cutout on real devices | Unverified. |
| T-A4 | Bundled font rendering on Android | Unverified on device (engine path used on Windows). |
| T-M3-06 | Human visual review of the 16 M3 screenshots | Not performed in this environment; files saved for review. |
| T-M3-07 | Full manual end-to-end playthrough (all 95 + mastery) on touch | Not run; core paths automated, not the whole UX. |
| T-M3-08 | Every session ending variant / mission-complete banner per figure | Core ending-once automated (session 1) + finale automated; full per-session matrix deferred to M4. |
| T-M3-09 | Row-by-row `content_diff` vs DOCX | Not run; content DB validated structurally/behaviorally, not diffed row-by-row. |
| T-M3-10 | Group shared-lives rule | **Not implemented** (decision unresolved). |
| T-M3-11 | Fresh v0.3.x APK build/sign/install | Not run (v0.2.0 remains latest). |

## 4. Known harness notes
- Harnesses bootstrap a deferred anchor to survive scene swaps (otherwise `change_scene_to_file` frees the test node). Quitting mid-transition can emit benign `ObjectDB`/resource-in-use warnings; pass/fail is determined by the summary line and exit code.
- `--check-only --script` reports false autoload (`AudioManager`) errors outside runtime; runtime harness results are authoritative.
