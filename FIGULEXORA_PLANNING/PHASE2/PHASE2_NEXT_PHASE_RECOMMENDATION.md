# PHASE 2 — NEXT PHASE RECOMMENDATION (Phase 3)

**Recommendation: request Phase 3 approval, but only after the Android device session.** If the build fails on-device, the plan changes (Compatibility renderer preset) before any Phase 3 work.

---

## 1. What Phase 2 proved (and didn't)
Proven: landscape architecture end-to-end · Godot Mobile (Vulkan) on Windows · data-driven HUD over 3D diorama · DOCX-verbatim question with timer + feedback · local save with restart persistence · clean APK with zero permissions + landscape lock.
Not proven: Android runtime at all · performance budgets · wrong-answer/expiry flows in UI · save on real devices · battery/thermal behavior.

## 2. Phase 3 scope (as previously defined — unchanged)
1. Platform scaffold: `git init` (needs Git install or your authorization to install), first commit, `.gitignore` verification build.
2. Port the TAGORA_dev architecture with FIGULEXORA branding, copy-not-move: autoloads (Save/Progress/Question/Audio/Narration/Game/WorldDirector) → `figulexora` namespace; identical APIs; save file `user://figulexora.cfg` (already started — SaveService absorbed into SaveManager port).
3. All 36 screen shells reachable; landscape re-layout; navigation freeze.
4. Session-complete interstitials for all 10 sessions (closes known TAGORA_dev gap); timer enforcement in mission/practice HUDs.
5. `landscape_smoke_test`, `session_ending_test`, `timer_test`; re-run vendored boot/reliability/session-flow suites in the new namespace (executed, logged — never self-certified).
6. Content decision D-12 (mastery 10 s — approved) implemented in code/data review.
7. Keep Phase 2's PoC screens as the art/layout reference for the real screens; replace PoC art with Phase 5 pipeline later.

## 3. Suggested Phase 3 gate criteria (summary — full list in PHASE1_ACCEPTANCE_CRITERIA.md)
- boot/reliability/session_flow/session_ending/timer suites green on FIGULEXORA (executed, logged)
- Every screen reachable in landscape; no portrait layout remains
- Timer enforcement live; SIMULATE untimed; retries unlimited everywhere
- Save schema migration path from PoC `figulexora.cfg` to full v2 (trivial) documented

## 4. What I recommend you do before saying "Phase 3 GO"
1. Device session (30 min): install APK, run the §2 checklist, send me model + Android version + pass/fail + any logcat crash lines.
2. Git: tell me whether to install Git for Windows on this machine (winget) or you will provide it / use another machine.
3. Confirm: PR/AAB timing (internal APK now — approved) and whether the developer phone should receive future CI builds automatically.
4. Confirm scope guard: Phase 3 builds shells, not art — Phase 5 owns art.

## 5. Open decisions carried into Phase 3 (all previously registered)
D-12b mastery timer (approved) · D-16 mastery L2 accepted full sentence (approved representation) · D-17 non_source tagging (approved) · D-19 group mode scope (names-only pass-and-play — needs your confirmation for Phase 3) · D-21 diorama strategy for mission scenes (confirm mix: 3D Jungle/River/Repair, 2D Mastery cockpit) · D-05 Unity skip (confirmed) · D-24 git remote (blocked on Git install decision) · D-09/D-08 (difficulty/Hot Style — dropped by recommendation; confirm) · D-07 EDT CATEGORY LEVEL (drop vs rename — confirm).

## 6. Risk watch items for Phase 3
- Merging PoC SaveService with TAGORA_dev SaveManager v2 — must preserve PoC save (3 dev points) or deliberately reset; document decision.
- Portrait disposition: every TAGORA_dev screen documented as redesign A/B/C — no silent reuse.
- Test-harness namespace collisions (`SaveService` vs `SaveManager`) — unify naming now, not later.
- APK exclusion filter: keep planning folder out; re-audit at each build.

## 7. Ready-to-execute checklist (waiting on your approvals)
- [ ] Device test report (you → me)
- [ ] Git install authorization + remote choice (or defer)
- [ ] Phase 3 scope confirmation (shells + navigation freeze; art excluded)
- [ ] D-19 / D-21 / D-07 / D-08 / D-09 rulings
