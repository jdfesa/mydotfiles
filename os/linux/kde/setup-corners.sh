#!/usr/bin/env bash
# Round the window corners and outline the active window, with the KDE Rounded
# Corners effect: violet as in the top bar, gray and faint when out of focus.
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

effect=kwin4_effect_shapecorners
gdbus call --session --dest org.kde.KWin --object-path /Effects \
  --method org.freedesktop.DBus.Properties.Get org.kde.kwin.Effects listOfEffects |
  grep -q "'$effect'" || {
  printf 'ERROR: install the effect first: os/linux/debian/debian-apps.md#rounded-corners\n' >&2
  exit 1
}

# group|key|value; the plugin goes last, once its settings are in place. The
# radius is the one of the top bar. The effect leaves tiled windows square unless
# told otherwise, and Krohnkite tiles them all.
settings=(
  'Round-Corners|Size|9'
  'Round-Corners|InactiveCornerRadius|9'
  'Round-Corners|OutlineThickness|2'
  'Round-Corners|OutlineColor|152,122,251'
  'Round-Corners|ActiveOutlineAlpha|200'
  'Round-Corners|InactiveOutlineThickness|1'
  'Round-Corners|InactiveOutlineColor|88,91,112'
  'Round-Corners|InactiveOutlineAlpha|96'
  'Round-Corners|SecondOutlineThickness|0'
  'Round-Corners|InactiveSecondOutlineThickness|0'
  'Round-Corners|DisableRoundTile|false'
  'Round-Corners|DisableOutlineTile|false'
  "Plugins|${effect}Enabled|true"
)
for entry in "${settings[@]}"; do
  IFS='|' read -r group key value <<<"$entry"
  if [[ $(kreadconfig6 --file kwinrc --group "$group" --key "$key") == "$value" ]]; then
    printf '  set      %s %s\n' "$key" "$value"
  elif (( execute == 0 )); then
    printf '  pending  %s %s\n' "$key" "$value"
  else
    kwriteconfig6 --file kwinrc --group "$group" --key "$key" "$value"
    printf '  set      %s %s\n' "$key" "$value"
  fi
done

if (( execute == 0 )); then
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi
gdbus call --session --dest org.kde.KWin --object-path /KWin \
  --method org.kde.KWin.reconfigure >/dev/null
# Reconfiguring applies the settings, but loads no effect turned on after KWin started.
gdbus call --session --dest org.kde.KWin --object-path /Effects \
  --method org.kde.kwin.Effects.loadEffect "$effect" >/dev/null
printf '\nCORNERS_OK\n'
