# Kitty on macOS

Este directorio contiene el entrypoint macOS. Conserva `Command+Option` como
`kitty_mod`, configura la tecla Option derecha como Alt y mantiene los bindings
basados en Command fuera de la configuracion Linux.

La base portable sigue en `shared/kitty/common.conf`; el perfil `macos-main`
enlaza este archivo como `~/.config/kitty/kitty.conf`.

## Sessions and Tab Titles

Kitty abre un shell normal y muestra en la pestaña el último componente del
directorio que ve el emulador. La integración de Zsh notifica los cambios de
título para que Kitty refresque la pestaña al volver al prompt tras un `cd`.
Si el shell ya estaba abierto, abre una pestaña nueva para cargar esta
integración. Dentro de tmux, el título de Kitty no sigue cada panel.

Kitty no inicia su sesión `home` ni usa los atajos heredados de sesiones
(`Ctrl+b` y `Ctrl+Shift+s`). Linux utiliza el mismo flujo sin sesión `home`;
no hay lanzadores de proyectos predefinidos. La paleta, la transparencia y
el estilo de la barra se configuran por separado del flujo de sesiones.

tmux gestiona las sesiones, ventanas y paneles; se inicia o adjunta desde el
shell. Si ya existe una sesión, `tmux a` permite volver a ella. Los cambios de
atajos y títulos se pueden recargar; para comprobar el arranque sin sesión
hay que cerrar y volver a abrir Kitty cuando no haya trabajo pendiente.

## Appearance

`appearance.conf` se carga después de la base compartida. Lo usan macOS y el
[entrypoint de Debian](../../linux/debian/kitty/README.md), así que un cambio
aquí también se aplica en Debian:

- Paleta de fondo casi negro, texto blanco, acentos cian/violeta y cursor magenta
  en `active-theme.conf`.
- Opacidad de fondo `0.75`, opacidad dinámica y desenfoque desactivado.
- Decoraciones ocultas con `hide_window_decorations yes`.
- Estela `cursor-trail-blaze` magenta con borde violeta, definida en
  `shaders/cursor-trail-blaze.pipeline`. Reutiliza la estela nativa ya habilitada
  en la base (`cursor_trail 1`, decaimiento `0.01 0.5`, umbral `0`).
- Barra superior powerline nativa, conservando los títulos por directorio.

La fuente, el tamaño, el padding, los atajos, tmux, el shell y las sesiones no
cambian. No se cargan renderizadores de pestañas, watchers, indicadores de
agentes ni scripts externos. El entrypoint Linux genérico, que usa Arch,
conserva su tema y sus opciones actuales; la paleta compartida no se modifica.

## Requirements

Los [shaders personalizados](https://sw.kovidgoyal.net/kitty/custom-shaders/)
requieren **Kitty 0.49 o posterior**. Se utiliza el shader incluido en la app;
no hay que instalar shaders de terceros. La ruta absoluta del pipeline evita
agregar enlaces al perfil. El entrypoint ya enlazado incorpora los archivos
nuevos directamente desde el clon.

Para actualizar una instalación oficial de macOS, consultar el
[instalador oficial](https://sw.kovidgoyal.net/kitty/binary/). Actualizar los
archivos de la app no actualiza un proceso que ya está abierto: abrir una
instancia nueva de Kitty para probar el motor nuevo sin cerrar sesiones.

## Verification

```bash
rtk kitty --version
rtk proxy python3 scripts/test-linux-terminal KittyTests
rtk proxy sh -c 'HOME=$(mktemp -d) scripts/link macos-main'
```

La prueba de `KittyTests` analiza ambos entrypoints sin abrir ventanas ni
modificar sesiones; comprueba el aislamiento de la apariencia y conserva
las garantías de títulos y atajos. Para diagnosticar los enlaces reales,
usar `rtk proxy scripts/doctor macos-main`.

Recargar con `Ctrl+Cmd+,` aplica las opciones recargables en la versión que
ya esté ejecutándose. La opacidad dinámica debe estar habilitada desde el
arranque para cambiar la transparencia en caliente; las decoraciones requieren
una ventana nueva y no se deben validar cerrando trabajo activo. Para una
prueba independiente del proceso anterior:

```bash
rtk proxy /Applications/kitty.app/Contents/MacOS/kitty --detach \
  --config "$HOME/mydotfiles/os/macos/kitty/kitty.conf" \
  --override 'listen_on=none' --override 'startup_session=none'
```

Comprobar la estela al mover el cursor varios caracteres en una aplicación
TUI, el fondo transparente y los colores de pestañas. La validación del parser
no demuestra por sí sola la compilación del shader ni la aceptación visual.

## Cursor Trail Triggers

Blaze se activa automáticamente al mover el cursor de texto; no sigue al
puntero del mouse ni tiene un atajo de activación. Las flechas o las teclas
de navegación de cada aplicación solo provocan el movimiento que dispara la
estela. `cursor_trail 1` exige que la posición anterior haya durado más de
1 ms; `cursor_trail_start_threshold 0` no añade distancia mínima. El
desvanecimiento se controla con `cursor_trail_decay 0.01 0.5` (segundos).

El pipeline escucha `cursor-trail-move` para iniciar y `cursor-trail-stop`
para detener la animación. Se selecciona `cursor-trail-blaze`, no
`cursor-trail-lightning`; son shaders diferentes. `Ctrl+Cmd+,` recarga la
configuración, no activa el efecto de manera momentánea.
