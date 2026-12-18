#!/usr/bin/env bash
# Turn the bottom Plasma panel into a dock: a button for all the applications, the
# pinned and open ones, the clipboard and the trash, centered and hidden until the
# pointer reaches the bottom edge.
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

# Pinned applications, in order. One that is not installed is left out.
pinned=(
  org.kde.dolphin
  helium
  kitty
  md.obsidian.Obsidian
  org.kde.plasma-systemmonitor
  systemsettings
  org.kde.discover
)
names=$(printf '%s.desktop,' "${pinned[@]}")

# Plasma keeps the clipboard history, and Super+V, only while its widget exists.
find_dock="const wanted = ['kickerdash', 'icontasks', 'clipboard', 'trash'].map(n => 'org.kde.plasma.' + n);
const launchers = '${names%,}'.split(',').filter(n => applicationExists(n)).map(n => 'applications:' + n);
const dock = panels().find(p => p.location === 'bottom');
const widgets = dock ? dock.widgets() : [];
const extra = widgets.filter(w => !wanted.includes(w.type));
const placed = widgets.map(w => w.type).join() === wanted.join();
const read = (type, key) => {
  const w = widgets.find(w => w.type === 'org.kde.plasma.' + type);
  if (!w) return '';
  w.currentConfigGroup = ['General'];
  return String(w.readConfig(key));
};
const ready = placed && dock.hiding === 'autohide' && dock.height === 68
  && read('icontasks', 'launchers') === launchers.join() && read('kickerdash', 'icon') === 'app-grid';"

state=$(plasma "$find_dock
print(extra.length ? 'panel' : ready ? 'dock' : 'incomplete');") || {
  printf 'ERROR: run this inside a KDE Plasma session.\n' >&2
  exit 1
}

if (( execute == 0 )); then
  case $state in
    *dock*) printf '  set      dock at the bottom edge\n' ;;
    *panel*) printf '  pending  replace the widgets of the bottom panel with those of the dock\n' ;;
    *) printf '  pending  dock at the bottom edge\n' ;;
  esac
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

plasma "$find_dock
const target = dock ?? new Panel();
if (!placed) {
  widgets.forEach(w => w.remove());
  wanted.forEach(type => target.addWidget(type));
}
target.location = 'bottom';
target.alignment = 'center';
target.lengthMode = 'fit';
target.floating = true;
target.height = 68;
target.hiding = 'autohide';" >/dev/null

# A widget that is still loading overwrites its settings with the defaults.
sleep 2
plasma "$find_dock
const set = (type, values) => {
  const w = widgets.find(w => w.type === 'org.kde.plasma.' + type);
  w.currentConfigGroup = ['General'];
  Object.entries(values).forEach(([key, value]) => w.writeConfig(key, value));
};
set('icontasks', { launchers });
set('kickerdash', { icon: 'app-grid', showRecentApps: false, showRecentDocs: false });" >/dev/null

# Plasma keeps receiving the notifications until it restarts, and the bar only
# takes them over when it starts.
if [[ $state == *panel* ]]; then
  systemctl --user restart plasma-plasmashell.service
  quickshell -c bar kill >/dev/null 2>&1 || true
  quickshell -c bar -d >/dev/null
fi
printf '\nDOCK_OK\n'
