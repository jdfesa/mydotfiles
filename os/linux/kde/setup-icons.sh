#!/usr/bin/env bash
# Build a vivid copy of the Gruvbox Plus icons, same drawings with the colors of
# icons/vivid.sed, and make it the Plasma icon theme.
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

palette=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/icons/vivid.sed
icons=${XDG_DATA_HOME:-$HOME/.local/share}/icons
source=$icons/Gruvbox-Plus-Dark
theme=Gruvbox-Plus-Vivid

[[ -f $source/index.theme ]] || {
  printf 'ERROR: install Gruvbox Plus first: os/linux/debian/debian-apps.md#gruvbox-plus\n' >&2
  exit 1
}

if (( execute == 0 )); then
  [[ -d $icons/$theme ]] && printf '  set      %s built\n' "$theme" || printf '  pending  build %s\n' "$theme"
  if [[ $(kreadconfig6 --file kdeglobals --group Icons --key Theme) == "$theme" ]]; then
    printf '  set      Plasma icon theme\n'
  else
    printf '  pending  Plasma icon theme\n'
  fi
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

# Built aside, so a failure leaves the theme in use intact.
build=$(mktemp -d "$icons/.$theme.XXXXXX")
trap 'rm -rf -- "$build"' EXIT
cp -a --reflink=auto "$source/." "$build/"
find "$build" -type f -name '*.svg' -print0 | xargs -0 -P 4 -n 500 sed -i -f "$palette"
sed -i 's/^Name=.*/Name=Gruvbox Plus Vivid/; s/^Comment=.*/Comment=Gruvbox Plus with vivid colors/' "$build/index.theme"
# Below 64 px the pack gives applications a gray icon meant for panels; menus and
# launchers look better with the colored one.
sed -i '/^\[apps\/scalable/,/^$/s/^MinSize=.*/MinSize=16/' "$build/index.theme"
# It describes the source; GTK reads the folders without it.
rm -f -- "$build/icon-theme.cache"
# Helium asks for "helium" and the pack names it after its full name.
ln -sfn helium-browser.svg "$build/apps/scalable/helium.svg"
chmod 755 "$build"
rm -rf -- "${icons:?}/$theme"
mv -- "$build" "$icons/$theme"
trap - EXIT

"$(find /usr/lib -name plasma-changeicons -print -quit)" "$theme"
printf '\nICONS_OK\n'
