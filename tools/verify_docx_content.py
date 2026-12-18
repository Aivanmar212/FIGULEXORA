#!/usr/bin/env python3
"""Verify data/questions/*.json against TAGORA_10_SESSIONS-REVISED.docx (Milestone 1).

Extracts the 95 PLAY items from the DOCX (10 sessions: simile 1-3, metaphor 4-6,
personification 7-9, mastery 10) and compares them to the committed JSON.

Usage:
    python tools/verify_docx_content.py            # human-readable report
    python tools/verify_docx_content.py --json     # machine-readable summary

Exit code 0 when the checked fields match, 1 otherwise. The report is strict about
prompt/choices/answer/explanation so any wording drift surfaces for review.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
ROOT = Path(__file__).resolve().parent.parent
DOCX = ROOT / "TAGORA_10_SESSIONS-REVISED.docx"

_QUOTES = {
    "\u2018": "'", "\u2019": "'", "\u201a": "'",
    "\u201c": '"', "\u201d": '"',
    "\u2013": "-", "\u2014": "-", "\u2026": "...", "\u00a0": " ",
}


def normalize(text: str) -> str:
    for src, dst in _QUOTES.items():
        text = text.replace(src, dst)
    # DOCX answer slots use varying underscore counts; treat them as one placeholder.
    text = re.sub(r"_{2,}", "___", text)
    return re.sub(r"\s+", " ", text).strip()


def strip_blank_tail(text: str) -> str:
    """Remove trailing answer-slot prompts (e.g. '___ and ___') from open items."""
    return re.sub(r"(?:\s*___\s*(?:and|,)?)+\s*$", "", text).strip()


def load_docx_lines() -> list[str]:
    with zipfile.ZipFile(DOCX) as z:
        root = ET.fromstring(z.read("word/document.xml"))
    return ["".join(t.text or "" for t in p.iter(W + "t")) for p in root.iter(W + "p")]


LEVEL_RE = re.compile(r"^\s*LEVEL\s*0?(\d+)\s*:?", re.IGNORECASE)
ANSWER_RE = re.compile(r"ANSWER:\s*(.*)$", re.IGNORECASE)
EXPL_RE = re.compile(r"^\s*Short explanation:\s*(.*)$", re.IGNORECASE)
OPTION_RE = re.compile(r"(?:^|\s)([A-C])\.\s*")
END_RE = re.compile(r"^\s*(End of Session|Ending Screen|Final Screen|Technological/)", re.IGNORECASE)
BLANK_ANSWER_RE = re.compile(r"^\s*Answer:\s*_+", re.IGNORECASE)


def play_blocks(lines: list[str]) -> list[list[str]]:
    """Return one list of paragraphs per session, from 'Example: PLAY' to session end."""
    blocks: list[list[str]] = []
    current: list[str] | None = None
    for line in lines:
        if line.strip().lower() == "example: play":
            current = []
            blocks.append(current)
            continue
        if current is None:
            continue
        if END_RE.match(line):
            current = None
            continue
        current.append(line)
    return blocks


def split_levels(block: list[str]) -> dict[int, list[str]]:
    levels: dict[int, list[str]] = {}
    current: int | None = None
    for line in block:
        m = LEVEL_RE.match(line)
        if m:
            current = int(m.group(1))
            rest = LEVEL_RE.sub("", line).strip()
            # Mastery headers append the figure name (e.g. "LEVEL 2 : METAPHOR").
            if rest and rest.upper() in {"SIMILE", "METAPHOR", "PERSONIFICATION", "METHAPOR"}:
                rest = ""
            levels[current] = [rest] if rest else []
            continue
        if current is not None:
            levels[current].append(line)
    return levels


def parse_item(level_lines: list[str]) -> dict:
    answer_text = ""
    explanation = ""
    body: list[str] = []
    for line in level_lines:
        am = ANSWER_RE.search(line)
        if am:
            raw = am.group(1).replace("\u2705", "").strip()
            lm = re.match(r"([A-C])\.\s*(.*)$", raw)
            answer_text = (lm.group(2) if lm else raw).strip()
            continue
        em = EXPL_RE.match(line)
        if em:
            explanation = em.group(1).strip()
            continue
        if BLANK_ANSWER_RE.match(line):
            continue
        body.append(line)
    text = normalize(" ".join(body))
    marks = list(OPTION_RE.finditer(text))
    if marks:
        prompt = text[: marks[0].start()].strip()
        choices = []
        for i, mk in enumerate(marks):
            start = mk.end()
            end = marks[i + 1].start() if i + 1 < len(marks) else len(text)
            choices.append(text[start:end].strip())
        return {"kind": "mcq", "prompt": prompt, "choices": choices,
                "answer_text": normalize(answer_text), "explanation": normalize(explanation)}
    return {"kind": "open", "prompt": text,
            "answer_text": normalize(answer_text), "explanation": normalize(explanation)}


def session_meta() -> list[dict]:
    data = json.loads((ROOT / "data" / "sessions.json").read_text(encoding="utf-8"))
    sessions = data["sessions"] if isinstance(data, dict) else data
    return sorted(sessions, key=lambda s: int(s["number"]))


def load_json_questions() -> dict[tuple[str, int, int], dict]:
    out: dict[tuple[str, int, int], dict] = {}
    for figure in ("simile", "metaphor", "personification", "mastery"):
        data = json.loads((ROOT / "data" / "questions" / f"{figure}.json").read_text(encoding="utf-8"))
        for q in data["questions"]:
            out[(figure, int(q["session"]), int(q["level"]))] = q
    return out


def _answer_matches(json_answer: str, docx_answer: str, q: dict) -> bool:
    j = normalize(json_answer).lower()
    d = normalize(docx_answer).lower()
    if not d:
        return True
    if j == d:
        return True
    accepted = [normalize(str(a)).lower() for a in q.get("accepted_texts", [])]
    if d in accepted or j in d or d in j:
        return True
    for a in q.get("tiles", []):
        if normalize(str(a)).lower() == d:
            return True
    return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true", help="emit machine-readable JSON")
    args = ap.parse_args()

    blocks = play_blocks(load_docx_lines())
    sessions = session_meta()
    questions = load_json_questions()
    problems: list[dict] = []
    checked = 0

    if len(blocks) != len(sessions):
        problems.append({"scope": "docx", "field": "play_blocks",
                         "docx": len(blocks), "json": len(sessions)})

    for sess, block in zip(sessions, blocks):
        figure = str(sess["figure"])
        session = int(sess["number"])
        lo, hi = int(sess["level_start"]), int(sess["level_end"])
        levels = split_levels(block)
        expected_levels = list(range(lo, hi + 1))
        missing = [lv for lv in expected_levels if lv not in levels]
        extra = [lv for lv in levels if lv not in expected_levels]
        if missing or extra:
            problems.append({"scope": f"session {session}", "field": "level_numbers",
                             "docx": sorted(levels), "json": expected_levels})
        for level in expected_levels:
            if level not in levels:
                continue
            q = questions.get((figure, session, level))
            scope = f"{figure}/L{level}"
            if q is None:
                problems.append({"scope": scope, "field": "missing_json",
                                 "docx": "present", "json": None})
                continue
            checked += 1
            d = parse_item(levels[level])
            qtype = str(q.get("type", ""))
            prompt = normalize(str(q.get("prompt", "")))
            if qtype == "arrange":
                # DOCX embeds the word bank in the prompt; JSON keeps a generic
                # instruction plus `tiles`. Verify every tile is present instead.
                haystack = normalize(" ".join(levels[level])).lower()
                missing_tiles = [t for t in q.get("tiles", [])
                                 if normalize(str(t)).lower() not in haystack]
                if missing_tiles:
                    problems.append({"scope": scope, "field": "tiles",
                                     "docx": normalize(" ".join(levels[level])),
                                     "json": missing_tiles})
            elif d["prompt"] and strip_blank_tail(d["prompt"]) != prompt:
                problems.append({"scope": scope, "field": "prompt",
                                 "docx": strip_blank_tail(d["prompt"]), "json": prompt})
            if qtype == "mcq" and d["kind"] == "mcq":
                jchoices = [normalize(str(c)) for c in q.get("choices", [])]
                if d["choices"] != jchoices:
                    problems.append({"scope": scope, "field": "choices",
                                     "docx": d["choices"], "json": jchoices})
                letter = None
                for line in levels[level]:
                    am = ANSWER_RE.search(line)
                    if am:
                        lm = re.match(r"([A-C])\.", am.group(1).replace("\u2705", "").strip())
                        if lm:
                            letter = lm.group(1)
                if letter and int(q.get("correct_answer", -1)) != ord(letter) - ord("A"):
                    problems.append({"scope": scope, "field": "correct_answer",
                                     "docx": letter, "json": q.get("correct_answer")})
            elif d["answer_text"]:
                if not _answer_matches(str(q.get("answer_text", "")), d["answer_text"], q):
                    problems.append({"scope": scope, "field": "answer_text",
                                     "docx": d["answer_text"],
                                     "json": str(q.get("answer_text", ""))})
            if d["explanation"] and d["explanation"] != normalize(str(q.get("explanation", ""))):
                problems.append({"scope": scope, "field": "explanation",
                                 "docx": d["explanation"], "json": normalize(str(q.get("explanation", "")))})

    summary = {
        "docx_blocks": len(blocks),
        "items_checked": checked,
        "json_items": len(questions),
        "discrepancies": len(problems),
        "problems": problems,
    }
    if args.json:
        print(json.dumps(summary, ensure_ascii=False, indent=2))
    else:
        print(f"DOCX PLAY blocks: {len(blocks)}")
        print(f"Items checked:    {checked}")
        print(f"JSON items:       {len(questions)}")
        print(f"Discrepancies:    {len(problems)}")
        for p in problems:
            print(f"  [{p['scope']}] {p['field']}")
            print(f"    docx: {p['docx']!r}")
            print(f"    json: {p['json']!r}")
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
