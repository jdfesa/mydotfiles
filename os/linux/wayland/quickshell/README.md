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
| [`FrontApp`](bar/FrontApp.qml) | ícono de la ventana activa | | | |
| [`Microphone`](bar/Microphone.qml) | entrada y nivel, sobre la salida | silencia el micrófono | dispositivos de audio | nivel ±5 % |
| [`NetworkSpeed`](bar/NetworkSpeed.qml) | bajada y subida, en bits por segundo | | | |
| [`Countdown`](bar/Countdown.qml) | ciclos *Sit/Stand* y temporizadores | menú | menú | |
| [`Media`](bar/Media.qml) | artista, título y avance | reproduce o pausa | pista siguiente | |
| [`Sessions`](bar/Sessions.qml) | sesiones de Claude Code, Codex y OpenCode en terminales | | | |
| [`Meters`](bar/Meters.qml) | disco, GPU, RAM y CPU | monitor del sistema | monitor del sistema | |
| [`Volume`](bar/Volume.qml) | volumen de la salida | silencia la salida | dispositivos de audio | volumen ±5 % |
| [`Network`](bar/Network.qml) | cable, Wi-Fi o sin conexión | ajustes de red | ajustes de red | |
| [`DoNotDisturb`](bar/DoNotDisturb.qml) | No molestar de Plasma | lo activa o desactiva | lo activa o desactiva | |
| [`Updates`](bar/Updates.qml) | actualizaciones de APT pendientes | abre Discover | abre Discover | |
| [`Weather`](bar/Weather.qml) | temperatura y, si se espera, lluvia de las próximas dos horas | pronóstico en el navegador | pronóstico en el navegador | |
| [`Clock`](bar/Clock.qml) | fecha y hora | | | |

`Media` y `Sessions` se ocultan cuando no hay nada que mostrar. En los gráficos,
cada recuadro muestra el último minuto: el área violeta es el uso y la azul, la
swap en RAM y el tiempo de sistema en CPU. `G`, `R` y `C` agregan la temperatura
de la GPU, la swap usada y la temperatura de la CPU. El uso pasa a amarillo desde
el 50 % y a rojo desde el 85 %; la temperatura, desde 70° y 85°.

El menú de audio ([`AudioMenu`](bar/AudioMenu.qml)) cambia la salida y la entrada
predeterminadas de todo el sistema, igual que Plasma, y WirePlumber recuerda la
elección.

El clima viene de [Open-Meteo](https://open-meteo.com), sin cuenta ni clave, igual
que en la [barra de macOS](../../../macos/sketchybar/README.md). Se actualiza cada 20
minutos y, si falla la conexión, reintenta cada minuto y conserva el último dato. El
lugar es fijo: se cambia en `latitude` y `longitude` de
[`Weather.qml`](bar/Weather.qml).

Los colores, la fuente y las medidas están en [`Theme.qml`](bar/Theme.qml);
para otra variante visual se cambia solo ese archivo. Los colores siguen el
tema activo de Kitty. Ahí también se define, en `outputNames`, el nombre con que se
muestra una salida de audio cuando el del hardware no dice qué es.

## Plasma Integration

La barra reutiliza módulos QML que ya trae Plasma: sensores (`ksystemstats`),
gráficos, No molestar y lista de ventanas. Por eso no necesita otros paquetes,
pero tampoco funciona completa en otro escritorio.

- KWin solo comparte la lista de ventanas con los programas que la piden en un
  archivo `.desktop` de aplicaciones, identificados por su ruta completa. Por eso
  el perfil enlaza [`quickshell-bar.desktop`](../../kde/quickshell-bar.desktop)
  también en `~/.local/share/applications`. El permiso se lee al conectar: tras
  enlazarlo hay que reiniciar la barra.
- `Meters` usa `gpu/gpu1`. En un equipo con otra GPU, el identificador se busca con
  `busctl --user --json=short call org.kde.ksystemstats1 /org/kde/ksystemstats1 org.kde.ksystemstats1 allSensors`.

## Install

Quickshell está en `trixie-backports`; los pasos están en
[Debian Apps](../../debian/debian-apps.md#quickshell). El perfil `debian-kde`
enlaza la configuración y el [inicio automático](../../kde/quickshell-bar.desktop),
que solo actúa en Plasma y se omite si Quickshell no está instalado.

## Use

```bash
quickshell -c bar -d
quickshell -c bar log
quickshell -c bar kill
```

El primer comando inicia la barra en segundo plano, el segundo muestra el
registro y el último la cierra. Al guardar un archivo `.qml`, la barra se
recarga sola. Para probar una copia sin enlazarla: `quickshell -p <carpeta>`.

## Bottom Panel

El panel inferior de Plasma se conserva hasta que la barra cubra lo que solo
ofrece el panel. La bandeja del sistema también contiene el widget que muestra
las notificaciones; sin él, Plasma las recibe pero no las presenta. La
[tarea pendiente](../../../../TODO.md#desktop-trial) define cuándo retirarlo.
