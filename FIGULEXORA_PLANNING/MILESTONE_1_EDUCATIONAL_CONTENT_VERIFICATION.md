# Milestone 1 — Educational Content Verification and Correction Planning

## 1. Objective
Conduct a comprehensive, question-by-question verification of all **95 PLAY questions** in the authoritative revised educational content document (`TAGORA_10_SESSIONS-REVISED.docx`) against the current FIGULEXORA implementation. This milestone is strictly for verification, evidence collection, discrepancy identification, and correction planning. No production files are modified.

## 2. Source-of-Truth Rules
1. **Primary educational authority:** `TAGORA_10_SESSIONS-REVISED.docx`
2. **Current implementation:** Actual FIGULEXORA source files, question banks, JSON/CSV data, and related gameplay scripts.
3. **Supporting project documentation:** Relevant files under `FIGULEXORA_PLANNING`.

Important:
- The revised DOCX is authoritative for educational content.
- The current implementation must be inspected directly. Do not assume that existing questions are correct.
- Do not replace client-provided educational material with general knowledge.
- Do not silently correct spelling, grammar, wording, examples, answers, or explanations.
- Preserve the source document's terminology and intended educational meaning.
- If a question or answer is ambiguous, report it for human review instead of guessing.

## 3. Scope of Verification
Locate and inspect all 95 PLAY questions in the actual game implementation. Verify each question against the revised DOCX, including:
1. Session number and question placement.
2. Question wording.
3. Answer choices, where applicable.
4. Correct answer.
5. Explanation or feedback shown to the player.
6. Educational concept being assessed.
7. Question type and expected interaction.
8. Duplicate, missing, or misplaced questions.
9. Whether the question is associated with the correct session.
10. Whether the implementation changes the original educational meaning.

Check all ten sessions. Do not stop after inspecting a sample.

## 4. Comparison Requirements
Create a traceable comparison for every question. Use these classifications:
- **MATCH:** Implementation accurately matches the revised DOCX.
- **WORDING DIFFERENCE:** Wording differs; determine whether the educational meaning remains unchanged.
- **ANSWER MISMATCH:** The implemented correct answer differs from the source.
- **CHOICE MISMATCH:** Answer choices are missing, changed, or incorrectly assigned.
- **EXPLANATION MISMATCH:** Feedback or explanation differs materially.
- **MISSING:** A question in the revised DOCX is absent from the implementation.
- **EXTRA:** An implemented question cannot be found in the authoritative source.
- **MISPLACED:** A question belongs to a different session or position.
- **AMBIGUOUS:** The source or implementation does not provide enough evidence to determine correctness.
- **NOT VERIFIABLE:** Required implementation data or source content cannot be accessed.

Do not classify a question as MATCH merely because its topic is similar.

## 5. Evidence Requirements
For every discrepancy, provide:
- Question ID or implementation identifier.
- Session number.
- Exact location in the DOCX (page, heading, or question number where available).
- Exact implementation file and relevant line number or data key.
- Source version of the question, answer, or explanation.
- Implemented version.
- Clear description of the difference.
- Classification and severity.
- Recommended correction, without applying it.

Use exact quotations only where necessary to demonstrate a discrepancy.

If the DOCX extraction is incomplete or formatting makes a question unclear, inspect the original document carefully. Do not invent missing text.

## 6. Required Deliverables
Create the following files under `D:\FIGURIXORA\FIGULEXORA_PLANNING\`:

### A. `MILESTONE_1_EDUCATIONAL_CONTENT_VERIFICATION.md`
Include:
- Audit objective and scope.
- Source documents and implementation files inspected.
- Complete inventory of all 95 questions.
- Question-by-question comparison results.
- Session-by-session verification summary.
- Evidence references for every discrepancy.
- Total counts for MATCH, WORDING DIFFERENCE, ANSWER MISMATCH, CHOICE MISMATCH, EXPLANATION MISMATCH, MISSING, EXTRA, MISPLACED, AMBIGUOUS, and NOT VERIFIABLE.
- Overall verification conclusion.

### B. `MILESTONE_1_EDUCATIONAL_CONTENT_GAP_REGISTER.md`
Create a numbered register of every identified discrepancy. For each item include:
- Gap ID.
- Question ID.
- Session.
- Classification.
- Severity: CRITICAL, HIGH, MEDIUM, or LOW.
- Source evidence.
- Implementation evidence.
- Educational or gameplay impact.
- Recommended correction.
- Dependencies or clarification needed.

Do not inflate severity. Explain why each severity was assigned.

### C. `MILESTONE_1_EDUCATIONAL_CONTENT_CORRECTION_PLAN.md`
Create a prioritized correction plan based strictly on verified discrepancies. Include:
- Proposed correction order.
- Exact affected question IDs and files.
- Required changes.
- Risks and dependencies.
- Regression tests needed.
- Manual educational-content review requirements.
- Acceptance criteria for a future implementation phase.

Do not begin the correction phase.

## 7. Preservation and Safety Constraints
STRICTLY PROHIBITED:
- Modifying production scripts or scenes.
- Editing question banks or educational content files.
- Changing answers or explanations.
- Modifying save files or player progress.
- Changing mission IDs, session IDs, progression, scoring, or unlock logic.
- Changing project settings.
- Building an APK.
- Switching branches.
- Running destructive Git operations.
- Discarding or overwriting uncommitted work.

You may create only the three requested audit deliverables. Preserve the current branch and all existing work.

## 8. Verification Procedure
Before concluding:
1. Confirm that the revised DOCX was successfully read.
2. Confirm that all ten sessions were inspected.
3. Confirm that all 95 PLAY questions were located or explicitly accounted for.
4. Check that no question was silently omitted from the comparison.
5. Cross-check the totals in all three deliverables.
6. Confirm that every reported discrepancy has source and implementation evidence.
7. Confirm that no production file or save was modified.
8. Run only safe, non-destructive checks necessary to establish the current baseline. Do not alter the project to make tests pass.

If the source document does not contain 95 questions, report the actual count and explain the difference. Do not force the results to equal 95.

## 9. Final Report
When finished, provide:
- Classification: COMPLETE, PARTIALLY COMPLETE, or BLOCKED.
- Number of source questions found.
- Number of implemented questions found.
- Number successfully compared.
- Number of discrepancies by classification.
- Any questions that could not be verified.
- All three deliverable paths.
- Confirmation that production files and saves remain unchanged.
- Any limitations encountered.

**STOP CONDITION:** This is Milestone 1 verification and planning only. After generating the three deliverables and final report, STOP. Do not start corrections, implementation, or Milestone 2. Wait for explicit human review and approval.