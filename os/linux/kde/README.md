# KDE Plasma

Este módulo queda reservado para ajustes de Plasma y KWin. El perfil
[`debian-kde`](../../../profiles/debian-kde.links) apunta a una sesión
Wayland e incluye la [base de Debian](../debian/README.md) y
[Kitty](../debian/kitty/README.md).

Antes de incorporar ajustes, comprueba en Plasma la versión, los atajos y
qué archivos reescribe el escritorio. Selecciona solo preferencias
reproducibles; no enlaces `~/.config` en bloque ni guardes el estado de la
sesión. Conserva los paneles, notificaciones y bloqueo de Plasma al probar Sway.

## Top Bar

La barra superior es una configuración de
[Quickshell](../wayland/quickshell/README.md), no un panel de Plasma. El perfil
la inicia con la sesión mediante [`quickshell-bar.desktop`](quickshell-bar.desktop).
[`setup-bar.sh`](setup-bar.sh) la deja lista en un sistema nuevo:

```bash
os/linux/kde/setup-bar.sh
os/linux/kde/setup-bar.sh --execute
```

## Shortcuts

[`apply-shortcuts.sh`](apply-shortcuts.sh) libera y asigna los atajos globales
de Plasma del esquema de teclado de Debian. Usa la misma llamada D-Bus
que Preferencias del sistema, así que el cambio se aplica en el momento y
Plasma lo guarda en `kglobalshortcutsrc`:

```bash
os/linux/kde/apply-shortcuts.sh
os/linux/kde/apply-shortcuts.sh --execute
```

Sin argumentos solo muestra qué atajos están en uso o pendientes. Es idempotente: si una
acción ya no existe en Plasma, lo informa sin fallar. La lista completa de
atajos está en [Debian Shortcuts](../debian/shortcuts.md).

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
