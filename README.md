# mydotfiles

[![Lint](https://github.com/jdfesa/mydotfiles/actions/workflows/lint.yml/badge.svg)](https://github.com/jdfesa/mydotfiles/actions/workflows/lint.yml)
[![Perfiles de instalación](https://img.shields.io/badge/Install-profiles-blue)](profiles/README.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)
![macOS](https://img.shields.io/badge/macOS-000000?logo=apple&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D6)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?logo=debian&logoColor=white)

Repositorio central de configuraciones reproducibles para macOS, GNU/Linux y Windows.
Los archivos versionados son la fuente de verdad y se despliegan en las rutas que espera
cada aplicación mediante symlinks declarados en perfiles.

> Una fuente de verdad para reconstruir el entorno, entender por qué existe cada
> configuración y detectar enlaces rotos antes de que se conviertan en problemas.

## Platforms

| Plataforma | Estado | Módulo | Reglas |
|---|---|---|---|
| macOS | Producción en `main-workstation`, perfil `macos-main` | [`os/macos`](os/macos/README.md) | [guía](os/macos/CONTRIBUTING.md) |
| Debian | Estación de trabajo con Plasma sobre Wayland, perfil `debian-kde`; Sway opcional | [`os/linux/debian`](os/linux/debian/README.md) | [guía](os/linux/debian/CONTRIBUTING.md) |
| Arch Linux | Canary en `lab-desktop-01`: Hyprland sobre Wayland, XFCE X11 y XRDP de recuperación | [`os/linux/arch`](os/linux/arch/README.md) | [guía](os/linux/arch/CONTRIBUTING.md) |
| Windows | Planificada, sin perfil | [`os/windows`](os/windows/README.md) | — |

La configuración de Plasma, común a las distribuciones, está en
[`os/linux/kde`](os/linux/kde/README.md) y tiene su propia [guía](os/linux/kde/CONTRIBUTING.md).

## Quick Start

```sh
git clone https://github.com/jdfesa/mydotfiles.git ~/mydotfiles
cd ~/mydotfiles
scripts/profile-resolve <profile>    # qué enlaza el perfil
scripts/link --dry-run <profile>     # qué cambiaría
scripts/link <profile>
scripts/doctor <profile>             # estado de los enlaces
```

Los perfiles enlazan configuración, pero no instalan programas. Eso se hace según cada
sistema: [Restore macOS](docs/RESTORE.md), [Debian Apps](os/linux/debian/debian-apps.md) y
[Linux Packages](os/linux/packages/README.md) para Arch. El linker nunca sobrescribe un
archivo real: si un destino existe y no es un symlink, se detiene.

## Repository Layout

```text
mydotfiles/
  shared/        # configuraciones comunes a varios sistemas
  os/            # lo exclusivo de cada sistema: macos/, linux/<distribución y sesión>/, windows/
  profiles/      # perfiles instalables: qué se enlaza y dónde
  hosts/         # inventario y nivel de riesgo de cada máquina
  hardware/      # teclados y otros periféricos
  scripts/       # link, doctor y validaciones del repositorio
  docs/          # arquitectura, ADR, restauración e inventarios
  references/    # dotfiles externos en estudio; nunca se despliegan
  experiments/   # evaluaciones aisladas; nunca son fuente de un perfil
```

Las reglas de ubicación y el flujo de despliegue están en
[Dotfiles Architecture](docs/ARCHITECTURE.md).

## Documentation

| Documento | Contenido |
|---|---|
| [`AGENTS.md`](AGENTS.md) | procedimiento obligatorio para agentes |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | reglas para cambiar el repositorio |
| [Dotfiles Architecture](docs/ARCHITECTURE.md) | estructura, ubicación, despliegue y verificación |
| [Profiles](profiles/README.md) | sintaxis de perfiles, comandos y migraciones |
| [`ROADMAP.md`](ROADMAP.md) | capacidades, prioridades y límites |
| [`TODO.md`](TODO.md) | tareas con evidencia y criterio de cierre |
| [Architecture Decision Records](docs/adr/README.md) | decisiones y sus motivos |
| [Workstation Lifecycle](docs/WORKSTATION_LIFECYCLE.md) | producción, canary y promoción de cambios |
| [Hosts](hosts/README.md) | máquinas físicas y su relación con los perfiles |
| [External References](references/README.md) | cómo se estudian dotfiles ajenos |

## License

[MIT](LICENSE). Lo que viene de otro proyecto, como el código de `dwm` o los temas de
Kitty, conserva su licencia original, que está en un archivo `LICENSE` dentro de su
carpeta.
