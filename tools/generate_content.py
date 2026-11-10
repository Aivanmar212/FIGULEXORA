#!/usr/bin/env python3
"""
FIGULEXORA content injection helper (dev tool).
Helps format the remaining questions (Sessions 2-10) from TAGORA_10_SESSIONS-REVISED.docx
into the engine's JSON schema for data/questions/*.json.

Usage examples:
  python tools/generate_content.py --template            # print all session scaffolds
  python tools/generate_content.py --template simile_2   # scaffold for one session
  python tools/generate_content.py --validate             # validate data/questions + sessions
  python tools/generate_content.py --merge <session_id> <questions.json>
      # replace that session's questions inside the correct figure file.
      # <questions.json> must contain a JSON array of question objects.

Workflow (copy-paste from .docx):
  1. Open TAGORA_10_SESSIONS-REVISED.docx and find the session (e.g., Session 2).
  2. Run:  python tools/generate_content.py --template simile_2 > simile_2_draft.json
  3. Edit simile_2_draft.json: paste prompts/choices/answers/hints from the docx into
     each placeholder. Keep question_id, figure, session, level, type correct.
  4. Merge: python tools/generate_content.py --merge simile_2 simile_2_draft.json
  5. Validate: python tools/generate_content.py --validate
  6. Run in Godot:  Godot --headless --path . --script res://tools/content_audit.gd

Schema (must match scripts/data/content.gd expectations):
  mcq:     prompt, choices[], correct_answer (0-based index), explanation, hint, time_limit, points
  typed:   prompt, accepted[] (strings), answer_text, explanation, hint, time_limit, points
  typed2:  prompt, accepted[[a,b],...] (pairs), answer_text, explanation, hint, time_limit, points
  arrange: prompt, tiles[], answer_text, accepted_texts[], explanation, hint, time_limit, points
Common:  question_id, figure, session, level, type
"""
from __future__ import annotations
import argparse, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
QDIR = DATA / "questions"

SESSION_MAP = [
    # (session_id, figure, file, session_num, level_start, level_end, count, default_types_hint)
    ("simile_1", "simile", "simile.json", 1, 1, 10, 10, "mcq"),
    ("simile_2", "simile", "simile.json", 2, 11, 20, 10, "typed/typed2/mcq (per docx)"),
    ("simile_3", "simile", "simile.json", 3, 21, 30, 10, "arrange (per docx)"),
    ("metaphor_1", "metaphor", "metaphor.json", 4, 1, 10, 10, "mcq"),
    ("metaphor_2", "metaphor", "metaphor.json", 5, 11, 20, 10, "typed (per docx)"),
    ("metaphor_3", "metaphor", "metaphor.json", 6, 21, 30, 10, "arrange (per docx)"),
    ("personification_1", "personification", "personification.json", 7, 1, 10, 10, "mcq"),
    ("personification_2", "personification", "personification.json", 8, 11, 20, 10, "typed (per docx)"),
    ("personification_3", "personification", "personification.json", 9, 21, 30, 10, "arrange (per docx)"),
    ("mastery_1", "mastery", "mastery.json", 10, 1, 5, 5, "mixed arrange+mcq (per docx)"),
]

def q_template(figure, session_num, level, idx, type_hint):
    base = {
        "question_id": f"{figure}_{idx:02d}" if figure != "mastery" else f"mastery_{idx:02d}",
        "figure": figure,
        "session": session_num,
        "level": level,
        "type": "mcq" if "mcq" in type_hint and "arrange" not in type_hint else ("arrange" if "arrange" in type_hint else "typed"),
        "prompt": "[PASTE PROMPT FROM DOCX]",
        "explanation": "[PASTE EXPLANATION]",
        "hint": "[PASTE HINT]",
        "time_limit": 10 if session_num in (1,4,7,10) else 30,
        "points": 25 if figure == "mastery" else (10 if level % 10 <= 10 and session_num in (1,4,7) else (20 if "arrange" in type_hint else 15)),
    }
    # include all optional fields as placeholders so the dev can switch type easily
    base["choices"] = ["[A]", "[B]", "[C]", "[D]"]
    base["correct_answer"] = 0
    base["accepted"] = ["[accepted]"]
    base["answer_text"] = "[answer text]"
    base["tiles"] = ["[tile 1]", "[tile 2]", "[tile 3]"]
    base["accepted_texts"] = ["[accepted sentence]"]
    base["_note"] = f"Set 'type' per docx ({type_hint}); keep only fields relevant to that type before merge, or leave extras (engine ignores unknown keys in most cases - verify)."
    return base

def template_for(session_id: str):
    for row in SESSION_MAP:
        sid, fig, fn, sn, ls, le, count, hint = row
        if sid != session_id:
            continue
        start_idx = (sn - 1) * 10 + 1 if fig != "mastery" else 1
        qs = []
        for i in range(count):
            qs.append(q_template(fig, sn, ls + i, start_idx + i, hint))
        return {"_target_file": f"data/questions/{fn}", "_session": sid, "questions": qs}
    raise SystemExit(f"Unknown session_id: {session_id}")

def cmd_template(args):
    if args.session:
        print(json.dumps(template_for(args.session), ensure_ascii=False, indent=2))
    else:
        out = {"sessions": {row[0]: template_for(row[0]) for row in SESSION_MAP if row[0] != "simile_1"}}
        print(json.dumps(out, ensure_ascii=False, indent=2))

def load_json(p: Path):
    with p.open("r", encoding="utf-8-sig") as f:
        return json.load(f)

def save_json(p: Path, obj):
    with p.open("w", encoding="utf-8", newline="\n") as f:
        json.dump(obj, f, ensure_ascii=False, indent=2)
        f.write("\n")

def cmd_merge(args):
    target = None
    for row in SESSION_MAP:
        if row[0] == args.session:
            target = row; break
    if not target:
        raise SystemExit(f"Unknown session: {args.session}")
    sid, fig, fn, sn, ls, le, count, _ = target
    incoming = load_json(Path(args.questions_json))
    qs = incoming.get("questions", incoming) if isinstance(incoming, dict) else incoming
    if not isinstance(qs, list):
        raise SystemExit("questions JSON must be an array or {questions:[...]}")
    if len(qs) != count:
        print(f"WARNING: expected {count} questions for {sid}, got {len(qs)}", file=sys.stderr)
    # basic normalization
    for q in qs:
        q["figure"] = fig; q["session"] = sn
        # strip helper notes
        q.pop("_note", None)
    fp = QDIR / fn
    data = load_json(fp)
    existing = data.get("questions", [])
    kept = [q for q in existing if int(q.get("session", -1)) != sn]
    merged = kept + qs
    merged.sort(key=lambda q: (int(q.get("session",0)), int(q.get("level",0))))
    data["questions"] = merged
    save_json(fp, data)
    print(f"Merged {len(qs)} questions into {fp} for {sid} (session {sn}).")

def cmd_validate(args):
    errs = 0
    sd = load_json(DATA / "sessions.json")
    sessions = sd.get("sessions", [])
    by_session = {}
    total = 0
    for fn in ["simile.json","metaphor.json","personification.json","mastery.json"]:
        d = load_json(QDIR / fn)
        qs = d.get("questions", [])
        total += len(qs)
        for q in qs:
            sn = int(q.get("session",0))
            by_session[sn] = by_session.get(sn,0)+1
            for k in ["question_id","figure","session","level","type","prompt"]:
                if k not in q:
                    print(f"ERR missing {k} in {q.get('question_id')}"); errs+=1
            t = q.get("type")
            if t=="mcq" and ("choices" not in q or "correct_answer" not in q): print(f"ERR mcq schema {q.get('question_id')}"); errs+=1
            if t=="typed" and "accepted" not in q: print(f"ERR typed schema {q.get('question_id')}"); errs+=1
            if t=="typed2" and "accepted" not in q: print(f"ERR typed2 schema {q.get('question_id')}"); errs+=1
            if t=="arrange" and ("tiles" not in q or "accepted_texts" not in q): print(f"ERR arrange schema {q.get('question_id')}"); errs+=1
    for s in sessions:
        sn = int(s.get("number",0)); exp = 5 if sn==10 else 10
        got = by_session.get(sn,0)
        ok = got==exp and bool(s.get("learn")) and bool(s.get("ending"))
        if not ok: errs+=1
        print(f"session {sn} {s.get('id')}: questions={got}/{exp} learn={'Y' if s.get('learn') else 'N'} ending={'Y' if s.get('ending') else 'N'} {'OK' if ok else 'ERR'}")
    print(f"TOTAL={total} (expected 95) {'OK' if total==95 else 'ERR'}; schema/errors={errs}")
    return 0 if errs==0 and total==95 else 1

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    sp = ap.add_subparsers(dest="cmd", required=True)
    p1=sp.add_parser("template"); p1.add_argument("session", nargs="?"); p1.set_defaults(func=cmd_template)
    p2=sp.add_parser("merge"); p2.add_argument("session"); p2.add_argument("questions_json"); p2.set_defaults(func=cmd_merge)
    p3=sp.add_parser("validate"); p3.set_defaults(func=cmd_validate)
    args=ap.parse_args()
    raise SystemExit(args.func(args) or 0)
