# Contributing on Debian

Reglas para cambiar la parte de Debian del repo. Se suman a las de
[`CONTRIBUTING.md`](../../../CONTRIBUTING.md); en una sesión de Plasma se lee además la
[guía de KDE](../kde/CONTRIBUTING.md). Qué contiene esta carpeta y cómo se usa está en
el [README](README.md).

## Scope

Debian 13 (`trixie`) en amd64 es una estación de trabajo de uso diario. La sesión
validada es KDE Plasma 6.3 sobre Wayland; Sway es un perfil opcional sin validación
nativa. Esta carpeta guarda solo lo exclusivo de Debian: paquetes, rutas propias de la
distribución y su inventario. Lo de la sesión vive en su módulo (`os/linux/kde/`,
`os/linux/sway/`) y la infraestructura Wayland, en `os/linux/wayland/`; ver
[Linux Layers](../README.md#linux-layers).

## Stability First

Debian se eligió para que esta máquina sea estable. Ante dos formas de lograr lo mismo,
se toma la que menos cambia el sistema:

1. Un paquete de los repositorios de Debian, incluido `trixie-backports` solo si el
   paquete no existe en otra fuente.
2. Un release oficial del proyecto, instalado sin `sudo` en el directorio personal
   (`~/.local`, `~/.icons` o el que el programa exija), con su versión fija y su checksum
   o firma verificados.
3. Una aplicación gráfica de Flathub, instalada para el usuario y sin `sudo`, si su
   paquete parte del release oficial del proyecto. Flatpak comprueba la firma y la
   actualiza sin tocar las bibliotecas del sistema.
4. Si hace falta `sudo` o compilar contra bibliotecas del sistema: un paquete `.deb`
   propio que APT registre y pueda quitar, construido desde un commit fijo y con la
   dependencia exacta de lo que necesita, como
   [Rounded Corners](debian-apps.md#rounded-corners).

No se agregan repositorios de APT de terceros ni se instalan archivos sueltos en `/usr`.
Si no queda otra opción, se acuerda antes y se documenta el motivo.

## Installing a Tool

Toda herramienta que se instala se registra en
[`debian-apps.md`](debian-apps.md), en su lugar del orden de instalación y con su
comando, aunque no se pueda automatizar. En el mismo cambio se agrega a
[`install-apps.sh`](install-apps.sh):

- un paquete APT estable, a la lista `packages`, que el script instala;
- una aplicación de Flathub, a la lista `flatpaks`, que el script instala sin fallar si
  Flathub no responde;
- otra descarga de terceros, cuyo formato puede cambiar, solo como comprobación con
  `report_manual`, que informa sin instalar ni fallar.

Cada instalación manual documenta la versión, el comando de descarga y la verificación:
`sha256sum -c` con el checksum calculado o publicado, o `gpg --verify` con la huella de
la clave, usando un keyring temporal. Si el proyecto no publica checksum, se revisa el
contenido del archivo antes de calcularlo y se dice en la documentación.

`install-apps.sh` tiene que seguir funcionando sin errores en un sistema nuevo.
Verifícalo antes de publicar:

```bash
os/linux/debian/install-apps.sh          # modo plan: no cambia nada
scripts/lint-shell
```

## Keyboard Shortcuts

Todo atajo de teclado que se agregue o cambie se registra en
[`shortcuts.md`](shortcuts.md) en el mismo cambio, con la aplicación y el archivo donde
se define. Los atajos de Plasma se aplican con un script; ver la
[guía de KDE](../kde/CONTRIBUTING.md#keyboard-shortcuts).

## Profiles and Verification

| Perfil | Uso |
|---|---|
| `debian-workstation` | base de terminal: Zsh y Starship |
| `debian-kde` | Plasma sobre Wayland; el perfil aplicado en la estación de trabajo |
| `debian-sway` | Sway, opcional |

```bash
scripts/profile-resolve debian-kde       # qué enlaza el perfil
scripts/link --dry-run debian-kde        # qué cambiaría
scripts/doctor debian-kde                # estado de los enlaces aplicados
```

[`lint.yml`](../../../.github/workflows/lint.yml) guarda la lista exacta de enlaces de los
tres perfiles. Un enlace que se agrega o se quita en un perfil de Debian se actualiza ahí
en el mismo cambio, o la validación de GitHub falla.

## Recovery Path

El orden para reconstruir la máquina desde un clon limpio es el de
[`debian-apps.md`](debian-apps.md): paquetes de APT, instalaciones manuales y después la
[configuración](debian-apps.md#configuration), paso por paso. Un cambio que agrega un
paso a ese recorrido lo agrega también ahí. Los pasos que dependen de una cuenta, como
vincular Dropbox, se describen sin datos de la cuenta.
