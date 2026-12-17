# Repository Tasks

Tareas concretas de mantenimiento del repositorio. Las prioridades generales
viven en [ROADMAP.md](ROADMAP.md); las reglas de trabajo, en
[AGENTS.md](AGENTS.md). Este archivo no sustituye los procedimientos técnicos ni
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

- [ ] **Completar la barra superior de Plasma y retirar el panel inferior.**
  - Alcance: [barra de Quickshell](os/linux/wayland/quickshell/README.md) en
    Debian. La bandeja y las notificaciones están implementadas; falta decidir
    si se agrega una lista de ventanas y retirar el panel.
  - Motivo: mientras exista el panel, las notificaciones las muestra Plasma y no
    la barra. Sin él se pierden la lista de ventanas y `Meta+1` … `Meta+9`.
  - Cierre: se decide si hace falta la lista de ventanas, y la sesión se usa sin
    el panel tras reiniciar, con las notificaciones en la barra.

- [ ] **Probar Krohnkite para el mosaico de ventanas en Plasma.**
  - Alcance: [Krohnkite](https://codeberg.org/anametologin/Krohnkite), script de
    KWin para Plasma 6, en el [módulo de KDE](os/linux/kde/README.md). Se instala
    por usuario con `kpackagetool6`; no está en los repositorios de Debian 13.
  - Motivo: `Super`, `Super+Shift` y `Super+Ctrl` están
    [reservados para el mosaico](os/linux/debian/shortcuts.md) y hoy nada los usa.
    Los atajos predeterminados de Krohnkite chocan con `Meta+T`, `Meta+Return`,
    `Meta+Ctrl+H` (Kitty), `Meta+L` (bloqueo) y `Meta+D` (escritorio).
  - Cierre: atajos sin conflictos, asignados con `apply-shortcuts.sh` y registrados;
    configuración e instalación reproducibles; y uso comprobado con la barra
    superior, varios escritorios y ventanas flotantes tras reiniciar la sesión.

- [ ] **Probar esquinas redondeadas en las ventanas de Plasma.**
  - Alcance: [KDE Rounded Corners](https://github.com/matinlotfali/KDE-Rounded-Corners),
    efecto compilado para KWin. El proyecto prueba Debian 13 con Plasma 6.3 y ofrece
    un `.deb`; también se compila con `kwin-dev`. No está en los repositorios de
    Debian 13.
  - Motivo: solo carga en la versión de KWin para la que se compiló. Con el `.deb`,
    `apt upgrade` retiene las actualizaciones de KWin y `apt full-upgrade` quita el
    efecto.
  - Cierre: se elige entre `.deb` y compilación, con la forma de actualizarlo y de
    quitarlo documentada; radio y borde siguen el [tema de la barra](os/linux/wayland/quickshell/bar/Theme.qml);
    y el escritorio arranca bien con el efecto y sin él.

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

- [ ] **Evaluar la redundancia de posición de la barra de tmux.**
  - Evidencia: [la base compartida](shared/tmux/tmux.conf) establece primero
    `bottom` y después `top`; las capas [macOS](os/macos/tmux/tmux.conf) y
    [Linux](os/linux/tmux/tmux.conf) fijan `bottom` al final.
  - Cierre: decidir si se conserva la base upstream intacta, como documenta
    [Tmux](shared/tmux/README.md), o si se justifica modificarla. Cualquier cambio
    debe conservar el resultado por plataforma y probarse en instancias aisladas.

## Completed Foundations

- [x] **Explicitar la sincronización antes de cualquier trabajo en cada máquina.**
  Evidencia: [Cross-Machine Synchronization](AGENTS.md#cross-machine-synchronization)
  distingue `fetch`, actualización de archivos, protección del trabajo local y
  despliegue.
- [x] **Reconciliar el roadmap con las fuentes y perfiles actuales.**
  Evidencia: [Established Capabilities](ROADMAP.md#established-capabilities)
  reconoce Lazygit, Yazi, Btop, tmux, Brewfiles y la ruta `shared/nvim/`, sin
  presentarlos como instalaciones futuras ni garantizar despliegue universal.
- [x] **Separar prioridades y tareas verificables.**
  Evidencia: [Documentation Maintenance](AGENTS.md#documentation-maintenance)
  define el papel de este archivo, del roadmap y de las guías canónicas.
