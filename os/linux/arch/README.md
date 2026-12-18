# Arch Linux

Esta carpeta reúne las diferencias propias de Arch. Los [manifiestos y scripts
de paquetes](../packages/README.md) de `pacman`, AUR y Reflector conservan su
ruta histórica `os/linux/packages/` para no romper los comandos existentes.
No son una base para Debian. Las reglas para cambiar esta parte están en
[`CONTRIBUTING.md`](CONTRIBUTING.md).

## Profiles

La [base de Arch](../../../profiles/arch-workstation.links) compone las
herramientas compartidas y las capas de Linux. Los perfiles de sesión añaden
[DWM sobre X11](../../../profiles/arch-dwm.links) o
[Hyprland sobre Wayland](../../../profiles/arch-hyprland.links).
Usa `scripts/profile-resolve` para inspeccionar la composición y
`scripts/doctor` para comprobar los enlaces del perfil elegido en el equipo.
