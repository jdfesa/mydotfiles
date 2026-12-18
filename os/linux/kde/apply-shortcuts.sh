#!/usr/bin/env bash
# Free and assign the Plasma global shortcuts of the Debian keyboard scheme.
# Same D-Bus call as System Settings; Plasma stores the result itself.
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

# component|action|key the Debian scheme needs; see os/linux/debian/shortcuts.md.
cleared=(
  'kwin|Edit Tiles|Super+T'
  'kwin|Overview|Super+W'
  'KDE Keyboard Layout Switcher|Switch to Next Keyboard Layout|Super+Alt+K'
  'KDE Keyboard Layout Switcher|Switch to Last-Used Keyboard Layout|Super+Alt+L'
  'kaccess|Toggle Screen Reader On and Off|Super+Alt+S'
  'plasmashell|cycle-panels|Super+Alt+P'
  'plasmashell|manage activities|Super+Q'
  'kwin|KrohnkiteTileLayout|Super+T'
  'org_kde_powerdevil|powerProfile|Super+B'
)

# component|action|keys|Qt key codes, which is what Plasma stores. Runs after
# the cleared list, so the keys are already free. Application launchers use the
# desktop file name and the _launch action. Krohnkite takes its other keys by
# itself when it loads; these were in use, so the lock moves before Super+L.
assigned=(
  'kwin|Window Close|Alt+F4 and Super+Q|[([150994995, 0, 0, 0],), ([268435537, 0, 0, 0],)]'
  'kitty.desktop|_launch|Super+Enter|[([285212676, 0, 0, 0],)]'
  'fuzzel.desktop|_launch|Super+Space|[([268435488, 0, 0, 0],)]'
  'power-mode.desktop|_launch|Super+B|[([268435522, 0, 0, 0],)]'
  # Spectacle comes with Super+Shift+S as well; it keeps only Print.
  'org.kde.spectacle.desktop|_launch|Print|[([16777225, 0, 0, 0],)]'
  'screenshot.desktop|_launch|Super+Shift+S|[([301989971, 0, 0, 0],)]'
  'ksmserver|Lock Session|Super+Ctrl+Q and Screensaver|[([335544401, 0, 0, 0],), ([16777402, 0, 0, 0],)]'
  'kwin|KrohnkiteFocusRight|Super+L|[([268435532, 0, 0, 0],)]'
  'kwin|KrohnkiteSetMaster|Super+Shift+Enter|[([318767108, 0, 0, 0],)]'
  'kwin|KrohnkiteDecrease|Super+Shift+I|[([301989961, 0, 0, 0],)]'
  'kwin|Next Occupied Desktop|Super+Tab|[([285212673, 0, 0, 0],)]'
  'kwin|Previous Occupied Desktop|Super+Shift+Tab|[([318767105, 0, 0, 0],)]'
)

# Super+digit goes to a virtual desktop and Super+Shift+digit takes the window
# there. KWin receives Shift+digit as the symbol that the US layout prints on it.
symbols='!@#$%^&*('
for n in {1..9}; do
  printf -v symbol '%d' "'${symbols:n-1:1}"
  cleared+=("plasmashell|activate task manager entry $n|Super+$n")
  assigned+=("kwin|Switch to Desktop $n|Super+$n|[([$((268435504 + n)), 0, 0, 0],)]")
  assigned+=("kwin|Take Window to Desktop $n|Super+Shift+$n|[([$((268435456 + symbol)), 0, 0, 0],)]")
done

accel() {
  gdbus call --session --dest org.kde.kglobalaccel --object-path /kglobalaccel \
    --method "org.kde.KGlobalAccel.$1" "${@:2}"
}

command -v gdbus >/dev/null 2>&1 || {
  printf 'ERROR: gdbus is required.\n' >&2
  exit 1
}
accel allMainComponents >/dev/null 2>&1 || {
  printf 'ERROR: run this inside a KDE Plasma session.\n' >&2
  exit 1
}

# An unknown action also reports no keys, so confirm it exists first.
known() {
  accel allActionsForComponent "['$1', '', '', '']" 2>/dev/null | grep -qF "'$2'" && return
  printf '  missing  %s: %s; check %s in System Settings\n' "$1" "$2" "$3"
  return 1
}

component_call() {
  gdbus call --session --dest org.kde.kglobalaccel --object-path "$1" \
    --method "org.kde.kglobalaccel.Component.$2"
}

component_path() {
  { accel getComponent "'$1'" 2>/dev/null || true; } | sed -n "s/^(objectpath '\(.*\)',)\$/\1/p"
}

# Keys alone are not enough: a launcher also has to be active to react.
assigned_ok() {
  local path
  [[ $(accel shortcutKeys "$2") == "($3,)" ]] || return
  [[ $1 == *.desktop ]] || return 0
  path=$(component_path "$1")
  [[ -n $path && $(component_call "$path" isActive) == '(true,)' ]]
}

# Register a launcher the way System Settings does: a throwaway action makes
# Plasma load the desktop file. Registering _launch directly leaves it inactive
# in kglobalacceld 6.3, so drop any earlier component first. An active one, such
# as Spectacle's, is left alone: dropping it would lose its other shortcuts.
register_launcher() {
  local path dummy="['$1', '', '${1%.desktop}', '']"
  path=$(component_path "$1")
  [[ -z $path || $(component_call "$path" isActive) != '(true,)' ]] || return 0
  [[ -z $path ]] || component_call "$path" cleanUp >/dev/null
  accel doRegister "$dummy" >/dev/null
  accel unRegister "$dummy" >/dev/null
}

desktop_file() {
  local dir
  for dir in "${XDG_DATA_HOME:-$HOME/.local/share}" /usr/local/share /usr/share; do
    [[ -f $dir/applications/$1 ]] && return
  done
  return 1
}

for entry in "${cleared[@]}"; do
  IFS='|' read -r component action key <<<"$entry"
  id="['$component', '$action', '', '']"
  if ! known "$component" "$action" "$key"; then
    :
  elif [[ $(accel shortcutKeys "$id") == '(@a(ai) [],)' ]]; then
    printf '  free     %s (%s: %s)\n' "$key" "$component" "$action"
  elif (( execute == 0 )); then
    printf '  in use   %s by %s: %s\n' "$key" "$component" "$action"
  else
    accel setForeignShortcutKeys "$id" '@a(ai) []' >/dev/null
    [[ $(accel shortcutKeys "$id") == '(@a(ai) [],)' ]] || {
      printf 'ERROR: Plasma kept %s for %s: %s\n' "$key" "$component" "$action" >&2
      exit 1
    }
    printf '  cleared  %s (%s: %s)\n' "$key" "$component" "$action"
  fi
done

for entry in "${assigned[@]}"; do
  IFS='|' read -r component action key codes <<<"$entry"
  id="['$component', '$action', '', '']"
  if [[ $component == *.desktop ]]; then
    if ! desktop_file "$component"; then
      printf '  missing  %s; install it before assigning %s\n' "$component" "$key"
      continue
    fi
  elif ! known "$component" "$action" "$key"; then
    continue
  fi
  if assigned_ok "$component" "$id" "$codes"; then
    printf '  set      %s (%s: %s)\n' "$key" "$component" "$action"
  elif (( execute == 0 )); then
    printf '  pending  %s for %s: %s\n' "$key" "$component" "$action"
  else
    [[ $component != *.desktop ]] || register_launcher "$component"
    accel setForeignShortcutKeys "$id" "$codes" >/dev/null
    assigned_ok "$component" "$id" "$codes" || {
      printf 'ERROR: Plasma did not assign %s to %s: %s\n' "$key" "$component" "$action" >&2
      exit 1
    }
    printf '  assigned %s (%s: %s)\n' "$key" "$component" "$action"
  fi
done

if (( execute == 0 )); then
  printf '\nPLAN_ONLY: no shortcuts changed.\n'
else
  printf '\nSHORTCUTS_OK\n'
fi
