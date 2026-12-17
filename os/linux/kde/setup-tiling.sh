#!/usr/bin/env bash
# Configure Krohnkite, the tiling script for KWin, and turn it on.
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

# group|key|value; the plugin goes last, once its settings are in place.
# Krohnkite takes the top bar for a regular window and moves it.
settings=(
  'Script-krohnkite|ignoreClass|quickshell'
  'Script-krohnkite|screenGapLeft|8'
  'Script-krohnkite|screenGapRight|8'
  'Script-krohnkite|screenGapTop|8'
  'Script-krohnkite|screenGapBottom|8'
  'Script-krohnkite|screenGapBetween|8'
  'Script-krohnkite|soleWindowNoGaps|true'
  'Plugins|krohnkiteEnabled|true'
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
printf '\nTILING_OK\nNext step: os/linux/kde/apply-shortcuts.sh --execute\n'
