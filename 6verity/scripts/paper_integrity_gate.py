#!/usr/bin/env python3
"""Dependency-aware LaTeX citation, reference, label and figure gate."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path


INPUT_RE = re.compile(r"\\(?:input|include)\{([^}]+)\}")
CITE_RE = re.compile(r"\\cite\w*\{([^}]+)\}")
BIB_RE = re.compile(r"\\bibitem(?:\[[^]]*\])?\{([^}]+)\}")
LABEL_RE = re.compile(r"\\label\{([^}]+)\}")
REF_RE = re.compile(r"\\(?:ref|eqref|pageref|autoref)\{([^}]+)\}")
GRAPHIC_RE = re.compile(r"\\includegraphics(?:\[[^]]*\])?\{([^}]+)\}")


def tex_path(base: Path, raw: str) -> Path:
    path = (base / raw).resolve()
    return path if path.suffix else path.with_suffix(".tex")


def load_tree(main: Path) -> dict[Path, str]:
    loaded: dict[Path, str] = {}

    def visit(path: Path) -> None:
        path = path.resolve()
        if path in loaded:
            return
        if not path.is_file():
            raise FileNotFoundError(f"included TeX file not found: {path}")
        text = path.read_text(encoding="utf-8", errors="replace")
        loaded[path] = text
        for raw in INPUT_RE.findall(text):
            visit(tex_path(path.parent, raw.strip()))

    visit(main)
    return loaded


def split_keys(matches: list[str]) -> set[str]:
    return {key.strip() for group in matches for key in group.split(",") if key.strip()}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--main", required=True, type=Path)
    ap.add_argument("--references", type=Path)
    ap.add_argument("--log", type=Path)
    args = ap.parse_args()
    errors: list[str] = []
    warnings: list[str] = []

    try:
        files = load_tree(args.main)
    except Exception as exc:
        print(f"FAIL: {exc}")
        return 1

    if args.references:
        ref_path = args.references.resolve()
        if not ref_path.is_file():
            errors.append(f"references file not found: {ref_path}")
        elif ref_path not in files:
            files[ref_path] = ref_path.read_text(encoding="utf-8", errors="replace")

    text = "\n".join(files.values())
    citations = split_keys(CITE_RE.findall(text))
    bibitems = BIB_RE.findall(text)
    bibset = set(bibitems)
    labels = LABEL_RE.findall(text)
    labelset = set(labels)
    refs = set(REF_RE.findall(text))

    for key in sorted(citations - bibset):
        errors.append(f"citation has no bibitem: {key}")
    for key in sorted(bibset - citations):
        errors.append(f"bibitem is never cited: {key}")
    for key in sorted({x for x in bibitems if bibitems.count(x) > 1}):
        errors.append(f"duplicate bibitem: {key}")
    for key in sorted({x for x in labels if labels.count(x) > 1}):
        errors.append(f"duplicate label: {key}")
    for key in sorted(refs - labelset):
        errors.append(f"reference has no label: {key}")

    exts = (".pdf", ".png", ".jpg", ".jpeg", ".svg", ".eps")
    for source, source_text in files.items():
        for raw in GRAPHIC_RE.findall(source_text):
            candidate = (source.parent / raw.strip()).resolve()
            exists = candidate.is_file() if candidate.suffix else any(candidate.with_suffix(ext).is_file() for ext in exts)
            if not exists:
                errors.append(f"missing graphic from {source.name}: {raw}")

    if args.log and args.log.is_file():
        log = args.log.read_text(encoding="utf-8", errors="replace")
        hard_patterns = ("Citation `", "Reference `", "undefined citations", "undefined references")
        for pattern in hard_patterns:
            if pattern.lower() in log.lower():
                errors.append(f"LaTeX log contains: {pattern}")
        if "Overfull \\hbox" in log or "Overfull \\vbox" in log:
            warnings.append("LaTeX log contains overfull boxes")

    for warning in warnings:
        print(f"WARN: {warning}")
    for error in errors:
        print(f"FAIL: {error}")
    if errors:
        print(f"RESULT: FAIL ({len(errors)} issues; {len(files)} TeX files scanned)")
        return 1
    print(f"RESULT: PASS ({len(files)} TeX files; {len(citations)} citations; {len(labels)} labels; {len(refs)} references)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
