# Debian Shortcuts

Registro de los atajos de teclado en Debian con KDE Plasma: qué atajos define
cada aplicación, dónde se configuran y qué atajos globales de Plasma se
liberaron o asignaron. `Super` es la tecla Gui del teclado; Plasma la llama `Meta`. Las
flechas están en una capa del teclado, por eso la navegación usa `hjkl` y el
modificador indica el alcance.

| Aplicación | Dónde se define | Cómo se aplica |
|---|---|---|
| Kitty | [`kitty/kitty.conf`](kitty/kitty.conf) y las capas que incluye | enlace del perfil; `Ctrl+Super+,` recarga |
| Plasma | [`apply-shortcuts.sh`](../kde/apply-shortcuts.sh) | D-Bus, igual que System Settings |
| Krohnkite | atajos por defecto y los que asigna [`apply-shortcuts.sh`](../kde/apply-shortcuts.sh) | al [activar el mosaico](../kde/README.md#tiling) |
| Fuzzel | atajos por defecto; config en [`fuzzel.ini`](../wayland/fuzzel/fuzzel.ini) | enlace del perfil |

## Navigation Scheme

| Modificador + `hjkl` | Alcance |
|---|---|
| `Ctrl` | splits de Neovim, tmux y Kitty |
| `Super+Alt` | pestañas (`H`/`L`) y scroll (`J`/`K`) de Kitty |
| `Super` / `Super+Shift` / `Super+Ctrl` | enfocar / mover / redimensionar [ventanas en mosaico](#window-tiling) |

## Kitty

La prueba `KittyTests` de [`scripts/test-linux-terminal`](../../../scripts/test-linux-terminal)
comprueba los atajos de pestañas y scroll. Al cerrar una ventana que tiene más
de una pestaña o split, Kitty pide confirmación (`confirm_os_window_close 2`).

| Atajo | Acción |
|---|---|
| `Super+T` | nueva pestaña en el directorio actual |
| `Super+W` | cerrar la pestaña; con la última se cierra la ventana, como `Cmd+W` en macOS |
| `Super+Alt+H` / `Super+Alt+L` | pestaña anterior / siguiente |
| `Ctrl+Shift+Tab` / `Ctrl+Tab` | pestaña anterior / siguiente |
| `Super+Alt+,` / `Super+Alt+.` | mover la pestaña a la izquierda / derecha |
| `Super+Alt+T` | renombrar la pestaña |
| `Super+Alt+J` / `Super+Alt+K` | scroll abajo / arriba |
| `Super+Alt+Z` | abrir el scrollback en Neovim |
| `Super+Alt+Enter` | nueva ventana (split); `Super+Enter` lo usa Plasma para abrir Kitty |
| `Super+Alt+W` | cerrar la ventana (split) |
| `Ctrl+H/J/K/L` | moverse entre splits, o enviar la tecla a Neovim o tmux |
| `Ctrl+Shift+H` / `Ctrl+Shift+L` | ventana anterior / siguiente |
| `Super+Alt+X` | intercambiar ventanas (splits). En Debian reemplaza a `Ctrl+Super+H`, que usa el mosaico |
| `Ctrl+Super+Alt+H/J/K/L` | redimensionar el split |
| `Ctrl+Super+Alt+U` / `I` / `O` | layout tall / fat / stack |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | copiar / pegar |
| `Super+Alt+=` / `Super+Alt+-` | agrandar / achicar la fuente |
| `Ctrl+Super+,` | recargar la configuración |

## Plasma

Plasma captura sus atajos globales antes que la aplicación enfocada.
`apply-shortcuts.sh` primero libera los atajos de la primera tabla y después
asigna los de la segunda.

### Freed Shortcuts

| Atajo | Acción de Plasma | Lo usa |
|---|---|---|
| `Meta+T` | editor de mosaicos | Kitty: nueva pestaña |
| `Meta+W` | vista general | Kitty: cerrar pestaña. La vista en cuadrícula sigue en `Meta+G` |
| `Meta+Alt+K` | siguiente distribución de teclado | Kitty: scroll. Se usa una sola distribución |
| `Meta+Alt+L` | última distribución de teclado | Kitty: siguiente pestaña |
| `Meta+Alt+S` | lector de pantalla | Kitty: pegar la selección; evita activarlo por error |
| `Meta+Alt+P` | foco entre paneles | Kitty: prefijo de los *hints* |
| `Meta+Q` | selector de actividades | Plasma: cerrar la ventana |
| `Meta+T` | mosaico simple de Krohnkite | Kitty: nueva pestaña |
| `Meta+1` … `Meta+9` | abrir la aplicación anclada en esa posición del dock | Plasma: ir a un escritorio |
| `Meta+B` | siguiente modo de energía, con un cartel en el centro | Barra superior: lo mismo, con el cartel debajo de su ícono |
| `Meta+L` | bloquear la sesión, que pasa a `Meta+Ctrl+Q` | Krohnkite: enfocar a la derecha |
| `Meta+Shift+S` | abrir Spectacle, que sigue en `Print` | captura de pantalla con Flameshot |

### Assigned Shortcuts

| Atajo | Acción de Plasma |
|---|---|
| `Meta+Q`, además de `Alt+F4` | cerrar la ventana enfocada, en cualquier aplicación |
| `Meta+Return` | abrir Kitty, la terminal predeterminada |
| `Meta+Space` | abrir Fuzzel, el lanzador de aplicaciones |
| `Meta+B` | siguiente modo de energía (ahorro, equilibrado, rendimiento), que muestra la [barra superior](../wayland/quickshell/README.md#layout) |
| `Meta+Shift+S` | captura de pantalla con Flameshot: región, guardar o anotar; ver [Screenshots](../kde/README.md#screenshots) |
| `Meta+Ctrl+Q`, además de la tecla de bloqueo | bloquear la sesión, como `Ctrl+Cmd+Q` en macOS |

## Window Tiling

| Atajo | Acción de Krohnkite |
|---|---|
| `Meta+H/J/K/L` | enfocar la ventana de la izquierda, abajo, arriba o derecha |
| `Meta+Shift+H/J/K/L` | mover la ventana en esa dirección |
| `Meta+Ctrl+H` / `Meta+Ctrl+L` | achicar / agrandar el ancho |
| `Meta+Ctrl+K` / `Meta+Ctrl+J` | achicar / agrandar el alto |
| `Meta+F` / `Meta+Shift+F` | hacer flotar la ventana / todas, o devolverlas al mosaico |
| `Meta+M` | una ventana a la vez, a pantalla completa |
| `Meta+\` / `Meta+\|` | distribución siguiente / anterior |
| `Meta+Shift+Return` | pasar la ventana al lugar principal |
| `Meta+I` / `Meta+Shift+I` | más / menos ventanas en el lugar principal |
| `Meta+,` | enfocar la ventana anterior |

## Virtual Desktops

| Atajo | Acción |
|---|---|
| `Meta+1` … `Meta+9` | ir a ese escritorio, aunque esté vacío |
| `Meta+Shift+1` … `Meta+Shift+9` | llevar la ventana a ese escritorio y seguirla |
| `Meta+Tab` / `Meta+Shift+Tab` | escritorio siguiente / anterior, sin pasar por los vacíos |

KWin recibe `Meta+Shift+` y un dígito como el símbolo que esa tecla tiene en la
distribución de Estados Unidos (`Meta+!`, `Meta+@`…). Con otra distribución hay que
cambiar `symbols` en [`apply-shortcuts.sh`](../kde/apply-shortcuts.sh).

## Fuzzel

| Atajo | Acción |
|---|---|
| `Ctrl+N` / `Ctrl+P` | resultado siguiente / anterior |
| `Tab` | completar o pasar al siguiente resultado |
| `Enter` | abrir la aplicación |
| `Esc` | cerrar |

Escribir *Shutdown*, *Restart* o *Suspend* y `Enter` apaga, reinicia o suspende la máquina;
ver [Session Power](../kde/README.md#session-power).

### Kept Shortcuts

Atajos de Plasma que siguen activos:

| Atajo | Acción |
|---|---|
| `Alt+Space` / `Alt+F2` | KRunner |
| `Meta+G` | vista en cuadrícula de escritorios y ventanas |
| `Ctrl+F9` / `Ctrl+F10` | ventanas del escritorio actual / de todos |
| `Meta+D` | mostrar el escritorio |
| `Meta+Alt+flechas` | mover el foco a la ventana vecina |
| `Meta+flechas` | acomodar la ventana en un lado o en una esquina |
| `Meta+PgUp` / `Meta+PgDown` | maximizar / minimizar |
| `Meta+Ctrl+←` / `Meta+Ctrl+→` | escritorio virtual anterior / siguiente |
| `Meta+V` | historial del portapapeles |

## Adding a Shortcut

1. Elige la combinación según [Keyboard Shortcuts](../../../CONTRIBUTING.md#keyboard-shortcuts)
   y comprueba que no esté en las tablas de este archivo ni en
   System Settings → Keyboard → Shortcuts.
2. Defínelo en el archivo de la aplicación que aparece en la primera tabla. Si
   la aplicación todavía no figura, agrégala con su archivo y su forma de
   aplicarlo.
3. Si Plasma ya usa ese atajo, agrega la acción a la lista `cleared` de
   `apply-shortcuts.sh`. Si es un atajo global de Plasma, agrégalo a la lista
   `assigned` con los códigos de tecla que Plasma guarda: asígnalo una vez en
   System Settings y léelos con
   `gdbus call --session --dest org.kde.kglobalaccel --object-path /kglobalaccel --method org.kde.KGlobalAccel.shortcutKeys "['<componente>', '<acción>', '', '']"`.
   Después ejecuta el script con `--execute`.
4. Actualiza las tablas de este archivo en el mismo cambio.
