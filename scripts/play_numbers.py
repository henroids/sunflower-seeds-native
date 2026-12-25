#!/usr/bin/env python3
"""The table "Every game" of peanuts-docs/project/test-results.md, from the logs the test app sends.

    python3 scripts/play_numbers.py <folder with .log or .log.gz files>            the rows, by device and build
    python3 scripts/play_numbers.py <folder> --write                               written into the page, between its two markers

What counts as play: from a minute after the game is entered (loading, the first effects) to its last at-bat, in games with at least three at-bats. A log whose player changed
between docked and handheld gives a row for each. The app writes the lines read here about every five seconds ("pace up to frame"). The logs themselves are private and
stay out of the repository: a row holds the device's model, the build and the numbers. Exit 1: no log with a game in the folder.
"""
import argparse
import gzip
import re
import statistics
import sys
from pathlib import Path

PAGE = Path(__file__).resolve().parent.parent / 'peanuts-docs/project/test-results.md'
MARKS = ('<!-- play_numbers.py: begin -->', '<!-- play_numbers.py: end -->')
DEVICES = {'AYN Thor': 'AYN Thor', 'Retroid Pocket Duo': 'Retroid Pocket Duo', 'XQ-DQ62': 'Sony Xperia 1 V'}
DRIVERS = {'Turnip_Gen8_V39': 'Gen8 V39', 'Turnip_Duo_v5.1': 'Duo v5.1', 'Turnip_Adreno_Driver_T30_Mr_Purple_666_': 'T30'}
PACE = re.compile(r'pace up to frame \d+ \(([\d.]+) s\): interval[^;]*; ([\d.]+) fps; GPU busy p50/p90 ([\d.]+)/')
HEAD = '| Build | Date | Driver | Mode | Crowd | At-bats | Minutes | fps, average | fps, slowest tenth | Graphics, ms | CPU, MHz at the end |\n|---|---|---|---|---|---|---|---|---|---|---|'
MIN_BATS, MIN_LINES = 3, 12   # a row needs three at-bats, and a minute of lines in its mode


def rows(path):
    """The table rows of one log: (device, build as numbers, date and time, cells)"""
    data = path.read_bytes()
    lines = (gzip.decompress(data) if path.suffix == '.gz' else data).decode('utf-8', 'replace').split('\n')
    head = '\n'.join(lines[:400])
    build, device = re.search(r'native-(0\.2\.(\d+))', head), re.search(r'\[nxlaunch\] device (.*?), Android', head)
    when = re.search(r'-(20\d\d)(\d\d)(\d\d)-(\d{6})\.log', path.name)
    bats = [i for i, line in enumerate(lines) if 'recorded an at bat' in line]
    if not (build and device and when and len(bats) >= MIN_BATS):
        return []
    name = next((n for key, n in DEVICES.items() if key in device[1]), device[1])
    driver = re.search(r'custom driver ([^;,\s]+)', head)
    driver = DRIVERS.get(driver[1], driver[1]) if driver else 'System'
    crowd = 'Hidden' if re.search(r'env DM_VK_SKIP_VS=', head) else 'Drawn'
    mode, clock, seen = 'Docked', None, {}   # clock: seconds since the game was entered
    for line in lines[:bats[-1] + 1]:
        if 'WindowCrop' in line:
            mode = 'Handheld' if '1280x720' in line else 'Docked'
        elif 'GAME ENTERED' in line:
            clock = 0.0
        elif clock is not None and (m := PACE.search(line)):
            clock += float(m[1])
            if clock > 60:
                caps = re.search(r'CPU MHz [\d/]+ \d+/(\d+) \d+/(\d+)', line)
                seen.setdefault(mode, []).append((float(m[2]), float(m[3]), f'{caps[1]} / {caps[2]}' if caps else '', float(m[1])))
    out = []
    for mode, got in seen.items():
        if len(got) < MIN_LINES:
            continue
        fps = sorted(g[0] for g in got)
        cells = [build[1], f'{when[1]}-{when[2]}-{when[3]}', driver, mode, crowd, str(len(bats)) if len(seen) == 1 else 'part', f'{sum(g[3] for g in got) / 60:.0f}',
                 f'{statistics.mean(fps):.1f}', f'{fps[len(fps) // 10]:.1f}', f'{statistics.median(g[1] for g in got):.1f}', got[-1][2] or 'not logged']
        out.append((name, int(build[2]), when[0], cells))
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('folder', type=Path)
    ap.add_argument('--write', action='store_true', help='write the tables into the page')
    a = ap.parse_args()
    found = sorted(r for p in a.folder.iterdir() if p.name.endswith(('.log', '.log.gz')) for r in rows(p))
    if not found:
        sys.exit(f'{a.folder}: no log with a game in it')
    text = ''
    for device in dict.fromkeys(r[0] for r in found):
        text += f'\n### {device}\n\n{HEAD}\n' + ''.join('| ' + ' | '.join(r[3]) + ' |\n' for r in found if r[0] == device)
    if not a.write:
        print(text)
        return
    page = PAGE.read_text(encoding='utf-8')
    if any(page.count(m) != 1 for m in MARKS):
        sys.exit(f'{PAGE.name} does not have the two markers {MARKS} once each')
    before, rest = page.split(MARKS[0])
    PAGE.write_text(before + MARKS[0] + '\n' + text + '\n' + MARKS[1] + rest.split(MARKS[1])[1], encoding='utf-8')
    print(f'{PAGE.name}: {len(found)} rows')


if __name__ == '__main__':
    main()
