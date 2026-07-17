#!/usr/bin/env python3
"""Fail-fast objective gate for 3coding-visual figure deliverables."""

from __future__ import annotations

import argparse
import json
import struct
import sys
from pathlib import Path


REQUIRED = {
    "figure", "core", "role", "source", "plot_type", "units", "caption",
    "real_names_used", "data_reconciled", "overlap_checked",
    "grayscale_checked", "final_size_checked", "uncertainty", "encoding",
    "deliverables",
}
BOOL_TRUE = {
    "real_names_used", "data_reconciled", "overlap_checked",
    "grayscale_checked", "final_size_checked",
}


def png_dpi(path: Path) -> tuple[float, float] | None:
    """Read PNG pHYs without third-party packages."""
    with path.open("rb") as f:
        if f.read(8) != b"\x89PNG\r\n\x1a\n":
            return None
        while True:
            header = f.read(8)
            if len(header) < 8:
                return None
            length, kind = struct.unpack(">I4s", header)
            data = f.read(length)
            f.read(4)
            if kind == b"pHYs" and len(data) == 9:
                x, y, unit = struct.unpack(">IIB", data)
                return (x * 0.0254, y * 0.0254) if unit == 1 else None
            if kind == b"IEND":
                return None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-root", required=True, type=Path)
    ap.add_argument("--contracts", type=Path)
    args = ap.parse_args()
    root = args.project_root.resolve()
    figures = root / "figures"
    contracts_path = args.contracts or root / "results" / "figure_contracts.json"
    errors: list[str] = []

    try:
        contracts = json.loads(contracts_path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"FAIL: cannot read contracts: {exc}")
        return 1
    if not isinstance(contracts, list) or not contracts:
        print("FAIL: contracts must be a non-empty JSON list")
        return 1

    seen: set[str] = set()
    for c in contracts:
        name = str(c.get("figure", "<unnamed>"))
        missing = sorted(REQUIRED - set(c))
        if missing:
            errors.append(f"{name}: missing contract fields: {', '.join(missing)}")
            continue
        if name in seen:
            errors.append(f"{name}: duplicate figure id")
        seen.add(name)
        for key in BOOL_TRUE:
            if c.get(key) is not True:
                errors.append(f"{name}: {key} must be true")
        if not str(c.get("core", "")).strip() or not str(c.get("source", "")).strip():
            errors.append(f"{name}: empty claim or source")

        unc = c.get("uncertainty")
        if not isinstance(unc, dict) or "required" not in unc or "shown" not in unc:
            errors.append(f"{name}: uncertainty needs required/shown booleans")
        elif unc["required"] and not unc["shown"]:
            errors.append(f"{name}: required uncertainty is not shown")
        elif not unc["required"] and not str(unc.get("reason", "")).strip():
            errors.append(f"{name}: explain why uncertainty is not required")

        enc = c.get("encoding")
        if not isinstance(enc, dict):
            errors.append(f"{name}: encoding must be an object")
        else:
            if not enc.get("legend_complete"):
                errors.append(f"{name}: legend/direct labels are incomplete")
            if int(enc.get("category_count", 1)) > 1 and not enc.get("redundant_channel"):
                errors.append(f"{name}: multiple categories need redundant encoding")

        deliverables = set(c.get("deliverables", []))
        for ext in ("pdf", "svg", "png"):
            if ext not in deliverables:
                errors.append(f"{name}: deliverables must declare {ext}")
            path = figures / f"{name}.{ext}"
            if not path.is_file() or path.stat().st_size == 0:
                errors.append(f"{name}: missing/non-empty {ext}")
                continue
            if ext == "pdf" and path.read_bytes()[:4] != b"%PDF":
                errors.append(f"{name}: invalid PDF header")
            if ext == "svg" and "<text" not in path.read_text(encoding="utf-8", errors="ignore"):
                errors.append(f"{name}: SVG text is not editable")
            if ext == "png":
                dpi = png_dpi(path)
                if dpi is None or min(dpi) < 299:
                    errors.append(f"{name}: PNG DPI is below 300 or unspecified")

    if errors:
        for error in errors:
            print(f"FAIL: {error}")
        print(f"RESULT: FAIL ({len(errors)} issues)")
        return 1
    print(f"RESULT: PASS ({len(contracts)} figures)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
