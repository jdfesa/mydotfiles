#!/usr/bin/env bash
# Apply the Black Violet colors, the matching Plasma style, the title bar with its
# buttons on the left, which the debian-kde profile links, and the macOS cursor.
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
for file in color-schemes/BlackViolet.colors plasma/desktoptheme/black-violet/metadata.json \
  aurorae/themes/BlackViolet/decoration.svg; do
  [[ -f $data/$file ]] || {
    printf 'ERROR: %s is missing; run scripts/link debian-kde first.\n' "$data/$file" >&2
    exit 1
  }
done
# Debian's libXcursor looks in ~/.icons, not in ~/.local/share/icons.
[[ -f $HOME/.icons/macOS/index.theme ]] || {
  printf 'ERROR: install the macOS cursor first: os/linux/debian/debian-apps.md#apple-cursor\n' >&2
  exit 1
}

# Close, minimize and maximize; KWin hands them to GTK applications too.
window=(
  library=org.kde.kwin.aurorae
  theme=__aurorae__svg__BlackViolet
  ButtonsOnLeft=XIA
  ButtonsOnRight=
  BorderSizeAuto=false
  BorderSize=None
)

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
  state 'cursor' kcminputrc Mouse cursorTheme macOS
  for entry in "${window[@]}"; do
    state "title bar ${entry%%=*}" kwinrc org.kde.kdecoration2 "${entry%%=*}" "${entry#*=}"
  done
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

plasma-apply-colorscheme BlackViolet
plasma-apply-desktoptheme black-violet
plasma-apply-cursortheme macOS
for entry in "${window[@]}"; do
  kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key "${entry%%=*}" "${entry#*=}"
done
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null
printf '\nTHEME_OK\n'
