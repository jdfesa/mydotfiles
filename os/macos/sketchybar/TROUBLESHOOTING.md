# Sketchybar — Troubleshooting

## Numeric Trial Scope

Los ejemplos numéricos corresponden a la distribución en prueba. Antes de
diagnosticar, consultar `aerospace list-workspaces --all` y distinguir la fuente
en disco de los bindings cargados (`aerospace config --get mode.main.binding --json`).
Si el proceso todavía usa letras, la ausencia de `space.1` no demuestra un fallo:
la [migración controlada](../aerospace/WORKSPACES.md#migration-and-verification) sigue pendiente.

Registro de problemas encontrados en producción y sus soluciones confirmadas.
Para problemas genéricos de instalación, ver el [README](README.md#-troubleshooting-solución-de-problemas).

---

## Problema: Los workspaces de AeroSpace no aparecen después de reiniciar

**Síntoma**: La barra carga, pero los ítems `space.1`, `space.2`, etc. no se crean. En su lugar aparecen ítems genéricos (`item_0`, `item_1`...) sin número ni iconos de apps. Funciona si se recarga manualmente con `sketchybar --reload` o `brew services restart sketchybar` *después* de que el sistema ya cargó.

**Verificación rápida**:
```bash
sketchybar --query space.1
# Si devuelve: [!] Query: Invalid query, or item 'space.1' not found
# → Confirmado: el bug está activo.
```

### Causa raíz

Sketchybar arranca al inicio de sesión (vía Login Items o `launchd`) **antes de que el entorno del shell del usuario esté disponible**. El proceso de Sketchybar corre con un `PATH` mínimo del sistema (`/usr/bin:/bin:/usr/sbin:/sbin`) que **no incluye** `/usr/local/bin`, donde Homebrew instala `aerospace`.

El módulo Lua [`items/spaces/window_managers/aerospace.lua`](items/spaces/window_managers/aerospace.lua) ejecutaba `io.popen("aerospace list-workspaces --all")` con el nombre relativo `aerospace`. Al no encontrarlo, `io.popen` devuelve una cadena vacía sin error visible. El resultado: la tabla de workspaces queda vacía, el bucle `for i, workspace in ipairs(...)` no itera, y los ítems `space.*` nunca se crean.

> Este es el mismo principio documentado en AeroSpace para `exec-and-forget`, pero en dirección opuesta (Sketchybar → AeroSpace).
> Ver: [AeroSpace SCRIPTS.md](../aerospace/SCRIPTS.md), donde se documenta la regla de usar rutas absolutas en scripts y comandos ejecutados por servicios.

### Implementación actual

Definir una constante con la ruta absoluta al binario y usarla en todas las llamadas:

```lua
-- items/spaces/window_managers/aerospace.lua

-- Ruta absoluta necesaria: al iniciar sesión, Sketchybar corre sin el PATH
-- del shell, por lo que 'aerospace' sin ruta completa no se encuentra.
local AEROSPACE = "/usr/local/bin/aerospace"

local function get_workspaces()
  local file = io.popen(AEROSPACE .. " list-workspaces --all")
  ...
end
```

Afecta tres llamadas en el mismo archivo: `get_workspaces()`, `get_current_workspace()`, y `update_space_labels()`.

**Confirmar ruta del binario** si cambia en el futuro:
```bash
which aerospace
# /usr/local/bin/aerospace  ← actualizar la constante si difiere
```

### Regla general

Cualquier `io.popen(...)` o `SBAR.exec(...)` dentro de la config Lua de Sketchybar que llame a un binario instalado por Homebrew **debe usar ruta absoluta**. El PATH del proceso no es el del shell.

| Binario | Ruta absoluta |
|---|---|
| `aerospace` | `/usr/local/bin/aerospace` |
| `sketchybar` | `/usr/local/bin/sketchybar` |
| Otros (`jq`, etc.) | verificar con `which <binario>` |

---

## Manejo de Workspaces vacíos al arrancar (Race Condition)

**Síntoma**: La barra carga pero los workspaces (1, 2, 3, 4, 5) aparecen vacíos o sin iconos de apps. Después de unos segundos, aparecen correctamente sin intervención manual.

**Causa**: Sketchybar arranca (vía LaunchAgent `RunAtLoad` o brew) **antes** que AeroSpace. Cuando `aerospace.lua` se ejecuta, `aerospace list-workspaces --all` devuelve una lista vacía porque el binario aún no está disponible o no terminó de inicializar.

### Asynchronous Initialization

El módulo [`aerospace.lua`](items/spaces/window_managers/aerospace.lua):

1. Programa consultas de lista y foco con `SBAR.exec` y salida JSON, sin
   bloquear la inicialización de los otros widgets.
2. Crea un timer invisible `aerospace_retry` cada **3 segundos**. Lo elimina
   en cuanto los callbacks validan la lista y el foco y crean los ítems.
3. Si una consulta falla, devuelve una lista vacía o datos inválidos, permite
   reintentar. Mientras una consulta esté pendiente no lanza otra en paralelo.
4. Después del intento inicial permite hasta **10 reintentos** del timer
   (30 segundos); al alcanzar el límite elimina el watcher.
5. Si AeroSpace ya responde, crea los ítems al completar los callbacks sin
   esperar el primer tick del timer.

Las consultas se coordinan en `try_initialize()`. Los nombres numéricos
permanecen como strings en las tablas JSON. La actualización periódica de
iconos sigue separada de esta inicialización.

**Por qué no usa reload**: en este caso, `sketchybar --reload` desde el callback
volvia a ejecutar la configuracion repetidamente. Cada ciclo intentaba crear otra
vez todos los items, generaba mensajes `Item already exists` y hacia crecer
`sketchybar.out.log` continuamente. La inicializacion diferida evita recargar la
configuracion completa.

**Fallback**: Si AeroSpace no responde durante los 10 intentos, los workspaces no se crean en ese arranque. El resto de la barra sigue disponible y un reinicio controlado del servicio permite reintentar.

---

## Blocked Lua Initialization

Si el daemon responde pero `sketchybar --query bar` muestra cero ítems, comprobar
si el proceso Lua está detenido en `io_pclose`, `pclose` o `wait4` antes de
completar `SBAR.end_config()`. En ese estado, repetir recargas no corrige la
consulta síncrona que bloquea la inicialización.

El módulo de AeroSpace utiliza `SBAR.exec` para consultar
`list-workspaces --all --json` y `list-workspaces --focused --json`. Esto
mantiene libre el hilo de SbarLua y conserva los nombres numéricos como strings.
No usar `io.popen` en ese camino; SbarLua recomienda su
[API asíncrona](https://github.com/FelixKratz/SbarLua#important-remarks).

Prueba de regresión sin procesos gráficos (Lua 5.4):

```bash
lua os/macos/sketchybar/tests/test-aerospace.lua
```

Verifica callbacks diferidos, IDs numéricos y anteriores, fallos de consulta,
respuestas inválidas, reintentos acotados y ausencia de consultas solapadas.
Una ejecución manual de `lua sketchybarrc` no sustituye al proceso gestionado
por el LaunchAgent.

## Rescate: solo aparece la app actual y faltan los workspaces

**Síntoma confirmado**: Sketchybar carga `front_app` y otros widgets, pero no
muestra los workspaces `1`–`5`. Ejecutar `sketchybar --reload` no lo
resuelve o deja la barra vacía durante el nuevo arranque.

Este caso puede combinar dos problemas:

1. AeroSpace no está corriendo, por lo que el módulo Lua no puede obtener la
   lista de workspaces.
2. Varias recargas dejaron procesos `lua .../sketchybarrc` anteriores vivos.
   Cada proceso intenta administrar los mismos ítems y el log se llena de
   mensajes `Item already exists`.

### Recuperación comprobada

1. Confirmar que AeroSpace responde **antes** de tocar Sketchybar:

```bash
pgrep -fl AeroSpace
aerospace list-workspaces --all
```

El segundo comando debe devolver los cinco workspaces de la prueba aplicada:

```text
1
2
3
4
5
```

Si devuelve `Can't connect to AeroSpace server`, abrir la aplicación y volver a
consultar:

```bash
open -a AeroSpace
aerospace list-workspaces --all
```

No recargar Sketchybar hasta que este comando responda correctamente.

2. Comprobar si hay configuraciones antiguas acumuladas:

```bash
ps ax -o pid,ppid,lstart,command | rg 'sketchybar|sketchybarrc'
```

El estado problemático muestra varios procesos hermanos
`lua ~/.config/sketchybar/sketchybarrc`, con distintas horas de inicio y el
daemon de Sketchybar como `PPID`. Un arranque limpio tiene un único árbol de
configuración; SbarLua puede crear un proceso Lua hijo dentro de ese mismo árbol.

3. Reiniciar el **LaunchAgent completo**, no volver a ejecutar `--reload`:

```bash
launchctl kickstart -k gui/$(id -u)/homebrew.mxcl.sketchybar
```

Este comando termina el daemon y todos sus procesos de configuración antiguos,
y luego inicia una sola instancia desde el LaunchAgent de Homebrew. Es
preferible para este caso a matar PIDs manualmente.

Como alternativa, si Homebrew permite cargar la fórmula:

```bash
brew services restart sketchybar
```

Si Homebrew rechaza el comando porque el tap de Sketchybar no está marcado como
confiable, usar `launchctl kickstart` evita modificar la política de confianza
solo para reiniciar un servicio ya instalado.

4. Esperar unos segundos y verificar:

```bash
aerospace list-workspaces --all
sketchybar --query space.1
sketchybar --query space.2
sketchybar --query space.3
sketchybar --query space.4
sketchybar --query space.5
```

Cada consulta debe devolver un objeto con `"type": "item"` y
`"drawing": "on"`.

### Qué no hacer

- No insistir con `sketchybar --reload` si AeroSpace no responde.
- No ejecutar `killall lua`: puede terminar procesos Lua ajenos a Sketchybar.
- No ejecutar `lua sketchybarrc` como solución permanente. Sirve para
  diagnóstico, pero deja otro event loop fuera del árbol del LaunchAgent.
- No agregar un hook de AeroSpace que recargue Sketchybar automáticamente.

Si hubo muchas recargas, revisar también el tamaño de
`/usr/local/var/log/sketchybar/sketchybar.out.log`. La sección siguiente explica
cómo limpiar el log sin borrarlo.

---

## Problema: El log de Sketchybar crece hasta llenar el disco

**Síntoma**: El sistema empieza a quedarse sin espacio sin una causa evidente. Sketchybar sigue funcionando, pero el archivo de log crece de forma silenciosa durante horas o días.

**Caso real detectado**: `sketchybar.out.log` llegó a ocupar **22 GB**.

**Archivos involucrados**:
```bash
/usr/local/var/log/sketchybar/sketchybar.out.log
/usr/local/var/log/sketchybar/sketchybar.err.log
```

El `LaunchAgent` de Homebrew para Sketchybar redirige stdout y stderr a esos archivos:

```bash
~/Library/LaunchAgents/homebrew.mxcl.sketchybar.plist
```

### Verificación rápida

```bash
du -sh /usr/local/var/log/sketchybar/*.log
ls -lh /usr/local/var/log/sketchybar/*.log
tail -n 80 /usr/local/var/log/sketchybar/sketchybar.out.log
df -h /usr/local/var/log/sketchybar
```

### Log Growth Warning

**Log Warning** aparece en rojo cuando `sketchybar.out.log` o
`sketchybar.err.log` crece al menos 2 MiB respecto de su propia lectura
anterior. La primera lectura deja una línea base; un archivo grande pero
estable no enciende el aviso. Si el archivo cambia de inodo o reduce su
tamaño, se toma una nueva línea base para ese archivo.

El ítem comprueba los tamaños al iniciar la barra y luego cada 12 horas
mientras siga activa. El estado se guarda en
`~/Library/Application Support/sketchybar-log-warning.state` y limita las
comprobaciones a dos por día local, incluso si se inicia la barra varias
veces. El módulo usa el temporizador de SketchyBar y su script termina al
finalizar la lectura de metadatos. No requiere otro servicio de fondo ni lee,
borra o rota los logs. El checker usa el Python 3 de las herramientas de
línea de comandos de macOS.

El aviso se oculta en la siguiente comprobación sin crecimiento. Puedes
desactivar el ítem con `MODULES.log_warning.enable = false` en
[`settings.lua`](settings.lua). Para probar el indicador y el checker sin
reiniciar la barra ni leer los logs reales:

```bash
lua os/macos/sketchybar/tests/test-log-warning.lua
python3 os/macos/sketchybar/tests/test-log-warning.py
```

La prueba de Python también ejecuta el checker como un proceso independiente,
con un prefijo de Homebrew temporal. Aumenta cada log de prueba por separado
y verifica que ambos disparen el aviso sin modificar los archivos.

### Known Log Messages

Si el log contiene muchas líneas como esta:

```text
[i] sketchybar: [?] Regex: No match found for regex '/brew.package\..*/'
```

el ruido viene del módulo de Brew intentando borrar ítems `brew.package.*` aunque no existan.

También se detectó ruido desde el módulo de música cuando `media-control get` devolvía `null`, generando errores repetidos sobre `music.anchor` y artwork ausente.

### Missing Front-App Icons

Si aparecen avisos `Image: Invalid application name` al cambiar de app,
revisa [`front_app.lua`](items/front_app/front_app.lua). Este módulo usa PNG
locales para `scrcpy` y `qemu-system-x86_64`: SketchyBar necesita la ruta de la
imagen, no busca archivos por nombre cuando recibe `app.<nombre>`.

Para las otras apps, el módulo consulta Launch Services de forma asíncrona y
solo solicita un ícono nativo si obtiene un identificador de bundle resoluble.
Si falta la imagen local o no hay bundle, muestra un glifo sin enviar una
ruta inválida. Las consultas se recuerdan mientras se ejecuta la configuración.

Los PNG están en [`items/front_app/icons/`](items/front_app/icons/), con sus
fuentes SVG. Para regenerar un PNG transparente de 64 × 64 px desde esa carpeta,
usa `rsvg-convert` (solo se necesita para editar los recursos):

```bash
rsvg-convert --width 64 --height 64 --output scrcpy.png scrcpy.svg
```

La prueba de regresión no requiere recargar la barra:

```bash
lua os/macos/sketchybar/tests/test-front-app.lua
```

Después de aplicar el cambio de forma controlada, abre un seguimiento con
`tail -n 0 -F /usr/local/var/log/sketchybar/sketchybar.out.log` y alterna entre
`scrcpy`, QEMU y una app como Finder. Los íconos deben cambiar sin nuevos
avisos de ese tipo. Esto no borra el log existente ni lo rota, y no corrige
avisos de ítems duplicados.

### Causas observadas

1. El módulo `brew` ejecutaba `brew update && brew outdated` y dejaba que parte del output terminara en el log de Sketchybar.
2. `SBAR.remove("/brew.package\\..*/")` generaba una línea de log cada vez que no había ítems que coincidieran con ese regex.
3. El módulo `music` consultaba `media-control` cada segundo. Si no había reproducción activa o `media-control` respondía `null`, el módulo intentaba pintar valores inválidos y ensuciaba el log.

### Solución aplicada

1. Vaciar el log gigante sin borrar el archivo:

```bash
truncate -s 0 /usr/local/var/log/sketchybar/sketchybar.out.log
truncate -s 0 /usr/local/var/log/sketchybar/sketchybar.err.log
```

No usar `rm` para esto: mantener el archivo evita problemas con el `LaunchAgent` que ya tiene esa ruta abierta.

2. Desactivar módulos ruidosos o de bajo valor:

```lua
-- settings.lua
music = { enable = false },
```

3. En el módulo Brew, silenciar `brew update` / `brew outdated` y evitar llamar a `SBAR.remove(...)` si antes no se renderizaron paquetes:

```lua
local rendered_package_count = 0

local function render_popup(outdated)
  if rendered_package_count > 0 then
    SBAR.remove("/brew.package\\..*/")
    rendered_package_count = 0
  end
  ...
end

SBAR.exec("/bin/zsh -lc '/usr/local/bin/brew update >/dev/null 2>&1 && /usr/local/bin/brew outdated 2>/dev/null'", function(outdated)
  ...
end)
```

4. Recargar solo Sketchybar para probar:

```bash
sketchybar --reload
```

**No tocar AeroSpace para este problema.** No agregar hooks de reload en `aerospace.toml`.

### Confirmación

Después de vaciar logs, recargar Sketchybar y esperar unos segundos:

```bash
du -sh /usr/local/var/log/sketchybar/*.log
tail -n 40 /usr/local/var/log/sketchybar/sketchybar.out.log
```

El resultado esperado es que los logs queden en `0B` o unos pocos KB y no vuelvan a crecer con el mismo patrón repetitivo.

---

## ⛔ PELIGRO: Lo que NUNCA hay que hacer

> [!CAUTION]
> Las siguientes acciones pueden **congelar macOS** y dejar la máquina inutilizable, requiriendo un reinicio forzado (manteniendo el botón de encendido).

### ❌ NUNCA usar `after-startup-command` con `sketchybar --reload` en `aerospace.toml`

```toml
# ❌ PELIGRO — CAUSA CONGELAMIENTO DE PANTALLA
after-startup-command = ['exec-and-forget /usr/local/bin/sketchybar --reload']
```

**Qué pasa**: `aerospace reload-config` re-dispara `after-startup-command` (bug conocido de AeroSpace). Esto genera un **loop de reload exponencial**:

```
aerospace reload-config
  → re-ejecuta after-startup-command
    → sketchybar --reload
      → aerospace.lua consulta AeroSpace
        → exec-on-workspace-change dispara scripts
          → los scripts llaman a sketchybar
            → posible re-trigger → LOOP
```

Cada iteración spawna procesos nuevos vía `exec-and-forget` (sin control). Los procesos se acumulan exponencialmente → CPU al 100% → **macOS se congela**.

**Por qué es crítico**: AeroSpace es un **window manager** — controla el input de teclado y mouse de toda la máquina. Si entra en un loop de reload:
- No puede procesar eventos de input (teclado, mouse)
- macOS WindowServer se satura con reposicionamientos
- **La pantalla se congela**, sin poder hacer nada salvo reiniciar forzado

### ❌ NUNCA ejecutar `aerospace reload-config` justo después de agregar hooks de startup

Si necesitás agregar un hook como `after-startup-command` o `after-login-command`, **no recargues la config en caliente**. Hacé un reinicio manual controlado donde puedas forzar quit si algo falla.

### Regla general: archivos de riesgo crítico

| Archivo | Riesgo | Por qué |
|---------|--------|---------|
| `aerospace.toml` | 🔴 **CRÍTICO** | Controla el window manager. Un error congela la pantalla. |
| LaunchAgents (`~/Library/LaunchAgents/`) | 🔴 **CRÍTICO** | Se ejecutan al login. Un loop puede impedir el arranque. |
| `sketchybarrc` / `init.lua` | 🟡 **ALTO** | Corre como daemon. Un crash reinicia en loop (por `KeepAlive`). |

### Cómo recuperarse si la pantalla se congela

1. **Opción 1**: Mantener el botón de encendido ~10 segundos para forzar apagado.
2. **Opción 2**: Si SSH está habilitado, conectarse desde otro dispositivo y matar los procesos: `killall AeroSpace && killall sketchybar`.
3. **Opción 3**: Si podés abrir Terminal (Cmd+Opt+Esc → Force Quit), revertir el cambio: `git checkout -- aerospace/aerospace.toml` en el repo de dotfiles.

---
