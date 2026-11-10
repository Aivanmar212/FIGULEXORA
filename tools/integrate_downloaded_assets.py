#!/usr/bin/env python3
"""Post-download asset integrator (run after Quaternius/CC0 zips are extracted).
- Finds FBX character candidates and copies/renames to assets/characters/3d/<id>.fbx
  IDs: adrian,ruby,kai,aivan,dimple,flor,kate,marie (order-mapped to discovered models).
- Scans nature GLBs and prints locations (adventure_map_3d loads dynamically at runtime).
Safe: does not overwrite existing target files unless --force.
"""
from __future__ import annotations
import argparse, shutil, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SURVIVOR_IDS = ["adrian","ruby","kai","aivan","dimple","flor","kate","marie"]

def find_files(base: Path, exts: set[str]):
    if not base.exists(): return []
    out = []
    for p in base.rglob("*"):
        if p.is_file() and p.suffix.lower() in exts:
            out.append(p)
    return out

def integrate_characters(force=False):
    src_base = ROOT / "external_assets" / "characters"
    dst = ROOT / "assets" / "characters" / "3d"
    dst.mkdir(parents=True, exist_ok=True)
    fbxs = find_files(src_base, {".fbx", ".FBX"})
    glbs = find_files(src_base, {".glb", ".gltf"})
    # Prefer FBX as requested; fallback to GLB
    candidates = fbxs if fbxs else glbs
    candidates = sorted(candidates, key=lambda p: (str(p).lower()))
    # Heuristic: prefer files containing character/people/modular keywords, avoid animation-only dirs
    pref = [p for p in candidates if any(k in str(p).lower() for k in ["character","people","kid","child","adventur","modular","base"]) and "anim" not in str(p).lower()]
    pool = pref if len(pref) >= 8 else candidates
    print(f"Found {len(fbxs)} FBX, {len(glbs)} GLB/GLTF candidates under {src_base}")
    print(f"Using {len(pool)} candidate(s) for 8 survivors")
    mapped = []
    for i, sid in enumerate(SURVIVOR_IDS):
        ext = ".fbx" if fbxs else ".glb"
        target = dst / f"{sid}{ext}"
        if target.exists() and not force:
            mapped.append((sid, str(target), "exists"))
            continue
        if i < len(pool):
            shutil.copy2(pool[i], target)
            mapped.append((sid, str(pool[i]), str(target)))
        else:
            mapped.append((sid, None, "missing-candidate"))
    return mapped

def scan_nature():
    base = ROOT / "external_assets" / "nature"
    glbs = find_files(base, {".glb",".gltf"})
    fbx = find_files(base, {".fbx"})
    print(f"Nature: {len(glbs)} GLB/GLTF, {len(fbx)} FBX under {base}")
    for p in glbs[:25]:
        print(" ", p.relative_to(ROOT))
    if len(glbs)>25: print(f"  ... +{len(glbs)-25} more")
    return glbs

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()
    print("== Integrate characters ==")
    for sid, src, dst in integrate_characters(args.force):
        print(f"  {sid}: {src} -> {dst}")
    print("== Scan nature ==")
    scan_nature()
