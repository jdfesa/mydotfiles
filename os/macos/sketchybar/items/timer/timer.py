#!/usr/bin/env python3
"""Counts time in the label of the bar's timer item.

timer.py up                    stopwatch
timer.py down 300              one timer, in seconds
timer.py cycle sit=1800 ...    phases that repeat until stopped
timer.py stop

It runs apart from the bar, so a timer goes on when the bar restarts.
"""
import os
import signal
import subprocess
import sys
import time

ITEM = "timer"
PID_FILE = f"/tmp/sketchybar_timer_{os.getuid()}.pid"
WHITE, RED = "0xffffffff", "0xfff16c75"
GLYPHS = {"sit": "\U000f0482 ", "stand": "\U000f064d "}


def clock(seconds):
    minutes, seconds = divmod(seconds, 60)
    hours, minutes = divmod(minutes, 60)
    return f"{hours}:{minutes:02}:{seconds:02}" if hours else f"{minutes:02}:{seconds:02}"


def show(text, color=WHITE):
    # The bar does not answer while it restarts; the next second tries again.
    subprocess.run(["sketchybar", "--set", ITEM, f"label={text}", f"label.color={color}"],
                   stderr=subprocess.DEVNULL, check=False)


def notify(message):
    show(message)
    # A Focus hides the notification; the sound still plays.
    subprocess.run(["osascript", "-e", f'display notification "{message}" with title "Timer"'], check=False)
    subprocess.run(["afplay", "/System/Library/Sounds/Blow.aiff"], check=False)


def stop():
    """Ends the running timer, if there is one."""
    try:
        with open(PID_FILE, encoding="utf-8") as file:
            pid = int(file.read())
        # The number may belong to another program by now.
        command = subprocess.run(["ps", "-p", str(pid), "-o", "command="], capture_output=True, text=True, check=False)
        if os.path.basename(__file__) in command.stdout:
            os.kill(pid, signal.SIGTERM)
            time.sleep(0.1)  # its last label may still be on the way
    except (FileNotFoundError, ValueError, ProcessLookupError):
        pass


def count_down(seconds, glyph=""):
    end = time.time() + seconds
    while (left := round(end - time.time())) > 0:
        show(glyph + clock(left), RED if left < 60 else WHITE)
        time.sleep(1)


def phases(arguments):
    result = []
    for argument in arguments:
        name, _, seconds = argument.partition("=")
        if name not in GLYPHS or not seconds.isdigit() or int(seconds) < 1:
            raise ValueError(argument)
        result.append((name, int(seconds)))
    return result


def main(command="", *arguments):
    if command == "stop":
        stop()
        show("")
        return
    if command == "down" and len(arguments) == 1 and arguments[0].isdigit() and int(arguments[0]) > 0:
        cycle = None
    elif command == "cycle" and arguments:
        cycle = phases(arguments)
    elif command != "up" or arguments:
        sys.exit(__doc__)

    stop()
    # launchd stops the bar's whole process group when the bar restarts.
    if os.getpgrp() != os.getpid():
        os.setsid()
    with open(PID_FILE, "w", encoding="utf-8") as file:
        file.write(str(os.getpid()))

    if command == "up":
        start = time.time()
        while True:
            show(clock(round(time.time() - start)))
            time.sleep(1)
    elif command == "down":
        count_down(int(arguments[0]))
        notify("Time is up")
        show("")
    else:
        while True:
            for index, (name, seconds) in enumerate(cycle):
                count_down(seconds, GLYPHS[name])
                notify(f"Time to {cycle[(index + 1) % len(cycle)][0]}")


if __name__ == "__main__":
    main(*sys.argv[1:])
