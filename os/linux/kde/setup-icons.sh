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

drawings=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/icons
palette=$drawings/vivid.sed
icons=${XDG_DATA_HOME:-$HOME/.local/share}/icons
source=$icons/Gruvbox-Plus-Dark
theme=Gruvbox-Plus-Vivid

# kind=color. The pack draws each kind of folder in 25 colors; see places/scalable.
# The rest, and the plain folder, are light blue.
folders=(
  documents=jade dropbox=jade
  download=citron
  pictures=violet photo=violet
  music=firebrick
  video=orange videos=orange
  publicshare=gold image-people=gold # Plasma asks for folder-public, a link to the last
  templates=lavender
  code=green development=green projects=green script=green
  git=rust github=black
  games=purple
)
# Below 32 px a place is a one-color glyph, as in Dolphin's sidebar. It gets a lighter
# tone of its folder's color; the ones not listed here are light blue.
declare -A glyph=(
  [jade]=#4da3ff [citron]=#7ee03a [violet]=#cb8cff [firebrick]=#ff6b62
  [orange]=#ff9f3f [gold]=#ffd83d [lavender]=#d59cff [green]=#4ade80
  [rust]=#ff7a00 [black]=#eef1f6 [purple]=#af7bff
)
glyphs=(
  user-desktop=#4da3ff
  folder-network=#2fd6c0 network-workgroup=#2fd6c0
  document-open-recent=#ffd83d folder-open-recent=#ffd83d
  user-trash=#ff8fa3 user-trash-full=#ff8fa3
)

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
# The pack's own default, "plasma", takes the selection color instead.
find "$build/places/scalable" -type l -lname 'folder-plasma*' -print0 |
  while IFS= read -r -d '' link; do
    ln -sfn "$(readlink "$link" | sed 's/plasma/blue/')" "$link"
  done
paint() {
  sed -i "s/class=\"ColorScheme-Text\"//g; s/currentColor/$1/g" "${@:2}"
}
for entry in "${glyphs[@]}"; do
  paint "${entry#*=}" "$build/places/16/${entry%=*}.svg"
done
for entry in "${folders[@]}"; do
  kind=${entry%=*} color=${entry#*=} found=0
  small=$build/places/16/folder-$kind.svg
  [[ ! -f $small || -L $small ]] || paint "${glyph[$color]}" "$small"
  for name in "$kind" "$kind-open"; do
    [[ -e $build/places/scalable/folder-$color-$name.svg ]] || continue
    ln -sfn "folder-$color-$name.svg" "$build/places/scalable/folder-$name.svg"
    found=1
  done
  (( found )) || {
    printf 'ERROR: Gruvbox Plus has no %s folder in %s.\n' "$kind" "$color" >&2
    exit 1
  }
done
find "$build/places/16" "$build/devices/16" -type f -name '*.svg' -exec \
  sed -i 's/class="ColorScheme-Text"//g; s/currentColor/#64c1ff/g' {} +
ln -sfn user-sapphire-desktop.svg "$build/places/scalable/user-desktop.svg"
# Own drawings for the dock: the applications button and a trash can with depth.
cp --remove-destination "$drawings/app-grid.svg" "$build/apps/scalable/"
cp --remove-destination "$drawings/user-trash-symbolic.svg" "$build/places/symbolic/"
cp --remove-destination "$drawings/user-trash-full-symbolic.svg" "$build/status/symbolic/"
chmod 755 "$build"
rm -rf -- "${icons:?}/$theme"
mv -- "$build" "$icons/$theme"
trap - EXIT

"$(find /usr/lib -name plasma-changeicons -print -quit)" "$theme"
# The line above does nothing when only the drawings changed; this reloads them.
gdbus emit --session --object-path /KIconLoader --signal org.kde.KIconLoader.iconChanged 0

# Plasma knows the standard folders; this one gets its icon from a .directory file.
if [[ -d $HOME/github && ! -e $HOME/github/.directory ]]; then
  printf '[Desktop Entry]\nIcon=folder-github\n' > "$HOME/github/.directory"
fi
printf '\nICONS_OK\n'
