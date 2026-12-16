# Debian

Esta carpeta se reserva para diferencias de Debian, como paquetes de APT y
rutas propias de la distribución. No hay instalador de paquetes, inventario
de hardware ni configuración gráfica desplegada por estos perfiles.

## Profile Tree

```text
debian-workstation            → layers/shared-terminal → ~/.config/starship.toml
├── debian-kde                → KDE Plasma sobre Wayland
└── debian-sway               → Sway sobre Wayland (opcional)
```

Los dos perfiles de sesión incluyen la misma base. Por ahora **solo enlazan
la configuración de Starship**: no instalan el programa, no lo activan en el
shell ni cambian la sesión de inicio. El enlace es idéntico para ambas sesiones.
El perfil de [Plasma](../kde/README.md) no requiere [Sway](../sway/README.md)
ni viceversa.

## First Check on Debian

Desde la raíz del clon sincronizado, comprueba la distribución, la sesión y
los destinos sin modificar el equipo:

```sh
uname -snrm
grep -E '^(ID|VERSION_ID)=' /etc/os-release
printf '%s / %s\n' "$XDG_SESSION_TYPE" "$XDG_CURRENT_DESKTOP"
command -v starship
scripts/profile-resolve debian-kde
scripts/link --dry-run debian-kde
scripts/doctor debian-kde
```

Si Starship no está instalado o ya existe una configuración local, revisa
primero las dependencias o el conflicto. No uses `--repair` para cambiar de
sesión. Antes de aplicar, confirma también que el destino bajo `~/.config`
corresponda a la ruta que usa el programa en esa máquina.

## Adding Components

- Comprueba versiones, rutas y paquetes en Debian. No ejecutes los scripts de
  [Arch](../arch/README.md) ni copies listas de `pacman` como manifiestos de APT.
- Agrega a `debian-workstation` solo herramientas válidas para ambas sesiones.
  Reutiliza capas existentes cuando todas sus entradas sean compatibles.
- Reserva cada ajuste gráfico para su perfil. Si ambos necesitan el mismo
  destino, comparte una única fuente o selecciona la variante desde la sesión;
  no alternes enlaces en el mismo `$HOME`.
- Prueba ambos perfiles juntos en un hogar temporal como en
  [CI](../../../.github/workflows/lint.yml). Verifica después cada sesión
  por separado en Debian antes de registrar un despliegue en [hosts](../../../hosts/README.md).
