# CLIENT DECISION SHEET — FIGULEXORA

**Date:** 2026-11-08  
**Purpose:** Help the client make clear decisions on items where the source documents conflict, are unclear, or where the app differs from the documents. **No application code has been changed.**  
**How to use:** For each item, review the evidence and choose one option (or provide your own). Mark your choice in the **Client Decision** box. Recommendations are suggestions only — **not approved decisions**.

---

## CLR-001 — Hearts, Heart Jar, and Number of Tries (during PLAY)

### What the client documents say (exact evidence)
- **PDF (presentation mockups):**
  - Page 2 Settings / Page 3 Progress mockup shows **“3 attempts”** in the answer/attempt context.
  - Page 7 feature card shows **“Points and Hearts”**, **“Heart Jar”** (to show progress), and **“Three Attempts”** (to encourage learning from mistakes) plus “Try Again”.
- **DOCX (revised lesson plan, S1–S10):**
  - **SIMULATE:** “Wrong answer: ‘Try again!’ appears with a hint, and learners may try again as many times as needed because there is no timer.”
  - **PLAY:** “Wrong = ‘Try again!’ with a hint.” (No heart count, no Heart Jar, and no explicit “3 tries only” limit stated for PLAY.)
- **Earlier planning note (context):** described as “retry, no hearts”.

### What the app does now
- During **PLAY**, each session starts with **3 hearts** (shown on screen).
- Each question allows up to **3 tries**.
- On the 3rd wrong try, the app shows the answer and the player loses **1 heart**.
- If hearts reach **0**, the session ends in a game-over style flow (then continues per app flow).
- There is **no Heart Jar picture/container** — only a heart count/chip.

### Why this decision matters
This changes how challenging the game feels, how mistakes are handled, and what appears on screen. It also affects testing and future visual work (Heart Jar). The PDF and DOCX do **not** fully agree.

### Choices
| Option | What it means | Good points | Trade-offs / consequences |
|---|---|---|---|
| **A. Keep current app behavior** | 3 tries per question + 3 hearts per session (no Heart Jar image). | Matches the “three attempts” idea shown in the PDF; clear challenge. | Does **not** match “no hearts” guidance; adds limits not explicitly written in the DOCX PLAY steps. |
| **B. Unlimited tries in PLAY, no hearts** | Player can keep trying with hints (like SIMULATE describes), no heart limit, no game-over from hearts. | Closest to DOCX wording; less frustrating for learners. | Removes the heart/challenge system shown in PDF; requires gameplay/test changes. |
| **C. Hybrid (client specifies)** | Example: unlimited tries but keep hearts as a visual reward, or 3 tries without hearts — you decide the exact rule. | Can balance learning and motivation. | Needs a clear written rule; more design/test work. |

**Recommendation (not approved):** **Ask the client to choose A, B, or C.** If the educational goal is low-stress practice, **B** fits the DOCX better. If the goal is challenge/reward as shown in the PDF, **A** fits better. Also decide whether a **Heart Jar visual** is required (PDF p7) under the chosen option.

**Client Decision (circle/write):** A / B / C / Other: ____________________  Date/Initials: ________

---

## CLR-002 — SIMULATE: How many practice questions?

### What the DOCX says (exact evidence)
For **every session (S1–S10)**, Step 3 (SIMULATE) states the app should draw **5 random questions** from that session’s question pool, **one per level**, using that level’s question type. Practice is **untimed** and results are **not counted** in progress. Example (S1): “The app draws 5 random questions from the Levels 1–10 simile question pool, one for each level, using the question type of that level… no countdown.” S10 uses a combined pool with a specified mix (4 sentence construction + Level 4 multiple choice).

### What the app does now
- SIMULATE shows **all 10 questions** for the session, one after another (not 5 random).
- It is **untimed**, gives **no points**, and does **not** count toward progress (this part matches).

### Why this decision matters
The DOCX clearly specifies 5 random questions. Showing all 10 gives more practice but changes the intended activity design and “stars up to 5” expectations.

### Choices
| Option | What it means | Consequence |
|---|---|---|
| **A. Follow the DOCX (recommended default)** | SIMULATE shows **5 random questions**, one per level/type as specified (S10 follows its stated mix/pool rule). | Matches the written lesson plan; requires implementation + test updates. |
| **B. Keep current behavior** | SIMULATE shows all 10 questions. | Only if the client gives **documented approval** for this deviation. |
| **C. Client specifies another rule** | e.g., 5 random but allow replay, or different S10 behavior. | Must be written clearly. |

**Recommendation (not approved):** **Option A — follow the DOCX**, unless the client has already approved showing all 10 questions in writing. (The DOCX is treated as the default confirmed requirement absent documented approval.)

**Client Decision:** A / B / C / Other: ____________________  Date/Initials: ________

---

## CLR-003 — Mastery (Session 10): What are the 5 levels?

### What the DOCX says (conflicting evidence)
- **Learn (map cards):** 5 locked map pieces labeled **Level 1 – Simile, Level 2 – Metaphor, Level 3 – Personification, Level 4 – Simile, Level 5 – Metaphor**.
- **SIMULATE:** “Four levels are sentence construction and Level 4 is multiple choice.”
- **PLAY text:** says “All items are sentence construction…” but the **sample** shows **Level 4 as a multiple-choice Personification question** (“Which figure of speech fits?” answer C) and Level 5 as Metaphor.
- **PLAY Level 2 sample:** shows `ANSWER: A. mirror` — this looks like a **typing/copy error** in the DOCX; the correct answer should be the sentence “The Tagongon river is a mirror.”

### What the app does now
- L1: sentence arrangement (Simile)
- L2: sentence arrangement (Metaphor) — answer stored as the correct sentence (fixes the DOCX typo)
- L3: sentence arrangement (Personification)
- L4: **multiple choice (Personification)**
- L5: sentence arrangement (Metaphor)

This matches the **PLAY sample** but not the Learn map-card label for L4 and not the “all sentence construction” sentence.

### Why this decision matters
Mastery is the final assessment. The source document contradicts itself, so the team needs the client to confirm the correct structure.

### Choices / questions for the client
1. **Level 4:** Should it be **Simile** (as map cards say) or **Personification** (as the PLAY sample shows)? Should it be **multiple choice** or **sentence arrangement**?
2. **PLAY format:** Are all 5 items sentence arrangement, or is Level 4 multiple choice (as SIMULATE/sample indicate)?
3. **Level 2 answer:** Confirm the answer is the sentence **“The Tagongon river is a mirror.”** (not “A. mirror”).

**Recommendation (not approved):** Follow the **PLAY/SIMULATE sample intent** (L4 = Personification multiple choice; others arrangement) **and** correct the L2 typo to the full sentence — **but only after client confirmation** because the DOCX is internally inconsistent.

**Client Decision:** L4 = Simile / Personification; MCQ / Arrange. All arrange? Yes / No. L2 answer confirmed? Yes / No. Notes: ____________________

---

## CLR-004 — “Push ON/OFF” in Settings

### What the documents say
- **PDF (page 2, Settings mockup):** shows **“Push ON/OFF”**.
- **DOCX:** does **not** mention push notifications.

### What the app does now
- No “Push ON/OFF” setting.
- No push notifications or phone-notification system.

### Why this decision matters
A real push notification feature usually needs phone permissions and extra technical components. A mockup may show an idea that is not required for the pilot. The project rules also avoid unnecessary external services/APIs.

### Choices
| Option | What it means | Consequence |
|---|---|---|
| **A. Not required (mockup only)** | Remove it from the required list; keep Settings as-is. | No new technical risk. |
| **B. Required** | Add a working Push setting. | Client must specify: local reminders or remote push, message timing, permission text. May require platform work and is **not** a simple content change. |

**Recommendation (not approved):** **Option A** for the pilot unless the client explicitly requires notifications and provides the exact behavior. Do **not** add external notification APIs without approval.

**Client Decision:** A / B (specify behavior): ____________________

---

## CLR-005 — Visual style: PDF (Blue/Yellow Y2K) vs. current app look

### What the PDF shows (primary visual reference)
The presentation shows a **Blue/Yellow Y2K** style: blue/white checkerboard borders, wavy/chrome/pink accents, arched **FIGULEXORA** branding, explorer/jungle art, wooden signs, parchment panels, and specific screen layouts (Home, map, lessons, etc.).

### What the app does now
The app uses a consistent **parchment/wood/navy/sky/jungle/orange/gold** look (readable and functional) but **does not fully match** the PDF’s Blue/Yellow Y2K framing and exact compositions.

### Why this decision matters
Making the app look exactly like the PDF can be a **large visual redesign** (art, colors, layout, components). The client’s presentation is the primary visual reference, but we need to confirm how strict the match must be.

### Choices
| Option | What it means | Consequence |
|---|---|---|
| **A. PDF is the strict visual target** | Update screens/assets/layout to match the PDF as closely as practical. | Highest effort; plan in phases (start with Splash/Home/World Map). |
| **B. Keep current look, fix specific issues** | Preserve current theme; only fix confirmed usability/content/navigation issues. | Fastest; may not satisfy visual expectations from the PDF. |
| **C. Hybrid** | Keep the current working layout/flow but adopt key PDF colors, logo treatment, and important assets. | Moderate effort; needs a prioritized list. |

**Recommendation (not approved):** Use the **PDF presentation as the primary visual reference** (per client instructions). Choose **A (phased)** or **C** based on timeline/budget, and confirm which screens are highest priority.

**Client Decision:** A / B / C / Priority screens: ____________________

---

## CLR-006 — Which files are the final approved versions?

### What we were asked to use
- `TAGORA_10_SESSIONS-REVISED(4).docx`
- `Blue Yellow Y2K Project Presentation(1).pdf`

### What we found (workspace search)
- Found in project: `D:\FIGURIXORA\TAGORA_10_SESSIONS-REVISED.docx`
- Found in project: `D:\FIGURIXORA\Blue Yellow Y2K Project Presentation.pdf`
- **Not found** (searched `D:\` and user profile, excluding system-heavy areas): files with the exact `(4)` and `(1)` suffixes in the names above.

### Why this decision matters
If newer file versions exist, questions, wording, or screens may be different. The audit may need to be updated.

### Choices
| Option | What it means |
|---|---|
| **A. The files in `D:\FIGURIXORA\` are final** | The non-suffixed DOCX/PDF are the approved versions. |
| **B. Provide the `(4)` / `(1)` files** | Client sends/uploads the exact files; team re-checks for differences. |

**Recommendation (not approved):** **Option B if those files exist**; otherwise confirm Option A in writing.

**Client Decision:** A / B (file locations): ____________________

---

## CLR-007 — “How to Play”: 7 steps (PDF) vs. 6 steps (app)

### What the PDF shows (evidence)
PDF page 3 shows a **“How to Play”** panel with **7 numbered step cards** (in a 3×2 grid plus one wide card) and a tagline/banner context. The visual analysis identifies steps including: (1) Choose a Game Mode, (2) Choose the Survivor, (3) Opt for the Adventure, (4) Walk the Paths, (5) Complete the Mission, (6) Learn and Have Fun, (7) Find the Way Home. *Some text in the PDF image is partly illegible; exact final wording for all 7 steps and the tagline should be confirmed from the clearest PDF source or client text.*

### What the app shows now (6 steps)
1. Choose Mode — “Pick SOLO to learn at your own pace, or GROUP to play and learn with friends.”
2. Choose Survivor — “Select your survivor character to join the Great Language Adventure.”
3. Mini Lesson — “Read a short lesson about Simile, Metaphor, or Personification before you play.”
4. Mini Game — “Answer challenges in the gameplay path. Read carefully, think, and try your best.”
5. Progress — “Earn points and track your progress as you complete missions and levels.”
6. Unlock — “Finish missions to unlock new areas and reach the Mastery challenge.”

### Why this decision matters
The number of steps and the wording guide new players. The PDF appears to require 7 steps; the app currently shows 6 with different wording.

### Missing/mismatched (to confirm)
- **Step count:** 7 (PDF) vs 6 (app).
- **Likely missing theme/step:** “Find the Way Home” (step 7 in analysis) and/or the PDF’s exact “Walk the Paths / Complete the Mission / Learn and Have Fun” framing.
- **Tagline:** PDF-related tagline referenced as “Learn the language, help the survivors, and find the way home.” (confirm exact text/placement).

### Choices
| Option | What it means |
|---|---|
| **A. Match the PDF’s 7 steps** | Client provides/confirms the exact 7 step titles + descriptions + tagline; app is updated to match. |
| **B. Keep 6 steps** | Only if client approves current wording as final. |

**Recommendation (not approved):** **Option A** — confirm the exact 7 steps and tagline from the client/PDF and update the app to match.

**Client Decision:** A / B. Approved 7 steps/tagline: ____________________ (attach text)

---

## Quick summary for the client
- **Most important decisions:** CLR-001 (hearts/tries), CLR-002 (SIMULATE 5 questions — DOCX default), CLR-005 (visual style).
- **Easy confirmations:** CLR-004 (Push), CLR-006 (final files), CLR-007 (How to Play text).
- **Needs careful review:** CLR-003 (Mastery has conflicting instructions in the DOCX).

*All recommendations are for discussion only. No gameplay or content has been changed.*