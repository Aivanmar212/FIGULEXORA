# PHASE 1 — PHASE ACCEPTANCE CRITERIA (Phases 1–8)

**Rule:** a phase is complete only when ALL criteria are met and the user signs the gate. Status markers: ✅ met · 🟡 proposed · ❌ not met.

---

## PHASE 1 — Framework & architecture (this phase)
- ✅ Empty project skeleton exists at `D:\FIGURIXORA` (created 2026-11-07; directories only, no game files)
- ✅ Architecture ADRs 001–013 written (PHASE1_TECHNICAL_ARCHITECTURE.md)
- ✅ Android landscape config spec written (PHASE1_LANDSCAPE_ANDROID_CONFIG.md) — not yet applied to a project.godot (that is Phase 2 kickoff after approval)
- ✅ Folder/git strategy written (skeleton created)
- ✅ Asset pipeline spec written
- ✅ Content migration & validation plan with executed preliminary conformance check (71/95 OK; 24 flags explained)
- ✅ Test strategy written; acceptance criteria (this file) written
- 🔴 **User ratification required for all §D-items before Phase 2**
- **Gate artifact:** this report set signed off

## PHASE 2 — Landscape UI + 3D Android PoC
- Project boots in Godot 4.7; landscape 1920×1080 preset applied; orientation lock on device (rotate = no-op)
- One slice works: Splash → Home → world-map scene → one PLAY MCQ with working TimerRing → save persists
- FPS ≥ 55 mid-tier; cold start ≤ 4 s; APK ≤ 45 MB
- `landscape_smoke_test` + compile check green (executed, logged)
- Gate: perf + device sign-off by user

## PHASE 3 — Core structure & navigation
- All 36 screens reachable; Home↔menus, Mode→Survivor→Name(group), map⇄session hub; back/X semantics uniform
- Session-complete interstitial for all 10 sessions; timer enforced; SIMULATE untimed; retries unlimited
- compile/boot/session_flow/session_ending/timer/reliability suites green on FIGULEXORA namespace (executed logs)
- Gate: navigation freeze sign-off

## PHASE 4 — Content & activities
- `content_diff` exits 0: 95/95 items conform (verdict file committed)
- LEARN/EXPLORE/SIMULATE/PLAY per session; verbatim DOCX copy loaded; TTS narrates learn strings
- Badges granted at S6/S9; stars isolated to PLAY; items unlock per Explorer Bag spec
- Gate: content freeze — no content edits afterward except typo fixes logged in decision register

## PHASE 5 — Art & 3D
- Style frames signed off (P5-A…P5-E); all placeholder assets replaced; no `source: non_source` **artwork** (code-tagged content data is fine)
- Biomes render ≥ 55 fps; APK ≤ 45 MB; memory ≤ 250 MB
- Provenance file complete for every shipped file; zero unclear-copyright assets
- Gate: art sign-off by user

## PHASE 6 — Integration
- Solo + group pass-and-play E2E green; My Progress computes real metrics; Explorer Bag unlock pipeline verified; Settings fully functional (sound/volume/font/theme variants) — no difficulty system
- `e2e_solo_run` green; migration test green; accessibility pass documented
- Gate: feature freeze; release notes locked

## PHASE 7 — Android testing & optimization
- Zero crash/ANR in 30-min soak on each matrix device; orientation lock; install/upgrade loops; release AAB signed (keystore user-held)
- Device matrix report attached; sizes under budget; manifest permission audit = zero sensitive permissions
- Gate: release candidate approval

## PHASE 8 — Release & docs
- v1.0.0 AAB/APK delivered or published; checksums recorded; README + teacher one-pager + store listing; `FIGULEXORA_PLANNING` archived in-repo; tag `v1.0.0`
- Definition of Done (report 10) satisfied and checklist attached
- Gate: release approval

## Global Definition of Done (v1.0.0)
Landscape-only on every supported device ✔ · 95 verbatim questions ✔ · all sessions/interstitials/ending texts ✔ · offline with save ✔ · zero TAGORA strings/branding ✔ · two source docs untouched ✔ · no hearts/difficulty systems (unless D-09 ratified otherwise) ✔ · all Phase gates signed ✔
