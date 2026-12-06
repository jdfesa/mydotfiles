import fcntl
import os
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch


WIDGET = Path(__file__).resolve().parents[1] / "items/log_warning"
MODULE = runpy.run_path(str(WIDGET / "check-logs.py"))
check = MODULE["check"]
out, err = MODULE["LOGS"]
threshold = MODULE["GROWTH_BYTES"]
today, tomorrow = "2026-12-06", "2026-12-07"


class LogWarningTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.state = self.root / "log-warning.state"

    def resize(self, name, size):
        with (self.root / name).open("ab") as stream:
            stream.truncate(size)

    def test_first_sample_and_large_but_stable_log(self):
        self.resize(out, 128 * 1024 * 1024)
        self.resize(err, 7)
        self.assertFalse(check(self.state, self.root, today))
        self.assertFalse(check(self.state, self.root, today))

    def test_each_log_is_compared_with_its_own_baseline(self):
        for name in (out, err):
            with self.subTest(name=name):
                state = self.root / (name + ".state")
                self.resize(out, 30 * threshold)
                self.resize(err, 2 * threshold)
                self.assertFalse(check(state, self.root, today))
                self.resize(name, (self.root / name).stat().st_size + threshold)
                self.assertTrue(check(state, self.root, today))

    def test_cli_checks_each_log_under_homebrew_prefix(self):
        prefix = self.root / "test Homebrew"
        log_dir = prefix / "var/log/sketchybar"
        log_dir.mkdir(parents=True)
        env = {**os.environ, "HOMEBREW_PREFIX": str(prefix)}

        for grown in (out, err):
            with self.subTest(grown=grown):
                state = self.root / "Application Support" / f"{grown}.state"
                command = [sys.executable, str(WIDGET / "check-logs.py"), str(state)]
                for name in (out, err):
                    (log_dir / name).write_bytes(b"sample")
                baseline = subprocess.run(command, env=env, check=True, capture_output=True, text=True)
                self.assertEqual(baseline.stdout.strip(), "off")

                with (log_dir / grown).open("ab") as log:
                    log.truncate(len(b"sample") + threshold)
                detected = subprocess.run(command, env=env, check=True, capture_output=True, text=True)
                self.assertEqual(detected.stdout.strip(), "on")
                sizes = {name: (log_dir / name).stat().st_size for name in (out, err)}
                expected = {name: len(b"sample") + (threshold if name == grown else 0) for name in (out, err)}
                self.assertEqual(sizes, expected)
                sampled = MODULE["read_state"](state)[3]
                self.assertEqual({name: sample[2] for name, sample in sampled.items()}, expected)

    def test_small_growth_is_not_a_warning(self):
        self.resize(out, 0)
        self.assertFalse(check(self.state, self.root, today))
        self.resize(out, threshold - 1)
        self.assertFalse(check(self.state, self.root, today))

    def test_two_checks_per_day_and_badge_clears_on_quiet_sample(self):
        self.resize(out, 0)
        self.assertFalse(check(self.state, self.root, today))
        self.resize(out, threshold)
        self.assertTrue(check(self.state, self.root, today))
        before = self.state.read_text()
        with patch.dict(check.__globals__, {"snapshot": lambda _: self.fail("checked a third time")}):
            self.assertTrue(check(self.state, self.root, today))
        self.assertEqual(self.state.read_text(), before)
        self.assertFalse(check(self.state, self.root, tomorrow))

    def test_missing_replaced_and_truncated_logs_reset_their_baseline(self):
        self.resize(out, 100)
        self.assertFalse(check(self.state, self.root, today))
        (self.root / out).rename(self.root / "archive.log")
        self.resize(out, 10 * threshold)
        self.resize(err, 10 * threshold)
        self.assertFalse(check(self.state, self.root, today))
        self.resize(out, 0)
        self.assertFalse(check(self.state, self.root, tomorrow))
        self.resize(out, threshold)
        self.assertTrue(check(self.state, self.root, tomorrow))

    def test_another_check_holding_the_lock_is_not_repeated(self):
        self.resize(out, 0)
        self.assertFalse(check(self.state, self.root, today))
        self.resize(out, threshold)
        with self.state.with_suffix(".lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            with patch.dict(check.__globals__, {"snapshot": lambda _: self.fail("lock ignored")}):
                self.assertFalse(check(self.state, self.root, today))
        self.assertTrue(check(self.state, self.root, today))


if __name__ == "__main__":
    unittest.main()
