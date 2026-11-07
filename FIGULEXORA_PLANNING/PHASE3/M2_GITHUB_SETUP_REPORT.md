# M2 — GITHUB SETUP REPORT

**Date:** 2026-11-08 · **Outcome:** LOCAL REPO READY & SECURE; PRIVATE REMOTE NOT YET CREATED (authentication required — user step).

## What was done
1. GitHub CLI installed: **gh 2.103.3** (`winget install --id GitHub.cli -e`).
2. Authentication check: `gh auth status` → **"You are not logged into any GitHub hosts."**
   - I did **not** run `gh auth login` (it is your interactive browser step and I will not touch credentials/tokens).
   - No public repo was created. No password/token was requested, seen, or stored.
3. Repository content reviewed for leakage **before** any push:
   - `.gitignore` excludes: `build/`, `FIGULEXORA_RELEASES/`, `.godot/`, all APK/AAB/idsig, keystores (`*.jks`,`*.keystore`,`*.p12`,`*.pem`,`*.key`), local prototype save `figulexora.cfg`, source documents (PDF/DOCX), `FIGULEXORA_PLANNING/**/screenshots_raw/`.
   - `git ls-files` audit (83+95+16 paths): **no APK, no build output, no keystore, no local save cfg, no source document** staged or committed.
   - Commit history: 4 commits, all authored locally as "FIGULEXORA Dev <dev@figulexora.local>" (placeholder identity — configurable with `git config user.name/user.email` before pushing).
4. Local state: branch `main`, working tree clean. Commits: `cd7a4bb` (baseline) → `886e241` (M2) → `771c0ae` (docs) → `e24d67f` (version 0.2.0).

## Precise remaining step (yours, ~2 minutes)
```
gh auth login                     # choose: GitHub.com → HTTPS → Login with web browser → paste one-time code
gh repo create FIGULEXORA --private --source=D:\FIGURIXORA --remote=origin --push
gh repo view FIGULEXORA --json url,visibility   # expect "url": ... "visibility": "PRIVATE"
```
After that, `git remote -v` shows `origin  <url> (push)`. Do **not** run these with `--public`.
If `gh auth login` fails (no browser here), tell me and I'll document the SSH alternative — still no tokens through me.

## Verification commands to run after pushing
```
git ls-remote --heads origin            # expect refs/heads/main
gh repo view FIGULEXORA --json visibility # expect PRIVATE
git status                              # expect: up to date, nothing to commit
```

## What stays OUT of the repo (intentionally)
Source documents (client property) · APKs/builds · keystores/credentials · local `figulexora.cfg` saves · logs.

## Status: ⏳ WAITING ON USER AUTHENTICATION — push not attempted, repo private by default, nothing uploaded.
