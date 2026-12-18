# Mydotfiles Agent Guide

Este archivo es lo primero que lee un agente (Claude, Codex u otro) en este repositorio.
Define qué tiene que leer, cómo empieza cada trabajo y qué no puede hacer sin permiso.
Las reglas comunes para cambiar el repo están en [`CONTRIBUTING.md`](CONTRIBUTING.md) y
las de cada sistema, en su guía. Este archivo no las reemplaza: las hace obligatorias.

Los dotfiles reúnen años de ajustes y preferencias de trabajo. Un cambio que funciona
pero no queda documentado, o que rompe algo en otro sistema, es un retroceso. Por eso el
procedimiento es estricto.

## Reading Order

Antes de cambiar cualquier archivo, y también antes de un análisis o una auditoría, lee
completos, en este orden:

1. Este archivo.
2. [`CONTRIBUTING.md`](CONTRIBUTING.md): sincronización, ramas, commits, PR,
   documentación, secretos, despliegue y verificación.
3. La guía del sistema y, si la hay, la de la sesión gráfica en la que trabajas (ver
   [Platform Guides](#platform-guides)).
4. El `README.md` de cada módulo que vayas a tocar, y su `CONTRIBUTING.md` si existe.

El motivo es el contexto: se trabaja en un sistema por vez, y cada guía trae solo lo que
aplica a ese sistema. Leer la guía equivocada, o ninguna, lleva a cambiar archivos que
otro sistema usa o a saltear un registro obligatorio.

## Start of Work

1. **Identifica la máquina.** Ejecuta `uname -snrm`. En Linux, lee `ID` y, si existe,
   `VERSION_ID` en `/etc/os-release` para distinguir Arch de Debian; en macOS usa
   `sw_vers`. No deduzcas la distribución del hostname.
2. **Identifica la sesión.** En Linux, para trabajo gráfico, comprueba
   `XDG_SESSION_TYPE` y `XDG_CURRENT_DESKTOP`. Si no hay sesión gráfica identificable,
   por ejemplo por SSH, no supongas Wayland, X11 ni un escritorio.
3. **Lee las guías** que correspondan según la tabla de abajo. Si el sistema no tiene
   guía, dilo y trabaja solo con `CONTRIBUTING.md` y los README del módulo.
4. **Sincroniza Git** como indica
   [Cross-Machine Synchronization](CONTRIBUTING.md#cross-machine-synchronization):
   rama, upstream, `git status --short --branch`, `git remote -v`, `git fetch origin` y,
   si corresponde, `git pull --ff-only`. Si hay cambios locales, commits sin publicar o
   divergencia, explica el estado y espera una decisión.
5. **Contrasta el estado real.** Revisa el inventario de `hosts/` si existe, los perfiles
   pertinentes (`scripts/profile-resolve`) y los enlaces locales (`scripts/doctor`). Un
   perfil disponible no implica que esté aplicado.
6. **Crea la rama** desde `main` actualizada antes de cambiar archivos, salvo una
   excepción autorizada.

Distingue siempre el sistema donde trabajas del sistema de destino. Para otro sistema,
usa pruebas aisladas, sin modificar sus configuraciones activas ni presentar los
resultados como validación nativa.

## Platform Guides

| Detectas | Lee además |
|---|---|
| macOS (`sw_vers`) | [`os/macos/CONTRIBUTING.md`](os/macos/CONTRIBUTING.md) |
| Debian (`ID=debian`) | [`os/linux/debian/CONTRIBUTING.md`](os/linux/debian/CONTRIBUTING.md) |
| Arch Linux (`ID=arch`) | [`os/linux/arch/CONTRIBUTING.md`](os/linux/arch/CONTRIBUTING.md) |
| KDE Plasma (`XDG_CURRENT_DESKTOP=KDE`), en cualquier distribución | [`os/linux/kde/CONTRIBUTING.md`](os/linux/kde/CONTRIBUTING.md) |
| Windows | sin guía todavía; [`os/windows/README.md`](os/windows/README.md) |
| Otro sistema | ninguna: detente y pregunta antes de cambiar nada |

Si el trabajo es sobre archivos de otro sistema, lee también la guía de ese sistema.

## Approval Gates

Estas acciones requieren que la persona lo pida o lo apruebe para ese cambio en
particular. Una aprobación anterior no se extiende a otro cambio.

- **Publicar:** push, abrir o actualizar un PR, integrarlo y borrar ramas, locales o en
  GitHub. Un PR por vez: no publiques una rama nueva mientras haya otro PR abierto.
- **Trabajar en `main`:** solo con una excepción explícita para ese cambio.
- **Cambiar el sistema:** instalar o quitar paquetes, usar `sudo`, aplicar perfiles con
  `scripts/link` o ejecutar con `--execute` un script que cambia la configuración activa,
  fuera del alcance ya acordado.
- **Interrumpir el trabajo:** reiniciar, cerrar o recargar sesiones, aplicaciones o
  servicios que la persona está usando. Detén solo los procesos que iniciaste tú.
- **Salir de esta máquina:** cambiar configuraciones activas de otra máquina o copiar
  archivos por SSH.

Sin permiso, sí puedes leer, crear la rama de trabajo, editar archivos del repo, ejecutar
comprobaciones en modo de solo lectura o en una instancia aislada y hacer commits locales
del trabajo acordado.

## Rules Without Exception

Están detalladas en [`CONTRIBUTING.md`](CONTRIBUTING.md); se repiten aquí porque
saltearlas causa daños difíciles de revertir:

- Nunca guardes credenciales, claves, tokens, datos personales ni estado privado de
  sesiones en Git, ni en la documentación, los commits o los PR.
- Conventional Commits en inglés en todo: la rama `<type>/<description>` (nunca
  `codex/...`, `claude/...` ni el nombre de otro agente), cada commit y el título del PR.
  Integración con merge commit y asunto `<PR title> (#<number>)`.
- Revisa el diff antes de cada commit y haz commit de cada paso verificado.
- No uses `reset --hard`, `clean`, stash automático ni force push para sincronizar o
  resolver divergencias.
- Toda herramienta, atajo o ajuste que se aplica en una máquina queda en el repo, con su
  documentación, en el mismo cambio. Lo que solo existe en la máquina se pierde al
  reinstalarla.
- El repo es una referencia técnica: nada de transcripciones, anécdotas ni referencias a
  conversaciones privadas.
- Informa los resultados tal como son: lo que falló, lo que no se comprobó y lo que
  quedó pendiente.

Si una regla cambia, se actualiza en `CONTRIBUTING.md` y aquí en el mismo commit.

## Local Tooling

- Si la máquina tiene `$HOME/.codex/RTK.md`, respeta sus instrucciones para los comandos
  locales.
