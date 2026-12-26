# Debian

Esta carpeta se reserva para diferencias de Debian, como paquetes de APT y
rutas propias de la distribución. [`debian-apps.md`](debian-apps.md) registra
cada herramienta instalada, en orden, con su comando; [`install-apps.sh`](install-apps.sh)
instala las que vienen de APT y de Flathub. No hay inventario de hardware. Los perfiles de
sesión despliegan [Kitty](kitty/README.md) y [Fuzzel](../wayland/fuzzel/fuzzel.ini),
iguales en Plasma y en Sway; los atajos están en [Debian Shortcuts](shortcuts.md).
Las reglas para cambiar esta parte están en [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Profile Tree

```text
debian-workstation            → layers/shared-terminal → ~/.config/starship.toml
│                             → ~/.zshrc, ~/.zprofile
├── debian-kde                → KDE Plasma sobre Wayland + layers/debian-kitty, layers/debian-fuzzel
│                             → ~/.local/share/applications/fuzzel.desktop
│                             → ~/.local/share/applications/power-mode.desktop
│                             → ~/.local/share/applications/screenshot.desktop
│                             → ~/.local/share/kwin/scripts/occupied-desktops/
│                             → ~/.config/quickshell/bar
│                             → ~/.config/autostart/quickshell-bar.desktop
│                             → ~/.local/share/applications/quickshell-bar.desktop
│                             → ~/.var/app/com.visualstudio.code/config/Code/User/settings.json
│                             → ~/.var/app/com.visualstudio.code/data/node_modules/bin/{php,composer}
└── debian-sway               → Sway sobre Wayland (opcional) + layers/debian-kitty, layers/debian-fuzzel
```

Los dos perfiles de sesión incluyen la misma base, con Starship y Zsh, y la
mismas capas de Kitty y Fuzzel. Enlazan configuración, pero **no instalan programas** ni
cambian la sesión de inicio: los programas se instalan según
[Debian Apps](debian-apps.md). El shell de login
se cambia aparte, como indica [Login Shell](#login-shell). Los enlaces de
la base y de esas capas son idénticos para ambas sesiones; la
[barra superior](../wayland/quickshell/README.md) es solo de Plasma.
El perfil de [Plasma](../kde/README.md) no requiere [Sway](../sway/README.md)
ni viceversa.

## First Check on Debian

Desde la raíz del clon sincronizado, comprueba la distribución, la sesión y
los destinos sin modificar el equipo:

```sh
uname -snrm
grep -E '^(ID|VERSION_ID)=' /etc/os-release
printf '%s / %s\n' "$XDG_SESSION_TYPE" "$XDG_CURRENT_DESKTOP"
command -v starship zsh kitty
scripts/profile-resolve debian-kde
scripts/link --dry-run debian-kde
scripts/doctor debian-kde
```

Si Starship no está instalado o ya existe una configuración local, revisa
primero las dependencias o el conflicto. No uses `--repair` para cambiar de
sesión. Antes de aplicar, confirma también que el destino bajo `~/.config`
corresponda a la ruta que usa el programa en esa máquina.

## Login Shell

Con Zsh y Starship instalados por [`install-apps.sh`](debian-apps.md#apt-packages),
Zsh pasa a ser el shell de login:

```sh
chsh -s /usr/bin/zsh
```

El cambio se aplica al volver a iniciar sesión. SDDM inicia Plasma a través del
shell de login, y zsh no lee `~/.profile`, que es donde Debian agrega
`~/.local/bin` al `PATH`. Por eso el perfil enlaza [`zsh/zprofile`](zsh/zprofile)
como `~/.zprofile`, que carga `~/.profile` en modo `sh`. Para comprobarlo después
de iniciar sesión:

```sh
getent passwd "$USER" | cut -d: -f7
command -v kitty gh starship
```

## Adding Components

- Comprueba versiones, rutas y paquetes en Debian. No ejecutes los scripts de
  [Arch](../arch/README.md) ni copies listas de `pacman` como manifiestos de APT.
- Registra cada herramienta en [Debian Apps](debian-apps.md#adding-a-tool);
  `install-apps.sh` instala solo los paquetes APT estables y las aplicaciones de Flathub.
- Agrega a `debian-workstation` solo herramientas válidas para ambas sesiones.
  Reutiliza capas existentes cuando todas sus entradas sean compatibles.
- Reserva cada ajuste gráfico para su perfil. Si ambos necesitan el mismo
  destino, comparte una única fuente o selecciona la variante desde la sesión;
  no alternes enlaces en el mismo `$HOME`.
- Prueba ambos perfiles juntos en un hogar temporal como en
  [CI](../../../.github/workflows/lint.yml). Verifica después cada sesión
  por separado en Debian antes de registrar un despliegue en [hosts](../../../hosts/README.md).
