"""Compare the sizes of SketchyBar's logs without opening their contents."""

import argparse
from datetime import date
import fcntl
import os
from pathlib import Path
import stat
import tempfile


LOGS = ("sketchybar.out.log", "sketchybar.err.log")
DAILY_LIMIT = 2
GROWTH_BYTES = 2 * 1024 * 1024


def read_state(path):
    try:
        header, *rows = path.read_text(encoding="ascii").splitlines()
        day, remaining, warning = header.split()
        remaining = int(remaining)
        if not 0 <= remaining <= DAILY_LIMIT or warning not in ("0", "1"):
            raise ValueError("invalid state")
        samples = {}
        for row in rows:
            name, device, inode, size = row.split()
            samples[name] = (int(device), int(inode), int(size))
        return day, remaining, warning == "1", samples
    except (FileNotFoundError, ValueError):
        return "", DAILY_LIMIT, False, {}


def write_state(path, day, remaining, warning, samples):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as stream:
        temp = Path(stream.name)
        # The Lua indicator reads only this header to restore the badge and check the quota.
        stream.write(f"{day} {remaining} {int(warning)}\n")
        for name, (device, inode, size) in samples.items():
            stream.write(f"{name} {device} {inode} {size}\n")
    try:
        temp.replace(path)
    finally:
        temp.unlink(missing_ok=True)


def snapshot(log_dir):
    samples = {}
    for name in LOGS:
        try:
            info = (log_dir / name).stat()
        except FileNotFoundError:
            continue
        if stat.S_ISREG(info.st_mode):
            samples[name] = (info.st_dev, info.st_ino, info.st_size)
    return samples


def check(state, log_dir, today):
    state.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with state.with_suffix(".lock").open("a") as lock:
        # The lock is released on exit, including a crash or forced shutdown.
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return read_state(state)[2]
        day, remaining, warning, previous = read_state(state)
        if day != today:
            remaining = DAILY_LIMIT
        if remaining == 0:
            return warning

        current = snapshot(log_dir)
        warning = any(
            name in previous
            and sample[:2] == previous[name][:2]
            and sample[2] - previous[name][2] >= GROWTH_BYTES
            for name, sample in current.items()
        )
        write_state(state, today, remaining - 1, warning, current)
        return warning


def main():
    prefix = os.environ.get("HOMEBREW_PREFIX") or (
        "/opt/homebrew" if os.uname().machine == "arm64" else "/usr/local"
    )
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("state", type=Path)
    parser.add_argument("--log-dir", type=Path, default=Path(prefix) / "var/log/sketchybar")
    args = parser.parse_args()
    print("on" if check(args.state, args.log_dir, date.today().isoformat()) else "off")


if __name__ == "__main__":
    main()
