# SketchyBar

Barra superior de macOS, escrita en Lua con [SbarLua](https://github.com/FelixKratz/SbarLua).
Toma el diseño de la
[SketchyBar de linkarzu](https://github.com/linkarzu/dotfiles-latest/tree/main/sketchybar)
y los clics y paneles de la [barra de Debian](../../linux/wayland/quickshell/README.md).
Ese repositorio no declara una licencia, así que se reproduce el aspecto con código
propio. La base en Lua viene de la
[configuración de Efterklang](https://github.com/Efterklang/sketchybar).

![Lado izquierdo de la barra](screenshots/preview_left.png)

![Lado derecho de la barra](screenshots/preview_right.png)

![Paneles de GPU, RAM, CPU, disco y calendario](screenshots/panels.png)

![Menús de red, Homebrew, sonido y temporizador, y panel del clima](screenshots/menus.png)

Los menús y el panel del clima de la última imagen tienen datos de ejemplo.

## Layout

[`items/init.lua`](items/init.lua) carga los bloques: los de la izquierda en orden y los de
la derecha desde el borde. Cada bloque tiene su carpeta y se apaga en `MODULES`, en
[`settings.lua`](settings.lua). `volume`, `network`, `dnd` y `brew` comparten una cápsula,
[`status`](items/status/status.lua), y se apagan juntos.

| Bloque | Muestra | Clic | Clic derecho | Rueda |
|---|---|---|---|---|
| [`logo`](items/logo/apple.lua) | la manzana | menú Apple | menú Apple | |
| [`spaces`](items/spaces/window_managers/aerospace.lua) | [workspaces de AeroSpace](#aerospace-integration) con sus aplicaciones, y el actual con borde violeta | va a ese workspace | | |
| [`front_app`](items/front_app/front_app.lua) | ícono de la aplicación activa y, desde dos, cuántas ventanas tiene | sus menús | sus menús | |
| [`microphone`](items/microphone/microphone.lua) | entrada y nivel, sobre la salida; en rojo, silenciado | silencia el micrófono | dispositivos de audio | nivel ±5 % |
| [`network_speed`](items/network_speed/network_speed.lua) | bajada y subida, en bits por segundo | | | |
| [`timer`](items/timer/timer.lua) | ciclos *Sit/Stand*, temporizadores y cronómetro | menú | menú | |
| [`log_warning`](items/log_warning/log_warning.lua) | [aviso de crecimiento de los logs](TROUBLESHOOTING.md#log-growth-warning), solo cuando ocurre | | | |
| [`meters`](items/meters/meters.lua) | disco, GPU, RAM y CPU | su panel | *Activity Monitor*; en el disco, *Disk Utility* | |
| [`volume`](items/volume/volume.lua) | volumen de la salida | control de nivel; doble clic, silencia | dispositivos de audio | volumen ±5 % |
| [`network`](items/network/network.lua) | cable, Wi-Fi, celular por USB, VPN o sin conexión; en amarillo y con un `!`, conectado pero sin internet | su menú | ajustes de red | |
| [`dnd`](items/dnd/dnd.lua) | No molestar: una luna gris, o violeta y con `DND` cuando está activo | [lo activa o desactiva](#do-not-disturb) | ajustes de *Focus* | |
| [`brew`](items/brew/brew.lua) | paquetes de Homebrew desactualizados | lista | busca actualizaciones | |
| [`weather`](items/weather/weather.lua) | temperatura y, si se espera, lluvia de las próximas dos horas | su panel | pronóstico en el navegador | |
| [`clock`](items/clock/clock.lua) | fecha y hora | su calendario | *Calendar* | |

Los menús y paneles se cierran con otro clic en el bloque, al elegir una opción, al
abrir otro o al cambiar de aplicación. Un clic fuera de la barra no los cierra:
SketchyBar no recibe ese evento.

### Meters

Cada recuadro muestra el uso en porcentaje y su gráfico: poco más del último minuto en GPU,
RAM y CPU, y los últimos 36 minutos en el disco. El área violeta es el uso y la azul, la swap
en RAM. `G`, `R` y `C` agregan la temperatura de la GPU, la swap usada y la temperatura de la
CPU. El uso pasa a amarillo desde el 50 % y a rojo desde el 85 %; la temperatura, desde 70° y
90°.

Los [paneles](items/meters/panels.lua) tienen el contenido de los de Debian, con lo que
macOS informa sin permisos de administrador:

- **CPU:** modelo, frecuencia base, uso total y de cada núcleo lógico, temperaturas y
  carga promedio. Las temperaturas de los núcleos van en su propia fila porque nada
  indica a qué núcleo pertenece cada sensor.
- **RAM:** uso, archivos en caché, memoria disponible y swap.
- **GPU:** uso, memoria de video, temperatura, consumo, frecuencias y ventilador. Salen
  del controlador de Radeon en el registro de E/S; con otra GPU hay que revisar los
  nombres en [`panels.lua`](items/meters/panels.lua).
- **Disco:** espacio del volumen de datos, y lectura y escritura.

CPU, RAM, swap y red vienen de `stats_provider`, que [`init.lua`](init.lua) inicia con la
barra. Mide la interfaz que tiene la ruta predeterminada en ese momento: si cambia la
conexión, la velocidad sigue a la nueva después de recargar la barra.

### Audio

[`helpers/audio`](helpers/audio/audio.c) avisa a la barra de cada cambio de dispositivo,
nivel o silencio, venga de donde venga, y los modifica con CoreAudio. No se usa
`osascript -e 'set volume …'` porque quita el silencio del micrófono al cambiar su nivel.

El micrófono queda silenciado la primera vez que la barra inicia después de encender el
equipo. Recargar la barra no lo vuelve a silenciar, para no cortar una llamada. Si el
dispositivo no tiene control de silencio, el clic no hace nada.

El menú de dispositivos cambia la entrada y la salida predeterminadas con
`SwitchAudioSource`. `AUDIO_OUTPUT_NAMES`, en [`settings.lua`](settings.lua), define el
nombre de una salida cuando el del hardware no dice qué es.

### Network Menu

Muestra la velocidad del enlace, la demora hasta el router y hasta internet, IPv4, puerta
de enlace, DNS, IPv6, interfaz y MAC. Un clic en un dato lo copia. La velocidad del cable
es la que negoció la placa: 100 Mb/s en lugar de 1000 indica un cable o un puerto que no
llega a gigabit.

*Speed test* usa `networkQuality`, de macOS, y tarda cerca de un minuto. *Flush the DNS
cache* y *Renew the DHCP lease* se abren en una pestaña de Kitty porque piden la
contraseña.

### Homebrew

Busca actualizaciones cada media hora. El ícono es verde sin pendientes, amarillo desde
10, violeta desde 30 y rojo desde 60. Un clic en un paquete abre su actualización en una
pestaña de Kitty, donde Homebrew muestra qué va a instalar y pide confirmación. *Upgrade all*
los actualiza todos. En una Mac con procesador Intel, Homebrew ya no publica binarios y compila
los paquetes desde el código: una actualización puede tardar y sumar dependencias.

Para refrescar la cuenta desde una terminal:

```bash
sketchybar --trigger brew_update
```

### Weather

Los datos son de [Open-Meteo](https://open-meteo.com), sin cuenta ni clave. Se actualizan
cada 20 minutos; si falla la conexión, reintenta cada minuto y conserva el último dato. El
lugar es fijo: se cambia en `LATITUDE` y `LONGITUDE`, en
[`weather.lua`](items/weather/weather.lua).

El [panel](items/weather/forecast.lua) muestra el tiempo actual, la temperatura del día hora
por hora con la probabilidad de lluvia, y la semana: un clic en un día muestra sus horas. La
línea vertical marca la hora del último dato. Mientras no haya datos, el clic abre el
navegador.

### Calendar and Timer

El [calendario](items/clock/calendar.lua) tiene semanas que empiezan el lunes. Las flechas
simples pasan de mes y las dobles, de año; al volver a abrirlo se ve otra vez el mes actual.

[`timer.py`](items/timer/timer.py) cuenta fuera de la barra, así que un temporizador
sigue aunque la barra se recargue. Al terminar muestra una notificación y suena.

### Do Not Disturb

macOS no tiene un comando para cambiar un modo de *Focus*, así que el clic ejecuta un atajo de
*Shortcuts* que se crea una vez a mano, en el paso 5 de [Install](#install). Mientras no
exista, abre los ajustes de *Focus*.

El estado se lee después de cada clic y cada 10 segundos, que es lo que puede tardar en verse
un cambio hecho desde *Control Center*. Sale de un archivo privado del sistema: si una versión
de macOS lo mueve, la luna queda siempre gris.

## Install

1. Los paquetes y las fuentes están en los `Brewfile` de
   [`00-base`](../packages/homebrew/00-base/Brewfile) y
   [`10-essential`](../packages/homebrew/10-essential/Brewfile). Para instalar solo lo de la
   barra:

   ```bash
   brew tap FelixKratz/formulae
   brew tap joncrangle/tap
   brew trust --formula felixkratz/formulae/sketchybar joncrangle/tap/sketchybar-system-stats
   brew install sketchybar sketchybar-system-stats lua switchaudio-osx
   brew install --cask font-meslo-lg-nerd-font font-sketchybar-app-font font-sf-pro
   ```

   Homebrew ignora las fórmulas de otros taps hasta que se confía en ellas con `brew trust`.
   Los helpers en C se compilan al iniciar la barra y necesitan las herramientas de línea
   de comandos de Xcode (`xcode-select --install`).

2. SbarLua se compila aparte. Queda en `~/.local/share/sketchybar_lua/`:

   ```bash
   git clone --depth 1 https://github.com/FelixKratz/SbarLua.git /tmp/sbarlua
   (cd /tmp/sbarlua && make install)
   ```

3. El perfil `macos-main` enlaza la carpeta en `~/.config/sketchybar`. Después se inicia el
   servicio:

   ```bash
   scripts/link --dry-run macos-main
   scripts/link macos-main
   brew services start sketchybar
   ```

4. En *System Settings* → *Privacy & Security* → *Accessibility*, habilita `sketchybar`. Lo
   necesitan el menú Apple y los menús de la aplicación activa.

5. Para el clic de No molestar, crea un atajo en *Shortcuts*, que viene con macOS y se abre
   con `open -a Shortcuts`:

   1. Abre un atajo nuevo con el botón `+`.
   2. En la lista de la derecha, elige *Controls* y haz doble clic en *Set Focus*.
   3. En la acción *Turn Do Not Disturb Off*, haz clic en *Turn* y elige *Toggle*.
   4. Cierra la ventana. El atajo se guarda como `Set Focus`, que es el nombre que usa la
      barra.

   Este comando activa No molestar y, repetido, lo desactiva:

   ```bash
   shortcuts run 'Set Focus' </dev/null
   ```

## Structure

| Ruta | Contenido |
|---|---|
| [`sketchybarrc`](sketchybarrc), [`init.lua`](init.lua) | inicio, aspecto general de la barra y `stats_provider` |
| [`settings.lua`](settings.lua) | bloques activos, medidas, fuentes y tema |
| [`themes/`](themes/quickshell.lua) | colores; son los de la barra de Debian |
| [`items/`](items/init.lua) | un bloque por carpeta, con sus scripts |
| [`helpers/`](helpers/popup.lua) | piezas que comparten los bloques |
| [`tests/`](tests/fake_bar.lua) | pruebas sin iniciar una barra |

| Helper | Uso |
|---|---|
| [`popup.lua`](helpers/popup.lua) | menús de filas, y un solo menú o panel abierto a la vez |
| [`panel.lua`](helpers/panel.lua) | paneles con el aspecto de btop: texto, barras, gráficos y curvas |
| [`stack.lua`](helpers/stack.lua) | dos líneas de texto en el lugar de un bloque |
| [`audio.lua`](helpers/audio.lua) | nivel, silencio y dispositivos de una entrada o salida |
| [`kitty_run.sh`](helpers/kitty_run.sh) | ejecuta un comando en una pestaña nueva de Kitty |
| [`panel_image/`](helpers/panel_image/panel_image.c) | dibuja un panel como imagen: una fila de SketchyBar admite solo dos colores |
| [`cpu_cores/`](helpers/cpu_cores/cpu_cores.c) | uso por núcleo, temperaturas y carga |
| [`audio/`](helpers/audio/audio.c) | avisos y cambios de audio con CoreAudio |
| [`menus/`](helpers/menus/menus.c) | lista y abre los menús de la aplicación activa |

Para agregar un bloque: crea `items/<name>/<name>.lua`, súmalo en su posición a
[`items/init.lua`](items/init.lua) y a `MODULES` en [`settings.lua`](settings.lua), y agrega
`tests/test-<name>.lua` con [`fake_bar.lua`](tests/fake_bar.lua). La validación de GitHub
ejecuta todos los archivos `tests/test-*`.

Lo que un bloque ejecuta con `SBAR.exec` tiene estas condiciones:

- No recibe el `PATH` de la terminal: los programas de Homebrew van con la ruta completa.
- SbarLua lo corta al minuto. Lo que tarda más va en segundo plano y avisa con
  `sketchybar --trigger <event>`, como en [`brew.lua`](items/brew/brew.lua).
- Hereda ignorada la señal del fin de sus procesos, y Homebrew falla sin ella. Por eso se
  ejecuta con `/bin/zsh -c`, que la restablece.

## AeroSpace Integration

`WINDOW_MANAGER = "aerospace"`, en [`settings.lua`](settings.lua), muestra los
[workspaces de AeroSpace](../aerospace/WORKSPACES.md) en lugar de los *Spaces* de macOS. El
módulo para estos últimos, `macos_native.lua`, se conserva sin uso.

El orden a la izquierda es `1 → 2 → 3 → 4 → 5 → aplicación activa`; el módulo lo fija después
de crear los workspaces. `aerospace_mode` es un bloque oculto que AeroSpace muestra con `[S]`
en el modo de servicio y `[R]` en el de tamaño.

| Problema | Solución |
|---|---|
| `SBAR.add("space", ...)` solo acepta los números de los *Spaces* de macOS | Se usa `SBAR.add("item", ...)`, que acepta los nombres de AeroSpace |
| Los eventos propios en Lua no siempre llegaban al cambiar de workspace o de modo | AeroSpace cambia los ítems con `sketchybar --set`, desde sus [scripts](../aerospace/SCRIPTS.md) |
| Al iniciar sesión no hay `PATH` de la terminal | Rutas completas a `aerospace` y `sketchybar` |
| `io.popen` puede bloquear la carga de la barra | Consultas asíncronas con `SBAR.exec` y salida JSON |
| AeroSpace puede iniciar después que la barra | [Reintentos](TROUBLESHOOTING.md#manejo-de-workspaces-vacíos-al-arrancar-race-condition) cada 3 segundos, hasta 10 |
| `sketchybar --reload` no siempre reemplaza los procesos anteriores | Se [reinicia el servicio](#use) |

La barra lee la lista de workspaces al iniciar: recargar AeroSpace no la reconstruye. La
distribución numérica está en prueba y sigue su
[migración controlada](../aerospace/WORKSPACES.md#migration-and-verification).

## Use

```bash
launchctl kickstart -k gui/$(id -u)/homebrew.mxcl.sketchybar
tail -n 40 /usr/local/var/log/sketchybar/sketchybar.out.log
sketchybar --query <item>
```

El primer comando reinicia la barra con todos sus procesos, el segundo muestra el registro y
el último, el estado de un bloque.

Las pruebas no necesitan una barra ni cambian la que está en uso:

```bash
for test in os/macos/sketchybar/tests/test-*.lua; do lua "$test"; done
for test in os/macos/sketchybar/tests/test-*.py; do python3 "$test"; done
```

### Checking the Clicks

Las pruebas comprueban el comando de cada clic, no su efecto. Después de instalar la barra o
de actualizar macOS, estos clics se prueban en la barra en uso:

| Clic | Resultado |
|---|---|
| en la luna, dos veces | No molestar se activa, con la luna violeta y `DND`, y se desactiva |
| doble en el volumen, dos veces | la salida se silencia, con el ícono en rojo, y vuelve a sonar |
| derecho en el volumen, y otra salida | cambia la salida; el mismo menú devuelve la anterior |
| en la aplicación activa, y *Edit* | se abre ese menú, donde lo muestra macOS |
| en Homebrew, y un paquete | una pestaña de Kitty muestra el cambio y pide confirmación; con `n` no instala nada |
| en la red, y *Flush the DNS cache* | una pestaña de Kitty pide la contraseña y termina en `Done` |
| en la red, y *Renew the DHCP lease* | igual; la conexión puede cortarse un momento |

## Common Problems

| Síntoma | Qué revisar |
|---|---|
| Cuadrados en lugar de íconos | las fuentes de [Install](#install); después, reiniciar la barra |
| La barra queda vacía o hay un error de Lua | que exista `~/.local/share/sketchybar_lua/sketchybar.so` |
| Un panel no abre | `helpers/panel_image/bin/panel_image`: si falta, ejecutar `make` en `helpers/` |
| El menú de la aplicación solo ofrece *Allow Accessibility…* | el permiso del paso 4 de [Install](#install) |
| Un clic en la luna abre los ajustes de *Focus* | que `shortcuts list` muestre `Set Focus`, el atajo del paso 5 de [Install](#install) |
| La luna sigue gris con No molestar activo | que `sketchybar` tenga *Full Disk Access*, en *Privacy & Security*: macOS protege la carpeta `~/Library/DoNotDisturb` |
| Faltan los workspaces | que AeroSpace responda a `aerospace list-workspaces --all`, y el [procedimiento de rescate](TROUBLESHOOTING.md#rescate-solo-aparece-la-app-actual-y-faltan-los-workspaces) |
| No aparece `[S]` o `[R]` | que `aerospace.toml` llame a [`update_mode_indicator.sh`](../aerospace/scripts/update_mode_indicator.sh) |

Nunca se usa `after-startup-command` con `sketchybar --reload` en `aerospace.toml`: genera un
ciclo que [congela el equipo](TROUBLESHOOTING.md#-peligro-lo-que-nunca-hay-que-hacer).
