# Btop

Configuracion para [btop](https://github.com/aristocratos/btop), monitor de sistema en terminal.

## Estado

Activo y enlazado desde `~/.config/btop` hacia `~/mydotfiles/shared/btop`.

## Que aporta

- Tema personalizado en `themes/btop-theme.theme`.
- Navegacion con teclas Vim.
- Vista de CPU, memoria, red y procesos.
- Configuracion orientada a terminales con TrueColor.

## Instalacion

```bash
brew install btop
```

## Activacion

```bash
ln -s ~/mydotfiles/shared/btop ~/.config/btop
```

En esta maquina la carpeta previa quedo respaldada en
`~/.config/btop.bak-before-mydotfiles`. La fuente de verdad queda en
`~/mydotfiles/shared/btop`.

## Notas

`show_cpu_watts = false` queda desactivado para evitar warnings o permisos extra en macOS. Se puede activar mas adelante si el equipo lo soporta bien.

## Debian

Debian 13 trae btop 1.3.2 por APT, y btop reescribe su configuración cuando el
archivo es de otra versión: con esta carpeta enlazada cambiaría la de macOS (1.4.5).
Por eso Debian usa [`btop.conf`](../../os/linux/debian/btop/btop.conf), la misma
configuración convertida por btop 1.3.2, con un preset más al final: `cpu:0:default`,
solo el recuadro de la CPU. La [barra superior](../../os/linux/wayland/quickshell/README.md)
lo abre con `btop -p 4`.

El perfil `debian-workstation` enlaza ese archivo y el tema, no la carpeta:
`~/.config/btop` queda como carpeta local, donde btop escribe su registro. Un ajuste
nuevo se agrega en las dos configuraciones.
