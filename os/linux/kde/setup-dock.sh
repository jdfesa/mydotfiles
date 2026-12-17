#!/usr/bin/env bash
# Turn the bottom Plasma panel into a dock: pinned and open applications plus the
# clipboard, centered and hidden until the pointer reaches the bottom edge.
set -Eeuo pipefail

usage() {
  printf 'Usage: %s [--execute]\n' "$0" >&2
  exit 2
}

execute=0
if [[ ${1-} == '--execute' ]]; then
  execute=1
  shift
fi
[[ $# -eq 0 ]] || usage

plasma() {
  gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell \
    --method org.kde.PlasmaShell.evaluateScript "$1"
}

# The existing panel is reused, so its pinned applications stay. Plasma keeps the
# clipboard history, and Super+V, only while its widget exists.
find_dock="const keep = ['org.kde.plasma.icontasks', 'org.kde.plasma.clipboard'];
const dock = panels().find(p => p.location === 'bottom');
const widgets = dock ? dock.widgets() : [];
const extra = widgets.filter(w => !keep.includes(w.type));
const missing = keep.filter(type => !widgets.some(w => w.type === type));"

state=$(plasma "$find_dock
print(extra.length ? 'panel' : missing.length || dock.hiding !== 'autohide' || dock.height !== 68 ? 'incomplete' : 'dock');") || {
  printf 'ERROR: run this inside a KDE Plasma session.\n' >&2
  exit 1
}

if (( execute == 0 )); then
  case $state in
    *dock*) printf '  set      dock at the bottom edge\n' ;;
    *panel*) printf '  pending  remove every widget but the applications and the clipboard from the bottom panel\n' ;;
    *) printf '  pending  dock at the bottom edge\n' ;;
  esac
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

plasma "$find_dock
const target = dock ?? new Panel();
extra.forEach(w => w.remove());
missing.forEach(type => target.addWidget(type));
target.location = 'bottom';
target.alignment = 'center';
target.lengthMode = 'fit';
target.floating = true;
target.height = 68;
target.hiding = 'autohide';" >/dev/null

# Plasma keeps receiving the notifications until it restarts, and the bar only
# takes them over when it starts.
if [[ $state == *panel* ]]; then
  systemctl --user restart plasma-plasmashell.service
  quickshell -c bar kill >/dev/null 2>&1 || true
  quickshell -c bar -d >/dev/null
fi
printf '\nDOCK_OK\n'
