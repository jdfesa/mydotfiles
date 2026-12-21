# Remove OpenSpec and the Chezmoi Pilot

Status: Accepted
Date: 2026-12-21

## Context

El repositorio es el entorno de trabajo diario en cada máquina: su objetivo es que un
sistema recién instalado quede como se lo usa, en funcionamiento y en aspecto, en minutos
y no en horas. Cada pieza versionada tiene que servir a ese objetivo y poder probarse.

El PR #14 (agosto de 2026) agregó un piloto aislado de Chezmoi, la evaluación que preveía
ADR 0003, e inicializó OpenSpec 1.9.0 con su integración para Codex para gobernar las
especificaciones del piloto. ADR 0008 nombró después a OpenSpec como el gobierno de los
cambios relevantes.

El piloto comparó Chezmoi con `scripts/link` y los perfiles para la configuración de
usuario. Todos sus controles de seguridad pasaron, pero no mostró un beneficio claro: un
comando de entrada en lugar de tres, a cambio de 10 pasos internos contra 6, un estado
persistente propio en cada ejecución y unas 2900 líneas de automatización y pruebas contra
393. No hubo evidencia nativa en Windows. Su resultado fue
`keep-and-continue-evaluation`, sin autorización de migrar.

El PR #17 (noviembre de 2026) retiró la planificación de OpenSpec: quitó `openspec/`,
hizo de `AGENTS.md` la guía de trabajo y eliminó el workflow del piloto, porque su
validación necesitaba esos archivos. Conservó el piloto como evidencia histórica, pero
dejó en `.agents/skills/` las seis skills de OpenSpec y no actualizó ADR 0008.

Desde entonces el piloto no puede ejecutarse ni lo corre el CI. Sus 32 archivos, unas 9300
líneas en `experiments/` y `docs/`, mezclaban una evaluación cerrada con la configuración
real, y las skills remitían a los agentes a una herramienta que el repositorio ya no tiene.
Mientras tanto, los symlinks declarados en perfiles funcionan en macOS, Arch y Debian, y el
CI reconstruye cada perfil en cada cambio.

## Decision

- Se quita OpenSpec: las skills de `.agents/skills/`. Los cambios se gobiernan con ramas,
  pull requests y las guías del repositorio (`AGENTS.md`, `CONTRIBUTING.md`). Esto
  formaliza el retiro del PR #17 y reemplaza solamente el punto de OpenSpec en ADR 0008;
  el resto de ADR 0008 continúa vigente.
- Se quitan el piloto de Chezmoi y su documentación: `experiments/chezmoi-pilot/`, su
  resultado, la matriz y el scorecard generados, y la guía de instalación de OpenSpec y
  Chezmoi. Siguen en el historial de Git:
  `git checkout 08422c8 -- experiments/chezmoi-pilot docs/chezmoi-pilot-result.md`
  los recupera.
- Los symlinks y `scripts/link` siguen como mecanismo productivo, como establece ADR 0003.
  Chezmoi y GNU Stow quedan como alternativas. Una nueva evaluación requiere una fricción
  concreta que el linker no resuelva, y se registra en un ADR nuevo.

## Consequences

- El repositorio deja de versionar una herramienta que no se usa y una evaluación que ya
  no puede ejecutarse.
- Repetir el piloto exige recuperarlo del historial y reinstalar OpenSpec 1.9.0 y
  Chezmoi 2.72.0, las versiones con las que se construyó.
- Los números del piloto quedan resumidos en este ADR; el detalle completo solo está en el
  historial.
- `experiments/` deja de existir. Una evaluación futura crea su propia carpeta, aislada y
  sin ser fuente de ningún perfil.
