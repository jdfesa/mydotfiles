# Separate Linux Distributions and Sessions

Status: Accepted
Date: 2026-12-16

## Context

Un equipo Debian puede ofrecer Plasma y Sway al mismo usuario. Ambos usan
Wayland, pero no por eso comparten los módulos de escritorio de Hyprland,
los paquetes de Arch ni todos sus destinos bajo `$HOME`.

## Decision

- Reservar `os/linux/arch/` y `os/linux/debian/` para diferencias de
  distribución. Conservar los paquetes de Arch en `os/linux/packages/`:
  sus instaladores, pruebas y consumidores ya usan esa ruta.
- Mantener los módulos de sesión al mismo nivel que `x11/` y `wayland/`,
  según el [ADR 0004](0004-use-standard-linux-runtime-paths.md). Los perfiles
  seleccionan las piezas compatibles, no árboles completos por distribución.
- Componer cada sesión de Debian sobre la misma base. Si dos perfiles
  escriben el mismo destino, deben seleccionar la misma fuente. No usar
  `--repair` para alternar sesiones.

## Consequences

No se mueven fuentes enlazadas ni se duplican configuraciones. La prueba de
ambos perfiles en un único hogar temporal detecta colisiones de enlaces, pero
no sustituye las pruebas de paquetes, arranque y servicios en Debian.
