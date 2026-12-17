# Debian Apps

Inventario de las herramientas instaladas en Debian, en el orden en que se
instalan en un sistema nuevo. [`install-apps.sh`](install-apps.sh) instala las
que vienen de APT: paquetes firmados por Debian cuyo nombre e instalación no
deberían cambiar en años. Las que dependen de releases de terceros quedan
documentadas aquí con su comando, porque el formato de esas descargas puede
cambiar; se instalan a mano y se verifica cada una.

Verificado en Debian 13 (KDE Plasma, amd64).

## Installation Order

| # | Herramienta | Origen | Instalación |
|---|---|---|---|
| 1 | Git, curl, GnuPG, xz | APT | [`install-apps.sh`](#apt-packages) |
| 2 | Zsh, Starship, ShellCheck | APT | [`install-apps.sh`](#apt-packages) |
| 3 | Kitty 0.41 (respaldo y terminfo) | APT | [`install-apps.sh`](#apt-packages) |
| 4 | Fuzzel (lanzador de aplicaciones) | APT | [`install-apps.sh`](#apt-packages) |
| 5 | GitHub CLI | release oficial en `~/.local` | [GitHub CLI](#github-cli) |
| 6 | Kitty ≥ 0.49 | release oficial en `~/.local` | [Kitty](#kitty) |
| 7 | MesloLGM Nerd Font Mono | release oficial en `~/.local` | [Font](#font) |
| 8 | Quickshell (barra superior de Plasma) | APT, `trixie-backports` | [Quickshell](#quickshell) |

Después se aplica la [configuración](#configuration).

## APT Packages

Desde la raíz del clon:

```bash
os/linux/debian/install-apps.sh
os/linux/debian/install-apps.sh --execute
```

Sin argumentos, el script comprueba que todos los paquetes existan en las
fuentes de APT, muestra cuáles faltan y no cambia nada. Con `--execute` ejecuta
`apt-get update` y `apt-get install` con `sudo`; APT pide confirmación antes de
instalar. Si un paquete deja de existir, el script se detiene antes de usar
`sudo`.

El script también comprueba las [instalaciones manuales](#manual-installs): las
informa como presentes o le indica la sección que hay que seguir, pero nunca las
instala ni falla por ellas.

## Manual Installs

Salvo [Quickshell](#quickshell), cada una se instala sin `sudo` en `~/.local` y
no se actualiza sola: para actualizar se repiten los mismos pasos. `~/.local/bin` tiene que estar en el
`PATH` de la sesión gráfica, no solo en el del shell; ver
[Login Shell](README.md#login-shell).

### GitHub CLI

El paquete `gh` de Debian 13 (2.46) es antiguo. La versión oficial se instala
según [GitHub CLI](../../../shared/git/README.md#github-cli), verificando el
checksum, y el login se hace con
[GitHub CLI login](../../../shared/git/README.md#github-cli-login).

### Kitty

Los [shaders](kitty/README.md) requieren Kitty ≥ 0.49; Debian 13 empaqueta
0.41. Kovid Goyal firma los binarios con la clave
`3CE1 780F 78DD 88DF 4519 4FD7 06BC 317B 515A CE7C`; la verificación usa un
keyring temporal para no tocar el del usuario:

```bash
V=$(curl -s https://api.github.com/repos/kovidgoyal/kitty/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4 | sed 's/^v//')
cd "$(mktemp -d)"
curl -sSLO https://github.com/kovidgoyal/kitty/releases/download/v$V/kitty-$V-x86_64.txz
curl -sSLO https://github.com/kovidgoyal/kitty/releases/download/v$V/kitty-$V-x86_64.txz.sig
curl -sSL -o kovid.gpg https://calibre-ebook.com/signatures/kovid.gpg
export GNUPGHOME="$(mktemp -d)"
gpg --import kovid.gpg
gpg --verify kitty-$V-x86_64.txz.sig kitty-$V-x86_64.txz
```

Solo si `gpg` informa `Good signature` con esa huella, se instala:

```bash
mkdir -p ~/.local/opt/kitty-$V ~/.local/bin ~/.local/share/applications
tar -xJf kitty-$V-x86_64.txz -C ~/.local/opt/kitty-$V
ln -sfn ~/.local/opt/kitty-$V ~/.local/opt/kitty
ln -sf ~/.local/opt/kitty/bin/kitty ~/.local/opt/kitty/bin/kitten ~/.local/bin/
cp ~/.local/opt/kitty/share/applications/kitty.desktop ~/.local/share/applications/
sed -i -e "s|Icon=kitty|Icon=$HOME/.local/opt/kitty/share/icons/hicolor/256x256/apps/kitty.png|g" \
  -e "s|Exec=kitty|Exec=$HOME/.local/opt/kitty/bin/kitty|g" ~/.local/share/applications/kitty.desktop
kitty --version
```

El `kitty.desktop` de `~/.local/share/applications` reemplaza en los menús al
del paquete de APT y apunta al enlace estable `~/.local/opt/kitty`. El paquete
de APT queda como respaldo: ignora `custom_shaders` y `tab_bar_filter` con un
aviso y abre sin la estela Blaze.

### Font

MesloLGM Nerd Font Mono, la fuente de Kitty y Fuzzel en Debian, desde el
release oficial de Nerd Fonts y verificando el checksum. Meslo deriva de Menlo,
la fuente monoespaciada clásica de macOS:

```bash
TAG=$(curl -s https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4)
cd "$(mktemp -d)"
curl -sSLO https://github.com/ryanoasis/nerd-fonts/releases/download/$TAG/Meslo.tar.xz
curl -sSLO https://github.com/ryanoasis/nerd-fonts/releases/download/$TAG/SHA-256.txt
grep ' Meslo.tar.xz$' SHA-256.txt | sha256sum -c -
```

Solo si `sha256sum` responde `OK`, se instala la variante `LGM` (interlineado
medio) en su versión `Mono`:

```bash
mkdir -p x ~/.local/share/fonts/MesloNerdFontMono
tar -xJf Meslo.tar.xz -C x
cp x/MesloLGMNerdFontMono-*.ttf ~/.local/share/fonts/MesloNerdFontMono/
fc-cache -f ~/.local/share/fonts/MesloNerdFontMono
fc-match 'MesloLGM Nerd Font Mono'
```

### Quickshell

Dibuja la [barra superior](../wayland/quickshell/README.md) de Plasma. Debian 13
solo lo ofrece en `trixie-backports`, que un sistema nuevo no trae habilitado;
por eso `install-apps.sh` lo comprueba pero no lo instala:

```bash
echo 'deb https://deb.debian.org/debian trixie-backports main' | sudo tee /etc/apt/sources.list.d/trixie-backports.list
sudo apt-get update
sudo apt-get install quickshell/trixie-backports
quickshell --version
```

Habilitar backports no actualiza otros paquetes: APT solo toma de ahí lo que se
pide de forma explícita y, después, las actualizaciones de esos paquetes. El
paquete exige la versión exacta de Qt con la que se compiló, así que APT avisa
del conflicto en lugar de dejar la barra rota tras un cambio de Qt.

## Configuration

Con las herramientas instaladas, desde la raíz del clon:

1. Identidad de Git: [Bootstrap](../../../shared/git/README.md#bootstrap-de-git-en-una-maquina-nueva).
2. Login de GitHub: [GitHub CLI login](../../../shared/git/README.md#github-cli-login).
3. Enlaces del perfil: `scripts/link --dry-run debian-kde` y después
   `scripts/link debian-kde`.
4. Zsh como shell de login: [Login Shell](README.md#login-shell).
5. Kitty como terminal de Plasma: [Default Terminal](../kde/README.md#default-terminal).
6. Atajos de Plasma: `os/linux/kde/apply-shortcuts.sh --execute`; ver
   [Debian Shortcuts](shortcuts.md).

## Adding a Tool

Cada herramienta nueva se agrega a la tabla de este archivo, en el lugar que le
corresponde en el orden de instalación, y también a `install-apps.sh`:

- Si viene de APT y su paquete es estable, se agrega a la lista `packages`.
- Si no, su comando queda en [Manual Installs](#manual-installs) y el script
  solo la comprueba con `report_manual`, para que un cambio de terceros no lo
  rompa.

Su configuración se versiona en el repo y se enlaza con un perfil de Debian,
sin cambiar los archivos de otros sistemas.
