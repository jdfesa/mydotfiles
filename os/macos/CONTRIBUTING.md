# Contributing on macOS

Reglas para cambiar la parte de macOS del repo. Se suman a las de
[`CONTRIBUTING.md`](../../CONTRIBUTING.md). Qué contiene esta carpeta y cómo se usa está
en el [README](README.md).

## Scope

macOS corre en [`main-workstation`](../../docs/machines/main-workstation.md), el
Hackintosh de uso diario y el entorno de **producción**: trabajo, universidad, notas y
presentaciones. Una falla puede costar uno o dos días de reinstalación, así que aquí se
cambia lo mínimo y con más controles que en cualquier otro sistema. El perfil aplicado es
`macos-main`.

## Production Rules

- Durante una refactorización del repo no se aplican perfiles, no se reparan symlinks, no
  se instalan paquetes ni se reinician servicios en esta máquina.
- Editar archivos versionados no autoriza a ejecutar `scripts/link`.
- Un cambio operativo requiere una necesidad concreta, un backup verificado, una
  previsualización (`scripts/link --dry-run`) y una aprobación separada.
- Las pruebas de Linux, Hyprland y plugins pertenecen al host canary, no a esta máquina.
- `macos-main` se mantiene compatible hasta una migración planificada de forma explícita.

El detalle de los niveles de riesgo está en
[Workstation Lifecycle](../../docs/WORKSTATION_LIFECYCLE.md).

## Installing a Tool

Los paquetes, aplicaciones y fuentes se declaran en los `Brewfile` de
[Homebrew](packages/homebrew/README.md), por capas: `00-base`, `10-essential`,
`15-nice-to-haves` y `20-optional`. Una herramienta nueva se agrega a la capa que le
corresponde y se valida contra este entorno antes de instalarla; no se ejecuta una capa
entera a ciegas. La configuración de cada herramienta se documenta en su módulo cuando no
vive en Homebrew.

## Where a Setting Goes

- Lo que solo existe en macOS (AeroSpace, Sketchybar, Hammerspoon, JankyBorders) vive en
  `os/macos/<tool>/`.
- Lo que se comparte con Linux (Kitty, Neovim, Zsh, Starship y otras) vive en
  `shared/<tool>/`; un cambio ahí afecta también a los perfiles de Linux, así que se
  comprueba con la validación de esos perfiles.
- Los archivos locales ignorados, como `shared/zsh/local.zsh`, se crean desde su ejemplo
  y nunca contienen secretos versionados.

## Verification

```bash
scripts/doctor macos-main                # solo lectura
scripts/link --dry-run --repair macos-main
```

La reconstrucción completa en una Mac nueva está en [Restore macOS](../../docs/RESTORE.md).
