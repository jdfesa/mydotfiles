# Debian Apps

Inventario de las herramientas instaladas en Debian, en el orden en que se
instalan en un sistema nuevo. [`install-apps.sh`](install-apps.sh) instala las
que vienen de APT, paquetes firmados por Debian cuyo nombre e instalación no
deberían cambiar en años, y las [aplicaciones de Flathub](#flathub-apps). Las que
dependen de otros releases de terceros quedan documentadas aquí con su comando,
porque el formato de esas descargas puede cambiar; se instalan a mano y se verifica
cada una.

Verificado en Debian 13 (KDE Plasma, amd64).

## Installation Order

| # | Herramienta | Origen | Instalación |
|---|---|---|---|
| 1 | Git, curl, GnuPG, xz, unzip | APT | [`install-apps.sh`](#apt-packages) |
| 2 | Zsh, Starship, ShellCheck, btop | APT | [`install-apps.sh`](#apt-packages) |
| 3 | Kitty 0.41 (respaldo y terminfo) | APT | [`install-apps.sh`](#apt-packages) |
| 4 | Fuzzel (lanzador de aplicaciones), Flameshot (capturas) | APT | [`install-apps.sh`](#apt-packages) |
| 5 | Quickshell (barra superior de Plasma) | APT, `trixie-backports` | [`install-apps.sh`](#apt-packages) |
| 6 | Paquetes para compilar Rounded Corners | APT | [`install-apps.sh`](#apt-packages) |
| 7 | PHP, sus extensiones y Composer | APT | [`install-apps.sh`](#apt-packages) |
| 8 | Flatpak y su integración con Discover | APT | [`install-apps.sh`](#apt-packages) |
| 9 | MarkText (editor de Markdown), Obsidian (bóveda de notas), VS Code (editor de código) | Flathub, para el usuario | [`install-apps.sh`](#flathub-apps) |
| 10 | GitHub CLI | release oficial en `~/.local` | [GitHub CLI](#github-cli) |
| 11 | Kitty ≥ 0.49 | release oficial en `~/.local` | [Kitty](#kitty) |
| 12 | MesloLGM Nerd Font Mono | release oficial en `~/.local` | [Font](#font) |
| 13 | Krohnkite (mosaico de ventanas de Plasma) | release oficial en `~/.local` | [Krohnkite](#krohnkite) |
| 14 | Gruvbox Plus (íconos) | release oficial en `~/.local` | [Gruvbox Plus](#gruvbox-plus) |
| 15 | Rounded Corners (efecto de KWin) | código fuente, compilado como `.deb` | [Rounded Corners](#rounded-corners) |
| 16 | Apple Cursor (cursor de macOS) | release oficial en `~/.icons` | [Apple Cursor](#apple-cursor) |
| 17 | Dropbox | release oficial en `~/.dropbox-dist` | [Dropbox](#dropbox) |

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
`sudo`. Después instala las [aplicaciones de Flathub](#flathub-apps) que falten.

Quickshell es la excepción: Debian 13 solo lo ofrece en `trixie-backports`, que un
sistema nuevo no trae habilitado. Si falta, `--execute` agrega esa fuente oficial
en `/etc/apt/sources.list.d/`. No actualiza otros paquetes: APT solo toma de ahí lo
que no existe en otra fuente o se pide de forma explícita. El paquete exige la
versión exacta de Qt con la que se compiló, así que APT avisa del conflicto en lugar
de dejar la barra rota tras un cambio de Qt.

La lista también trae lo necesario para compilar
[Rounded Corners](#rounded-corners): CMake, g++, `kwin-dev` y las cabeceras de Qt y KDE
Frameworks. Se quedan instalados porque el efecto se vuelve a compilar con cada versión
nueva de KWin.

El script también comprueba las [instalaciones manuales](#manual-installs): las
informa como presentes o le indica la sección que hay que seguir, pero nunca las
instala ni falla por ellas.

## Flathub Apps

`install-apps.sh --execute` también agrega [Flathub](https://flathub.org) e instala desde
ahí las aplicaciones de su lista `flatpaks`, para el usuario y sin `sudo`. Flatpak
comprueba la firma de Flathub en cada descarga. Si Flathub no responde o retira una
aplicación, el script lo avisa y termina bien. A mano:

```bash
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub com.github.marktext.marktext md.obsidian.Obsidian com.visualstudio.code
flatpak list --app
```

Se actualizan desde la [barra superior](../wayland/quickshell/README.md#layout) o desde
Discover, junto con el resto del sistema, o con `flatpak update`. Si Flatpak se acaba de
instalar, las aplicaciones aparecen en los menús después de cerrar la sesión y volver a
entrar.

### MarkText

[Editor de Markdown](https://github.com/marktext/marktext) con licencia MIT, para abrir
un archivo suelto: se escribe sobre el texto con formato, y `Ctrl+E` cambia al código y
vuelve. Instalado en la versión 0.24.0. Ocupa unos 480 MB, sin contar los componentes que
comparte con otras aplicaciones de Flatpak.

Flathub no lo marca como verificado por sus autores, pero su
[manifiesto](https://github.com/flathub/com.github.marktext.marktext) descarga el
binario del release oficial y comprueba su SHA-256; el de 0.24.0 coincide con el que
publica GitHub. MarkText solo ve la carpeta personal y `/tmp`. Un `.md` de otro disco se
abre igual desde Dolphin, que le pasa solo ese archivo, pero sin las imágenes que tenga al
lado. Para que vea la carpeta completa:

```bash
flatpak override --user --filesystem=/ruta/del/disco com.github.marktext.marktext
```

Para que Plasma abra con él los `.md`, ver
[Default Markdown Editor](../kde/README.md#default-markdown-editor). Para quitarlo con
sus datos: `flatpak uninstall --user --delete-data com.github.marktext.marktext`.

### Obsidian

[Notas en Markdown](https://obsidian.md) organizadas en una bóveda; para un archivo suelto
se usa [MarkText](#marktext). Es gratuito, pero no es software libre. Flathub lo marca como
verificado por `obsidian.md`. Instalado en la versión 1.15.1; ocupa unos 670 MB. Ve la
carpeta personal y los discos montados en `/media`, `/mnt` y `/run/media`.

Las notas no están en este repositorio: después de instalarlo se abre la carpeta de la
bóveda con *Open folder as vault*. [`setup-dock.sh`](../kde/setup-dock.sh) lo ancla al dock.

### VS Code

[Editor de código](https://code.visualstudio.com) de Microsoft, gratuito, pero con licencia
propietaria. Instalado en la versión 1.151.1. Ocupa unos 980 MB, más
1,8 GB del entorno de desarrollo de Flatpak. Se prefiere el paquete de Flathub al `.deb` de
Microsoft porque ese paquete agrega un repositorio de terceros a APT, y el `.tar.gz` oficial
no se actualiza solo.
Flathub no lo marca como verificado por Microsoft, pero su
[manifiesto](https://github.com/flathub/com.visualstudio.code) descarga el `.deb` oficial
y comprueba su SHA-256.

El perfil `debian-kde` enlaza su [configuración](vscode/settings.json) en
`~/.var/app/com.visualstudio.code/config/Code/User/settings.json`: la fuente del terminal y
el zsh del sistema. VS Code escribe en ese mismo archivo lo que se cambia desde *Settings*,
así que esos cambios aparecen en `git status`.

Ve la carpeta personal y los discos montados, pero no `/tmp`, y corre aislado del sistema:

- El terminal integrado abre el zsh del sistema con `host-spawn`, así que tiene las mismas
  herramientas que Kitty.
- Las extensiones no ven los programas de `/usr/bin` del sistema, sino los del paquete, que
  trae Git, Python y GCC. Para otro lenguaje se agrega su extensión de Flathub, como
  explica su [guía](https://github.com/flathub/com.visualstudio.code#support-for-language-extension).
- PHP y Composer sí son los del sistema, porque Flathub no tiene una extensión de PHP para
  este entorno. El perfil enlaza [`host-command`](vscode/host-command) con esos dos nombres
  en una carpeta que VS Code agrega a su `PATH`, así que el editor marca los errores de
  sintaxis sin más ajustes. Una extensión que le pase a PHP un archivo de `/tmp` falla: el
  sistema no ve el `/tmp` del paquete.
- No hay un comando `code`: desde un terminal se abre una carpeta con
  `flatpak run com.visualstudio.code .`.

No cambia con qué programa se abren los archivos: solo se asocia con los `.code-workspace`.
Para quitarlo con sus datos:
`flatpak uninstall --user --delete-data com.visualstudio.code`.

## Manual Installs

Cada una se instala sin `sudo` en `~/.local` y no se actualiza sola: para
actualizar se repiten los mismos pasos. `~/.local/bin` tiene que estar en el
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
sed -i "s|Exec=kitty|Exec=$HOME/.local/opt/kitty/bin/kitty|g" ~/.local/share/applications/kitty.desktop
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

### Krohnkite

Script de KWin que acomoda las ventanas en mosaico. El proyecto no publica checksums: el
de abajo se calculó sobre la versión 0.9.11.1, después de revisar que el paquete no usa la
red y que solo ejecuta un script local que copia sus íconos. Para otra versión hay que
repetir esa revisión y cambiar ambos valores:

```bash
V=0.9.11.1
cd "$(mktemp -d)"
curl -sSLO https://codeberg.org/anametologin/Krohnkite/releases/download/$V/krohnkite.kwinscript
echo '161930160cd071f79f2825af647092fcddfe1845dea85e66588e2a5946fa64f3  krohnkite.kwinscript' | sha256sum -c -
```

Solo si `sha256sum` responde `OK`, se instala; para actualizar se usa `--upgrade` en lugar
de `--install`:

```bash
kpackagetool6 --type KWin/Script --install krohnkite.kwinscript
```

### Gruvbox Plus

[Íconos](https://github.com/SylEleuth/gruvbox-plus-icon-pack) con licencia GPL-3.0, desde
el release oficial y verificando el checksum que publica GitHub:

```bash
V=6.7.0
cd "$(mktemp -d)"
curl -sSLO https://github.com/SylEleuth/gruvbox-plus-icon-pack/releases/download/v$V/gruvbox-plus-icon-pack-$V.zip
echo "107ae9cadc473f81aaea88e06a24bcb8cacd41af3bb75d81d0d5e19f0babd7d9  gruvbox-plus-icon-pack-$V.zip" | sha256sum -c -
```

Solo si `sha256sum` responde `OK`, se instala la variante oscura, que es la base de la
[versión de colores vivos](../kde/README.md#icons):

```bash
unzip -q gruvbox-plus-icon-pack-$V.zip 'Gruvbox-Plus-Dark/*'
mkdir -p ~/.local/share/icons
rm -rf ~/.local/share/icons/Gruvbox-Plus-Dark
cp -a Gruvbox-Plus-Dark ~/.local/share/icons/
```

### Apple Cursor

[Cursor de macOS](https://github.com/ful1e5/apple_cursor) con licencia GPL-3.0, en su
variante negra con borde blanco. El proyecto no publica checksums: el de abajo se calculó
sobre la versión 2.0.1, después de revisar que el paquete solo trae imágenes de cursor y
enlaces entre ellas, sin rutas que salgan de su carpeta:

```bash
V=2.0.1
cd "$(mktemp -d)"
curl -sSLO https://github.com/ful1e5/apple_cursor/releases/download/v$V/macOS.tar.xz
echo '9c6e5e13b068ce51a9e90a9abd6ce232ec7d25d4ceb05aa8ac76efbb99c76762  macOS.tar.xz' | sha256sum -c -
```

Solo si `sha256sum` responde `OK`, se instala. Va en `~/.icons` y no en
`~/.local/share/icons`, porque la biblioteca de cursores de Debian solo busca en la
primera; en la segunda, Plasma no lo encuentra:

```bash
tar -xf macOS.tar.xz ./macOS
mkdir -p ~/.icons
rm -rf ~/.icons/macOS
cp -a macOS ~/.icons/
```

### Dropbox

Cliente oficial en su versión sin paquete, que vive en `~/.dropbox-dist`. Se prefiere al
`.deb` de Dropbox porque ese paquete agrega un repositorio de terceros a APT y una
extensión de Nautilus que Plasma no usa. Dropbox firma la descarga con la clave
`1C61 A265 6FB5 7B7E 4DE0 F4C1 FC91 8B33 5044 912E`; la verificación usa un keyring
temporal:

```bash
cd "$(mktemp -d)"
curl -sSL -o dropbox.tar.gz 'https://www.dropbox.com/download?plat=lnx.x86_64'
curl -sSL -o dropbox.tar.gz.asc 'https://www.dropbox.com/download?plat=lnx.x86_64&signature=1'
curl -sSL -o dropbox.asc https://linux.dropbox.com/fedora/rpm-public-key.asc
export GNUPGHOME="$(mktemp -d)"
gpg --import dropbox.asc
gpg --verify dropbox.tar.gz.asc dropbox.tar.gz
```

Solo si `gpg` informa `Good signature` con esa huella, se instala y se inicia:

```bash
tar -xzf dropbox.tar.gz -C ~
~/.dropbox-dist/dropboxd &
```

La primera vez abre el navegador para vincular la cuenta y crea `~/Dropbox`. El plan
gratuito admite tres dispositivos: si ya están ocupados, la vinculación se queda en
*Starting...* hasta desvincular uno en la web. En Linux todos los archivos sincronizados
quedan en el disco; no hay archivos solo en línea.

Dropbox se actualiza solo dentro de `~/.dropbox-dist`. El perfil `debian-kde` enlaza
[`dropboxd.desktop`](dropboxd.desktop) en `~/.config/autostart` para iniciarlo con la
sesión; su ícono aparece en la bandeja de la barra superior y muestra el estado de la
sincronización. Si no aparece, `systemctl --user status app-dropboxd@autostart.service`
muestra por qué no arrancó. [`setup-places.sh`](../kde/setup-places.sh) agrega la
carpeta a *Places*. Para quitarlo: cerrar Dropbox desde su ícono y borrar
`~/.dropbox-dist` y `~/.dropbox`; la carpeta `~/Dropbox` queda con los archivos.

### Rounded Corners

[Efecto de KWin](https://github.com/matinlotfali/KDE-Rounded-Corners) con licencia
GPL-3.0 que redondea las esquinas de las ventanas y dibuja un borde alrededor; su
configuración está en [Window Corners](../kde/README.md#window-corners). No está en los
repositorios de Debian, y el `.deb` que publica el proyecto es una compilación nocturna
sin versión fija. [`build-rounded-corners.sh`](build-rounded-corners.sh) lo compila desde
un commit fijo, comprobado después de clonar, y arma un paquete propio que se instala con
APT y `sudo`, a diferencia de las demás instalaciones manuales:

```bash
os/linux/debian/build-rounded-corners.sh
os/linux/debian/build-rounded-corners.sh --execute
```

Un efecto solo carga en la versión de KWin para la que se compiló, así que el paquete
exige exactamente la instalada. Cuando Debian publica una versión nueva de KWin,
`apt upgrade` la retiene en lugar de dejar el efecto desparejado. Para actualizar:

```bash
sudo apt full-upgrade   # actualiza KWin y quita el efecto
os/linux/debian/build-rounded-corners.sh --execute
```

Mientras tanto las ventanas solo pierden las esquinas y el borde. El script no repite
la compilación si el paquete ya está instalado. Para otra versión del efecto hay que
revisar los cambios del proyecto y cambiar `version` y `commit` juntos. Para quitarlo:
`sudo apt remove kwin-effect-roundcorners`.

## Configuration

Con las herramientas instaladas, desde la raíz del clon:

1. Identidad de Git: [Bootstrap](../../../shared/git/README.md#bootstrap-de-git-en-una-maquina-nueva).
2. Login de GitHub: [GitHub CLI login](../../../shared/git/README.md#github-cli-login).
3. Enlaces del perfil: `scripts/link --dry-run debian-kde` y después
   `scripts/link debian-kde`.
4. Zsh como shell de login: [Login Shell](README.md#login-shell).
5. Kitty como terminal de Plasma: [Default Terminal](../kde/README.md#default-terminal).
6. MarkText para los archivos `.md`:
   [Default Markdown Editor](../kde/README.md#default-markdown-editor).
7. Mosaico de ventanas: `os/linux/kde/setup-tiling.sh --execute`; ver
   [Tiling](../kde/README.md#tiling).
8. Atajos de Plasma, después del mosaico: `os/linux/kde/apply-shortcuts.sh --execute`;
   ver [Debian Shortcuts](shortcuts.md).
9. Barra superior de Plasma: `os/linux/kde/setup-bar.sh --execute`; ver
   [Quickshell Bar](../wayland/quickshell/README.md#install).
10. Dock en lugar del panel inferior: `os/linux/kde/setup-dock.sh --execute`; ver
    [Dock](../kde/README.md#dock).
11. Íconos: `os/linux/kde/setup-icons.sh --execute`; ver [Icons](../kde/README.md#icons).
12. Colores, estilo del dock, barra de título y cursor:
    `os/linux/kde/setup-theme.sh --execute`; después, en Helium, *Use GTK*. Ver
    [Theme](../kde/README.md#theme).
13. Esquinas redondeadas y borde de la ventana activa:
    `os/linux/kde/setup-corners.sh --execute`; ver
    [Window Corners](../kde/README.md#window-corners).
14. Carpetas sincronizadas en *Places*, después de vincular [Dropbox](#dropbox):
    `os/linux/kde/setup-places.sh --execute`; ver [Places](../kde/README.md#places).
15. Capturas en la carpeta de Dropbox: `os/linux/kde/setup-flameshot.sh --execute`; ver
    [Screenshots](../kde/README.md#screenshots).

## Adding a Tool

Cada herramienta nueva se agrega a la tabla de este archivo, en el lugar que le
corresponde en el orden de instalación, y también a `install-apps.sh`:

- Si viene de APT y su paquete es estable, se agrega a la lista `packages`.
- Si es una aplicación gráfica de Flathub, su ID se agrega a la lista `flatpaks` y su
  procedencia queda en [Flathub Apps](#flathub-apps).
- Si no, su comando queda en [Manual Installs](#manual-installs) y el script
  solo la comprueba con `report_manual`, para que un cambio de terceros no lo
  rompa.

Su configuración se versiona en el repo y se enlaza con un perfil de Debian,
sin cambiar los archivos de otros sistemas.
