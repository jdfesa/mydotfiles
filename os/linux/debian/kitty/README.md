# Kitty on Debian

Entrypoint de Kitty para Debian, compartido por las sesiones
[Plasma](../../kde/README.md) y [Sway](../../sway/README.md). Combina dos
capas existentes sin modificarlas:

- los modificadores y atajos del [entrypoint Linux](../../kitty/README.md)
  (`kitty_mod super+alt`, `Ctrl+Shift+C/V`, navegación hacia Neovim y tmux),
  que a su vez carga la base `shared/kitty/common.conf`, más la navegación de
  pestañas con `hjkl` descrita en [Debian Shortcuts](../shortcuts.md);
- la [apariencia de macOS](../../../macos/kitty/README.md#appearance): paleta,
  opacidad y estela Blaze.

La fuente es MesloLGM Nerd Font Mono a 11.5, en lugar de JetBrains Mono a 15
de la base compartida. Meslo deriva de Menlo y se parece más a la terminal de
macOS. macOS calcula los puntos a 72 dpi y Linux a 96, así que 11.5 aquí se ve
de un tamaño parecido a 15 en macOS. Kitty trae los íconos de Nerd Font
incorporados, por lo que los de Starship se ven con cualquier fuente.

A diferencia de macOS, Debian conserva la barra de título de la ventana. En
Plasma, `hide_window_decorations yes` obliga a Kitty a usar decoraciones propias
y la ventana queda sin barra para moverla; con `no`, la barra la dibuja KWin.

Arch sigue usando solo el entrypoint Linux, con su paleta propia. Un cambio en
`os/macos/kitty/appearance.conf` también se aplica en Debian.

La capa [`debian-kitty`](../../../../profiles/layers/debian-kitty.links) enlaza
el entrypoint como `~/.config/kitty/kitty.conf` junto con `pass_keys.py`; la
incluyen `debian-kde` y `debian-sway`.

## Requirements

| Dependencia | Motivo | Instalación |
|---|---|---|
| Kitty ≥ 0.49 | `custom_shaders` de la estela Blaze; Debian 13 empaqueta 0.41 | [binario oficial en `~/.local`](../debian-apps.md#kitty) |
| MesloLGM Nerd Font Mono | `font_family` del entrypoint de Debian | [Nerd Fonts en `~/.local`](../debian-apps.md#font) |
| Zsh | la base abre `zsh --login` | [`install-apps.sh`](../debian-apps.md#apt-packages) |

`~/.local/bin` tiene que estar en el `PATH` de la sesión gráfica, no solo en el
del shell.

## Apply

Desde la raíz del clon:

```bash
scripts/link --dry-run debian-kde
scripts/link debian-kde
scripts/doctor debian-kde
```

El perfil también enlaza `~/.config/starship.toml` y `~/.zshrc`. Para que Kitty
sea la terminal predeterminada de Plasma, consulta
[Default Terminal](../../kde/README.md#default-terminal).

## Verification

```bash
kitty --version
python3 scripts/test-linux-terminal KittyTests
kitty --detach
```

`KittyTests` comprueba, sin abrir ventanas, que el entrypoint cargue sin errores,
aplique la apariencia de macOS y conserve los atajos de Linux. `kitty --detach`
abre una ventana nueva sin cerrar las existentes: fondo translúcido, barra de
título de Plasma, pestañas powerline arriba y estela magenta al mover el cursor
en una aplicación TUI. Las decoraciones no cambian al recargar la configuración:
hay que abrir una ventana nueva.
