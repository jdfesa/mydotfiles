# Mydotfiles Working Guide

## Documentation and Naming

- Escribe el cuerpo de la documentación en español. Usa inglés para los títulos y subtítulos.
- Usa nombres de archivo en inglés. Como regla general, usa minúsculas y separa las palabras con guiones medios (`kebab-case`), por ejemplo `terminal-shortcuts.md`.
- Como excepción, los documentos convencionales de la raíz llevan el nombre base en mayúsculas y la extensión habitual en minúsculas: `AGENTS.md`, `README.md`, `TODO.md`, `CHANGELOG.md`, etc. Respeta también los nombres exactos que exijan las herramientas.
- Mantén el repositorio como referencia técnica, no como bitácora de conversaciones. Documenta qué hace el cambio, por qué se tomó la decisión y cómo reproducir o verificar el resultado. No incluyas transcripciones, anécdotas personales ni referencias a conversaciones privadas en la documentación, los commits o los PR.

## Platform Check

- Al iniciar **cualquier trabajo**, identifica la máquina, el sistema operativo, su versión y la arquitectura (`uname -snrm`). En Linux comprueba `ID` y, si existe, `VERSION_ID` en `/etc/os-release` para distinguir Arch de Debian; en macOS usa `sw_vers`. No deduzcas la distribución del hostname.
- Distingue el sistema donde trabajas del sistema de destino. Para trabajo gráfico comprueba `XDG_SESSION_TYPE` y `XDG_CURRENT_DESKTOP` en Linux. Si no hay sesión gráfica identificable (por ejemplo, por SSH), no supongas Wayland, X11 ni un escritorio.
- Tras sincronizar Git, contrasta el inventario de `hosts/` si existe, los perfiles pertinentes (`scripts/profile-resolve`) y los enlaces locales (`scripts/doctor`). Un perfil disponible no implica que esté aplicado. Para otro sistema usa pruebas aisladas, sin modificar sus configuraciones activas ni presentar los resultados como validación nativa.

## Cross-Machine Synchronization

- GitHub (`origin`) es la fuente de verdad para los cambios compartidos. `main` es la base común una vez integrados los cambios; una rama de trabajo no actualiza `main` por sí sola.
- Al comenzar cualquier trabajo en cualquier máquina —incluidos análisis, auditorías y mantenimiento documental—, identifica la máquina, el clon, la rama y su upstream. Revisa `git status --short --branch` y `git remote -v`; ejecuta `git fetch origin` para comprobar si la rama está adelantada, atrasada o divergió. Esta sincronización se hace antes de analizar el contenido o crear una rama, no al terminar el trabajo.
- Si la rama correcta tiene upstream, el árbol está limpio y la actualización puede avanzar sin merge, ejecuta `git pull --ff-only` antes de continuar, aunque solo vayas a leer documentación. Para un trabajo nuevo, actualiza `main` desde `origin/main` y crea después la rama de trabajo, salvo que se haya autorizado explícitamente una excepción para trabajar directamente en `main`. Para retomar una rama existente, actualiza su upstream y revisa también cuánto avanzó `origin/main`; no cambies de rama ni integres historias automáticamente si hay trabajo pendiente.
- Si hay cambios locales, commits sin publicar, divergencia o un fallo de red o permisos, explica el estado y acuerda cómo continuar antes de empezar el trabajo sobre una base posiblemente desactualizada. No sobrescribas cambios, no hagas stash automáticamente y no uses `reset --hard`, `clean` ni force push para sincronizar.
- Los cambios ya integrados en `origin/main` constituyen la base compartida aceptada. Traerlos al clon no requiere repetir la aprobación de su PR. Esto no autoriza instalar paquetes, aplicar perfiles ni reiniciar o recargar procesos; esas operaciones siguen siendo independientes de la sincronización de archivos.
- La **máquina A**, donde se hace el cambio, modifica y valida la fuente versionada, revisa el diff, hace commit de lo que corresponde y publica la rama acordada en GitHub. Si hace falta un PR, espera a su integración antes de actualizar otros clones desde `main`. Verifica que el commit publicado esté en la rama esperada.
- La **máquina B** trae el cambio desde GitHub en la rama correcta antes de continuar o desplegar. `fetch` solo actualiza referencias; para actualizar los archivos del clon hace falta integrar esos cambios, normalmente con `pull --ff-only`. No uses SSH para sincronizar archivos versionados ni des la sincronización por hecha si falla el push o el pull.
- La sincronización inicial reduce conflictos evitables, pero no impide que otras máquinas publiquen mientras se trabaja. Antes de publicar o actualizar el PR, vuelve a ejecutar `git fetch origin` y revisa el upstream y `origin/main`. Si avanzaron, acuerda cómo integrar los cambios y vuelve a validar; no resuelvas divergencias con force push.

## Documentation Maintenance

- Usa `ROADMAP.md` para capacidades, prioridades y límites de adopción; usa `TODO.md` para tareas concretas con alcance, evidencia y criterio de cierre. Los README y las guías técnicas conservan los pasos de instalación, uso y verificación; los ADR conservan las decisiones y sus motivos.
- Realiza el mantenimiento documental en una rama `docs/<description>` creada desde `main` sincronizada, salvo una excepción explícita para ese cambio. Mantén el cambio separado de limpieza local, modificaciones de configuración o despliegues, salvo que formen parte del alcance aprobado.
- Al agregar, adoptar, retirar o completar una herramienta, revisa el roadmap y las tareas afectadas en el mismo cambio. Una idea o una configuración existente no demuestra por sí sola instalación, uso o validación en todas las máquinas.
- Antes de registrar un hallazgo como pendiente, contrástalo con los archivos y perfiles actuales. Cierra las tareas con enlaces a evidencia técnica; distingue contenido implementado en una rama, integración en `main` y despliegue en cada sistema. No conviertas archivos locales ignorados ni hallazgos descartados en tareas compartidas sin un motivo reproducible.

## Secrets and Recovery

- No guardes credenciales, claves privadas, tokens, datos personales ni estado privado de sesiones en Git. Mantén esos archivos fuera del clon cuando sea posible. Si deben vivir dentro del árbol de trabajo, agrégalos a `.gitignore` y comprueba antes de hacer commit que no estén versionados ni preparados para el commit. `.gitignore` no protege archivos ya rastreados ni borra el historial.
- Versiona en GitHub la configuración reproducible, las dependencias y los pasos de instalación y verificación por plataforma. Si hace falta un archivo privado, versiona solo una plantilla sin datos reales y documenta cómo obtener o recrear el archivo fuera de Git.
- El objetivo es recuperar el entorno base en pocos minutos desde un clon limpio, aunque no quede ninguna máquina anterior disponible. Para los secretos indispensables, usa un mecanismo de recuperación separado, como un gestor de secretos o una copia de seguridad cifrada, que no dependa de una sola máquina.
- Copiar por SSH entre máquinas es el último recurso, solo para archivos no versionados y cuando no exista otra vía segura. Limita la transferencia a lo imprescindible y no conviertas esa copia en un requisito del despliegue normal.

## Branches, Commits, and Pull Requests

- Trabaja en una rama separada creada desde `main` sincronizada con `origin/main`, incluso para cambios pequeños. Solo trabaja directamente en `main` cuando el usuario autorice explícitamente una excepción para ese cambio; no extiendas ese permiso a otros trabajos.
- Nombra la rama como `<type>/<description>`: empieza con un tipo de Conventional Commits (`feat`, `fix`, `chore`, `docs`, etc.) y usa una descripción breve en inglés y en `kebab-case`, por ejemplo `feat/terminal-workspaces` o `docs/recovery-guide`. No incluyas `codex` en el nombre de la rama. Escribe todos los mensajes de commit en inglés y en formato Conventional Commits, por ejemplo `feat(tmux): add terminal workspaces`.
- Para una rama de trabajo, haz push a `origin` y abre un pull request contra `main` después del primer push. Escribe el título en formato Conventional Commits y todo el PR íntegramente en inglés. Describe de forma directa el cambio, su motivo técnico y cómo se verificó; no te refieras al titular del repositorio en tercera persona. Si el trabajo sigue en curso, abre el PR como borrador y publica los avances en la misma rama.
- Solo evalúa integrar el PR cuando se haya comprobado el comportamiento esperado en los sistemas afectados, hayan pasado las comprobaciones pertinentes y se haya aceptado el resultado. No integres automáticamente por el solo hecho de haber publicado la rama o de que CI esté en verde.
- Integra con **Create a merge commit** para conservar los commits originales del PR. El asunto del commit de integración en `main` debe ser `<PR title> (#<PR number>)`, por ejemplo `feat(nvim): enable PHP diagnostics with Intelephense (#23)`. Verifica y ajusta el asunto antes de confirmar; con `gh pr merge`, usa `--merge` y `--subject`. No uses **Squash and merge** ni **Rebase and merge** como sustitutos. Si el método no está disponible, acuerda cómo continuar antes de integrar.
- Después de integrar, verifica que el PR figure como integrado en GitHub, que `main` contenga los cambios con el número de PR en el asunto del commit de integración y que sigan funcionando desde `main` actualizada. Solo entonces elimina la rama de trabajo en el clon de la máquina donde se trabajó y en `origin`. Si hay commits pendientes de integrar o no se pudo verificar el resultado, conserva la rama.

## Configuration and Deployment

- Distingue entre la fuente del repo, el archivo instalado o enlazado y la configuración que está usando el proceso. Revisa los tres cuando corresponda; un `pull` no recarga una aplicación ni instala enlaces nuevos.
- Mantén la configuración común en `shared/` y las diferencias de Linux y macOS en `os/linux/` y `os/macos/`. Separa lo exclusivo de [Arch y Debian](os/linux/README.md#linux-layers) de los módulos de sesión y de la infraestructura Wayland/X11. Comprueba las rutas, herramientas y atajos en el sistema afectado antes de aplicar un cambio compartido.
- En una auditoría, trabaja en solo lectura sobre las configuraciones activas. Para probar cambios de tmux o Kitty, prefiere una instancia aislada; no reinicies ni cierres aplicaciones o sesiones de trabajo como parte de una prueba. Si la configuración activa es un enlace al repo, ten en cuenta que actualizar el clon puede cambiar lo que se cargará en la próxima apertura o recarga.
- En Debian, toda herramienta que se instale se registra en [`os/linux/debian/debian-apps.md`](os/linux/debian/debian-apps.md), en su lugar del orden de instalación y con su comando, aunque no se pueda automatizar. También se agrega a `os/linux/debian/install-apps.sh` en el mismo cambio: los paquetes APT estables a la lista que instala, y las descargas de terceros, cuyo formato puede cambiar, solo como comprobación que informa sin instalar. El script debe seguir funcionando sin errores en un sistema nuevo; verifícalo en modo plan y con `scripts/lint-shell` antes de publicar.
- Si esta máquina tiene `$HOME/.codex/RTK.md`, respeta sus instrucciones para los comandos locales.
