# mydotfiles

[![Lint](https://github.com/jdfesa/mydotfiles/actions/workflows/lint.yml/badge.svg)](https://github.com/jdfesa/mydotfiles/actions/workflows/lint.yml)
[![Perfiles de instalación](https://img.shields.io/badge/Install-profiles-blue)](profiles/README.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)

Repositorio central de configuraciones reproducibles para macOS, GNU/Linux y Windows.
Los archivos versionados son la fuente de verdad y se despliegan en las rutas que espera
cada aplicación mediante symlinks declarados en perfiles.

> Una fuente de verdad para reconstruir el entorno, entender por qué existe cada
> configuración y detectar enlaces rotos antes de que se conviertan en problemas.

## Tech Stack

Lo más representativo de cada sistema. Cada badge lleva a su configuración o documentación;
los de Windows están planificados.

| [![macOS](https://img.shields.io/badge/macOS-48484A?style=for-the-badge&logo=apple&logoColor=white)](os/macos/README.md) | [![Debian](https://img.shields.io/badge/Debian-A81D33?style=for-the-badge&logo=debian&logoColor=white)](os/linux/debian/README.md) | [![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](os/linux/arch/README.md) | [![Windows](https://img.shields.io/badge/Windows-0078D6?style=for-the-badge)](os/windows/README.md) |
|:---:|:---:|:---:|:---:|
| [![AeroSpace](https://img.shields.io/badge/AeroSpace-48484A)](os/macos/aerospace/README.md) | [![KDE Plasma](https://img.shields.io/badge/KDE_Plasma-A81D33?logo=kdeplasma&logoColor=white)](os/linux/kde/README.md) | [![Hyprland](https://img.shields.io/badge/Hyprland-1793D1?logo=hyprland&logoColor=white)](os/linux/hyprland/README.md) | [![Windows Terminal (planned)](https://img.shields.io/badge/Windows_Terminal-planned-0078D6)](os/windows/README.md) |
| [![SketchyBar](https://img.shields.io/badge/SketchyBar-48484A)](os/macos/sketchybar/README.md) | [![Quickshell](https://img.shields.io/badge/Quickshell-A81D33)](os/linux/wayland/quickshell/README.md) | [![Waybar](https://img.shields.io/badge/Waybar-1793D1)](os/linux/wayland/waybar) | [![PowerShell (planned)](https://img.shields.io/badge/PowerShell-planned-0078D6)](os/windows/README.md) |
| [![JankyBorders](https://img.shields.io/badge/JankyBorders-48484A)](os/macos/borders/bordersrc) | [![Krohnkite](https://img.shields.io/badge/Krohnkite-A81D33)](os/linux/kde/README.md#tiling) | [![Wofi](https://img.shields.io/badge/Wofi-1793D1)](os/linux/wayland/wofi) | [![winget (planned)](https://img.shields.io/badge/winget-planned-0078D6)](os/windows/README.md) |
| [![Hammerspoon](https://img.shields.io/badge/Hammerspoon-48484A)](os/macos/hammerspoon/README.md) | [![Fuzzel](https://img.shields.io/badge/Fuzzel-A81D33)](os/linux/wayland/fuzzel) | [![Mako](https://img.shields.io/badge/Mako-1793D1)](os/linux/wayland/mako) |  |
| [![Homebrew](https://img.shields.io/badge/Homebrew-48484A?logo=homebrew&logoColor=white)](os/macos/packages/homebrew/README.md) | [![APT](https://img.shields.io/badge/APT-A81D33)](os/linux/debian/debian-apps.md#apt-packages) | [![pacman](https://img.shields.io/badge/pacman-1793D1)](os/linux/packages/README.md) |  |

Herramientas con configuración compartida entre sistemas:

[![Kitty](https://img.shields.io/badge/Kitty-784421?logo=kitty&logoColor=white)](shared/kitty/README.md)
[![Neovim](https://img.shields.io/badge/Neovim-57A143?logo=neovim&logoColor=white)](shared/nvim/README.md)
[![Zsh](https://img.shields.io/badge/Zsh-F15A24?logo=zsh&logoColor=white)](shared/zsh/README.md)
[![Starship](https://img.shields.io/badge/Starship-DD0B78?logo=starship&logoColor=white)](shared/starship/README.md)
[![tmux](https://img.shields.io/badge/tmux-1BB91F?logo=tmux&logoColor=white)](shared/tmux/README.md)
[![VS Code](https://img.shields.io/badge/VS_Code-007ACC)](shared/vscode/README.md)
[![Yazi](https://img.shields.io/badge/Yazi-7C3AED)](shared/yazi/README.md)
[![Lazygit](https://img.shields.io/badge/Lazygit-7C3AED)](shared/lazygit/README.md)
[![btop](https://img.shields.io/badge/btop-7C3AED)](shared/btop/README.md)
[![fastfetch](https://img.shields.io/badge/fastfetch-7C3AED)](shared/fastfetch/README.md)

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
