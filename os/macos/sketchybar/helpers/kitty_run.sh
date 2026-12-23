#!/usr/bin/env bash
# Runs a command in a new Kitty tab, where it can ask for a password, and leaves
# the tab open when it ends: kitty_run.sh <command> [argument...]
set -u

for socket in /tmp/kitty-*; do
  if /usr/local/bin/kitten @ --to "unix:$socket" launch --type=tab --hold "$@" >/dev/null 2>&1; then
    exec open -a kitty
  fi
done
# Kitty is closed, or does not take remote commands.
exec open -na kitty --args --hold "$@"
