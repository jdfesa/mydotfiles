#!/usr/bin/env python3
"""Runs timer.py with stand-ins for the commands it calls."""
import os
import subprocess
import sys
import tempfile
import time
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../items/timer/timer.py")


class TimerTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.log = os.path.join(folder.name, "log")
        for command in ("sketchybar", "osascript", "afplay"):
            path = os.path.join(folder.name, command)
            with open(path, "w", encoding="utf-8") as file:
                file.write(f'#!/bin/sh\necho "{command} $*" >> "{self.log}"\n')
            os.chmod(path, 0o755)
        # A copy with its own PID file, so a timer running in the bar goes on.
        self.script = os.path.join(folder.name, "test-timer-copy-timer.py")
        with open(SCRIPT, encoding="utf-8") as source, open(self.script, "w", encoding="utf-8") as copy:
            copy.write(source.read().replace("/tmp/sketchybar_timer_", folder.name + "/pid_"))
        self.env = {**os.environ, "PATH": folder.name + ":/usr/bin:/bin"}

    def start(self, *arguments):
        process = subprocess.Popen([sys.executable, self.script, *arguments], env=self.env, stderr=subprocess.DEVNULL)
        self.addCleanup(process.wait)
        self.addCleanup(process.kill)
        return process

    def labels(self):
        with open(self.log, encoding="utf-8") as file:
            return [line.split("label=")[1].split(" label.color=")[0] for line in file if "label=" in line]

    def test_timer_counts_down_notifies_and_clears(self):
        self.assertEqual(self.start("down", "2").wait(10), 0)
        self.assertEqual(self.labels(), ["00:02", "00:01", "Time is up", ""])
        with open(self.log, encoding="utf-8") as file:
            self.assertIn("display notification", file.read())

    def test_cycle_changes_phase_and_stop_ends_it(self):
        cycle = self.start("cycle", "sit=1", "stand=600")
        time.sleep(2.5)
        self.assertEqual(self.start("stop").wait(10), 0)
        self.assertNotEqual(cycle.wait(10), 0)
        labels = self.labels()
        self.assertEqual(labels[:3], ["\U000f0482 00:01", "Time to stand", "\U000f064d 10:00"])
        self.assertEqual(labels[-1], "")

    def test_a_new_timer_replaces_the_running_one(self):
        first = self.start("up")
        time.sleep(0.6)
        self.start("down", "600")
        self.assertNotEqual(first.wait(10), 0)
        time.sleep(0.5)
        self.assertEqual(self.labels()[-1], "10:00")

    def test_rejects_wrong_arguments(self):
        for arguments in ((), ("down",), ("down", "0"), ("down", "-5"), ("cycle",), ("cycle", "sit"), ("cycle", "nap=5"), ("up", "5")):
            self.assertNotEqual(self.start(*arguments).wait(10), 0, arguments)
        self.assertFalse(os.path.exists(self.log))


if __name__ == "__main__":
    unittest.main()
