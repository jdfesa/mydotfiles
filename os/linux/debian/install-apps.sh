#!/usr/bin/env bash
# Install the Debian tools whose APT packages should stay stable for years, and the
# Flathub apps. Other third-party releases are documented in debian-apps.md and only
# checked here.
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

# Installation order for a fresh system; keep it in sync with debian-apps.md.
packages=(
  git        # version control, needed to clone this repository
  curl       # downloads for the manual installs in debian-apps.md
  gnupg      # verifies the Kitty release signature
  xz-utils   # extracts the Kitty and Nerd Fonts archives
  unzip      # extracts the Gruvbox Plus icons
  zsh        # login shell and the shell Kitty opens
  starship   # prompt configured by shared/starship
  shellcheck # used by scripts/lint-shell
  btop       # system monitor for the terminal, configured in os/linux/debian/btop
  kitty      # 0.41 fallback and system terminfo; daily Kitty lives in ~/.local
  fuzzel     # application launcher, configured in os/linux/wayland/fuzzel
  quickshell # Plasma top bar; Debian 13 only has it in backports, see below
  flameshot  # screenshots with Super+Shift+S, configured by os/linux/kde/setup-flameshot.sh
  # PHP for Neovim and VS Code, with the extensions Composer projects usually need
  php-cli php-curl php-mbstring php-sqlite3 php-xml php-zip composer
  flatpak    # installs the Flathub apps below
  plasma-discover-backend-flatpak # Discover updates the Flathub apps too
  # Build the Rounded Corners effect, see build-rounded-corners.sh
  cmake gettext extra-cmake-modules kwin-dev qt6-base-private-dev qt6-base-dev-tools
  libkf6configwidgets-dev libkf6kcmutils-dev g++ dpkg-dev file
)

# Installed for this user, without sudo. A failure is reported and never stops the script.
flatpaks=(
  com.github.marktext.marktext # Markdown editor, default for .md files in Plasma
  md.obsidian.Obsidian         # notes vault, pinned by os/linux/kde/setup-dock.sh
  com.visualstudio.code        # code editor, configured in os/linux/debian/vscode
)

# shellcheck source=/dev/null
. /etc/os-release
[[ ${ID-} == debian ]] || {
  printf 'ERROR: this script targets Debian, not %s.\n' "${ID:-unknown}" >&2
  exit 1
}

unavailable=()
for package in "${packages[@]}"; do
  apt-cache show "$package" >/dev/null 2>&1 || unavailable+=("$package")
done

# APT takes nothing else from backports unless it is asked to.
backports_list=/etc/apt/sources.list.d/$VERSION_CODENAME-backports.list
enable_backports=0
if [[ ${unavailable[*]} == quickshell ]]; then
  enable_backports=1
  unavailable=()
fi
(( ${#unavailable[@]} == 0 )) || {
  printf 'ERROR: packages unavailable in the enabled APT sources:\n' >&2
  printf '  %s\n' "${unavailable[@]}" >&2
  exit 1
}

printf 'Debian %s packages, in installation order:\n' "${VERSION_ID:-unknown}"
# shellcheck disable=SC2016 # dpkg-query fields, not shell variables
installed() { [[ $(dpkg-query -W -f='${Status}' "$1" 2>/dev/null) == 'install ok installed' ]]; }
for package in "${packages[@]}"; do
  if installed "$package"; then
    # shellcheck disable=SC2016
    printf '  %-24s installed %s\n' "$package" "$(dpkg-query -W -f='${Version}' "$package")"
  else
    printf '  %-24s missing\n' "$package"
  fi
done

printf '\nFlathub apps, installed for this user:\n'
flatpak_installed() { flatpak info "$1" >/dev/null 2>&1; }
for app in "${flatpaks[@]}"; do
  if flatpak_installed "$app"; then
    printf '  %-28s present\n' "$app"
  else
    printf '  %-28s missing\n' "$app"
  fi
done

# Third-party releases can change their format, so these are only reported:
# a missing one points to its section and never makes the script fail.
report_manual() {
  local name=$1 anchor=$2
  shift 2
  if "$@" >/dev/null 2>&1; then
    printf '  %-28s present\n' "$name"
  else
    printf '  %-28s missing, see os/linux/debian/debian-apps.md#%s\n' "$name" "$anchor"
  fi
}
printf '\nManual installs, checked but never installed here:\n'
report_manual 'GitHub CLI' github-cli test -x "$HOME/.local/bin/gh"
report_manual 'Kitty >= 0.49' kitty test -x "$HOME/.local/opt/kitty/bin/kitty"
report_manual 'MesloLGM Nerd Font Mono' font fc-list -q 'MesloLGM Nerd Font Mono'
report_manual 'Krohnkite' krohnkite kpackagetool6 --type KWin/Script --show krohnkite
report_manual 'Gruvbox Plus icons' gruvbox-plus test -f "$HOME/.local/share/icons/Gruvbox-Plus-Dark/index.theme"
report_manual 'Rounded Corners' rounded-corners installed kwin-effect-roundcorners
report_manual 'Apple Cursor' apple-cursor test -f "$HOME/.icons/macOS/index.theme"
report_manual 'Dropbox' dropbox test -x "$HOME/.dropbox-dist/dropboxd"

if (( enable_backports )); then
  printf '\nQuickshell needs %s-backports, which --execute enables.\n' "$VERSION_CODENAME"
fi

if (( execute == 0 )); then
  printf '\nPLAN_ONLY: no packages changed.\n'
  exit 0
fi

sudo -v
if (( enable_backports )); then
  printf 'deb https://deb.debian.org/debian %s-backports main\n' "$VERSION_CODENAME" |
    sudo tee "$backports_list" >/dev/null
fi
sudo apt-get update
sudo apt-get install "${packages[@]}"
printf '\nAPT_PACKAGES_OK\n'

missing_flatpaks=()
for app in "${flatpaks[@]}"; do
  flatpak_installed "$app" || missing_flatpaks+=("$app")
done
if (( ${#missing_flatpaks[@]} )); then
  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
  for app in "${missing_flatpaks[@]}"; do
    flatpak install --user --noninteractive flathub "$app" ||
      printf 'WARNING: %s was not installed, see os/linux/debian/debian-apps.md#flathub-apps\n' "$app" >&2
  done
fi
printf 'Next steps: os/linux/debian/debian-apps.md\n'
