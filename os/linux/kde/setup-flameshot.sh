#!/usr/bin/env bash
# Point Flameshot's Save straight at the Dropbox screenshots folder, with names
# that sort by date and that every system accepts (no colons).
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

command -v flameshot >/dev/null 2>&1 || {
  printf 'ERROR: install Flameshot first: os/linux/debian/debian-apps.md#apt-packages\n' >&2
  exit 1
}
folder=$HOME/Dropbox/Screenshots
[[ -d $folder ]] || {
  printf 'ERROR: %s is missing; link Dropbox first: os/linux/debian/debian-apps.md#dropbox\n' "$folder" >&2
  exit 1
}

# Flameshot rewrites this file when a tool color or size changes, so it is not linked.
# shortcut: kwriteconfig6 misreads the \x escapes Flameshot writes for non-ASCII text,
# so values stay ASCII; write the file another way if one ever needs more.
config=${XDG_CONFIG_HOME:-$HOME/.config}/flameshot/flameshot.ini
settings=(
  "savePath=$folder"
  'savePathFixed=true'
  'filenamePattern=Screenshot %Y-%m-%d at %I.%M.%S %p'
)

if (( execute == 0 )); then
  for entry in "${settings[@]}"; do
    if [[ -f $config && $(kreadconfig6 --file "$config" --group General --key "${entry%%=*}") == "${entry#*=}" ]]; then
      printf '  set      %s\n' "${entry%%=*}"
    else
      printf '  pending  %s\n' "${entry%%=*}"
    fi
  done
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

mkdir -p "${config%/*}"
for entry in "${settings[@]}"; do
  kwriteconfig6 --file "$config" --group General --key "${entry%%=*}" "${entry#*=}"
done
flameshot config --check
printf '\nFLAMESHOT_OK\n'
