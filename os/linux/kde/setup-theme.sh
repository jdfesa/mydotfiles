#!/usr/bin/env bash
# Apply the Black Violet colors and the matching Plasma style, both linked by the
# debian-kde profile.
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

data=${XDG_DATA_HOME:-$HOME/.local/share}
for file in color-schemes/BlackViolet.colors plasma/desktoptheme/black-violet/metadata.json; do
  [[ -f $data/$file ]] || {
    printf 'ERROR: %s is missing; run scripts/link debian-kde first.\n' "$data/$file" >&2
    exit 1
  }
done

if (( execute == 0 )); then
  state() {
    if [[ $(kreadconfig6 --file "$2" --group "$3" --key "$4") == "$5" ]]; then
      printf '  set      %s\n' "$1"
    else
      printf '  pending  %s\n' "$1"
    fi
  }
  state 'system colors' kdeglobals General ColorScheme BlackViolet
  state 'Plasma style' plasmarc Theme name black-violet
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

plasma-apply-colorscheme BlackViolet
plasma-apply-desktoptheme black-violet
printf '\nTHEME_OK\n'
