# Repository Roadmap

Este documento resume las capacidades versionadas y las prioridades de evolución
del repositorio. Las tareas concretas y sus criterios de cierre viven en
[TODO.md](TODO.md); la instalación y la verificación se documentan junto a cada
herramienta. El historial de Git conserva los estados anteriores.

La presencia de una configuración o de un paquete en un manifiesto no acredita
su instalación ni su despliegue en todas las máquinas. Los destinos se declaran
en [perfiles](profiles/README.md), y la promoción entre sistemas sigue el
[ciclo de vida de las workstations](docs/WORKSTATION_LIFECYCLE.md).

## Established Capabilities

Estas capacidades ya tienen fuentes o procedimientos versionados; no son
instalaciones pendientes del roadmap.

| Capacidad | Estado y evidencia |
|---|---|
| Shell y utilidades CLI | Zsh integra Starship, `eza`, `bat`, `ripgrep`, `fzf` y `zoxide`; véase [Zsh](shared/zsh/README.md). |
| Entorno de ventanas macOS | AeroSpace, Sketchybar y Borders tienen fuentes bajo `os/macos/` y destinos en el [perfil macOS](profiles/macos-main.links). La [distribución numérica 1–5](os/macos/aerospace/WORKSPACES.md) está en prueba y requiere aceptación de uso real; no acredita despliegue. |
| Terminales | [Ghostty](shared/ghostty/README.md) tiene configuración compartida; Kitty separa sus entrypoints de [macOS](os/macos/kitty/README.md) y [Linux](os/linux/kitty/README.md). La [apariencia macOS](os/macos/kitty/README.md#appearance) tiene paleta y estela Blaze propias (Kitty ≥ 0.49); [Debian](os/linux/debian/kitty/README.md) la reutiliza y Arch conserva la apariencia Linux. |
| Sesiones de terminal | [Tmux](shared/tmux/README.md) tiene capas macOS/Linux, guías de uso diario, entrenamiento y recuperación de disposiciones. |
| Git y navegación | [Lazygit](shared/lazygit/README.md) y [Yazi](shared/yazi/README.md) tienen configuración y destinos en los perfiles macOS y Arch. |
| Monitorización | [Btop](shared/btop/README.md) y [Fastfetch](shared/fastfetch/README.md) tienen fuentes compartidas y destinos declarados por perfil. |
| Editores | [Neovim/LazyVim](shared/nvim/README.md) vive en `shared/nvim/` y configura [diagnósticos PHP con Intelephense](shared/nvim/README.md#php-diagnostics), cuya instalación y conexión deben verificarse por máquina; [VS Code](shared/vscode/README.md) mantiene una configuración propia. No se presupone una migración completa entre editores. |
| Paquetes macOS | Hay [Brewfiles por capas](os/macos/packages/homebrew/README.md). Su existencia está resuelta; el curado y la comprobación de recuperación siguen siendo trabajo independiente. |
| Despliegue de dotfiles | Los [perfiles y capas](profiles/README.md) se resuelven, enlazan y diagnostican con los [scripts del repositorio](scripts/README.md), sin depender de Stow. |
| Debian | [Base y perfiles de sesión](os/linux/debian/README.md) para Plasma y Sway opcional. Seleccionan Starship, Zsh, Kitty con la apariencia de macOS y Fuzzel como lanzador; los atajos de Plasma se aplican con un script. [Debian Apps](os/linux/debian/debian-apps.md) registra la instalación de cada herramienta y un script instala los paquetes APT estables y las aplicaciones de Flathub. En Plasma, la [barra superior](os/linux/wayland/quickshell/README.md) de Quickshell muestra el estado del equipo, la bandeja y las notificaciones, y elige los dispositivos de audio; el panel inferior es un [dock](os/linux/kde/README.md#dock) que se oculta solo y Krohnkite acomoda las ventanas en [mosaico](os/linux/kde/README.md#tiling), con las [esquinas redondeadas](os/linux/kde/README.md#window-corners) y la activa marcada con un borde, pendientes de [comprobar tras reiniciar](TODO.md#desktop-trial). |
| Verificación automatizada | [CI](.github/workflows/lint.yml) ejecuta ShellCheck, validadores, reconstrucción de perfiles en hogares aislados y pruebas de terminal Linux. |

## Current Focus

Las prioridades actuales no implican despliegues automáticos:

1. Mantener explícita la sincronización desde GitHub antes de cualquier trabajo
   en cada máquina, según [CONTRIBUTING.md](CONTRIBUTING.md#cross-machine-synchronization).
2. Separar capacidades existentes, tareas pendientes e ideas todavía no
   aprobadas, con evidencia enlazada y criterios de cierre en [TODO.md](TODO.md).
3. Normalizar los README de herramientas: cuerpo en español, títulos en inglés,
   fuente canónica, perfil, dependencias y verificación reproducible.
4. Alinear la documentación de restauración y los manifiestos sin presentar un
   inventario importado como una recuperación completa ya validada.
5. Validar primero la base de Debian en Plasma sobre Wayland y evaluar Sway
   por separado, sin sustituir la sesión existente.

## Future Capabilities

Estas líneas no autorizan instalaciones ni migraciones. Cada implementación
requiere un alcance propio, validación y aceptación antes de integrarse.

| Línea | Límite y criterio de avance |
|---|---|
| Recuperación reproducible | Curar dependencias y demostrar una restauración desde un entorno limpio, con secretos recuperables por separado; referencia: [Restore macOS](docs/RESTORE.md). |
| Calificación de Arch | Mantener el canary y documentar compatibilidad, uso sostenido y recuperación antes de promover cambios; referencia: [Workstation Lifecycle](docs/WORKSTATION_LIFECYCLE.md). |
| Provisioning de workstation | Ansible es candidato para paquetes, servicios y archivos privilegiados, no para duplicar el ownership de los dotfiles; requiere un piloto aislado según [ADR 0008](docs/adr/0008-separate-dotfile-deployment-from-workstation-provisioning.md). |
| Windows | Definir perfiles y automatización solo cuando exista validación nativa y una estrategia de privilegios; referencia: [Windows](os/windows/README.md). |

## Candidates And Boundaries

- **Atuin y otras utilidades opcionales:** permanecen como ideas en
  [Brew and Shell Ideas](os/macos/packages/homebrew/IDEAS.md). Antes de adoptar
  hooks de shell o sincronización de historial, definir necesidad, solapamientos
  y privacidad. No equivalen a tareas de instalación aprobadas.
- **Chezmoi:** un piloto no encontró un beneficio claro frente a los perfiles y
  symlinks, que siguen siendo el mecanismo productivo; ver
  [ADR 0011](docs/adr/0011-remove-openspec-and-the-chezmoi-pilot.md).
- **Stow, Yabai, Warp y frameworks de Zsh:** no tienen una adopción programada en
  este roadmap. Una reconsideración debe justificar una necesidad concreta y
  documentar convivencia o sustitución, verificación y recuperación.
- **Krohnkite y KDE Rounded Corners:** candidatos para el mosaico y las esquinas
  de las ventanas en Plasma. Se prueban en Debian según las
  [tareas del escritorio](TODO.md#desktop-trial) antes de sumarlos al perfil.
- **Plugins y nuevas capas de Hyprland:** se ensayan en el canary; no se activan
  implícitamente en perfiles estables ni se trasladan a macOS.

## Maintenance Rules

Actualizar este documento y las tareas afectadas cuando cambie una capacidad.
Enlazar a las fuentes canónicas en lugar de duplicar comandos de instalación.
No conservar como pendientes herramientas ya incorporadas ni marcar una
capacidad como desplegada en todas las máquinas por su sola presencia en Git.
El flujo de ramas, revisión e integración se define en
[CONTRIBUTING.md](CONTRIBUTING.md#documentation-maintenance).
