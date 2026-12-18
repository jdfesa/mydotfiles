# Profiles

Los perfiles describen capacidades instalables. No representan una maquina
fisica y no contienen copias de configuraciones. Una computadora concreta se
registra bajo `hosts/` y selecciona uno o mas perfiles compatibles.

## Manifest Syntax

Una entrada relaciona una fuente canonica con un destino:

```text
ruta/relativa/al/repo|$HOME/ruta/de/destino
```

Un perfil tambien puede incluir otro manifiesto:

```text
@include layers/shared-workstation
@include layers/linux-hyprland-wayland
```

El nombre del include es relativo a `profiles/` y omite `.links`.
`scripts/profile-resolve` genera un manifiesto plano y rechaza:

- includes ciclicos o inexistentes;
- fuentes ausentes o fuera del repositorio;
- destinos fuera de `$HOME`;
- dos fuentes distintas para el mismo destino.

Una misma relacion repetida por dos caminos se deduplica sin error.

## Layers And Installable Profiles

`profiles/layers/` contiene fragmentos reusables; no son hosts ni fuentes de
configuracion. Los perfiles superiores expresan roles completos:

| Perfil | Responsabilidad |
|---|---|
| `macos-main` | Contrato activo del Hackintosh de produccion |
| `arch-workstation` | Base Arch de usuario, sin elegir X11 o Wayland |
| `arch-vscode` | Ajuste opcional de fuente para el terminal de [VS Code](../shared/vscode/README.md#arch-linux) |
| `arch-dwm` | Base Arch más DWM y utilidades X11 |
| `arch-hyprland` | Base Arch más Hyprland y utilidades Wayland |
| `arch-hyprland-quattro-lab` | Hyprland estable más una sesion Lua Quattro canary aislada |
| `arch-hyprland-preview` | Subconjunto canary ya aplicado en el laboratorio |
| `debian-workstation` | Base mínima sin sesión gráfica: Starship y Zsh |
| `debian-kde` | Base Debian para Plasma sobre Wayland, con [Kitty](../os/linux/debian/kitty/README.md), Fuzzel y la [barra superior](../os/linux/wayland/quickshell/README.md) |
| `debian-sway` | Base Debian para Sway opcional, con la misma configuración de Kitty y Fuzzel |

`arch-desktop` es un alias de compatibilidad para el antiguo perfil DWM. El
hostname remoto puede seguir siendo `arch-desktop`, pero la automatizacion nueva
debe usar nombres funcionales.

Los [perfiles de Debian](../os/linux/debian/README.md) no incluyen perfiles
de Arch. KDE y Sway comparten el mismo `$HOME`: cada destino debe tener una
única fuente compatible. El resolver detecta conflictos dentro de un perfil;
la [prueba de convivencia](../.github/workflows/lint.yml) enlaza ambos sin
`--repair` en el mismo hogar temporal.

## Commands

Resolver sin modificar el sistema:

```sh
scripts/profile-resolve arch-hyprland
scripts/validate-profiles
```

Diagnosticar un perfil aplicado:

```sh
scripts/doctor arch-hyprland-preview
```

Previsualizar antes de aplicar:

```sh
scripts/link --dry-run --repair arch-hyprland
```

Aplicar, creando los enlaces ausentes y reparando los que apuntan a rutas antiguas:

```sh
scripts/link --repair arch-hyprland
```

El linker nunca reemplaza un archivo o directorio real. `--repair` solo cambia
symlinks incorrectos. Si un destino existe y no es un symlink, se detiene para permitir
una revisión y un respaldo manual.

## Moving A Configuration

Para mover una configuracion activa:

1. Registrar su enlace actual en el perfil.
2. Ejecutar `scripts/doctor <profile>` y obtener cero errores.
3. Mover la fuente a su ubicacion canonica.
4. Actualizar rutas internas y documentacion.
5. Actualizar el origen en el perfil.
6. Ejecutar `scripts/link --dry-run --repair <profile>`.
7. Reparar los enlaces y volver a ejecutar `scripts/doctor <profile>`.
8. Validar la aplicacion afectada antes de migrar la siguiente.

No se borran configuraciones o scripts encontrados en una maquina remota antes
de leerlos, clasificarlos y conservar un rollback.

## Adding A Tool

1. Crear una unica fuente en `shared/<tool>/` u `os/<system>/<tool>/`.
2. Decidir que capacidad consume la herramienta.
3. Agregar el enlace a una capa existente solo si comparte su ciclo de vida;
   de lo contrario, crear una capa pequena y cohesiva.
4. Ejecutar `scripts/validate-profiles`.
5. Probar el perfil completo dentro de un `$HOME` temporal.
6. Aplicar primero en el host canary y promoverlo solo despues de validacion.

No agregar una herramienta a `macos-main` solamente porque existe en Arch ni
viceversa. La pertenencia depende de una necesidad real y probada.
