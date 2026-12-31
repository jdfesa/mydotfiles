# Quickshell Bar

Barra superior para Plasma sobre Wayland, escrita en QML. Toma el diseño de la
[SketchyBar de linkarzu](https://github.com/linkarzu/dotfiles-latest/tree/main/sketchybar),
que solo funciona en macOS: se reutiliza el aspecto, no sus scripts.

Se eligió Quickshell porque permite dibujar bloques y menús propios y deja toda
la configuración en el repo. Plasma reescribe el archivo de sus paneles, y la
[Waybar](../README.md) del repo depende de módulos de Hyprland.

## Layout

[`shell.qml`](bar/shell.qml) ubica los bloques y crea una barra por pantalla.
Cada bloque tiene su archivo:

| Bloque | Muestra | Clic | Clic derecho | Rueda |
|---|---|---|---|---|
| [`Logo`](bar/Logo.qml) | Debian | abre Fuzzel | abre Fuzzel | |
| [`Desktops`](bar/Desktops.qml) | [escritorios virtuales](../../kde/README.md#virtual-desktops) con ventanas, y el actual | va a ese escritorio | va a ese escritorio | |
| [`FrontApp`](bar/FrontApp.qml) | ícono de la ventana activa | | | |
| [`Microphone`](bar/Microphone.qml) | entrada y nivel, sobre la salida | silencia el micrófono | dispositivos de audio | nivel ±5 % |
| [`NetworkSpeed`](bar/NetworkSpeed.qml) | bajada y subida, en bits por segundo | su panel | su panel | |
| [`Countdown`](bar/Countdown.qml) | ciclos *Sit/Stand* y temporizadores | menú | menú | |
| [`Media`](bar/Media.qml) | artista, título y avance | reproduce o pausa | pista siguiente | |
| [`Sessions`](bar/Sessions.qml) | sesiones de Claude Code, Codex y OpenCode en terminales | | | |
| [`Meters`](bar/Meters.qml) | disco, GPU, RAM y CPU | su panel | su panel | |
| [`Tray`](bar/Tray.qml) | íconos de aplicaciones en segundo plano; en Dropbox, el estado de la sincronización | abre la aplicación; en Dropbox, su panel | menú de la aplicación | la que defina la aplicación |
| [`Volume`](bar/Volume.qml) | volumen de la salida | abre o cierra el control de volumen; doble clic, silencia | dispositivos de audio | volumen ±5 % |
| [`Network`](bar/Network.qml) | cable, Wi-Fi con su señal, el celular por USB o sin conexión; en amarillo y con un `!` al lado, conectado pero sin internet | su panel | ajustes de red | |
| [`PowerMode`](bar/PowerMode.qml) | modo de energía: ahorro (hoja), equilibrado (balanza) o rendimiento (velocímetro) | elige el modo | elige el modo | |
| [`DoNotDisturb`](bar/DoNotDisturb.qml) | No molestar de Plasma y notificaciones sin leer | lo activa o desactiva | historial de notificaciones | |
| [`Updates`](bar/Updates.qml) | cuántos paquetes de APT y Flatpak tienen una actualización pendiente; con un `!`, APT falló | lista con la versión instalada y la nueva | busca actualizaciones | |
| [`Weather`](bar/Weather.qml) | temperatura y, si se espera, lluvia de las próximas dos horas | su panel | pronóstico en el navegador | |
| [`Clock`](bar/Clock.qml) | fecha y hora | su calendario | su calendario | |

`Media` y `Sessions` se ocultan cuando no hay nada que mostrar. En los gráficos,
cada recuadro muestra el último minuto: el área violeta es el uso y la azul, la
swap en RAM y el tiempo de sistema en CPU. `G`, `R` y `C` agregan la temperatura
de la GPU, la swap usada y la temperatura de la CPU. El uso pasa a amarillo desde
el 50 % y a rojo desde el 85 %; la temperatura, desde 70° y 85°.

Cada medidor abre un panel con el aspecto de btop: un recuadro con el título
en el borde, barras de cuadrados de verde a rojo y gráficos en braille del último
minuto. El del disco ([`DiskPanel`](bar/DiskPanel.qml)) muestra el espacio usado y
libre y la lectura y escritura, una hacia arriba y otra hacia abajo. El de la GPU
([`GpuPanel`](bar/GpuPanel.qml)) muestra el uso, la memoria de video, la
temperatura, el consumo, las frecuencias y el ventilador; el modelo sale de la tabla
de AMD de libdrm, porque el nombre PCI abarca toda la familia (RX 470 a 590). El de
la RAM ([`MemoryPanel`](bar/MemoryPanel.qml)) muestra el uso, la caché, la memoria
disponible y la swap. El de la CPU ([`CpuPanel`](bar/CpuPanel.qml)) muestra el
modelo, la frecuencia, el uso total, cada núcleo lógico con su uso y temperatura, y la
carga promedio; los sensores de cada núcleo solo se leen con el panel abierto. Se
cierran con un clic fuera del panel. btop queda para la terminal; ver
[Btop](../../../../shared/btop/README.md#debian).

El panel de tráfico ([`NetworkSpeedPanel`](bar/NetworkSpeedPanel.qml)) usa el mismo aspecto
y suma la bajada y la subida de todas las conexiones: la velocidad actual, el pico de los
últimos tres minutos, el total desde que arrancó el equipo y un gráfico con la bajada hacia
arriba y la subida hacia abajo. Cada mitad del gráfico tiene su propia escala, la de su
pico.

Debajo están los cinco programas que más datos movieron desde que se abrió el panel, con su
bajada y subida actuales. Los procesos con el mismo nombre se suman, y lo que se ejecuta en
una terminal aparece con su nombre, como `curl`, no como Kitty. Los datos son los del
Monitor del sistema de Plasma: `ksgrd_network_helper`, de `libksysguard-bin`, captura los
paquetes sin `sudo` y solo funciona con el panel abierto. No ve los procesos de otros
usuarios, como las descargas de APT, que solo cuentan en el total. Un programa que solo se
conecta con el propio equipo, como un servidor local, se omite con los datos de `ss`; si
además usa la red, su cifra suma las dos cosas.

El panel de red ([`NetworkMenu`](bar/NetworkMenu.qml)) muestra la conexión en uso y sus
datos: velocidad del enlace, IPv4 e IPv6, puerta de enlace, DNS, interfaz y MAC; en Wi-Fi
agrega la red, la señal, la banda con su canal y la seguridad. La velocidad del cable es la
que negoció la placa: 100 Mb/s en lugar de 1000 indica un cable o un puerto que no llega a
gigabit. Quickshell no ofrece las direcciones ni la banda; esas salen de `nmcli`, cada tres
segundos con el panel abierto.

*Ethernet* y *Wi-Fi* eligen la conexión, una sola a la vez; la que está en uso se ve en
verde. Elegir el cable apaga el Wi-Fi, que sigue apagado después de reiniciar; elegir
*Wi-Fi* lo enciende, NetworkManager se une a la red guardada y recién entonces el cable se
desconecta. La conexión anterior se suelta solo cuando la elegida conectó: una contraseña
equivocada o un cable desenchufado no dejan la máquina sin red. El cambio no es
automático: si se corta el cable, se elige el Wi-Fi o el celular en el panel. Al reiniciar
estando en Wi-Fi, NetworkManager vuelve a conectar el cable; elegir *Wi-Fi* lo suelta.

Un celular que comparte internet por USB aparece como otra placa de cable, con una interfaz
`usb*` o `enx*`, y tiene su propio botón, *Phone (USB)*. Activar el anclaje USB en el
teléfono equivale a elegirlo: cuando NetworkManager lo conecta, el cable y el Wi-Fi se
sueltan y el ícono pasa a un teléfono, para que se note que se usan los datos del celular.
Al apagar el anclaje o desenchufarlo, si no queda otra conexión, el panel vuelve al cable.
Compartido por Wi-Fi, el celular es una red más, con el nombre que tenga en el teléfono.

Debajo están las redes Wi-Fi a la vista, que se buscan solo con el panel abierto. Un clic
conecta a una red guardada o abierta; una red nueva con contraseña la pide en el lugar, y
NetworkManager la guarda para la próxima vez. *Wi-Fi* conecta la red guardada con mejor
señal y, si el Wi-Fi está apagado, lo enciende.

El menú de audio ([`AudioMenu`](bar/AudioMenu.qml)) cambia la salida y la entrada
predeterminadas de todo el sistema, igual que Plasma, y WirePlumber recuerda la
elección.

El panel de Dropbox ([`DropboxMenu`](bar/DropboxMenu.qml)) muestra el estado del cliente,
los últimos diez archivos y carpetas sincronizados, la cuenta con el espacio usado y las
opciones del cliente. Los cambios forman un árbol ([`DropboxRow`](bar/DropboxRow.qml)):
cada carpeta aparece una vez, primero la del cambio más reciente, y los archivos sueltos
van al final. La flecha verde indica que subió, la violeta que bajó y el cesto rojo que se
borró. Una ruta o un nombre que no entra se acorta, y se ve completo al pasar el puntero.
Un clic lo muestra en Dolphin. El clic derecho en el ícono abre el menú original.

Los botones son opciones del menú del cliente, que se reconocen por su texto en inglés. Las
que no tienen botón, o cuyo texto cambió, están en `…`. *Snooze notifications* silencia los
avisos de Dropbox; no pausa la sincronización.

Sobre el ícono de Dropbox, una insignia muestra el estado de la sincronización, como en
macOS y Windows: verde si está al día, azul mientras sincroniza, amarilla en pausa y roja
si hay un error o el cliente no responde. Una pausa con plazo muestra al lado el tiempo que
falta. [`Dropbox`](bar/Dropbox.qml) lee el estado cada segundo del socket del cliente,
`~/.dropbox/command_socket`, con el mismo pedido que `dropbox.py status`.

*Pause syncing…* ofrece las duraciones de Dropbox en macOS y Windows: 30 minutos, una hora,
hasta mañana (medianoche) o hasta reanudarla. El cliente de Linux solo pausa sin plazo, así
que la barra lo reanuda al vencer. El plazo sobrevive a una recarga de la barra, no a un
reinicio: entonces la pausa queda sin plazo. Si se reanuda desde el menú original, el plazo
se descarta.

El cliente reconstruye su menú, con identificadores nuevos, solo cuando se le avisa que se va
a mostrar (`AboutToShow`) y si su estado cambió. Por eso el panel vuelve a abrir el menú en
cada visita, y pausar o reanudar busca la opción justo antes de accionarla: de lo contrario,
el panel muestra el estado de la visita anterior y el clic acciona su opción.

El cliente solo ofrece los archivos recientes en un submenú, sin hora, dirección ni
ubicación, que el panel omite por repetido. El panel los lee, sin modificarlos, de
`~/.dropbox/instance1/sync_history.db`. Esa base es interna de Dropbox y guarda una sola
entrada por archivo, así que la hora puede ser la de una edición anterior. Si una
actualización la cambia, el árbol queda vacío y las opciones siguen disponibles. Los
archivos de `.obsidian/` se omiten porque Obsidian los reescribe todo el tiempo.

El control de nivel ([`LevelPopup`](bar/LevelPopup.qml)) aparece debajo del volumen o
del micrófono ante cualquier cambio, también con las teclas multimedia, y se cierra a
los dos segundos si el puntero no está encima; el del volumen, también con otro clic en su
ícono. Reemplaza los carteles que Plasma muestra en el centro de la pantalla. Para
recuperarlos:

```bash
for key in VolumeOsd MuteOsd MicrophoneSensitivityOsd; do
  kwriteconfig6 --notify --file plasmaparc --group General --key "$key" --delete
done
```

El modo de energía es el de Plasma, que lo aplica con `power-profiles-daemon` y lo
guarda. Cambia cuánto prioriza el procesador la velocidad sobre el consumo: en una PC de
escritorio, equilibrado alcanza para casi todo. `Super+B` pasa al siguiente y muestra su
nombre debajo del ícono durante dos segundos. Plasma no permite apagar su propio cartel,
el del centro de la pantalla, sin apagar todos los demás; por eso
[`apply-shortcuts.sh`](../../kde/apply-shortcuts.sh) le quita el atajo y se lo da a
[`power-mode.desktop`](../../kde/power-mode.desktop), que llama a la barra:

```bash
quickshell -c bar ipc call powerMode next
```

La lista de actualizaciones ([`Updates`](bar/Updates.qml)) muestra cada paquete con la
versión instalada y la nueva, como el bloque de Homebrew de la
[barra de macOS](../../../macos/sketchybar/README.md#homebrew). Un clic en un paquete abre su
actualización en una ventana de Kitty, y *Upgrade all* los actualiza todos. Flatpak siempre
pide confirmación. APT pide la contraseña; en un solo paquete no pregunta nada más, salvo que
el cambio incluya otros. Al terminar, la cuenta se actualiza sola. *new build* indica la misma
versión compilada otra vez, algo común en los componentes de Flatpak.

[`Packages`](bar/Packages.qml) lee la cuenta cada diez minutos: en APT, de las listas que
Debian descarga una vez por día; en Flatpak, de Flathub o, sin conexión, de lo último que
descargó. El clic derecho descarga antes las listas de APT con PackageKit, que no pide
contraseña, y muestra `…` mientras tanto. Para releer la cuenta después de actualizar desde
otra terminal o desde Discover:

```bash
quickshell -c bar ipc call updates list
```

Las notificaciones ([`Notifications`](bar/Notifications.qml)) aparecen debajo del
extremo derecho de la barra. Un clic ejecuta la acción principal o, si no tiene, la
oculta; la cruz la descarta también del historial. Con el puntero encima no se cierran,
y las críticas (borde rojo) esperan un clic. La duración, las aplicaciones silenciadas
y las excepciones de Do Not Disturb son las de System Settings → Notifications.
La barra las muestra solo si no lo hace un [panel de Plasma](#bottom-panel).

El clima viene de [Open-Meteo](https://open-meteo.com), sin cuenta ni clave, igual
que en la [barra de macOS](../../../macos/sketchybar/README.md). Se actualiza cada 20
minutos y, si falla la conexión, reintenta cada minuto y conserva el último dato. El
lugar es fijo: se cambia en `latitude` y `longitude` de
[`Weather.qml`](bar/Weather.qml).

Su panel ([`WeatherPanel`](bar/WeatherPanel.qml)) muestra el tiempo actual con la sensación
térmica, la humedad y el viento, y debajo la temperatura del día hora por hora, de 00:00 a
23:00, con la máxima, la mínima y la probabilidad de lluvia. La línea vertical marca la hora
del último dato. El porcentaje junto a la gota es la probabilidad más alta de esas tres
horas. Abajo está la semana: un clic en un día muestra sus horas, y al volver a abrir el
panel se ve otra vez el día de hoy. Mientras no haya datos, el clic abre el navegador.

El calendario ([`CalendarPanel`](bar/CalendarPanel.qml)) muestra el mes actual, con semanas
que empiezan el lunes y el día de hoy sobre un recuadro violeta. Las flechas simples pasan
de mes y las dobles, de año; al volver a abrirlo se ve otra vez el mes actual. En gris están
los días del mes anterior y del siguiente.

Los colores, la fuente y las medidas están en [`Theme.qml`](bar/Theme.qml);
para otra variante visual se cambia solo ese archivo. Los colores siguen el
tema activo de Kitty. Ahí también se define, en `outputNames`, el nombre con que se
muestra una salida de audio cuando el del hardware no dice qué es.

## Plasma Integration

La barra reutiliza módulos QML que ya trae Plasma: sensores (`ksystemstats`),
gráficos, notificaciones y lista de ventanas. Por eso no necesita otros paquetes,
pero tampoco funciona completa en otro escritorio.

- KWin solo comparte la lista de ventanas con los programas que la piden en un
  archivo `.desktop` de aplicaciones, identificados por su ruta completa. Por eso
  el perfil enlaza [`quickshell-bar.desktop`](../../kde/quickshell-bar.desktop)
  también en `~/.local/share/applications`. El permiso se lee al conectar, por lo que
  `setup-bar.sh` reinicia la barra después de enlazarlo.
- `Tray` usa los menús de cada aplicación, que necesitan `UseQApplication`. Quickshell
  lee esa línea de `shell.qml` solo al iniciar, no al recargar.
- El disco de `Meters` es el sistema de archivos montado en `/`: busca su UUID con
  `findmnt` al iniciar. No usa `disk/all`, que suma todos los volúmenes que vio
  `ksystemstats`, incluso el espacio usado de uno ya desmontado, y puede pasar de 100.
- `Meters` usa `gpu/gpu1`. En un equipo con otra GPU, el identificador se busca con
  `busctl --user --json=short call org.kde.ksystemstats1 /org/kde/ksystemstats1 org.kde.ksystemstats1 allSensors`.

## Install

En un sistema nuevo, desde la raíz del clon y dentro de una sesión de Plasma:

```bash
os/linux/debian/install-apps.sh --execute
os/linux/kde/setup-bar.sh --execute
```

El primero instala Quickshell junto con los demás paquetes de
[Debian Apps](../../debian/debian-apps.md#apt-packages); la fuente de los íconos se
instala [a mano](../../debian/debian-apps.md#font).
[`setup-bar.sh`](../../kde/setup-bar.sh) enlaza el perfil `debian-kde`, apaga los
carteles de volumen de Plasma y abre la barra, o la reinicia si ya estaba abierta. Se
puede repetir sin efectos adversos y, sin `--execute`, solo muestra lo que haría.
Desde el siguiente inicio de sesión, la barra
[arranca sola](../../kde/quickshell-bar.desktop).

## Use

```bash
quickshell -c bar -d
quickshell -c bar log
quickshell -c bar kill
```

El primer comando inicia la barra en segundo plano, el segundo muestra el
registro y el último la cierra. Al guardar un archivo `.qml`, la barra se
recarga sola. Para probar una copia sin enlazarla: `quickshell -p <carpeta>`.

Un panel nuevo se prueba en un KWin anidado, como indica la
[guía de KDE](../../kde/CONTRIBUTING.md#testing-without-touching-the-session), con
`quickshell -p` en lugar de Dolphin. `ksystemstats` arranca solo en ese bus de
D-Bus, así que los sensores tienen datos, y el scope de la prueba lo cierra al final. Para verlo sin hacer clic, en la copia se
agrega `visible: true` al panel y `grabFocus: false` a
[`BtopPopup`](bar/BtopPopup.qml).

## Bottom Panel

Un solo programa a la vez puede recibir las notificaciones. Mientras exista un panel de
Plasma con bandeja del sistema, las recibe y muestra ese panel, y el historial de la
barra queda vacío. [`setup-dock.sh`](../../kde/README.md#dock) quita esa bandeja y deja el
panel como un dock que se oculta solo. Después reinicia `plasmashell` y la barra, porque
`plasmashell` no suelta las notificaciones hasta que se reinicia y la barra solo las toma
al arrancar.
