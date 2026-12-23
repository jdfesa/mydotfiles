#!/bin/bash
# Script llamado por aerospace exec-on-workspace-change.
# Actualiza el highlight de los workspaces en Sketchybar via CLI directo.
# AeroSpace pasa $AEROSPACE_FOCUSED_WORKSPACE como variable de entorno.

FOCUSED="${AEROSPACE_FOCUSED_WORKSPACE:-}"
AEROSPACE="${AEROSPACE_BIN:-/usr/local/bin/aerospace}"
SBAR="${SKETCHYBAR_BIN:-/usr/local/bin/sketchybar}"

# Consultar el proceso evita duplicar IDs y soporta una migración gradual.
# Las rutas alternativas permiten probar el hook sin tocar la sesión gráfica.
WORKSPACES=$("$AEROSPACE" list-workspaces --all) || exit 1

# Colores de la barra (ARGB hex), los de sketchybar/themes/quickshell.lua
COLOR_ACTIVE=0xff987afb     # borde activo, violeta
COLOR_INACTIVE=0x00000000   # sin borde

while IFS= read -r ws; do
  [ -n "$ws" ] || continue
  if [ "$ws" = "$FOCUSED" ]; then
    "$SBAR" --set "space.$ws" \
      icon.highlight=on \
      label.highlight=on \
      background.border_color="$COLOR_ACTIVE"
  else
    "$SBAR" --set "space.$ws" \
      icon.highlight=off \
      label.highlight=off \
      background.border_color="$COLOR_INACTIVE"
  fi
done <<< "$WORKSPACES"
