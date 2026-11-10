# HEART JAR / PUSH REQUIREMENTS REPORT — FIGULEXORA

**Date:** 2026-11-08

---

## 1. Heart Jar

### Evidence search
- Searched DOCX text (`TAGORA_10_SESSIONS-REVISED.docx`), all planning `.md`/`.txt`, and codebase for "Heart Jar" / "heart jar".
- "Heart Jar" appears only in PDF p7 (feature card V) and in derived analysis docs (`CLIENT_REFERENCE_COMPARISON.md`, `GAMEPLAY_FLOW_AUDIT.md`, `REQUIREMENTS_TRACEABILITY_MATRIX.md`, `PHASE1_CONTENT_MIGRATION_VALIDATION.md`).
- The revised DOCX specifies unlimited retries ("as many times as needed") and the pilot guide states "retry, no hearts."

### Intended behavior (per PDF p7)
- Card V "Points and Hearts System": "1 Points and Hearts (To reward correct answers.) 2 Heart Jar (To show learners their progress.) 3 Three Attempts (To encourage learning from mistakes.)"
- The Heart Jar is a visual progress indicator for hearts.

### Does it exist in the app?
- The app has numeric session hearts (3 per session, HUD chip) and game over at 0 hearts, plus 3 attempts per question. There is **no Heart Jar visual**.

### Classification
- **PENDING CLIENT DECISION.** Conflict: PDF p7 implies hearts + 3 attempts + Heart Jar; revised DOCX and pilot guide imply unlimited retries and no hearts. The app currently implements the PDF style (hearts + 3 attempts). 
- No change made. Heart Jar visual not added (would be a new asset/UI feature; client decision required on whether hearts remain at all).
- If client confirms hearts remain: add a Heart Jar visual (asset + UI) in a future pass.
- If client confirms DOCX (no hearts, unlimited retries): remove hearts and the 3-attempt cap (gameplay change — requires explicit approval).

---

## 2. Push

### Evidence search
- "Push ON/OFF" appears in PDF p2 Settings mockup and derived analysis. No push/notification code exists in the app (`scripts/` has no Notification/OS push references).
- DOCX does not mention push notifications.

### Intended purpose
- PDF p2 Settings row labeled "Push ON/OFF" (alongside Sound, Volume, Hot Style, Font Size, Category Level). Likely a toggle for push notifications.

### Does it exist?
- No. No push notification system, permission request, or toggle wired to any OS API.

### Classification
- **PENDING CLIENT DECISION / likely mockup-only.** No external API will be introduced (per strict rules). If push is required, it needs a native Android notification plugin and store-compliance review — out of scope for this pilot. Documented as not implemented. No change made.