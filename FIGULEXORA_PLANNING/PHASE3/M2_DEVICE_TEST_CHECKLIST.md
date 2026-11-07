# M2 — DEVICE TEST CHECKLIST (for the user; ~10 minutes)

**Target build:** `D:\FIGURIXORA\FIGULEXORA_RELEASES\FIGULEXORA_v0.2.0_M2_android.apk`
**Honesty note:** nothing on this list has been executed by me — there is no connected device. Fill in the blanks; this document is the acceptance evidence for the M2 build on hardware.

**Phone used:** ___________________________  (model)  ·  Android ________  (version)  ·  Date ________

```
adb devices                                      # or install via Files app (no cable needed)
adb install -r FIGULEXORA_v0.2.0_M2_android.apk  # if using a cable instead of Drive
```

| # | Test | Steps | Expected | Your result |
|---|------|-------|----------|-------------|
| 1 | Install | Drive → download → open file → allow unknown source → Install | App "FIGULEXORA" appears in drawer | ☐ Pass ☐ Fail |
| 2 | Splash | Open app; observe | FIGULEXORA sign + tap-to-begin; tap or wait 3–4 s → Home | ☐ ☐ |
| 3 | Home | Observe composition | Explorer art left-center; FIGULEXORA sign; SOLO/GROUP planks; bottom bar; gear + red ✕ top corners | ☐ ☐ |
| 4 | Solo navigation | SOLO → Survivor screen; tap Aivan; START | Name entry; enter "Aivan Tala"; START THE ADVENTURE → story | ☐ ☐ |
| 5 | Group player selection | Home → GROUP | Grid of 8; tap 2–4 players; START enables only at ≥2; order = roster order | ☐ ☐ |
| 6 | Sequential name entry | Continue app above | "PLAYER 1 OF N — Name for <Survivor>?" for each picked survivor; names saved; individual scores start at 0-0 | ☐ ☐ |
| 7 | Settings | Home gear → toggle MUSIC/FX; slide volumes; flip font size; flip hot style | Toggles flip; sliders move; text persists after leaving & returning to Settings; AUDIO buses respond (mute audible) | ☐ ☐ |
| 8 | Music & sound | With MUSIC + FX on | SFX audible on taps/correct/wrong (no music yet by design); mute removes all SFX | ☐ ☐ |
| 9 | Story → mini lessons | Name → YES! → BEGIN → NEXT ×4 → START | Verbatim intro; lessons pages (Simile/Metaphor/Personification); final page START → crash-site world | ☐ ☐ |
| 10 | World navigation | Drag to look; wheel/pinch zoom (if available); HOME button; START SIMILE MISSION | Camera orbits; buttons respond; 1920×1080 layout no clipping | ☐ ☐ |
| 11 | Landscape lock | Rotate phone 8×; background/foreground via Home button | Stays landscape; resumes without data loss (points intact) | ☐ ☐ |
| 12 | Force-stop & resume | Recents → swipe FIGULEXORA away; reopen | App relaunches cleanly; splash → home; points/name persist | ☐ ☐ |
| 13 | Save persistence | Play one question (correct A); force-stop; reopen Home → MY PROGRESS | Points ≥ 10; correct = 1; no crash | ☐ ☐ |

## Capture tips
`adb exec-out screencap -p > %TEMP%\figulexora_splash.png` (one per screen)
`adb logcat -d > %TEMP%\figulexora_log.txt` then search for `FATAL` / `ANR` — should be empty.

## If something fails
Note: phone model, Android version, screen you were on, what you tapped just before. Send it to me (paste into this file or the chat) and I'll triage before any M3 work.

## After all 13 pass
Mark Phase-2/M2 device evidence complete, then decide on M3 authorization. Until then every "works on Android" statement is **unverified**.
