# Repository Tasks

Tareas concretas de mantenimiento del repositorio. Las prioridades generales
viven en [ROADMAP.md](ROADMAP.md); las reglas de trabajo, en
[CONTRIBUTING.md](CONTRIBUTING.md). Este archivo no sustituye los procedimientos técnicos ni
los ADR.

## Status Rules

- `[ ]` indica trabajo pendiente o una decisión todavía sin cerrar; `[x]`
  indica que existe el resultado descrito y su evidencia enlazada.
- Una casilla describe el contenido de la revisión consultada. La integración
  en `main` la confirma el PR; un despliegue real necesita evidencia propia.
- Cada tarea debe tener alcance, motivo y criterio de cierre. Las decisiones
  pendientes no autorizan por sí solas cambios de configuración.
- No registrar como tareas compartidas archivos temporales locales, residuos
  ignorados o supuestos faltantes sin verificarlos en la fuente actual.

## Documentation

- [ ] **Normalizar los README de herramientas.**
  - Alcance inicial: [Ghostty](shared/ghostty/README.md),
    [Btop](shared/btop/README.md), [Fastfetch](shared/fastfetch/README.md) y
    [VS Code](shared/vscode/README.md). Los cuatro ya existen; no hay que
    crearlos de nuevo.
  - Motivo: hay cuerpos en inglés, títulos en español y contenido que describe
    pruebas o estados locales en lugar de un contrato técnico reproducible.
  - Cierre: cuerpo en español, títulos en inglés y explicación de fuente,
    destinos por perfil, dependencias y verificación; sin referencias privadas.

- [ ] **Alinear los ejemplos de activación con el flujo de perfiles.**
  - Alcance inicial: [Btop](shared/btop/README.md) y
    [Fastfetch](shared/fastfetch/README.md), que aún muestran enlaces manuales.
  - Motivo: el mecanismo compartido de despliegue ya resuelve fuentes,
    conflictos y destinos; los ejemplos no deben omitir esas protecciones.
  - Cierre: enlazar el procedimiento de perfiles, previsualización y diagnóstico;
    comprobar las rutas contra los manifiestos sin aplicar cambios en `$HOME`.

- [ ] **Precisar el alcance validado de la recuperación macOS.**
  - Alcance: [Restore macOS](docs/RESTORE.md), el
    [README de Homebrew](os/macos/packages/homebrew/README.md) y los
    [inventarios](docs/inventory/README.md).
  - Motivo: existen manifiestos por capas, pero su propia documentación indica
    que contienen una base importada pendiente de curado.
  - Cierre documental: distinguir dependencias necesarias, opcionales y
    referencias históricas; identificar qué validaciones de recuperación tienen
    evidencia y cuáles siguen pendientes. Curar paquetes o ejecutar una
    restauración se aborda en un cambio separado.

## Desktop Trial

- [ ] **Validar los perfiles en la máquina Debian.**
  - Alcance: [base y Plasma sobre Wayland](os/linux/debian/README.md) primero;
    [Sway](os/linux/sway/README.md) solo si se decide instalarlo.
  - Motivo: las pruebas de enlaces aisladas no confirman versiones, rutas,
    paquetes ni compatibilidad de los servicios gráficos del equipo.
  - Cierre: documentar el inventario sin secretos y las dependencias comprobadas,
    revisar los destinos locales antes de enlazar y verificar el perfil en
    Plasma. Si se incorpora Sway, comprobar ambas sesiones con el mismo usuario
    sin reemplazar enlaces ni activar servicios de una en la otra.

- [x] **Completar la barra superior de Plasma y retirar el panel inferior.**
  - Resultado: la [barra de Quickshell](os/linux/wayland/quickshell/README.md) muestra la
    bandeja, las notificaciones y el modo de energía, que también cambia con `Meta+B`. El
    panel inferior pasó a ser un [dock](os/linux/kde/README.md#dock) que se oculta solo y
    hace de lista de ventanas, por lo que la barra no necesita una.
  - Evidencia: [`setup-bar.sh`](os/linux/kde/setup-bar.sh) y
    [`setup-dock.sh`](os/linux/kde/setup-dock.sh), aplicados en Debian 13 con Plasma 6.3.
    Las notificaciones las recibe la barra, y `Meta+V` conserva el historial del
    portapapeles.

- [x] **Activar Krohnkite para el mosaico de ventanas en Plasma.**
  - Resultado: las ventanas se acomodan en [mosaico](os/linux/kde/README.md#tiling), con
    [atajos](os/linux/debian/shortcuts.md#window-tiling) sin conflictos con Kitty ni con
    Plasma e [instalación](os/linux/debian/debian-apps.md#krohnkite) reproducible.
  - Evidencia: [`setup-tiling.sh`](os/linux/kde/setup-tiling.sh) y
    [`apply-shortcuts.sh`](os/linux/kde/apply-shortcuts.sh), aplicados y en uso en la misma
    sesión, junto a la barra y el dock.

- [x] **Agregar los escritorios virtuales a la barra superior.**
  - Resultado: la barra muestra los [escritorios](os/linux/kde/README.md#virtual-desktops)
    con ventanas y el actual, con [atajos](os/linux/debian/shortcuts.md#virtual-desktops)
    para ir a uno, llevar una ventana y recorrer los ocupados.
  - Evidencia: [`setup-tiling.sh`](os/linux/kde/setup-tiling.sh) y
    [`occupied-desktops`](os/linux/kde/occupied-desktops/contents/code/main.js), probados
    con teclas simuladas en una sesión aislada de KWin junto a Krohnkite y la barra.

- [x] **Reemplazar los íconos predeterminados de Plasma.**
  - Resultado: [Gruvbox Plus con colores vivos](os/linux/kde/README.md#icons) en Plasma,
    GTK, el dock, la barra y Fuzzel, con un color por tipo de carpeta.
  - Evidencia: [`setup-icons.sh`](os/linux/kde/setup-icons.sh) y la
    [instalación](os/linux/debian/debian-apps.md#gruvbox-plus) con checksum, aplicados en
    Debian 13 con Plasma 6.3.

- [x] **Unificar los colores de Plasma con la barra y Kitty.**
  - Resultado: [colores Black Violet](os/linux/kde/README.md#theme) en las ventanas, GTK y
    Plasma, dock redondeado y translúcido con indicadores, íconos de color en *Places* y
    botones de ventana como los de macOS, a la izquierda.
  - Además, el [dock](os/linux/kde/README.md#dock) versiona sus aplicaciones ancladas y
    suma un botón con todas las aplicaciones y la papelera.
  - Evidencia: [`setup-theme.sh`](os/linux/kde/setup-theme.sh), probado en una sesión
    aislada de Plasma y aplicado en Debian 13 con Plasma 6.3.

- [ ] **Comprobar la sesión de Plasma después de reiniciar.**
  - Alcance: barra, dock, mosaico, esquinas y atajos en Debian, que hasta ahora se
    activaron en una sesión ya abierta.
  - Motivo: el arranque automático y el orden en que cargan Plasma, Krohnkite y la barra
    solo se comprueban al iniciar la sesión.
  - Cierre: tras reiniciar, sin ejecutar ningún script, la barra aparece y muestra las
    notificaciones, el dock se oculta, las ventanas se acomodan con las esquinas
    redondeadas y responden los atajos de
    [Debian Shortcuts](os/linux/debian/shortcuts.md); también con más de un escritorio
    virtual.

- [ ] **Sincronizar Google Drive con copia local en Debian.**
  - Alcance: Google Drive con los archivos en el disco y disponibles sin conexión, como
    [Dropbox](os/linux/debian/debian-apps.md#dropbox), y una entrada en *Places*.
  - Motivo: Google no publica cliente para Linux. La opción prevista es `rclone bisync`
    con una credencial OAuth propia de Google Cloud, porque la compartida de rclone tiene
    límites de uso. Debian 13 trae rclone 1.60, con `bisync` todavía en beta: hay que
    elegir entre esa versión y el release oficial.
  - Cierre: la carpeta sincroniza en los dos sentidos sin intervención, sobrevive a un
    reinicio, y la instalación y la configuración están documentadas sin datos privados.

- [ ] **Preparar PHP para los editores en Debian.**
  - Alcance: PHP y Composer del sistema, usados desde Neovim, el editor previsto, y desde
    [VS Code](os/linux/debian/debian-apps.md#vs-code), el de apoyo mientras tanto.
  - Motivo: VS Code corre aislado y no encuentra `/usr/bin/php`. El terminal integrado sí lo
    usa, pero fallan la validación de sintaxis y las extensiones que ejecutan PHP. Flathub
    no publica una extensión de PHP para el entorno 26.08 que usa VS Code. Neovim corre en
    el sistema y no tiene ese límite, pero falta instalarlo en Debian. Además, PHP y Composer
    están instalados desde APT sin figurar en
    [`install-apps.sh`](os/linux/debian/install-apps.sh): se perderían al reinstalar.
  - Opción probada: un script que ejecuta `/app/bin/host-spawn php "$@"` detecta desde el
    entorno de VS Code un error de sintaxis con `php -l`. Falta asignarlo a
    `php.validate.executablePath` y comprobarlo en el editor.
  - Cierre: PHP y Composer están en el inventario y en el script de instalación; Neovim
    muestra los [diagnósticos de Intelephense](shared/nvim/README.md#php-diagnostics) en
    Debian; y VS Code marca un error de sintaxis en un archivo de prueba, o queda
    documentado que PHP se trabaja solo en Neovim.

- [x] **Redondear las ventanas de Plasma y marcar la activa.**
  - Resultado: [esquinas redondeadas y borde violeta](os/linux/kde/README.md#window-corners)
    en la ventana activa, gris tenue en las demás, también en mosaico.
  - Evidencia: [Rounded Corners](os/linux/debian/debian-apps.md#rounded-corners) compilado
    desde un commit fijo como `.deb` que exige la versión instalada de KWin, y
    [`setup-corners.sh`](os/linux/kde/setup-corners.sh); probado en un KWin anidado con
    configuración aparte y aplicado en Debian 13 con Plasma 6.3 (KWin 6.3.6).

- [x] **Aceptar visualmente la apariencia de Kitty en macOS.**
  - Alcance: [paleta y estela Blaze](os/macos/kitty/README.md#appearance) de la
    capa macOS, sin modificar Linux, tmux ni los atajos existentes.
  - Evidencia técnica: [pruebas de terminal](scripts/test-linux-terminal) analizan
    ambos entrypoints; el shader requiere Kitty ≥ 0.49.
  - Resultado: estela Blaze, transparencia y pestañas verificadas en macOS con
    Kitty 0.51.1 en una instancia nueva, sin cerrar sesiones activas. Se conservan
    los títulos y atajos; Linux no cambia. Reproducción:
    [Verification](os/macos/kitty/README.md#verification).
  - La integración se comprueba por separado en el [PR #24](https://github.com/jdfesa/mydotfiles/pull/24).

- [ ] **Validar la distribución numérica de AeroSpace en uso real.**
  - Alcance: cinco workspaces `1`–`5`, atajos Hyper/Meh, las reglas existentes
    por aplicación y los ítems de Sketchybar. La distribución es experimental y
    puede cambiar; no se considera definitiva por existir en esta revisión.
  - Evidencia de implementación: [configuración](os/macos/aerospace/aerospace.toml),
    [mapa y migración](os/macos/aerospace/WORKSPACES.md) y
    [pruebas aisladas](os/macos/aerospace/scripts/test-workspaces.py).
  - Cierre: tras acordar la aplicación, comprobar los diez atajos de workspace
    con el teclado real, los destinos de nuevas ventanas de cada grupo y los
    cinco ítems de la barra; migrar las ventanas anteriores sin cerrarlas y
    aceptar o revisar la distribución. El dry-run no sustituye estas pruebas.
  - Integración en `main` y despliegue se verifican por separado. No recargar
    procesos ni mover ventanas automáticamente como parte de las pruebas aisladas.

- [x] **Completar No molestar en la SketchyBar de macOS.**
  - Resultado: la [luna](os/macos/sketchybar/README.md#do-not-disturb) se ve siempre, gris o
    violeta, y un clic activa o desactiva No molestar, como en la
    [barra de Debian](os/linux/wayland/quickshell/README.md#layout). Usa un atajo de
    *Shortcuts* que se crea a mano, en el paso 5 de
    [Install](os/macos/sketchybar/README.md#install), porque macOS no tiene un comando para
    cambiar un *Focus*.
  - La [cápsula de estado](os/macos/sketchybar/items/status/status.lua) sigue agrupando
    volumen, red, No molestar y Homebrew, como la barra de referencia. No lleva su indicador
    de batería, un rayo cuando está enchufada, porque este equipo no tiene batería.
  - Evidencia: [`dnd`](os/macos/sketchybar/items/dnd/dnd.lua) y su
    [prueba](os/macos/sketchybar/tests/test-dnd.lua). En la barra en uso, con macOS 15.5, un
    clic lo activó y otro lo desactivó, y un cambio hecho fuera de la barra se vio en 10
    segundos o menos.

- [ ] **Probar en uso los clics de red de la SketchyBar que piden la contraseña.**
  - Alcance: *Flush the DNS cache* y *Renew the DHCP lease*, en el
    [menú de red](os/macos/sketchybar/README.md#network-menu). Los demás clics de
    [Checking the Clicks](os/macos/sketchybar/README.md#checking-the-clicks) ya se probaron en
    la barra en uso; el de Homebrew, hasta su pedido de confirmación.
  - Motivo: las [pruebas](os/macos/sketchybar/README.md#use) comprueban el comando que arma
    cada clic, no su efecto en el sistema. Queda para otra ocasión y no impide integrar la
    barra.
  - Cierre: cada acción hecha con un clic en la barra en uso, y lo que falle, corregido.

- [x] **Retirar la configuración anterior de SketchyBar.**
  - Resultado: se borró `os/macos/old-sketchybar`, una copia para comparar durante el
    rediseño que ningún perfil enlazaba.
  - Evidencia: sus archivos siguen en el historial de Git, en la
    [versión anterior al rediseño](https://github.com/jdfesa/mydotfiles/tree/8bd0beca9779703a648c257e0491585d36742f3f/os/macos/sketchybar).

## Decisions Required

Las siguientes revisiones no forman parte de una limpieza automática ni del
mantenimiento exclusivamente documental.

- [ ] **Definir el rollback de VS Code antes de retirar el respaldo.**
  - Evidencia: [README de VS Code](shared/vscode/README.md#rollback) utiliza
    `settings.json.bak` como procedimiento de recuperación.
  - Cierre: decidir si se conserva o se sustituye por recuperación desde una
    revisión de Git; actualizar y verificar las instrucciones antes de eliminarlo.

- [ ] **Revisar la cobertura de archivos locales en Git.**
  - Evidencia: [.gitignore](.gitignore) limita `.venv` y `__pycache__` al teclado
    Silakka54; no tiene patrones generales para respaldos o temporales del editor.
  - Cierre: acordar patrones y excepciones, comprobarlos con `git check-ignore`
    y revisar los archivos ya rastreados. Ignorar un archivo no lo retira de Git.

- [ ] **Evaluar si conviene un hook local exclusivamente de validación.**
  - Evidencia: [CI](.github/workflows/lint.yml) ya ejecuta `lint-shell` y
    `validate-profiles`; el [test del renderizador](hardware/silakka54/test_render.py)
    exige actualmente que no exista `.githooks/pre-commit`.
  - Cierre: decidir si aporta valor frente a la validación manual y CI. Si se
    adopta, resolver dependencias, alcance sobre índice o árbol de trabajo,
    instalación reproducible y compatibilidad del test, sin generar artefactos
    ni hacer staging durante el commit.

- [ ] **Revisar el layout del teclado Silakka54.**
  - Evidencia: [Silakka54 Tasks](hardware/silakka54/TODO.md) reúne la revisión del
    layout de Vial y la evaluación de kanata o keyd.
  - Cierre: las dos tareas de ese archivo cerradas.

- [ ] **Evaluar la redundancia de posición de la barra de tmux.**
  - Evidencia: [la base compartida](shared/tmux/tmux.conf) establece primero
    `bottom` y después `top`; las capas [macOS](os/macos/tmux/tmux.conf) y
    [Linux](os/linux/tmux/tmux.conf) fijan `bottom` al final.
  - Cierre: decidir si se conserva la base upstream intacta, como documenta
    [Tmux](shared/tmux/README.md), o si se justifica modificarla. Cualquier cambio
    debe conservar el resultado por plataforma y probarse en instancias aisladas.

## Completed Foundations

- [x] **Explicitar la sincronización antes de cualquier trabajo en cada máquina.**
  Evidencia: [Cross-Machine Synchronization](CONTRIBUTING.md#cross-machine-synchronization)
  distingue `fetch`, actualización de archivos, protección del trabajo local y
  despliegue.
- [x] **Reconciliar el roadmap con las fuentes y perfiles actuales.**
  Evidencia: [Established Capabilities](ROADMAP.md#established-capabilities)
  reconoce Lazygit, Yazi, Btop, tmux, Brewfiles y la ruta `shared/nvim/`, sin
  presentarlos como instalaciones futuras ni garantizar despliegue universal.
- [x] **Separar prioridades y tareas verificables.**
  Evidencia: [Documentation Maintenance](CONTRIBUTING.md#documentation-maintenance)
  define el papel de este archivo, del roadmap y de las guías canónicas.
