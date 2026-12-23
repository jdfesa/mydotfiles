> [!NOTE]
> Configuración anterior de SketchyBar, conservada como referencia durante el
> rediseño. No está enlazada en ningún perfil; la barra activa es
> [`../sketchybar`](../sketchybar/README.md).

<h1 align="center">
  SketchyBar Configuration (Lua)
</h1>

<p align="center">
  <b>Left Side</b><br>
  <img src="screenshots/preview_left.png" alt="Sketchybar Preview Left" width="100%">
</p>
<p align="center">
  <b>Right Side</b><br>
  <img src="screenshots/preview_right.png" alt="Sketchybar Preview Right" width="100%">
</p>

<p align="center">
  <b>Una configuración moderna, rápida y mantenible escrita en Lua.</b>
</p>

Esta configuración es una evolución completa migrada de Bash a **Lua** (usando SbarLua). Ofrece un rendimiento superior, animaciones más fluidas y una estructura de código más limpia y mantenible.

---

## 🚀 Instalación y Dependencias

Para poder replicar esta configuración en cualquier máquina nueva, sigue estos pasos en orden.

### 1. Prerrequisitos (Homebrew)
Necesitamos instalar el núcleo de Sketchybar y varias utilidades para los widgets (clima, audio, etc.).

```sh
# Agregar los repositorios necesarios (Taps)
brew tap FelixKratz/formulae
brew tap joncrangle/tap

# Instalar Sketchybar y el helper de estadísticas
brew install sketchybar sketchybar-system-stats

# Instalar lenguajes y herramientas
# - lua: Lenguaje de la configuración
# - jq: Procesador JSON (vital para el clima)
# - switchaudio-osx: Cambiar dispositivos de audio
# - media-control: Controlar reproducción multimedia
# - imagemagick: Procesamiento de imágenes de iconos
brew install lua jq switchaudio-osx media-control imagemagick
```

### 2. Instalar Fuentes (CRÍTICO)
Sin estas fuentes, verás rectángulos o signos de interrogación en lugar de iconos.

```sh
# Fuentes de iconos y monoespaciadas
brew install --cask font-sketchybar-app-font font-maple-mono-nf-cn
brew install --cask font-hack-nerd-font
```

### 3. Instalar SbarLua (Motor Lua)
Esta configuración **NO** funciona con scripts bash tradicionales. Necesitas compilar e instalar el helper de Lua.

```sh
# Clonar y compilar SbarLua
git clone --depth 1 --quiet https://github.com/FelixKratz/SbarLua.git /tmp/sbarlua
cd /tmp/sbarlua && make install
rm -rf /tmp/sbarlua
```
> **Nota**: Esto instalará `sketchybar.so` en una ruta donde Lua pueda encontrarlo (usualmente `/usr/local/lib/` o `~/.local/share/sketchybar/`).

---

## 📂 Instalación de la Configuración (Dotfiles)

Si ya tienes este repositorio clonado en tu máquina, solo necesitas crear el enlace simbólico.

```sh
# Asegúrate de que no exista una configuración previa
rm -rf ~/.config/sketchybar

# Crea el enlace simbólico (Ajusta la ruta si tus dotfiles están en otro lado)
ln -sf ~/mydotfiles/os/macos/sketchybar ~/.config/sketchybar

# Reinicia Sketchybar para aplicar cambios
brew services restart sketchybar
```

---

## 📂 Estructura del Proyecto

Esta configuración carga un solo entorno Lua, lo que reduce drásticamente el uso de CPU comparado con scripts bash.

- **`init.lua`**: Punto de entrada. Inicializa la barra y carga los demás archivos.
- **`settings.lua`**: Configuración global (Fuentes, Colores, Márgenes, `WINDOW_MANAGER`).
- **`items/`**: Definición de cada widget.
  - **`spaces/window_managers/aerospace.lua`**: Módulo de integración con AeroSpace (workspaces + indicador de modo).
  - **`spaces/window_managers/macos_native.lua`**: Módulo para Spaces nativos de macOS (no activo).
  - **`weather/`**: Script híbrido para el clima (`weather.lua` + `weather.sh`).
  - **`monitor/`**: Scripts de sistema (CPU, RAM, Wifi).
  - **`front_app/`**: Muestra la app activa con un ícono local o nativo y usa
    un glifo si no hay imagen disponible.
  - **`log_warning/`**: Muestra un aviso rojo si crecen los logs de la barra.
- **`helpers/`**: Funciones de utilidad y tablas de iconos.

---

## 🌟 Widgets Destacados y Personalizaciones

Hemos realizado varias mejoras clave sobre la configuración base de *Efterklang*:

### 1. Clima (Weather)
- **Híbrido**: Usa un script shell para llamar a `wttr.in` y Lua para renderizar.
- **Requisito**: `jq` debe estar instalado.
- **Personalización**: Muestra iconos dinámicos según el estado del tiempo.

### 2. Monitor de RAM Preciso
- **Mejora**: Usamos un script personalizado (`ram.sh`) que calcula la memoria "Wired + App + Compressed" usando `vm_stat`, dando un % real de uso, mucho más preciso que el comando `memory_pressure`.

### 3. Integración con AeroSpace (Window Manager)

Sketchybar reemplaza los Spaces nativos de macOS mostrando los workspaces de AeroSpace.

- **Configuración**: En `settings.lua`, `WINDOW_MANAGER = "aerospace"` activa el módulo correspondiente.
- **Módulo**: `items/spaces/window_managers/aerospace.lua` crea los ítems de workspace.

#### Decisiones técnicas importantes

| Problema | Solución |
|---|---|
| `SBAR.add("space", ...)` solo acepta IDs enteros (Spaces de macOS) | Se usa `SBAR.add("item", ...)` que acepta nombres string como `"1"`, `"2"`, `"3"` (no son IDs nativos) |
| Los eventos Lua (`subscribe`) no reaccionaban bien para controlar el ítem de modo o el highlight del workspace | Se eliminaron los subscribers Lua; AeroSpace controla los ítems directamente vía CLI (`sketchybar --set`) usando scripts externos (Ver [SCRIPTS.md](../aerospace/SCRIPTS.md)) |
| `exec-and-forget` de AeroSpace no encontraba el binario `sketchybar` | Se usa la ruta absoluta `/usr/local/bin/sketchybar` (ver [SCRIPTS.md](../aerospace/SCRIPTS.md)) |
| `sketchybar --reload` no siempre reemplaza los procesos Lua anteriores | Se usa `launchctl kickstart -k gui/$(id -u)/homebrew.mxcl.sketchybar` para reiniciar todo el árbol del servicio. Ver el [procedimiento de rescate](TROUBLESHOOTING.md#rescate-solo-aparece-la-app-actual-y-faltan-los-workspaces) |
| Los workspaces no aparecen al reiniciar (los ítems `space.*` no se crean) | Sketchybar arranca sin el PATH del shell; `io.popen("aerospace ...")"` falla silenciosamente. Solución: ruta absoluta `"/usr/local/bin/aerospace"` en [`aerospace.lua`](items/spaces/window_managers/aerospace.lua). Ver [TROUBLESHOOTING.md](TROUBLESHOOTING.md) |
| La inicialización Lua puede bloquearse en `io.popen` / `pclose` antes de enviar los ítems a la barra | El módulo usa `SBAR.exec` con JSON para consultar lista y foco asíncronamente; incluye reintentos acotados y [regresión aislada](tests/test-aerospace.lua). |
| AeroSpace no estaba listo al arrancar (race condition) — los workspaces aparecen vacíos | Auto-retry timer en `aerospace.lua`: consulta AeroSpace cada 3s (máx. 10 intentos), crea los items cuando responde y luego se elimina. No ejecuta `sketchybar --reload`. Ver [TROUBLESHOOTING.md](TROUBLESHOOTING.md#manejo-de-workspaces-vacíos-al-arrancar-race-condition) |

#### Componentes

1. **Workspaces (1, 2, 3, 4, 5)**: Ítems a la izquierda de la barra que muestran cada workspace con su número e íconos de las apps que contiene. El workspace activo se resalta en color lavanda.
2. **Indicador de modo (`aerospace_mode`)**: Ítem oculto por defecto (`drawing = false`). AeroSpace lo muestra/oculta con `aerospace/scripts/update_mode_indicator.sh` al entrar/salir de modos. Muestra `[S]` para servicio y `[R]` para resize.

La distribución numérica está en prueba. El módulo consulta los workspaces al
inicializar; recargar AeroSpace no reconstruye los ítems existentes de la barra.
Seguir la [migración controlada](../aerospace/WORKSPACES.md#migration-and-verification)
antes de validar que solo aparezcan los cinco números.

El indicador de la aplicación activa (`front_app`, icono y nombre) queda
**después de `space.5`** en el bloque izquierdo: `1 → 2 → 3 → 4 → 5 → app activa`.
El módulo fija ese orden después de crear los workspaces asíncronamente, también
cuando el proceso aparece durante un reintento. Los iconos dentro de cada
workspace siguen representando sus ventanas y no sustituyen a `front_app`.

---

## 🔧 Troubleshooting (Solución de Problemas)

### "Veo cuadrados en lugar de iconos"
- **Causa**: Falta la fuente `sketchybar-app-font` o las Nerd Fonts.
- **Solución**: Reinstala las fuentes del paso 2 y reinicia la barra (`sketchybar --reload`).

### "El clima no carga o sale vacío"
- **Causa**: Probablemente `jq` no está instalado o no está en el PATH.
- **Verificación**: Ejecuta `which jq`. Si no sale nada, `brew install jq`.
- **API**: Verifica que tienes internet, ya que `wttr.in` requiere conexión.

### "No pasa nada al reiniciar o error de Lua"
- **Causa**: Probablemente **SbarLua** no se instaló bien.
- **Solución**: Repite el paso 3 ("Instalar SbarLua"). Verifica si existe el archivo con `ls /usr/local/lib/sketchybar.so` o `ls ~/.local/share/sketchybar/sketchybar.so`.

### "Espacios con nombres raros"
- Revisa `settings.lua`. Si quieres números, asegúrate de que `ID_STYLE` sea `nil`.

### "No veo los workspaces de AeroSpace / solo veo un Space"
- Verifica que `WINDOW_MANAGER = "aerospace"` en `settings.lua`.
- Ejecuta `brew services restart sketchybar` (un `--reload` no siempre recarga los módulos Lua).
- Verifica que AeroSpace está corriendo: `aerospace list-workspaces --all`.

### "Los workspaces no aparecen después de reiniciar el sistema"
- **Causa conocida**: Sketchybar arranca sin el PATH del shell; el binario `aerospace` no se encuentra desde Lua. O bien ocurre una "race condition" durante el arranque de macOS.
- **Estado de Pruebas**: Se implementó una solución (auto-retry timer) que funcionó con éxito en el arranque actual, logrando que AeroSpace cargue y al final Sketchybar se actualice con la información correcta de los workspaces. **IMPORTANTE:** Se debe probar este comportamiento durante N arranques para confirmar que siempre sea funcional de manera consistente y no dependa de otros factores aleatorios del arranque.
- **Verificación**: después de aplicar la prueba numérica, comprobar que `aerospace list-workspaces --all` incluya `1` y consultar `sketchybar --query space.1`. Si AeroSpace todavía usa letras, que no exista `space.1` no demuestra este fallo.
- **Implementación principal**: ruta absoluta en [`aerospace.lua`](items/spaces/window_managers/aerospace.lua) y auto-retry timer.
- **Detalle completo**: [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

### "El indicador de modo [S]/[R] no aparece al entrar a un modo"
- Verifica que `aerospace.toml` llama a `aerospace/scripts/update_mode_indicator.sh`.
- Si cambiaste la ubicación de Sketchybar, actualizá la ruta con `which sketchybar`.

### ⛔ "Se congeló la máquina después de modificar aerospace.toml"
- **Causa**: Se usó `after-startup-command` con `sketchybar --reload`, creando un loop de reload exponencial.
- **NUNCA hacer esto** — ver [TROUBLESHOOTING.md — Sección PELIGRO](TROUBLESHOOTING.md#-peligro-lo-que-nunca-hay-que-hacer).
- **Recovery**: Mantener el botón de encendido ~10s para apagar. Revertir con `git checkout -- aerospace/aerospace.toml`.
