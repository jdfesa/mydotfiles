# Git / GitHub identity

Notas para mantener una identidad de Git util sin exponer correos personales en commits futuros.

## Politica recomendada

- Usar un correo `noreply` de GitHub para commits publicos.
- No documentar correos personales ni institucionales dentro del repo.
- Mantener activado `Keep my email addresses private` en GitHub.
- Activar `Block command line pushes that expose my email` para evitar pushes accidentales con un correo privado.

## Configuracion en GitHub

En GitHub:

```text
Settings -> Emails
```

Verificar:

```text
Keep my email addresses private: On
Block command line pushes that expose my email: On
```

GitHub muestra un correo `noreply` con este formato:

```text
<id+usuario@users.noreply.github.com>
```

Ese es el correo que conviene usar en Git local.

### Por que activar el bloqueo si Git ya usa `noreply`

Son dos capas distintas:

- `git config --global user.email ...` define el camino normal: los commits futuros usan el correo `noreply`.
- `Block command line pushes that expose my email` es una red de seguridad de GitHub: si algun commit llega con un correo privado, GitHub bloquea el push antes de publicarlo.

El bloqueo no cambia commits buenos, no reescribe historial y no afecta pushes normales. Solo aparece cuando detecta un commit que expondria un correo marcado como privado en la cuenta de GitHub.

Casos en los que protege:

- un repo tiene un `user.email` local viejo que pisa el global;
- se usa otra maquina sin configurar;
- una herramienta crea commits con otra identidad;
- se cambia el correo temporalmente y queda olvidado;
- se clona o copia un repo antiguo con `.git/config` ya configurado.

## Linux installation

### Git

En Debian suele venir instalado. Verificar:

```bash
git --version
```

Si no está:

```bash
sudo apt install git
```

En Arch, `git` y `github-cli` forman parte de la lista oficial
[`10-workstation-base.txt`](../../os/linux/packages/lists/10-workstation-base.txt).

### GitHub CLI

Instalación en `~/.local`, sin `sudo`, verificada en Debian 13 (KDE Plasma, amd64).
Primero se descarga la última versión y se verifica su checksum:

```bash
V=$(curl -s https://api.github.com/repos/cli/cli/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4 | sed 's/^v//')
cd "$(mktemp -d)"
curl -sSLO https://github.com/cli/cli/releases/download/v$V/gh_${V}_linux_amd64.tar.gz
curl -sSLO https://github.com/cli/cli/releases/download/v$V/gh_${V}_checksums.txt
grep linux_amd64.tar.gz gh_${V}_checksums.txt | sha256sum -c -
```

Solo si `sha256sum` responde `OK`, se instala:

```bash
mkdir -p ~/.local/opt ~/.local/bin
tar -xzf gh_${V}_linux_amd64.tar.gz -C ~/.local/opt
ln -sfn ~/.local/opt/gh_${V}_linux_amd64 ~/.local/opt/gh
ln -sf ~/.local/opt/gh/bin/gh ~/.local/bin/gh
gh --version
```

Notas:

- `~/.local/bin` tiene que estar en el `PATH`.
- En ARM, reemplazar `linux_amd64` por `linux_arm64`.
- Esta instalación no se actualiza sola: para actualizar se repiten los mismos
  comandos. El enlace `~/.local/opt/gh` pasa a apuntar a la versión nueva.
- Con `sudo`, la alternativa es el repositorio apt oficial de GitHub (ver
  <https://cli.github.com>), que sí se actualiza con `apt`.

## Bootstrap de Git en una maquina nueva

Esto se hace una vez despues de instalar Git por primera vez:

```bash
git config --global init.defaultBranch main
git config --global user.name "José Sandoval"
git config --global user.email "<id+usuario@users.noreply.github.com>"
```

Verificacion base:

```bash
git config --global --list
git config --global --get init.defaultBranch
git config --global --get user.name
git config --global --get user.email
```

Valores esperados:

```text
init.defaultBranch=main
user.name=José Sandoval
user.email=<id+usuario@users.noreply.github.com>
```

Notas:

- `init.defaultBranch=main` evita que nuevos repos nazcan con `master`.
- `user.email` debe usar el `noreply` de GitHub si el repo puede ser publico.
- La configuracion local de un repo puede pisar la global; verificar con `git config --show-origin --get-all user.email` si algo no cuadra.
- Los acentos en `user.name` no causan problemas: Git guarda los nombres en UTF-8. GitHub vincula los commits a la cuenta por el correo, no por el nombre.

## GitHub CLI login

`gh auth login` usa menús interactivos, así que se ejecuta en una terminal
normal, no desde un agente ni desde un comando sin TTY:

```bash
gh auth login
```

Opciones:

```text
GitHub.com -> HTTPS -> Authenticate Git with your GitHub credentials: Yes -> Login with a web browser
```

Después se pega en el navegador el código de 8 caracteres que muestra la terminal.

Verificación:

```bash
gh auth status
git config --global --get-regexp credential
```

`gh auth status` tiene que mostrar:

```text
Logged in to github.com account <usuario> (keyring)
```

`git config` tiene que mostrar `gh auth git-credential` como helper de
`github.com` y `gist.github.com`:

```text
credential.https://github.com.helper
credential.https://github.com.helper !/home/<usuario-local>/.local/bin/gh auth git-credential
credential.https://gist.github.com.helper
credential.https://gist.github.com.helper !/home/<usuario-local>/.local/bin/gh auth git-credential
```

La línea `helper` vacía es normal: `gh` la agrega para que ningún otro helper
intervenga en esos hosts. El helper apunta al enlace `~/.local/bin/gh`, no al
directorio versionado, así que actualizar `gh` no lo rompe.

### Token lifetime

No hace falta volver a iniciar sesión. El token de acceso dura 8 horas y `gh` lo
renueva solo con un refresh token válido por 6 meses. Cada renovación entrega un
refresh token nuevo, así que la sesión no vence mientras se use `git` o `gh`
contra GitHub al menos una vez cada 6 meses. `gh auth status` lo indica con
`Expiring token that gh refreshes automatically` y las dos fechas de vencimiento
(verificado con `gh` 2.108.0).

No conviene reemplazarlo por un token classic sin vencimiento: si se filtra,
sirve indefinidamente hasta que se revoque a mano.

### Token storage

El token queda cifrado en el llavero del sistema, mediante la API Secret Service
(`org.freedesktop.secrets`). En Debian 13 con KDE Plasma la provee
`gnome-keyring`. Para comprobar que hay un llavero antes del login:

```bash
busctl --user list | grep org.freedesktop.secrets
```

> [!WARNING]
> Si no hay llavero, `gh` guarda el token en texto plano en
> `~/.config/gh/hosts.yml`, y `gh auth status` muestra esa ruta en lugar de
> `(keyring)`.

## Credenciales por sistema operativo

La identidad (`user.name`, `user.email`) y `init.defaultBranch` son portables entre macOS, Linux y Windows. Lo que cambia segun el sistema operativo es el `credential.helper`, es decir, donde Git guarda o recupera credenciales/tokens.

### macOS

```bash
git config --global credential.helper osxkeychain
```

Usa el llavero de macOS.

`gh` se instala desde el
[Brewfile](../../os/macos/packages/homebrew/10-essential/Brewfile). Si además se
quiere usar como helper para GitHub, `gh auth setup-git` lo configura igual que
en Linux; `osxkeychain` sigue cubriendo los demás hosts.

### Linux

Usar `gh` como helper de credenciales. Se configura solo al responder `Yes` a
`Authenticate Git with your GitHub credentials` durante `gh auth login` (ver
[GitHub CLI login](#github-cli-login)), o a mano:

```bash
gh auth setup-git
```

Solo cubre `github.com` y `gist.github.com`; para otros hosts sigue valiendo el
`credential.helper` general.

Alternativas sin `gh`:

```bash
git config --global credential.helper cache
git config --global credential.helper store
```

`cache` guarda las credenciales en memoria por un tiempo limitado. `store` las guarda en texto plano en `~/.git-credentials`, así que usarlo solo si se entiende el riesgo.

### Windows

Con Git for Windows normalmente conviene usar Git Credential Manager:

```bash
git config --global credential.helper manager
```

En instalaciones antiguas puede aparecer como `manager-core`. Si `gh` está
instalado, `gh auth setup-git` también funciona como en Linux.

## Configuracion local de Git

Global, para todos los repositorios:

```bash
git config --global user.name "José Sandoval"
git config --global user.email "<id+usuario@users.noreply.github.com>"
```

Solo para este repo:

```bash
git config user.name "José Sandoval"
git config user.email "<id+usuario@users.noreply.github.com>"
```

Verificar:

```bash
git config --global --get user.email
git config --get user.email
git log -1 --format='%an <%ae>'
```

## Commits antiguos

Cambiar `user.email` no reescribe commits anteriores. Los commits ya publicados conservan la metadata con la que fueron creados.

No reescribir historial salvo que haya una razon fuerte: cambia hashes, requiere force push y no elimina necesariamente copias, forks o caches. La prioridad es cortar la exposicion futura.
