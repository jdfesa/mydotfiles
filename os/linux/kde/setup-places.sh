#!/usr/bin/env bash
# Add the synced folders to Places, below Videos, in Dolphin and the file dialogs.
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

places=${XDG_DATA_HOME:-$HOME/.local/share}/user-places.xbel
[[ -f $places ]] || {
  printf 'ERROR: %s is missing; open Dolphin once first.\n' "$places" >&2
  exit 1
}

# folder|icon; a folder that does not exist yet is left for a later run.
folders=(
  "$HOME/Dropbox|folder-dropbox"
)
for entry in "${folders[@]}"; do
  IFS='|' read -r folder icon <<<"$entry"
  name=${folder##*/}
  if grep -qF "href=\"file://$folder\"" "$places"; then
    printf '  set      %s\n' "$name"
  elif [[ ! -d $folder ]]; then
    printf '  missing  %s does not exist yet\n' "$folder"
  elif (( execute == 0 )); then
    printf '  pending  %s\n' "$name"
  else
    # Plain text, so the rest of the file stays as Plasma wrote it; the Remote
    # group starts at the network entry.
    bookmark=" <bookmark href=\"file://$folder\">\n  <title>$name</title>\n  <info>\n   <metadata owner=\"http://freedesktop.org\">\n    <bookmark:icon name=\"$icon\"/>\n   </metadata>\n   <metadata owner=\"http://www.kde.org\">\n    <ID>$(date +%s)/$name</ID>\n   </metadata>\n  </info>\n </bookmark>"
    if grep -q '<bookmark href="remote:/">' "$places"; then
      sed -i "s|^ <bookmark href=\"remote:/\">|$bookmark\n&|" "$places"
    else
      sed -i "s|^</xbel>|$bookmark\n&|" "$places"
    fi
    printf '  set      %s\n' "$name"
  fi
done

(( execute )) || printf '\nPLAN_ONLY: nothing changed.\n'
