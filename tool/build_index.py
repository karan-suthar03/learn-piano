#!/usr/bin/env python3
"""Build assets/course/index.json from assets/course/stage*/_stage.json.

Each _stage.json: {"id": "stage1", "title": ..., "subtitle": ...,
"units": ["u01_keyboard.json", ...]}. Unit names may be bare file names
(relative to the stage folder) or paths relative to assets/course/. Without
"units", every u*.json in the folder is listed in name order.

Fails loudly if a listed unit file is missing.
"""
import json
import re
import sys
from pathlib import Path

COURSE = Path(__file__).resolve().parent.parent / "assets" / "course"


def stage_number(d: Path) -> int:
    m = re.fullmatch(r"stage(\d+)", d.name)
    return int(m.group(1)) if m else -1


def main() -> int:
    dirs = sorted((d for d in COURSE.glob("stage*") if d.is_dir() and stage_number(d) >= 0),
                  key=stage_number)
    stages, errors = [], []
    for d in dirs:
        meta_file = d / "_stage.json"
        if not meta_file.exists():
            errors.append(f"{meta_file} is missing")
            continue
        meta = json.loads(meta_file.read_text(encoding="utf-8"))
        names = meta.get("units")
        if names is None:
            names = sorted(p.name for p in d.glob("u*.json"))
        units = []
        for n in names:
            rel = n if "/" in n else f"{d.name}/{n}"
            if not (COURSE / rel).is_file():
                errors.append(f"{meta_file}: unit {rel} does not exist")
            units.append(rel)
        stages.append({
            "id": meta.get("id", d.name),
            "title": meta["title"],
            "subtitle": meta.get("subtitle", ""),
            "units": units,
        })
    if errors:
        for e in errors:
            print("error:", e, file=sys.stderr)
        return 1
    out = COURSE / "index.json"
    out.write_text(json.dumps({"stages": stages}, indent=2, ensure_ascii=False) + "\n",
                   encoding="utf-8")
    print(f"wrote {out} ({len(stages)} stages, {sum(len(s['units']) for s in stages)} units)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
