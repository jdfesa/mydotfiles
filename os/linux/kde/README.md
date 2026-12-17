# KDE Plasma

Este módulo queda reservado para ajustes de Plasma y KWin. El perfil
[`debian-kde`](../../../profiles/debian-kde.links) apunta a una sesión
Wayland e incluye la [base de Debian](../debian/README.md) y
[Kitty](../debian/kitty/README.md).

Antes de incorporar ajustes, comprueba en Plasma la versión, los atajos y
qué archivos reescribe el escritorio. Selecciona solo preferencias
reproducibles; no enlaces `~/.config` en bloque ni guardes el estado de la
sesión. Conserva los paneles, notificaciones y bloqueo de Plasma al probar Sway.

## Default Terminal

La terminal predeterminada de Plasma (Preferencias del sistema → Aplicaciones
predeterminadas → Emulador de terminal) se guarda en `kdeglobals`. Para usar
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
predeterminada. Para moverlo, en Preferencias del sistema → Teclado → Atajos de
teclado, quita `Ctrl+Alt+T` de Konsole y asígnalo a Kitty con «Añadir nuevo →
Aplicación».
