#!/usr/bin/env bash
# Link the Plasma profile, turn off the Plasma popups that the top bar replaces
# and start the bar, or restart it if it is open.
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

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd -P)
command -v quickshell >/dev/null 2>&1 || {
  printf 'ERROR: install Quickshell first: os/linux/debian/install-apps.sh --execute\n' >&2
  exit 1
}

# Volume, mute and microphone: the bar shows these below its own blocks.
popups=(VolumeOsd MuteOsd MicrophoneSensitivityOsd)
for key in "${popups[@]}"; do
  if [[ $(kreadconfig6 --file plasmaparc --group General --key "$key" --default true) == false ]]; then
    printf '  off      %s\n' "$key"
  elif (( execute == 0 )); then
    printf '  pending  turn off %s\n' "$key"
  else
    kwriteconfig6 --notify --file plasmaparc --group General --key "$key" --type bool false
    printf '  off      %s\n' "$key"
  fi
done

if (( execute == 0 )); then
  "$repo_root/scripts/link" --dry-run debian-kde
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

"$repo_root/scripts/link" debian-kde
# KWin looks up the desktop entry in this cache when the bar connects.
kbuildsycoca6 >/dev/null 2>&1
quickshell -c bar kill >/dev/null 2>&1 || true
quickshell -c bar -d >/dev/null
printf '\nBAR_OK\n'
