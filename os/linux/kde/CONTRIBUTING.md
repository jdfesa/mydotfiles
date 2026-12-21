# Contributing on KDE Plasma

Reglas para cambiar la configuración de Plasma y KWin. Se suman a las de
[`CONTRIBUTING.md`](../../../CONTRIBUTING.md) y a la guía del sistema, hoy la de
[Debian](../debian/CONTRIBUTING.md), la única distribución donde Plasma está validado.
Qué hace cada parte y cómo se usa está en el [README](README.md).

## Scope

Plasma 6 sobre Wayland, validado en Plasma 6.3 con KWin 6.3.6. Antes de incorporar un
ajuste, comprueba en la máquina la versión de Plasma, los atajos en uso y qué archivos
reescribe el escritorio. Se versionan solo preferencias reproducibles: nunca
`~/.config` en bloque ni el estado de la sesión.

## Where a Setting Goes

Plasma reescribe sus archivos de configuración (`kdeglobals`, `kwinrc`,
`kcminputrc`, `kglobalshortcutsrc`, `user-places.xbel` y otros), así que esos archivos no
se enlazan. Cada ajuste va en uno de estos lugares:

| Tipo | Dónde | Ejemplos |
|---|---|---|
| Recurso propio, que Plasma solo lee | carpeta del módulo, enlazada por `debian-kde` | tema de colores, estilo de Plasma, barra de título, scripts de KWin |
| Valor dentro de un archivo de Plasma | lista de valores de un `setup-*.sh` | mosaico, esquinas, cursor, dock |
| Atajo de teclado | [`apply-shortcuts.sh`](apply-shortcuts.sh) | atajos globales |

KWin no sigue una carpeta enlazada para sus scripts: se enlazan sus archivos uno por uno,
como [`occupied-desktops`](README.md#virtual-desktops). Un ajuste hecho solo desde
*System Settings* no cuenta como hecho hasta que su valor está en el repo.

## Setup Scripts

Los scripts `setup-*.sh` de este módulo siguen el mismo formato:

- Sin argumentos muestran cada valor como `set` o `pending` y terminan con
  `PLAN_ONLY: nothing changed.`; con `--execute` aplican los pendientes.
- Escriben con `kwriteconfig6` o con la herramienta de Plasma que corresponda
  (`plasma-apply-colorscheme`, `plasma-apply-cursortheme`, D-Bus) y después piden a
  KWin o a Plasma que recarguen.
- Son repetibles: una segunda ejecución no cambia nada.
- Si dependen de algo que se instala aparte, se detienen con un error que indica la
  sección de la instalación.

Un script nuevo se agrega a la lista de pasos de
[Configuration](../debian/debian-apps.md#configuration), en el orden en que se aplica.

## Keyboard Shortcuts

Los atajos globales de Plasma, y los que Plasma ya usa, se liberan o asignan con
[`apply-shortcuts.sh`](apply-shortcuts.sh); no se cambian solo desde *System Settings*.
Cada atajo que se agrega o cambia se registra en
[Debian Shortcuts](../debian/shortcuts.md) en el mismo cambio, como indica
[Adding a Shortcut](../debian/shortcuts.md#adding-a-shortcut).

## Testing Without Touching the Session

No reinicies `plasmashell` ni KWin en la sesión en uso para probar un cambio. Para un
efecto, un script o un ajuste de KWin, usa una instancia anidada con su propio bus de
D-Bus y una copia de la configuración:

```bash
test=$(mktemp -d)
mkdir -p "$test/config"
cp ~/.config/kwinrc ~/.config/kdeglobals "$test/config/"
# Cambia la copia con XDG_CONFIG_HOME="$test/config" kwriteconfig6 ...
TEST=$test systemd-run --user --scope --unit=kwin-test -- dbus-run-session -- bash -c '
  XDG_CONFIG_HOME=$TEST/config kwin_wayland --socket wayland-test \
    --width 1400 --height 850 --no-lockscreen --no-global-shortcuts --no-kactivities &
  kwin=$!
  sleep 5
  export WAYLAND_DISPLAY=wayland-test QT_QPA_PLATFORM=wayland
  dolphin &
  sleep 5
  spectacle -b -n -f -o "$TEST/shot.png"
  kill "$kwin"'
systemctl --user stop kwin-test.scope 2>/dev/null
```

KWin se abre como una ventana dentro de la sesión, con las aplicaciones que se lancen en
ese socket, y la captura queda en `$test/shot.png`. Si falla, la sesión en uso no se
entera. Solo después se aplica en la sesión real, con el script del repo.

Los servicios que el bus de prueba arranca solos, como `ksystemstats`, siguen vivos
después de `dbus-run-session`; el último comando detiene el scope y cierra lo que quedó.
Sin ese paso, cada prueba deja una copia de `ksystemstats` pidiéndole estadísticas a
NetworkManager: con varias lo saturan, y el Wi-Fi deja de conectarse con
*supplicant failed*. `pgrep -a ksystemstats` debe mostrar una sola copia.

## Reloading

- `gdbus call --session --dest org.kde.KWin --object-path /KWin --method
  org.kde.KWin.reconfigure` aplica los cambios de `kwinrc`.
- Un efecto que se activa después de que KWin arrancó no carga con `reconfigure`: hace
  falta `org.kde.kwin.Effects.loadEffect`, como en
  [`setup-corners.sh`](setup-corners.sh).
- Un SVG del estilo de Plasma queda en caché: después de editarlo se aumenta `Version`
  en su `metadata.json`; ver [Theme](README.md#theme).
