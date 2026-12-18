# macOS

Configuraciones, scripts y administracion de paquetes que solo tienen sentido
en macOS.

Contenido inicial:

- `aerospace/`: window manager;
- `borders/`: JankyBorders;
- `hammerspoon/`: automatizaciones Lua;
- `sketchybar/`: barra de estado;
- `packages/homebrew/`: manifiestos de Homebrew.

Las herramientas compartidas con GNU/Linux o Windows pertenecen a `shared/`, no
a esta carpeta.

## Active Layer

- [AeroSpace](aerospace/README.md)
- [Sketchybar](sketchybar/README.md)
- [Hammerspoon](hammerspoon/README.md)
- JankyBorders: [`borders/`](borders/bordersrc)
- [Homebrew](packages/homebrew/README.md)

Las herramientas compartidas activas incluyen Kitty, Ghostty, Neovim, Zsh, Starship,
VS Code, Btop, Yazi, Lazygit, Gh Dash, Sesh, Fastfetch, RTK y Engram, todas bajo
[`shared/`](../../shared/). Las reglas para cambiar esta parte están en
[`CONTRIBUTING.md`](CONTRIBUTING.md) y la reconstrucción completa, en
[Restore macOS](../../docs/RESTORE.md).
