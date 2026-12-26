#!/usr/bin/env python3
"""Puts scripts/installer into the one file people double-click on Windows, MLB-The-Show-Setup.cmd.

    python3 scripts/build_installer.py            write it
    python3 scripts/build_installer.py --check    exit 1 when it is not what the sources give
    python3 scripts/build_installer.py --pictures <log> <folder>    the window's pictures out of a run's log (gh run view <id> --log)

The fonts and the seed in scripts/installer/art are the app's (app/src/scoreboard), cut down to what the window shows: the letters of English, and Space
Grotesk at one weight. The background's seeds come from the app's own patterns (BulbBoard.java).
"""
import base64
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'scripts/installer'
OUT = ROOT / 'MLB-The-Show-Setup.cmd'
BOARD = ROOT / 'app/src/main/java/dev/peanuts/ui/BulbBoard.java'
HEAD = '''@echo off
rem MLB The Show Setup: double-click this file on Windows 10 or 11.
rem It makes the game files for Sunflower Seeds from your own game, update and keys. See
rem https://github.com/henroids/sunflower-seeds-native/blob/main/peanuts-docs/players/install-mlb-the-show.md
rem Built from scripts/installer by scripts/build_installer.py.
set "SEEDS_SELF=%~f0"
powershell -NoProfile -STA -ExecutionPolicy Bypass -Command "$t = [IO.File]::ReadAllText($env:SEEDS_SELF); & ([ScriptBlock]::Create($t.Substring($t.IndexOf('#' + 'WINDOW'))))"
if errorlevel 1 pause
exit /b
#WINDOW
'''


def read(name):
    return (SOURCE / name).read_text(encoding='utf-8').rstrip('\n')


def seeds():
    """The app's seed patterns, a blank line between two"""
    text = BOARD.read_text(encoding='utf-8')
    text = text[text.index('PATTERNS = {'):]
    blocks = re.split(r'\{ //', text[:text.index('    };')])[1:]
    return '\n\n'.join('\n'.join(re.findall(r'"([#o.]+)"', b)) for b in blocks)


def build():
    parts = {
        'window.xaml': read('window.xaml'),
        'question.xaml': read('question.xaml'),
        'make-game-files.sh': read('make-game-files.sh'),
        'art': '\n'.join(f'{p.name} {base64.b64encode(p.read_bytes()).decode()}' for p in sorted((SOURCE / 'art').iterdir(), key=lambda p: p.name) if p.suffix in ('.ttf', '.png')),
        'seeds': seeds(),
    }
    text = read('window.ps1')
    for name, part in parts.items():
        assert text.count(f'@@{name}@@') == 1 and "\n'@" not in part, name
        text = text.replace(f'@@{name}@@', part)
    return (HEAD + text + '\n').replace('\n', '\r\n').encode('ascii')


def pictures(log, folder):
    found = {}
    for name, part in re.findall(r'picture\|([^|]+)\|([A-Za-z0-9+/=]+)', Path(log).read_text(encoding='utf-8', errors='replace')):
        found[name] = found.get(name, '') + part
    Path(folder).mkdir(parents=True, exist_ok=True)
    for name, part in found.items():
        (Path(folder) / f'{Path(name).name}.png').write_bytes(base64.b64decode(part))


def main():
    if len(sys.argv) == 4 and sys.argv[1] == '--pictures':
        pictures(*sys.argv[2:])
        return
    data = build()
    if sys.argv[1:] == ['--check']:
        if not OUT.is_file() or OUT.read_bytes() != data:
            sys.exit(f'{OUT.name} is not what scripts/installer gives: run python3 scripts/build_installer.py')
    elif sys.argv[1:]:
        sys.exit(__doc__)
    else:
        OUT.write_bytes(data)
        print(f'{OUT.name}: {len(data) // 1024} KB')


if __name__ == '__main__':
    main()
