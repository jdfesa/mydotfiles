#!/usr/bin/env bash
# Build the KDE Rounded Corners effect from a pinned commit into a .deb that
# requires the installed KWin, and install it with APT.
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

# A tag can move; the commit cannot. Change both together, after reviewing the diff.
version=0.11.0
commit=66d7ce91a4f26062bba91bc7274ba85b6211391f
source=https://github.com/matinlotfali/KDE-Rounded-Corners.git
package='kwin-effect-roundcorners'

# The same list as install-apps.sh, which installs them.
build_deps=(cmake gettext extra-cmake-modules kwin-dev qt6-base-private-dev qt6-base-dev-tools
  libkf6configwidgets-dev libkf6kcmutils-dev g++ dpkg-dev file git)

# shellcheck disable=SC2016 # dpkg-query fields, not shell variables
field() { dpkg-query -W -f="\${$2}" "$1" 2>/dev/null; }
installed() { [[ $(field "$1" Status) == 'install ok installed' ]]; }

kwin=$(field libkwin6 Version) || {
  printf 'ERROR: KWin is not installed.\n' >&2
  exit 1
}
missing=()
for dep in "${build_deps[@]}"; do
  installed "$dep" || missing+=("$dep")
done

if installed "$package" && [[ $(field "$package" Version) == "$version" ]]; then
  printf '  set      %s %s for KWin %s\n' "$package" "$version" "$kwin"
  exit 0
fi
printf '  pending  %s %s for KWin %s\n' "$package" "$version" "$kwin"
if (( ${#missing[@]} )); then
  printf '  missing  build packages: %s\n' "${missing[*]}"
  printf 'Install them first with os/linux/debian/install-apps.sh --execute.\n'
  (( execute == 0 )) || exit 1
fi
if (( execute == 0 )); then
  printf '\nPLAN_ONLY: nothing changed.\n'
  exit 0
fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
git clone --quiet --depth 1 --branch "v$version" "$source" "$work/src"
[[ $(git -C "$work/src" rev-parse HEAD) == "$commit" ]] || {
  printf 'ERROR: v%s no longer points to %s.\n' "$version" "$commit" >&2
  exit 1
}

# The exact KWin dependency makes apt upgrade hold KWin back instead of leaving an
# effect built for another version; full-upgrade removes the effect instead.
cmake -S "$work/src" -B "$work/build" -DCMAKE_BUILD_TYPE=Release \
  -DCPACK_DEBIAN_PACKAGE_NAME="$package" \
  -DCPACK_DEBIAN_PACKAGE_VERSION="$version" \
  -DCPACK_DEBIAN_PACKAGE_DEPENDS="libkwin6 (= $kwin)" >/dev/null
cmake --build "$work/build" -j "$(nproc)"
(cd "$work/build" && cpack -G DEB >/dev/null)
deb=$(find "$work/build" -maxdepth 1 -name '*.deb' -print -quit)

# APT reads the package as its own user.
chmod 755 "$work" "$work/build"
sudo apt-get install "$deb"
printf '\nROUNDED_CORNERS_OK\nNext step: os/linux/kde/setup-corners.sh --execute\n'
