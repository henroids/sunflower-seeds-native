#!/usr/bin/env python3
"""Stops an app build that is not written up: peanuts-docs/project/build-history.md needs a row for its version.

    python3 scripts/build_row.py 0.2.204

Exit 0: a row names the version, alone, in a list or inside a "0.2.X to 0.2.Y". Exit 1: none does, or the page has no table. The build workflows run it first."""
import re
import sys
from pathlib import Path

PAGE = Path(__file__).resolve().parent.parent / 'peanuts-docs/project/build-history.md'


def versions(text):
    """The versions the tables' first columns name, as (line, major, minor, build)"""
    found = []
    for cell in re.findall(r'^\| ([^|]*\d+\.\d+\.\d+[^|]*) \|', text, re.M):
        for part in cell.split(','):
            ends = [tuple(map(int, v)) for v in re.findall(r'(\d+)\.(\d+)\.(\d+)', part)]
            if ends:
                first, last = ends[0], ends[-1]
                found += [(*first[:2], n) for n in range(first[2], last[2] + 1)]
    return found


def main():
    m = re.fullmatch(r'(\d+)\.(\d+)\.(\d+)', sys.argv[1]) if len(sys.argv) == 2 else None
    if not m:
        sys.exit(__doc__)
    if tuple(map(int, m.groups())) not in versions(PAGE.read_text(encoding='utf-8')):
        sys.exit(f'[RED] {PAGE.name} has no row for {sys.argv[1]}: write what it changes, and "Waits for a test"')


if __name__ == '__main__':
    main()
