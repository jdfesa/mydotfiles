# Contributing on Arch Linux

Reglas para cambiar la parte de Arch del repo. Se suman a las de
[`CONTRIBUTING.md`](../../../CONTRIBUTING.md); en una sesión de Plasma se lee además la
[guía de KDE](../kde/CONTRIBUTING.md). Qué contiene esta carpeta y cómo se usa está en
el [README](README.md).

## Scope

Arch corre en el host canary [`lab-desktop-01`](../../../docs/machines/lab-desktop-01.md)
(hostname `arch-desktop`): una máquina de laboratorio que puede reinstalarse y no guarda
datos sensibles. Es el primer destino para actualizaciones de Arch, cambios de kernel,
drivers y sesión, diferencias entre X11 y Wayland, Hyprland y sus plugins, y ensayos de
backup y rollback. Un cambio llega a otra máquina solo después de pasar por el
[flujo de promoción](../../../docs/WORKSTATION_LIFECYCLE.md#promotion-flow): no hay
promoción solo por tiempo.

Los paquetes de Arch (`pacman`, AUR, Reflector) conservan su ruta histórica
[`os/linux/packages/`](../packages/README.md); no son una base para Debian.

## Recovery Paths First

Antes de cambiar la sesión, el kernel o los drivers, comprueba que siguen disponibles
las rutas de recuperación del host: `linux-lts` como kernel de respaldo, XFCE sobre X11,
SSH y XRDP, y los snapshots de Snapper en GRUB. Tener snapshots no reemplaza una prueba
real de rollback ni un backup externo. El procedimiento de actualización y
recuperación está en [Arch Linux Maintenance](../packages/MAINTENANCE.md).

## Installing a Package

- El repo documenta qué se instala y cómo reconstruirlo, pero no guarda artefactos:
  ni cachés de `yay` o `pacman`, ni paquetes `*.pkg.tar.*`, ni fuentes descargadas, ni
  logs de compilación. Ver [Linux Packages](../packages/README.md#regla-principal).
- Un paquete oficial se agrega a la lista revisada que corresponda en
  `os/linux/packages/lists/`.
- Un paquete de AUR se revisa antes de instalarlo (el `PKGBUILD` y la firma o checksum
  de la fuente) y se registra en `lists/aur-reviewed.txt` con la versión, el commit
  revisado y el motivo.
- Las instalaciones siguen las [fases de la workstation](../packages/README.md#workstation-phases):
  cada una responde a una necesidad real, conserva rollback y termina con una
  validación antes de la siguiente.

## Sessions

Hyprland sobre Wayland es la sesión activa y XFCE sobre X11, la de recuperación. Su
configuración vive en su módulo ([Hyprland](../hyprland/README.md), [DWM](../dwm/README.md))
y la infraestructura, en `os/linux/wayland/` y `os/linux/x11/`; no se mezcla
configuración de X11 con la de Wayland. Los plugins de Hyprland se prueban solo en este
host; ver [Hyprland Core And Plugins](../../../docs/WORKSTATION_LIFECYCLE.md#hyprland-core-and-plugins).

## Profiles and Verification

| Perfil | Uso |
|---|---|
| `arch-workstation` | base de Arch |
| `arch-hyprland` | Hyprland sobre Wayland |
| `arch-hyprland-preview` | subconjunto compatible de Hyprland |
| `arch-dwm` | DWM sobre X11 |

Los demás perfiles de Arch están descritos en [Profiles](../../../profiles/README.md).

```bash
scripts/profile-resolve arch-hyprland    # qué enlaza el perfil
scripts/link --dry-run --repair arch-hyprland
scripts/doctor arch-hyprland             # estado de los enlaces aplicados
```

Antes de un cambio de sesión, deja `scripts/doctor` sin errores y un rollback claro.
