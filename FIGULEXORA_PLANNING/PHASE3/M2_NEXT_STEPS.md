# M2 — NEXT STEPS (waiting for your review before M3)

## 1. Decisions/rulings I need
1. **GitHub:** install `winget install GitHub.cli` (authorize?) → `gh auth login` (you, browser) → private repo `FIGULEXORA` + push. Until then local-only.
2. **Adventurer Rank row:** keep as-is / drop entirely (D-09 strict)?
3. **Group mode:** confirm pass-and-play semantics (sequential names, individual scores — as built) — or a variant (shared-lives — not recommended; conflicts with ratified no-hearts rule).
4. **Device session** (you, ~10 min): install `D:\FIGURIXORA\build\android\figulexora-debug.apk` (Phase-2 build — M2 not in it!) or wait for the M7 build; ideally both: quick sanity of Phase-2 APK + full M7 gate.
5. **APK now or after M4?** M2 could be packaged immediately (recommend: after M3–M4 content lands, single rebuild at M7; interim install any time you want — ask).

## 2. M3 preview (World & missions — after your approval)
World island parchment map (art-led, buttons overlay nodes) · mission maps ×3 (jungle/river/repair) + Mastery cockpit · 3D dioramas upgraded (lighting, props, fog, performance) · world HUD → client plank bar · node unlock/gating by progress (Phase-4 ledgers begin here) · M3 device check (FPS on YOUR phone — mandatory renderer question resolved) · gate: map + mission navigation freeze.

## 3. Boundaries honored until then
No M3 work begins. No mission content, endings, question bank, badges/items pipelines. TAGORA_dev read-only. Source docs untouched. Releases APK untouched. No keystore, no credentials.

## 4. Immediate repo actions (once you approve gh install)
```
winget install --id GitHub.cli -e
gh auth login          # you: browser flow
gh repo create FIGULEXORA --private --source=D:\FIGURIXORA --remote=origin --push
git remote -v          # confirm
```

## 5. What to check in the screenshots (your 5-minute review)
- Home vs PDF p2/p3: explorer art style acceptable? Sign wordmark fitting client look? Plank bar labels legible on your phone?
- Survivor portraits: style direction approved for replacement in M5? Kai's goggles read okay?
- Settings rows: all seven acceptable incl. the two judgment calls (RANK cosmetic / EDT viewer)?
- Any copy the client would reject (warning wording, button labels)?
