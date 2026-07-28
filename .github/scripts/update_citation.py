#!/usr/bin/env python3
"""
Update CITATION.cff's `version` and `date-released` fields for a release.

Used by .github/workflows/release.yml on a tag push, alongside
promote_changelog.py, so CITATION.cff never lags behind the actual code
being tagged -- and so contributors never have to remember to bump it
by hand.

Line-based (matches a `^version:`/`^date-released:` prefix and rewrites
that one line) rather than a full YAML parse-and-dump, so the rest of the
file -- comments, key order, quoting style -- is left exactly as a human
wrote it.
"""
from __future__ import annotations

import argparse
import re
import sys


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--citation", default="CITATION.cff")
    parser.add_argument("--version", required=True, help="e.g. 0.4.0 (no leading v)")
    parser.add_argument("--date", required=True, help="ISO date, e.g. 2026-07-28")
    args = parser.parse_args()

    with open(args.citation, encoding="utf-8") as f:
        lines = f.readlines()

    version_re = re.compile(r"^version:\s*.*$")
    date_re = re.compile(r"^date-released:\s*.*$")

    found = {"version": False, "date-released": False}
    for i, line in enumerate(lines):
        if version_re.match(line):
            lines[i] = f"version: {args.version}\n"
            found["version"] = True
        elif date_re.match(line):
            lines[i] = f'date-released: "{args.date}"\n'
            found["date-released"] = True

    missing = [k for k, ok in found.items() if not ok]
    if missing:
        print(f"{args.citation} is missing top-level field(s): {', '.join(missing)}", file=sys.stderr)
        sys.exit(1)

    with open(args.citation, "w", encoding="utf-8") as f:
        f.writelines(lines)

    print(f"Updated {args.citation} -> version={args.version}, date-released={args.date}")


if __name__ == "__main__":
    main()
