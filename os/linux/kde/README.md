# KDE Plasma

Este módulo queda reservado para ajustes de Plasma y KWin. El perfil
[`debian-kde`](../../../profiles/debian-kde.links) apunta a una sesión
Wayland e incluye la [base de Debian](../debian/README.md) y
[Kitty](../debian/kitty/README.md).

Antes de incorporar ajustes, comprueba en Plasma la versión, los atajos y
qué archivos reescribe el escritorio. Selecciona solo preferencias
reproducibles; no enlaces `~/.config` en bloque ni guardes el estado de la
sesión. Conserva los paneles, notificaciones y bloqueo de Plasma al probar Sway. Las
reglas para cambiar este módulo están en [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Top Bar

La barra superior es una configuración de
[Quickshell](../wayland/quickshell/README.md), no un panel de Plasma. El perfil
la inicia con la sesión mediante [`quickshell-bar.desktop`](quickshell-bar.desktop).
[`setup-bar.sh`](setup-bar.sh) la deja lista en un sistema nuevo:

```bash
os/linux/kde/setup-bar.sh
os/linux/kde/setup-bar.sh --execute
```

## Dock

[`setup-dock.sh`](setup-dock.sh) convierte el panel inferior de Plasma en un dock: un botón
con todas las aplicaciones, las ancladas y las abiertas, el portapapeles y la papelera,
centrado y oculto hasta que el puntero llega al borde inferior de la pantalla.

```bash
os/linux/kde/setup-dock.sh
os/linux/kde/setup-dock.sh --execute
```

Las aplicaciones ancladas, y su orden, están en la lista `pinned` del script: Dolphin,
Helium, Kitty, Obsidian, System Monitor, System Settings y Discover. Las que no están
instaladas se omiten. Los widgets que el panel tenía de antes los reemplaza la
[barra superior](#top-bar). Se puede repetir sin efectos adversos y vuelve a aplicar la
lista, así que un cambio hecho con clic derecho → anclar o desanclar dura hasta la
próxima ejecución; para que quede, se edita la lista.

El primer botón muestra todas las aplicaciones a pantalla completa, con buscador, como el
Launchpad de macOS. Es el widget *Application Dashboard* de Plasma, con el ícono
[`app-grid`](icons/app-grid.svg) del [tema de íconos](#icons) y sin aplicaciones ni
documentos recientes. La papelera es el widget de Plasma: abre la carpeta y, con clic
derecho, la vacía.

Debajo de cada ícono, un punto indica que la aplicación está abierta, uno más tenue que
está minimizada y una marca violeta que es la activa; con varias ventanas hay un punto a
cada lado. Un fondo amarillo pide atención y uno verde muestra el progreso de una tarea.
Esa apariencia es del [tema](#theme). Plasma no agranda los íconos al pasar el puntero.

El portapapeles se queda porque Plasma solo guarda el historial, que se abre con
`Meta+V`, mientras exista ese widget. Con el panel se va el menú de aplicaciones: `Meta`
sola ya no abre nada y Fuzzel lo reemplaza con `Meta+Space`, para buscar con el teclado.

Para volver al panel original: quitar el dock desde su modo de edición y después, con
clic derecho en el escritorio, agregar el panel predeterminado.

## Tiling

[Krohnkite](https://codeberg.org/anametologin/Krohnkite) acomoda las ventanas en mosaico.
Se instala [a mano](../debian/debian-apps.md#krohnkite), y
[`setup-tiling.sh`](setup-tiling.sh) lo configura y lo activa, junto con los
[escritorios virtuales](#virtual-desktops):

```bash
os/linux/kde/setup-tiling.sh
os/linux/kde/setup-tiling.sh --execute
os/linux/kde/apply-shortcuts.sh --execute
```

Los [atajos](../debian/shortcuts.md#window-tiling) se aplican después, porque Krohnkite
los registra al cargar. Las ventanas se separan 8 píxeles; una sola ocupa toda la
pantalla. La barra superior se excluye: si no, Krohnkite la toma por una ventana y la
mueve.

Una ventana maximizada queda fuera del mosaico y tapa a las demás: `Meta+PgUp` la
maximiza o la devuelve. Los diálogos flotan siempre. Para apagar el mosaico sin
desinstalarlo, y volver a encenderlo con `setup-tiling.sh --execute`:

```bash
kwriteconfig6 --file kwinrc --group Plugins --key krohnkiteEnabled false
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure
```

## Virtual Desktops

`setup-tiling.sh` crea nueve escritorios, uno por dígito. Plasma los mantiene siempre
abiertos, pero la [barra superior](#top-bar) muestra solo los que tienen ventanas y el
actual. Cada uno conserva su propia distribución de mosaico.

[`occupied-desktops`](occupied-desktops/contents/code/main.js) es un script de KWin que
agrega lo que Plasma no tiene: llevar una ventana a otro escritorio y seguirla, y recorrer
solo los ocupados. El perfil enlaza sus dos archivos, porque KWin no sigue una carpeta
enlazada. Los [atajos](../debian/shortcuts.md#virtual-desktops) los asigna
`apply-shortcuts.sh`.

## Theme

[`setup-theme.sh`](setup-theme.sh) aplica los colores de la barra, Kitty y Fuzzel al resto
del sistema, y el tamaño de las fuentes. El perfil `debian-kde` enlaza sus cuatro partes:

- [`BlackViolet.colors`](theme/BlackViolet.colors): Breeze Dark con fondo casi negro y
  acento violeta. Plasma lo pasa también a las aplicaciones GTK.
- [`plasma/`](theme/plasma/): estilo de Plasma con el panel redondeado y translúcido y los
  indicadores del [dock](#dock). Lo demás lo toma del estilo predeterminado, con los
  colores del sistema.
- [`window/`](theme/window/): barra de título de las ventanas, como la de macOS: cerrar,
  minimizar y maximizar a la izquierda, en círculos rojo, amarillo y verde que muestran
  su símbolo al pasar el puntero y se vuelven grises en la ventana sin foco. Es un tema
  de Aurorae, el motor de KWin para decoraciones en SVG, sin bordes.
- [`gtk-window-buttons.css`](theme/gtk-window-buttons.css): los mismos botones en las
  aplicaciones GTK 3 que dibujan su propia barra, con el tamaño y la separación de
  `window/`: 20 px entre centros, como en macOS. El script lo importa en
  `~/.config/gtk-3.0/gtk.css`, que Plasma reescribe y por eso no se enlaza.

Además aplica el cursor de macOS, que se [instala aparte](../debian/debian-apps.md#apple-cursor).
Plasma lo pasa a las aplicaciones GTK; las que ya estaban abiertas lo toman al
reiniciarlas. Al agitar el mouse, el efecto *Shake Cursor* de KWin, activo por defecto,
lo agranda; el tema trae tamaños hasta 96 px, así que se ve nítido.

```bash
os/linux/kde/setup-theme.sh
os/linux/kde/setup-theme.sh --execute
```

Para volver a los colores originales:

```bash
plasma-apply-colorscheme BreezeDark
plasma-apply-desktoptheme breeze-dark
plasma-apply-cursortheme breeze_cursors
for key in library theme ButtonsOnLeft ButtonsOnRight BorderSizeAuto BorderSize; do
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key "$key" --delete
done
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure
```

KWin dibuja la barra de título de casi todas las aplicaciones de Qt, y Plasma pasa el orden
de los botones a GTK (`gtk-decoration-layout`), así que también quedan a la izquierda.
Las aplicaciones que dibujan sus propios botones los conservan: las de GTK 4, Firefox y
ChatGPT.

Helium también dibuja la suya, pero puede tomar los botones y los colores de este tema: en
*Settings* → *Appearance* se elige *Use GTK*. Los botones quedan en la fila de las
pestañas. La otra opción, *Use system title bar and borders*, usa la barra de KWin y ocupa
una fila más. *Use Classic* vuelve al aspecto original. Se elige a mano porque Helium lo
guarda en su perfil, junto con datos privados, y lo reescribe.

Los botones del tema miden 20×20 porque Plasma los exporta a GTK en un cuadrado: con otra
proporción, los círculos salen ovalados. Los exporta al iniciar la sesión; después de editar
sus SVG se puede repetir sin cerrarla, y Helium los toma al volver a abrirse:

```bash
for method in unloadModule loadModule; do
  gdbus call --session --dest org.kde.kded6 --object-path /kded --method "org.kde.kded6.$method" gtkconfig
done
```

Plasma copia los colores al aplicarlos y guarda los dibujos en una caché. Después de
editar `BlackViolet.colors` hay que aplicar otro esquema y volver a este; después de
editar un SVG, aumentar `Version` en `metadata.json` y reiniciar Plasma con
`systemctl --user restart plasma-plasmashell.service`.

La pantalla usa la escala de 100 %, la predeterminada de Plasma para un monitor de
2560×1440: cada punto de la interfaz es un píxel. Para leer cómodo crece el texto, no
toda la interfaz: el script sube las fuentes de Plasma al 115 % (11,5 pt; 9 pt la
más chica). Una escala fraccionaria como 115 % da medidas que no son enteras, y con
ellas fallan algunas aplicaciones. Kitty y la [barra](../wayland/quickshell/README.md)
no usan estas fuentes: tienen su tamaño en `kitty.conf` y en `Theme.qml`.

## Window Corners

[`setup-corners.sh`](setup-corners.sh) redondea las esquinas de las ventanas y marca la
activa con un borde, como [JankyBorders](../../macos/borders/bordersrc) en macOS. Usa el
efecto [Rounded Corners](../debian/debian-apps.md#rounded-corners), que se instala antes:

```bash
os/linux/kde/setup-corners.sh
os/linux/kde/setup-corners.sh --execute
```

| | Ventana activa | Las demás |
|---|---|---|
| Radio | 9 px, el de la [barra superior](#top-bar) | 9 px |
| Borde | 2 px, violeta `#987afb` al 78 % | 1 px, gris `#585b70` al 38 % |

Las ventanas en [mosaico](#tiling) también se redondean, porque el efecto las deja rectas
salvo que se le indique lo contrario. Las maximizadas y las de pantalla completa quedan
rectas y sin borde. Los valores están en la lista `settings` del script; también se
pueden probar desde *System Settings* → *Window Management* → *Desktop Effects* →
*Rounded Corners*, y después pasarlos a la lista.

Mientras está activo, el efecto apaga en `~/.config/breezerc` el contorno y las esquinas
de Breeze, para no dibujarlos dos veces, y los devuelve al apagarse. Con la
[barra de título](#theme) de Black Violet eso no cambia nada.

Para apagar el efecto sin desinstalarlo, y volver a encenderlo con
`setup-corners.sh --execute`:

```bash
kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_shapecornersEnabled false
gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure
```

## Places

[`setup-places.sh`](setup-places.sh) agrega a *Places*, debajo de *Videos*, las carpetas
que se sincronizan con la nube; por ahora, `~/Dropbox`. Aparecen en Dolphin y en los
diálogos de abrir y guardar de Plasma:

```bash
os/linux/kde/setup-places.sh
os/linux/kde/setup-places.sh --execute
```

Una carpeta que todavía no existe se deja para otra ejecución. Plasma guarda *Places* en
`~/.local/share/user-places.xbel` y lo reescribe, por eso no se enlaza: el script solo
agrega la entrada que falta, y lo demás queda como estaba. Dolphin la muestra al volver
a abrirse. Para quitarla: clic derecho sobre ella → *Remove*.

## Screenshots

`Super+Shift+S` abre [Flameshot](https://flameshot.org) por medio de
[`screenshot.desktop`](screenshot.desktop): se arrastra para elegir una región, o
`Ctrl+A` toma la pantalla entera. Con la región elegida:

| Tecla | Acción |
|---|---|
| `Ctrl+S` | guardar en `~/Dropbox/Screenshots`, sin diálogo |
| `Enter` o `Ctrl+C` | copiar al portapapeles |
| `Esc` | cancelar |

Antes de guardar se puede anotar con la barra que aparece junto a la región: flechas,
rectángulos, pixelado y texto. [`setup-flameshot.sh`](setup-flameshot.sh) fija la carpeta
y el nombre, `Screenshot 2026-12-18 at 03.56.48 PM.png`: empieza por la fecha y no
lleva `:`, así que se ordena igual y se abre sin problemas en Linux, macOS y Windows.

```bash
os/linux/kde/setup-flameshot.sh
os/linux/kde/setup-flameshot.sh --execute
```

Flameshot reescribe su `flameshot.ini` al cambiar el color o el tamaño de una herramienta,
por eso no se enlaza. Plasma trae `Super+Shift+S` asignado a Spectacle, la herramienta de
KDE; [`apply-shortcuts.sh`](apply-shortcuts.sh) le deja solo `Print`.

## Session Power

En [Fuzzel](../wayland/fuzzel/fuzzel.ini), que se abre con `Super+Space`, se escribe
*Shutdown*, *Restart* o *Suspend*, y `Enter` apaga, reinicia o suspende la máquina sin
otra confirmación. También aparecen escribiendo *Power off*, *Reboot* o *Sleep*. Son tres
entradas de aplicación, [`session-shutdown.desktop`](session-shutdown.desktop),
[`session-restart.desktop`](session-restart.desktop) y
[`session-suspend.desktop`](session-suspend.desktop), que el perfil `debian-kde` enlaza
en `~/.local/share/applications`; por eso también figuran en el menú de aplicaciones de
Plasma.

Apagar y reiniciar usan `org.kde.Shutdown`, el cierre de sesión de Plasma: las
aplicaciones se cierran en orden y la que tiene algo sin guardar puede preguntar antes.
Fuera de Plasma usan `systemctl`. Suspender es `systemctl suspend`.

Fuzzel pone primero lo que más se abrió desde él, y con la búsqueda vacía `Enter` abre
el primero. Para que *Shutdown* nunca quede ahí, [`fuzzel.desktop`](fuzzel.desktop)
borra el recuento de estas tres entradas en `~/.cache/fuzzel` antes de abrir Fuzzel.

## Icons

[`setup-icons.sh`](setup-icons.sh) genera `Gruvbox-Plus-Vivid` a partir de
[Gruvbox Plus](../debian/debian-apps.md#gruvbox-plus) y lo aplica en Plasma, que lo pasa
también a las aplicaciones GTK:

```bash
os/linux/kde/setup-icons.sh
os/linux/kde/setup-icons.sh --execute
```

Los dibujos son los originales. Solo cambian los colores, según
[`icons/vivid.sed`](icons/vivid.sed): el tema usa los 35 de la paleta Gruvbox, y cada uno
pasa a otro más vivo del mismo tono, con blancos y grises neutros en lugar del crema.
Además, las aplicaciones se ven a color en los menús, donde el original usa una versión
gris. Para probar otros colores se edita ese archivo, se repite el script y se cierra la
sesión. El repo guarda solo la paleta, no los íconos.

Cada tipo de carpeta tiene su color, definido en la lista `folders` del script:

| Carpeta | Color |
|---|---|
| Desktop, Documents, Dropbox | azul |
| Downloads | verde claro |
| Pictures | violeta |
| Music | rojo |
| Videos | naranja |
| Public | amarillo |
| Templates | lavanda |
| Code, Projects | verde |
| Git | naranja oscuro |
| GitHub | negro |
| Games | violeta oscuro |

Las demás, incluida Home, son celestes. En tamaños chicos, como *Places* en Dolphin, el
paquete usa siluetas blancas; el script les da un tono claro del mismo color. Plasma
reconoce por sí solo las carpetas estándar del usuario; a otra se le asigna el ícono en
Dolphin, desde *Properties*, que lo guarda en un archivo `.directory` dentro de ella. El
script lo hace con `~/github` si existe y todavía no tiene ese archivo.

El script agrega tres dibujos propios de [`icons/`](icons/): el botón de aplicaciones del
[dock](#dock), una cuadrícula de puntos de colores, y la papelera vacía y llena, con
relieve hecho de transparencias porque Plasma la pinta de un solo color.

[Fuzzel](../wayland/fuzzel/fuzzel.ini) usa el mismo tema. Una aplicación que no está en el
paquete conserva su propio ícono.

## Shortcuts

[`apply-shortcuts.sh`](apply-shortcuts.sh) libera y asigna los atajos globales
de Plasma del esquema de teclado de Debian. Usa la misma llamada D-Bus
que System Settings, así que el cambio se aplica en el momento y
Plasma lo guarda en `kglobalshortcutsrc`:

```bash
os/linux/kde/apply-shortcuts.sh
os/linux/kde/apply-shortcuts.sh --execute
```

Sin argumentos solo muestra qué atajos están en uso o pendientes. Es idempotente: si una
acción ya no existe en Plasma, lo informa sin fallar. La lista completa de
atajos está en [Debian Shortcuts](../debian/shortcuts.md).

## Default Terminal

La terminal predeterminada de Plasma (System Settings → Default
Applications → Terminal emulator) se guarda en `kdeglobals`. Para usar
[Kitty](../debian/kitty/README.md):

```bash
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication "$HOME/.local/bin/kitty"
kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
kreadconfig6 --file kdeglobals --group General --key TerminalService
```

No se enlaza `kdeglobals`: Plasma guarda ahí muchas otras preferencias y lo
reescribe. Dolphin y las demás aplicaciones de KDE que abren una terminal usan
este ajuste.

`Ctrl+Alt+T` sigue abriendo Konsole: el atajo pertenece a su lanzador
(`X-KDE-Shortcuts` en `org.kde.konsole.desktop`), no a la terminal
predeterminada. Para moverlo, en System Settings → Keyboard →
Shortcuts, quita `Ctrl+Alt+T` de Konsole y asígnalo a Kitty con «Add New →
Application».

## Default Markdown Editor

Los archivos `.md` se abren con [MarkText](../debian/debian-apps.md#marktext). Plasma guarda
la elección en `~/.config/mimeapps.list`, junto con las demás aplicaciones
predeterminadas, y lo reescribe; por eso no se enlaza:

```bash
xdg-mime default com.github.marktext.marktext.desktop text/markdown
xdg-mime query default text/markdown
```

El primer comando puede avisar `qtpaths: not found`; el cambio se aplica igual. Kate sigue
siendo el editor de los demás archivos de texto, y para abrir un `.md` con ella: clic
derecho → *Open With*. Para volver a Kate se repite el comando con `org.kde.kate.desktop`.
