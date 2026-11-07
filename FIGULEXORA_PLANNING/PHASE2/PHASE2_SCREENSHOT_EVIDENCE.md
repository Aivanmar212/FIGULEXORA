# PHASE 2 — SCREENSHOT EVIDENCE

**How captured:** dev-only runner `tools/shot_runner.gd` (activated via temporary autoload, since removed) booted each scene in a real windowed Godot process (Vulkan, Forward Mobile, Intel UHD Graphics, Windows), waited a fixed number of frames, and saved the viewport via `get_viewport().get_texture().get_image()`. Screenshots are therefore **actual engine output, not mockups**. They were captured at the dev window size 960×540; on-device output renders at native resolution.

| File | Shows | Proves |
|------|-------|--------|
| screenshots/01_splash.png | Y2K splash: checkerboard frame, sun, mountains, sea, island, crashed plane, helicopter, wooden sign with compass medallion, FIGULEXORA wordmark + "THE GREAT LANGUAGE ADVENTURE" (Godot-drawn), TAP TO BEGIN | splash renders; brand direction; tap/auto-advance wired |
| screenshots/02_home.png | Cove backdrop; FIGULEXORA wordmark; WELCOME EXPLORER panel with persisted stats (best streak / correct / wrong); points chip top-left (shows 10 from the previous run — **persistence across restarts proven**); START THE ADVENTURE / HOW TO PLAY; footer controls | Home renders; buttons laid out; save loads into UI |
| screenshots/03_world.png | 3D crash-site diorama (terrain, path, river, crashed plane, palms, rocks, explorer figure) + goal gate "JUNGLE MISSION 1–10" with rotating gold coin + Label3D; 2D HUD: mission banner, points chip, YOUR JOURNEY panel, HOME / START SIMILE MISSION buttons | 3D world + 2D cockpit overlay render together; camera orbit works |
| screenshots/04_play_idle.png | SIMILE · LEVEL 1 OF 10 header; question card (DOCX-verbatim question); 10 s TimerRing (shows 9 mid-countdown); A/B/C answer buttons; points chip | PLAY screen renders; timer counts; answer UI matches DOCX type |
| screenshots/05_play_correct.png | Feedback overlay "Correct! +10 ☆" with verbatim explanation; answer A marked green; CONTINUE button; points chip (10 after fix) | Answer flow + first-try scoring + feedback rendering |

## Known caveats
- These are **Windows captures**, not Android device screenshots. Device capture requires adb + a connected phone: `adb exec-out screencap -p > screen.png`.
- Wrong-answer and timer-expiry overlays were not captured (paths reviewed only).
- The 02_home panel stats (10 points etc.) reflect dev-run data; the local prototype save was reset to zero afterwards (see Known Issues #5).
- 3D art is deliberately primitive geometry — functional proof, not final quality.
