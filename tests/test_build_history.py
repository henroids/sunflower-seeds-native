"""peanuts-docs/project/build-history.md: every number from the first row to the newest once, or named as having no release; and the two tools that keep the project's own pages
(scripts/build_row.py, scripts/play_numbers.py)."""
import gzip
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'scripts'))
import build_row  # noqa: E402
import play_numbers  # noqa: E402


class History(unittest.TestCase):
    page = build_row.PAGE.read_text(encoding='utf-8')

    def test_no_build_missing_or_twice(self):
        table = self.page[self.page.index('## The test app'):self.page.index('No release:')]
        gone = re.search(r'No release: (.*?)\. Those', self.page, re.S)[1]
        rows = [v[2] for v in build_row.versions(table)] + [v[2] for v in build_row.versions('| ' + re.sub(r'\s+', ' ', gone).replace(' and ', ', ') + ' |')]
        self.assertEqual(sorted(rows), list(range(73, max(rows) + 1)))

    def test_the_gate(self):
        def run(v):
            return subprocess.run([sys.executable, str(ROOT / 'scripts/build_row.py'), v], capture_output=True, text=True).returncode
        self.assertEqual([run('0.2.203'), run('0.2.146'), run('0.2.9999')], [0, 0, 1])

    def test_the_builds_run_it(self):
        for name in ('test-apk.yml', 'release-apk.yml'):
            self.assertIn('python3 scripts/build_row.py "$VERSION"', (ROOT / '.github/workflows' / name).read_text(encoding='utf-8'), name)


class Numbers(unittest.TestCase):
    def test_a_log_gives_its_row(self):
        pace = '[dm] [vk] pace up to frame 9 (5.0 s): interval 1 100 %; {} fps; GPU busy p50/p90 15.0/20.0 ms, x; CPU MHz 1/2 3/2803 4/3187; GPU'
        head = ['[nxlaunch] build sunflower-seeds-native-0.2.190-dev', '[nxlaunch] device AYN AYN Thor, Android 13 (SDK 33)', 'custom driver Turnip_Gen8_V39', '[nxlaunch] env DM_VK_SKIP_VS=1',
                'WindowCrop 0,0 1920x1080', '===GAME ENTERED===']
        play = [pace.format('10.0')] * 12 + [pace.format('50.0')] * 17 + [pace.format('40.0')] * 3 + ['recorded an at bat'] * 3 + [pace.format('60.0')] * 9
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / 'AYN-Thor-0100AA7024094000-20261224-025259.log.gz'
            p.write_bytes(gzip.compress('\n'.join(head + play).encode()))
            got = play_numbers.rows(p)
        # the first minute (12 lines of 5 s) and what follows the last at-bat are left out
        self.assertEqual([r[3] for r in got], [['0.2.190', '2026-12-24', 'Gen8 V39', 'Docked', 'Hidden', '3', '2', '48.5', '40.0', '15.0', '2803 / 3187']])


if __name__ == '__main__':
    unittest.main()
