# Split Contributor and Platform Guides

Status: Accepted
Date: 2026-12-18

## Context

`AGENTS.md` concentraba las reglas comunes de trabajo y las de cada sistema: el
inventario de Debian, los atajos de Plasma y el flujo de Git convivían en un solo
archivo, y el README raíz repetía partes de la arquitectura, los perfiles y la
restauración de macOS. Se trabaja en un sistema por vez, de modo que cada sesión cargaba
reglas que no aplicaban y el mapa del repositorio se volvía difícil de seguir. Solo
`AGENTS.md` se carga solo en los agentes; cualquier otro archivo se lee porque
`AGENTS.md` lo indica.

## Decision

- `CONTRIBUTING.md`, en la raíz, guarda las reglas comunes para cualquier persona o
  agente: sincronización, ramas, commits, PR, documentación, secretos, despliegue y
  verificación.
- `AGENTS.md` define el procedimiento obligatorio de los agentes: el orden de lectura,
  la detección del sistema y la sesión, la guía que corresponde a cada uno, las acciones
  que requieren aprobación y las reglas que no admiten excepción. Repite esas reglas a
  propósito, porque un agente puede no seguir un enlace; un cambio de regla actualiza
  los dos archivos en el mismo commit.
- Cada sistema o sesión con reglas propias tiene un `CONTRIBUTING.md` en su módulo
  (`os/macos/`, `os/linux/debian/`, `os/linux/arch/`, `os/linux/kde/`). Su `README.md`
  explica qué contiene y cómo se usa; su `CONTRIBUTING.md`, cómo se cambia.
- El README raíz queda como portada: plataformas, inicio rápido, estructura e índice. Su
  contenido detallado pasa al documento que trata cada tema.
- `scripts/check-doc-links` comprueba en CI los enlaces relativos y sus anclas.

## Consequences

Agregar un sistema implica crear su carpeta, su guía y una fila en las tablas de
`AGENTS.md` y `CONTRIBUTING.md`. Mover o renombrar una sección rompe la validación hasta
actualizar sus enlaces. La repetición entre `AGENTS.md` y `CONTRIBUTING.md` se limita a
las reglas que no admiten excepción.
