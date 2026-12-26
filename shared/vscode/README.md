# VS Code

## macOS

El perfil `macos-main` enlaza la configuración general de VS Code:

```bash
~/Library/Application Support/Code/User/settings.json -> ~/mydotfiles/shared/vscode/settings.json
```

La version actual adopta solo la parte segura de la estetica del repo `dotfiles-main`: color theme Catppuccin Mocha, pero iconos nativos de VS Code y sin CSS externo activo.

La lista de fuentes del terminal ya incluye `JetBrainsMono Nerd Font Mono`.
La fuente se instala con el cask `font-jetbrains-mono-nerd` del
[Brewfile esencial](../../os/macos/packages/homebrew/10-essential/Brewfile).

## Arch Linux

El perfil opcional `arch-vscode` enlaza la [configuración mínima de Linux](../../os/linux/vscode/settings.json)
a `~/.config/Code/User/settings.json`. Solo fija la fuente del terminal
integrado para que se vean los símbolos del prompt; no aplica los ajustes de macOS.
La fuente se instala con `ttf-jetbrains-mono-nerd`, incluido en el
[manifiesto base de Arch](../../os/linux/packages/lists/10-workstation-base.txt).

Desde la raíz del clon, con VS Code y la fuente instalados:

```sh
scripts/link --dry-run arch-vscode
scripts/link arch-vscode
scripts/doctor arch-vscode
fc-match -f '%{family}\n' 'JetBrainsMono Nerd Font Mono'
```

Si ya existe un `settings.json` local, el instalador no lo reemplaza. En ese
caso, ajusta `terminal.integrated.fontFamily` en los **ajustes de usuario (JSON)**
a `JetBrainsMono Nerd Font Mono` sin borrar otras preferencias. Comprueba que
`fc-match` devuelva esa familia y que los símbolos se vean en un terminal integrado nuevo.

## Debian

El perfil `debian-kde` enlaza una [configuración propia](../../os/linux/debian/vscode/settings.json)
para el paquete de Flathub: la fuente del terminal y el zsh del sistema. No aplica los
ajustes de macOS. Instalación y límites del paquete, en
[Debian Apps](../../os/linux/debian/debian-apps.md#vs-code).

## Archivos

- `settings.json`: configuracion activa. VS Code la lee por symlink.
- `custom.css`: CSS experimental basado en `dotfiles-main`. Queda guardado, pero no activo por defecto.
- `extensions.txt`: extensiones recomendadas para que esta configuracion no quede a medias.
- `settings.json.bak`: respaldo historico previo, util para volver a una base mas simple.

## Que cambia

- Tema principal: `Catppuccin Mocha`.
- Iconos de archivos: `vs-seti`, el tema Seti incluido por defecto en VS Code.
- Iconos internos de VS Code: `Default`.
- Activity bar arriba, como en la captura del repo descargado.
- Command palette y scrollbars quedan con comportamiento nativo por ahora.
- Explorer con iconos visibles. Se evita ocultar acciones del titulo del sidebar mientras se aprende la configuracion.
- Status bar con mejor lectura para modo Vim.
- Animaciones desactivadas por ahora para evitar efectos colaterales de `custom-ui-style`.

## Iconos

Hay tres capas distintas:

- `workbench.iconTheme`: iconos de archivos y carpetas del explorer. Ahora usa `vs-seti`.
- `workbench.productIconTheme`: iconos internos de VS Code, como search, source control, debug y layout. Ahora usa `Default`.
- `custom.css`: puede ocultar botones si usa `display: none`. No esta activo por defecto.

Si en el futuro quieres una interfaz mas minimalista, activar CSS solo de a un bloque por vez y documentar por que. El punto de partida debe ser una UI completa y entendible.

## Dependencias

Instalar extensiones desde esta carpeta:

```bash
cat ~/mydotfiles/shared/vscode/extensions.txt | xargs -L 1 code --install-extension
```

Las extensiones de Catppuccin pueden quedar instaladas para probar temas, pero la configuracion activa no depende de sus iconos. Las mas importantes si se reactiva la estetica experimental son:

- `subframe7536.custom-ui-style`
- `brandonkirbyson.vscode-animations`
- `catppuccin.catppuccin-vsc`
- `catppuccin.catppuccin-vsc-icons`
- `alexdauenhauer.catppuccin-noctis-icons`
- `miguelsolorio.fluent-icons`

## CSS experimental

Por defecto esta desactivado:

```jsonc
"custom-ui-style.external.imports": [],
"custom-ui-style.external.loadStrategy": "disable",
"custom-ui-style.stylesheet": {}
```

Para volver a probar el CSS:

```jsonc
"custom-ui-style.external.imports": [
  "file:///Users/jd/mydotfiles/shared/vscode/custom.css"
],
"custom-ui-style.external.loadStrategy": "refetch"
```

Despues:

1. Abrir la command palette.
2. Ejecutar `Enable custom ui style` o `Custom UI Style: Reload`.
3. Recargar VS Code.

Si algo desaparece, ejecutar `Custom UI Style: Rollback, cleanup and restart instantly`.

## Rollback

Si el cambio no convence:

1. Ejecutar `Custom UI Style: Rollback, cleanup and restart instantly` desde la command palette.
2. Restaurar el respaldo simple:

```bash
cp ~/mydotfiles/shared/vscode/settings.json.bak ~/mydotfiles/shared/vscode/settings.json
```

Si quieres volver exactamente al estado anterior de este repo antes de esta prueba y todavia no hiciste commit:

```bash
git restore shared/vscode/settings.json shared/vscode/extensions.txt shared/vscode/README.md
rm ~/mydotfiles/shared/vscode/custom.css
```

## Notas

El repo descargado tambien trae `keybindings.json`, pero no se adopta automaticamente porque cambia demasiado la memoria muscular: explorer estilo Vim, navegacion de paneles, terminal y Markdown. Si mas adelante quieres probarlo, conviene importarlo como experimento separado y documentar cada bloque.

Ghostty y Kitty no se tocan desde esta carpeta. Su estetica actual vive en sus propias configuraciones y ya tiene shaders/tema que te gustan.
