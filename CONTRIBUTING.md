# Contributing

Reglas para cambiar este repositorio, válidas para cualquier persona o agente.
[`AGENTS.md`](AGENTS.md) agrega el procedimiento que siguen los agentes al empezar, y
cada sistema tiene su propia guía con lo que solo aplica ahí (ver
[Platform Guides](#platform-guides)).

El repositorio es la fuente de verdad del entorno de trabajo: tiene que permitir
reconstruirlo en pocos minutos desde un clon limpio y explicar por qué existe cada
configuración. Se trabaja en un sistema por vez; las reglas comunes viven aquí y las
de cada sistema, en su módulo.

## Platform Guides

| Sistema o sesión | Guía | Qué agrega |
|---|---|---|
| macOS | [`os/macos/CONTRIBUTING.md`](os/macos/CONTRIBUTING.md) | máquina de producción, Homebrew |
| Debian | [`os/linux/debian/CONTRIBUTING.md`](os/linux/debian/CONTRIBUTING.md) | estabilidad, inventario de instalaciones |
| Arch Linux | [`os/linux/arch/CONTRIBUTING.md`](os/linux/arch/CONTRIBUTING.md) | máquina canary, pacman y AUR |
| KDE Plasma, en cualquier distribución | [`os/linux/kde/CONTRIBUTING.md`](os/linux/kde/CONTRIBUTING.md) | scripts de configuración, atajos, pruebas aisladas |
| Windows | sin guía todavía; ver [`os/windows/README.md`](os/windows/README.md) | planificado |

La guía de la sesión se suma a la del sistema: en Debian con Plasma se leen las dos.
Un sistema nuevo entra con su carpeta en `os/`, su guía y una fila en esta tabla y en la
de [`AGENTS.md`](AGENTS.md#platform-guides).

## Documentation and Naming

- Escribe el cuerpo de la documentación en español. Usa inglés para los títulos y
  subtítulos.
- Nombra las carpetas, menús y opciones de las aplicaciones en inglés, tal como se ven en
  pantalla, por ejemplo *System Settings* → *Window Management* → *Desktop Effects*.
- Usa nombres de archivo en inglés. Como regla general, usa minúsculas y separa las
  palabras con guiones medios (`kebab-case`), por ejemplo `terminal-shortcuts.md`.
- Como excepción, los documentos convencionales llevan el nombre base en mayúsculas y la
  extensión habitual en minúsculas: `AGENTS.md`, `README.md`, `CONTRIBUTING.md`,
  `TODO.md`, `CHANGELOG.md`, etc. Respeta también los nombres exactos que exijan las
  herramientas.
- Mantén el repositorio como referencia técnica, no como bitácora de conversaciones.
  Documenta qué hace el cambio, por qué se tomó la decisión y cómo reproducir o
  verificar el resultado. No incluyas transcripciones, anécdotas personales ni
  referencias a conversaciones privadas en la documentación, los commits o los PR.
- Los enlaces entre documentos se comprueban con `scripts/check-doc-links`; un enlace
  roto o un título renombrado sin actualizar sus referencias hace fallar la validación.

## Cross-Machine Synchronization

- GitHub (`origin`) es la fuente de verdad para los cambios compartidos. `main` es la base
  común una vez integrados los cambios; una rama de trabajo no actualiza `main` por sí
  sola.
- Al comenzar cualquier trabajo en cualquier máquina —incluidos análisis, auditorías y
  mantenimiento documental—, identifica la máquina, el clon, la rama y su upstream.
  Revisa `git status --short --branch` y `git remote -v`; ejecuta `git fetch origin` para
  comprobar si la rama está adelantada, atrasada o divergió. Esta sincronización se hace
  antes de analizar el contenido o crear una rama, no al terminar el trabajo.
- Si la rama correcta tiene upstream, el árbol está limpio y la actualización puede
  avanzar sin merge, ejecuta `git pull --ff-only` antes de continuar, aunque solo vayas a
  leer documentación. Para un trabajo nuevo, actualiza `main` desde `origin/main` y crea
  después la rama de trabajo. Para retomar una rama existente, actualiza su upstream y
  revisa también cuánto avanzó `origin/main`; no cambies de rama ni integres historias
  automáticamente si hay trabajo pendiente.
- Si hay cambios locales, commits sin publicar, divergencia o un fallo de red o permisos,
  explica el estado y acuerda cómo continuar antes de empezar el trabajo sobre una base
  posiblemente desactualizada. No sobrescribas cambios, no hagas stash automáticamente y
  no uses `reset --hard`, `clean` ni force push para sincronizar.
- Los cambios ya integrados en `origin/main` constituyen la base compartida aceptada.
  Traerlos al clon no requiere repetir la aprobación de su PR. Esto no autoriza instalar
  paquetes, aplicar perfiles ni reiniciar o recargar procesos; esas operaciones siguen
  siendo independientes de la sincronización de archivos.
- La **máquina A**, donde se hace el cambio, modifica y valida la fuente versionada,
  revisa el diff, hace commit de lo que corresponde y publica la rama acordada en GitHub.
  Si hace falta un PR, espera a su integración antes de actualizar otros clones desde
  `main`. Verifica que el commit publicado esté en la rama esperada.
- La **máquina B** trae el cambio desde GitHub en la rama correcta antes de continuar o
  desplegar. `fetch` solo actualiza referencias; para actualizar los archivos del clon
  hace falta integrar esos cambios, normalmente con `pull --ff-only`. No uses SSH para
  sincronizar archivos versionados ni des la sincronización por hecha si falla el push o
  el pull.
- La sincronización inicial reduce conflictos evitables, pero no impide que otras
  máquinas publiquen mientras se trabaja. Antes de publicar o actualizar el PR, vuelve a
  ejecutar `git fetch origin` y revisa el upstream y `origin/main`. Si avanzaron, acuerda
  cómo integrar los cambios y vuelve a validar; no resuelvas divergencias con force push.

## Branches and Commits

- Trabaja en una rama separada creada desde `main` sincronizada con `origin/main`, incluso
  para cambios pequeños. Solo se trabaja directamente en `main` con una excepción
  autorizada de forma explícita para ese cambio; el permiso no se extiende a otros
  trabajos.
- Nombra la rama como `<type>/<description>`: empieza con un tipo de Conventional Commits
  (`feat`, `fix`, `chore`, `docs`, `ci`, etc.) y sigue con una descripción breve en inglés
  y en `kebab-case`, por ejemplo `feat/terminal-workspaces` o `docs/recovery-guide`. El
  nombre dice de un vistazo qué tipo de cambio es, igual que el commit y el PR; por eso
  nunca empieza con el nombre de un agente o herramienta (`codex/...`, `claude/...`), que
  no dice nada del cambio.
- Escribe todos los mensajes de commit en inglés y en formato Conventional Commits, por
  ejemplo `feat(tmux): add terminal workspaces`. El cuerpo explica qué cambia y por qué.
- Revisa el diff antes de cada commit y confirma solo lo que pertenece al cambio.
- Haz commit de cada paso verificado en la rama, sin esperar al final: una máquina puede
  colgarse o apagarse, y `/tmp` vive en memoria en algunas de ellas.

## Pull Requests and Integration

- Hay un solo PR abierto por vez. Antes de publicar la rama siguiente, el PR anterior se
  integra, se verifica en `main` y su rama se elimina; no se apilan PR.
- Para una rama de trabajo, haz push a `origin` y abre un pull request contra `main`
  después del primer push. Escribe el título en formato Conventional Commits y todo el PR
  íntegramente en inglés. Describe de forma directa el cambio, su motivo técnico y cómo
  se verificó; no te refieras al titular del repositorio en tercera persona. Si el
  trabajo sigue en curso, abre el PR como borrador y publica los avances en la misma
  rama.
- Solo evalúa integrar el PR cuando se haya comprobado el comportamiento esperado en los
  sistemas afectados, hayan pasado las comprobaciones pertinentes y se haya aceptado el
  resultado. No integres automáticamente por el solo hecho de haber publicado la rama o
  de que CI esté en verde.
- Integra con **Create a merge commit** para conservar los commits originales del PR. El
  asunto del commit de integración en `main` debe ser `<PR title> (#<PR number>)`, por
  ejemplo `feat(nvim): enable PHP diagnostics with Intelephense (#23)`. Verifica y ajusta
  el asunto antes de confirmar; con `gh pr merge`, usa `--merge` y `--subject`. No uses
  **Squash and merge** ni **Rebase and merge** como sustitutos. Si el método no está
  disponible, acuerda cómo continuar antes de integrar.
- Un cambio pequeño y acotado puede integrarse sin PR solo si se autoriza de forma
  explícita para ese cambio. Se integra igual con un merge commit (`git merge --no-ff`)
  cuyo asunto sigue Conventional Commits, y después se publica `main`.
- Después de integrar, verifica que el PR figure como integrado en GitHub, que `main`
  contenga los cambios con el número de PR en el asunto del commit de integración y que
  sigan funcionando desde `main` actualizada. Solo entonces elimina la rama de trabajo en
  el clon de la máquina donde se trabajó y en `origin`. Si hay commits pendientes de
  integrar o no se pudo verificar el resultado, conserva la rama.

## Documentation Maintenance

- Usa [`ROADMAP.md`](ROADMAP.md) para capacidades, prioridades y límites de adopción; usa
  [`TODO.md`](TODO.md) para tareas concretas con alcance, evidencia y criterio de cierre.
  Los README y las guías técnicas conservan los pasos de instalación, uso y
  verificación; los [ADR](docs/adr/README.md) conservan las decisiones y sus motivos.
- Cada módulo tiene un `README.md` que explica qué contiene y cómo se usa. Un sistema o
  una sesión con reglas propias tiene además un `CONTRIBUTING.md` con las reglas para
  cambiarlo; no repite las de este archivo.
- Realiza el mantenimiento documental en una rama `docs/<description>` creada desde
  `main` sincronizada, salvo una excepción explícita para ese cambio. Mantén el cambio
  separado de limpieza local, modificaciones de configuración o despliegues, salvo que
  formen parte del alcance aprobado.
- Al agregar, adoptar, retirar o completar una herramienta, revisa el roadmap y las
  tareas afectadas en el mismo cambio. Una idea o una configuración existente no
  demuestra por sí sola instalación, uso o validación en todas las máquinas.
- Antes de registrar un hallazgo como pendiente, contrástalo con los archivos y perfiles
  actuales. Cierra las tareas con enlaces a evidencia técnica; distingue contenido
  implementado en una rama, integración en `main` y despliegue en cada sistema. No
  conviertas archivos locales ignorados ni hallazgos descartados en tareas compartidas
  sin un motivo reproducible.

## Keyboard Shortcuts

El trabajo diario pasa por el teclado, así que cada atajo se elige con estas reglas,
en cualquier sistema:

- **Una letra que recuerde la tarea.** El atajo se asocia a una acción concreta por
  la inicial de una palabra en inglés: `F` de *float*, `M` de *monocle*, `S` de
  *screenshot*.
- **El movimiento va por posición.** Moverse o mover ventanas entre lugares usa un
  patrón fijo en la fila central, aunque las letras no recuerden la acción: `H`, `J`,
  `K` y `L`, como en Vim.
- **Los dedos no salen más de una fila de la central.** La fila de números no se usa:
  un número es una capa del teclado más una tecla de la fila central; ver la
  [decisión de ergonomía](hardware/silakka54/README.md#decisión-personal-de-ergonomía-evitar-la-fila-superior).
- **Primero el sistema en el que se trabaja.** Se busca que el mismo atajo sirva
  después en los demás sistemas, sin trasladar a uno las limitaciones de otro.
- **Libre y registrado.** Antes de asignarlo se comprueba que ninguna otra acción del
  sistema lo use, y se agrega a la lista de atajos de ese sistema, como
  [Debian Shortcuts](os/linux/debian/shortcuts.md).

## Secrets and Recovery

- No guardes credenciales, claves privadas, tokens, datos personales ni estado privado
  de sesiones en Git. Mantén esos archivos fuera del clon cuando sea posible. Si deben
  vivir dentro del árbol de trabajo, agrégalos a `.gitignore` y comprueba antes de hacer
  commit que no estén versionados ni preparados para el commit. `.gitignore` no protege
  archivos ya rastreados ni borra el historial.
- Versiona en GitHub la configuración reproducible, las dependencias y los pasos de
  instalación y verificación por plataforma. Si hace falta un archivo privado, versiona
  solo una plantilla sin datos reales y documenta cómo obtener o recrear el archivo fuera
  de Git.
- El objetivo es recuperar el entorno base en pocos minutos desde un clon limpio, aunque
  no quede ninguna máquina anterior disponible. Para los secretos indispensables, usa un
  mecanismo de recuperación separado, como un gestor de secretos o una copia de seguridad
  cifrada, que no dependa de una sola máquina.
- Copiar por SSH entre máquinas es el último recurso, solo para archivos no versionados y
  cuando no exista otra vía segura. Limita la transferencia a lo imprescindible y no
  conviertas esa copia en un requisito del despliegue normal.

## Configuration and Deployment

- Distingue entre la fuente del repo, el archivo instalado o enlazado y la configuración
  que está usando el proceso. Revisa los tres cuando corresponda; un `pull` no recarga
  una aplicación ni instala enlaces nuevos.
- Mantén la configuración común en `shared/` y las diferencias de Linux y macOS en
  `os/linux/` y `os/macos/`. Separa lo exclusivo de
  [Arch y Debian](os/linux/README.md#linux-layers) de los módulos de sesión y de la
  infraestructura Wayland/X11. Las reglas de ubicación completas están en
  [Dotfiles Architecture](docs/ARCHITECTURE.md#placement-rules).
- Los enlaces se declaran en `profiles/` y se aplican con `scripts/link`; ver
  [Profiles](profiles/README.md). Un archivo que la aplicación reescribe no se enlaza: un
  script escribe en él solo los valores que el repo define.
- Un script que cambia el sistema muestra por defecto lo que haría y cambia algo solo con
  `--execute`. Es repetible: una segunda ejecución no cambia nada y lo informa.
- Toda instalación queda documentada con su comando, versión y forma de verificarla
  (checksum o firma) en el inventario del sistema correspondiente.
- En una auditoría, trabaja en solo lectura sobre las configuraciones activas. Para probar
  cambios, prefiere una instancia aislada; no reinicies ni cierres aplicaciones o
  sesiones de trabajo como parte de una prueba. Si la configuración activa es un enlace al
  repo, ten en cuenta que actualizar el clon puede cambiar lo que se cargará en la
  próxima apertura o recarga.
- Cambia solo la configuración activa de la máquina en la que trabajas. Para otro
  sistema, usa pruebas aisladas, sin modificar sus configuraciones activas ni presentar
  los resultados como validación nativa.

## Verification

Antes de publicar, ejecuta lo que corresponda al cambio:

```bash
scripts/lint-shell                       # ShellCheck sobre los scripts
scripts/validate-profiles                # perfiles sin ciclos ni fuentes ausentes
scripts/doctor <profile>                 # enlaces del perfil aplicado en esta máquina
scripts/check-doc-links                  # enlaces entre documentos
```

La validación de GitHub ([`lint.yml`](.github/workflows/lint.yml)) repite estas
comprobaciones y reconstruye los perfiles en un `$HOME` temporal. Para los perfiles de
Debian, `lint.yml` guarda la lista exacta de enlaces esperados: si cambian, se actualiza
en el mismo cambio.
