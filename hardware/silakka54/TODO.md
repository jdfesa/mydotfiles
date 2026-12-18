# Silakka54 Tasks

Revisiones pendientes del layout de Vial. Ninguna autoriza cambiar
[`silakka54_main.vil`](silakka54_main.vil): el layout actual es una decisión
pensada con cuidado, y un cambio se acuerda antes de hacerlo. Las reglas de estado
son las del [TODO del repositorio](../../TODO.md#status-rules).

## Review

- [ ] **Proponer mejoras al layout de Vial.**
  - Alcance: las capas, los combos, los *tap dances* y los *key overrides* de
    `silakka54_main.vil`.
  - Motivo: los atajos tienen que funcionar igual en macOS, Debian y Windows y
    viajar con el teclado, sin usar la fila superior; ver
    [la decisión de ergonomía](README.md#decisión-personal-de-ergonomía-evitar-la-fila-superior).
  - Evidencia: la `P` de la capa 2 envía `SGUI(KC_4)` (`Gui+Shift+4`). En macOS es
    la captura de una región; en Debian, `Super+Shift+4` lleva la ventana al
    escritorio 4, según [Virtual Desktops](../../os/linux/debian/shortcuts.md#virtual-desktops).
    El layout usa dos combos (`J+K` para `Esc` y los dos `Shift` para Caps Word) y
    ningún *tap dance*, *key override* ni macro.
  - Cierre: una lista de cambios propuestos con su motivo, revisada antes de tocar
    el archivo.

- [ ] **Evaluar un remapeador de teclado en el sistema: kanata o keyd.**
  - Alcance: decidir si conviene remapear en el sistema además de en el firmware.
  - Motivo: el firmware ya lleva las capas a cualquier sistema sin instalar nada.
    Un remapeador agrega otra capa con su propia configuración. kanata usa el mismo
    archivo en Linux, macOS y Windows, pero no está en APT; keyd solo funciona en
    Linux, está en APT (2.5.0) y corre como servicio del sistema.
  - Cierre: la decisión registrada con el caso que la justifique, como un teclado
    sin Vial o una tecla que tenga que enviar algo distinto en cada sistema, o su
    descarte.
