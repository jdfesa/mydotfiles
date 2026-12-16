# Sway

El perfil [`debian-sway`](../../../profiles/debian-sway.links) es opcional.
Comparte la [base de Debian](../debian/README.md) con Plasma, pero no presupone
que Sway esté instalado ni cambia el escritorio predeterminado.

Cuando se pruebe Sway, mantén aquí su configuración y limita el inicio de
barras, notificaciones y bloqueo a esa sesión. Revisa cada componente de
[Wayland](../wayland/README.md) antes de reutilizarlo: la barra actual usa
módulos `hyprland/*` y el menú de energía invoca `hyprlock`. No importes la
capa completa de Hyprland ni sus variables globales de entorno.
