#!/usr/bin/env bash
# Create the virtual desktops and turn on the KWin scripts that manage windows:
# Krohnkite, for tiling, and occupied-desktops, linked by the profile.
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

kpackagetool6 --type KWin/Script --show krohnkite >/dev/null 2>&1 || {
  printf 'ERROR: install Krohnkite first: os/linux/debian/debian-apps.md#krohnkite\n' >&2
  exit 1
}

# group|key|value; the plugins go last, once their settings are in place.
# Krohnkite takes the top bar for a regular window and moves it.
settings=(
  'Script-krohnkite|ignoreClass|quickshell'
  'Script-krohnkite|screenGapLeft|8'
  'Script-krohnkite|screenGapRight|8'
  'Script-krohnkite|screenGapTop|8'
  'Script-krohnkite|screenGapBottom|8'
  'Script-krohnkite|screenGapBetween|8'
  'Script-krohnkite|soleWindowNoGaps|true'
  'Script-krohnkite|focusMoveVDesktopsNormal|false'
  'Plugins|krohnkiteEnabled|true'
  'Plugins|occupied-desktopsEnabled|true'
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

# One per digit: the top bar shows only the ones in use. KWin saves them itself.
desktops=(org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager)
count=$(busctl --user get-property "${desktops[@]}" count | cut -d' ' -f2)
if (( count >= 9 )); then
  printf '  set      %s virtual desktops\n' "$count"
elif (( execute == 0 )); then
  printf '  pending  9 virtual desktops, now %s\n' "$count"
else
  for (( n = count; n < 9; n++ )); do
    busctl --user call "${desktops[@]}" createDesktop us "$n" "Desktop $((n + 1))"
  done
  printf '  set      9 virtual desktops\n'
fi

if (( execute == 0 )); then
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi
gdbus call --session --dest org.kde.KWin --object-path /KWin \
  --method org.kde.KWin.reconfigure >/dev/null
printf '\nTILING_OK\nNext step: os/linux/kde/apply-shortcuts.sh --execute\n'
