#!/usr/bin/env python3
"""Add or update one row in a README table.

    table_row.py add --table byok --cell "Provider=Groq" --cell "Base URL=..."
"""

import argparse
import re
import sys
from pathlib import Path

README = Path(__file__).resolve().parent.parent / "README.md"
EMPTY = "—"
BYOK = "byok"


def cell(text):
    """One table cell: no newlines, no bare pipes."""
    return " ".join(str(text).split()).replace("|", "\\|") or EMPTY


def split_cells(line):
    body = line.strip().strip("|")
    return [c.strip() for c in re.split(r"(?<!\\)\|", body)]


def render(row):
    return "| " + " | ".join(row) + " |"


def locate(lines, name):
    """Return (header, rows, first_row_index, end_index) for <!-- table:name -->."""
    marker = f"<!-- table:{name} -->"
    head = next((n for n, l in enumerate(lines) if l.strip() == marker), None)
    if head is None:
        sys.exit(f"README.md: no {marker}")
    hdr = next((n for n in range(head + 1, len(lines)) if lines[n].lstrip().startswith("|")), None)
    if hdr is None:
        sys.exit(f"README.md: no table under {marker}")
    end = hdr
    while end < len(lines) and lines[end].lstrip().startswith("|"):
        end += 1
    header = split_cells(lines[hdr])
    rows = [split_cells(l) for l in lines[hdr + 2 : end]]
    return header, rows, hdr + 2, end


def to_dict(header, row):
    return {h: row[n] if n < len(row) else EMPTY for n, h in enumerate(header)}


def key_cell(url):
    """Get key shows only an arrow; bare domains become absolute URLs."""
    if url == EMPTY:
        return EMPTY
    target = url.strip()
    if not target.startswith(("http://", "https://")):
        target = "https://" + target
    return f"[→]({cell(target)})"


def cmd_add(args):
    lines = README.read_text(encoding="utf-8").splitlines()
    header, rows, start, end = locate(lines, args.table)

    given = {}
    for item in args.cell:
        key, sep, value = item.partition("=")
        if not sep:
            sys.exit(f"--cell needs Header=value, got {item!r}")
        match = next((h for h in header if h.lower() == key.strip().lower()), None)
        if match is None:
            sys.exit(f"unknown column {key!r}; columns are: {', '.join(header)}")
        given[match] = key_cell(value) if match == "Get key" else cell(value)

    name = given.get(header[0], EMPTY)
    same = next((n for n, r in enumerate(rows) if r and r[0].lower() == name.lower() and name != EMPTY), None)
    if same is not None:
        row = to_dict(header, rows[same])
        row.update(given)
        rows[same] = [row[h] for h in header]
        action = "updated"
    else:
        row = {h: EMPTY for h in header}
        row.update(given)
        rows.insert(0, [row[h] for h in header])
        action = "added"

    lines[start:end] = [render(r) for r in rows]
    README.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{action} {name} in table '{args.table}'")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="cmd", required=True)

    a = sub.add_parser("add", help="add or update one row")
    a.add_argument("--table", required=True, choices=["setup", "byok", "source"])
    a.add_argument("--cell", action="append", default=[], metavar="HEADER=VALUE")
    a.set_defaults(func=cmd_add)

    args = p.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
