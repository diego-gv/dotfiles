# Instalación y actualización

El [README](../README.md#opción-1-instalación-rápida-one-liner) contiene los comandos de inicio.
El [catálogo](COMPONENTS.md#software-por-perfil) enlaza los perfiles y paquetes.

## Descarga inicial

El comando de una línea confía en HTTPS y en el origen oficial. Puede empezar
a ejecutar el bootstrap antes de que termine la descarga. Para revisar el
script y exigir que la descarga se complete, guárdalo primero en un archivo y
ejecútalo después de verificar que la descarga terminó correctamente. La
descarga publicada carece de una verificación SHA-256 previa.

El [bootstrap](../bootstrap.sh) necesita Bash, APT/dpkg y sudo cuando faltan
sus paquetes. Ejecútalo como tu usuario. Clona la versión publicada fijada en
el script y crea `main` en ese commit. El destino predeterminado es
`~/.dotfiles` y su directorio padre debe existir. Rechaza destinos existentes
y conserva un clon parcial si falla, para que puedas inspeccionarlo.

## Instalación desde la copia de trabajo

Desde el clon, consulta `bash install.sh --help` para la lista de opciones.
Este ejemplo selecciona todos los perfiles sin abrir el menú ni pedir confirmación:

```bash
bash install.sh --all --non-interactive --yes
```

- Las selecciones explícitas conservan su orden. El menú y `--all` siguen el
  orden de los [scripts de perfil](../scripts/profiles/). Los perfiles sin
  pasos se pueden seleccionar sin modificar el equipo.
- El modo interactivo requiere una terminal. El menú requiere además que
  `TERM` tenga valor y sea distinto de `dumb`. Usa flechas para moverte,
  Espacio para marcar e Intro para continuar. Escape, `q` o fin de entrada
  cancelan. Define `NO_COLOR` para desactivar los colores.
- `--yes` confirma la instalación. Para omitir todas las preguntas usa también
  `--non-interactive` y una selección explícita. Si se necesitan privilegios,
  el modo no interactivo requiere que sudo ya esté autorizado o que el proceso
  se ejecute como administrador. Ejecuta los perfiles que gestionan archivos de
  usuario con la cuenta propietaria, sin sudo. La política del equipo determina
  si se reutiliza la autorización de una fase a otra.
- `XDG_CONFIG_HOME`, `XDG_DATA_HOME` y `XDG_STATE_HOME` deben ser rutas
  absolutas si se definen con valor. El instalador comprueba el entorno antes
  de ejecutar perfiles. [Comprobaciones y privilegios](../core/system.sh)

## Configuración y entrada en Zsh

El [perfil `terminal`](../scripts/profiles/20-terminal.sh) enlaza la
configuración, prepara los plugins y establece Zsh como shell predeterminada.
Ejecuta el instalador como propietario del entorno, con el `HOME` de la
cuenta. Un `ZDOTDIR` distinto de `HOME` queda fuera del contrato. En modo
interactivo se abre una sesión Zsh al final. `exit` vuelve a la shell anterior.

### Registro y respaldos de usuario

El registro privado está en `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/v1`.
El original de cada destino sustituido se conserva como `<recurso>/original`
y `shell-before` guarda la shell anterior. Se registran enlaces y el cambio de
shell. El registro queda fuera del clon y sus datos se leen como valores literales.

Una nueva ejecución conserva los enlaces y respaldos correctos. Los enlaces
correctos preexistentes se conservan sin atribuirlos al proyecto. Un destino
ocupado por un directorio, un enlace gestionado alterado, otro clon o un formato
de registro antiguo provocan un bloqueo con `5`. El estado anterior y sus
respaldos se conservan.

El bloqueo protege el registro durante cada componente. Si se interrumpe
después del respaldo, el enlace pendiente se puede reanudar. Las operaciones
ya completadas se conservan cuando falla otro paso. Mantén el clon, el estado
y los respaldos en su sitio mientras estén en uso. La restauración automática
sigue pendiente. [Gestión de recursos](../core/resources.sh)

### Antidote

Para actualizar el gestor, cambia la versión y el commit fijados en su
[componente](../scripts/components/antidote.sh). Para cambiar un plugin,
revisa su commit en la [lista anterior a `compinit`](../config/antidote/plugins-pre-compinit.txt)
o en la [posterior](../config/antidote/plugins-post-compinit.txt). Vuelve a
ejecutar `bash install.sh --profile terminal` tras actualizar el clon. El
arranque de Zsh usa los archivos ya preparados y funciona sin red.

### Revisión manual de Zsh

Desde la raíz del clon puedes probar la configuración en una shell hija:

```zsh
zsh -df
source ./config/zsh/zshrc
```

La prueba usa el historial y la caché habituales. La configuración ejecuta
`~/.secrets.local` y después `~/.zshrc.local` si son legibles. Son scripts
opcionales mantenidos por el usuario fuera del repositorio. Usa `exit`
para cerrar la sesión de prueba.

## Instantáneas del sistema

`bash install.sh --profile system` instala Timeshift. En modo interactivo
ofrece particiones Linux con UUID, de escritura y distintas de la raíz.
Se recomienda un disco separado. `Skip`, la ausencia de destino compatible
o el modo no interactivo dejan la configuración para más adelante.

Si ya hay configuración o una tarea de Timeshift, se pide permiso antes de
aplicar los ajustes del repositorio. Rechazar el cambio conserva los archivos.
Cada archivo sustituido recibe un respaldo numerado junto al original, por
ejemplo `timeshift.json.~1~`.

La elección completa el UUID en la [plantilla rsync](../config/timeshift/timeshift.json)
e instala la [tarea](../config/timeshift/timeshift-hourly) en `/etc/cron.d/`.
El servicio de cron debe estar activo para ejecutar la tarea. Gestiona desde
Timeshift los ajustes posteriores, BTRFS y la restauración. Mantén respaldos
aparte de los datos que queden fuera de las instantáneas.

## Fuentes de usuario

`bash install.sh --profile fonts` instala y registra las fuentes para
Fontconfig. Si una copia descargada que se iba a reutilizar ha sido alterada,
el perfil devuelve `5` y la conserva para inspección.
[Perfil de fuentes](../scripts/profiles/60-fonts.sh)

Selecciona la familia en el emulador de terminal o editor. Para los iconos de
Starship, selecciona `MesloLGS Nerd Font Mono`.

## Actualización

```bash
bash ~/.dotfiles/install.sh --update
```

Ejecuta `--update` por separado de las opciones de instalación. Actualiza
únicamente el clon que contiene el script. Requiere la rama
`main`, el origen oficial, un repositorio sin operaciones Git pendientes
y curl o wget. Usa la última publicación estable de GitHub con etiqueta
`vMAJOR.MINOR.PATCH`. Solo avanza si el commit actual es antecesor del
publicado, o confirma que ya coincide con él.

Git conserva los cambios locales compatibles. Si el avance sobrescribiría
archivos, incluidos los ignorados, o descartaría commits locales, se bloquea
con `5`. Tras actualizar, revisa los scripts antes de volver a instalar.
[Implementación de la actualización](../scripts/update.sh)

## Códigos de salida

| Código | Significado |
| ---: | --- |
| `0` | Operación correcta, incluido un estado ya conforme. |
| `1` | Error operativo, de red o sin clasificar. |
| `2` | Argumentos o selección inválidos. |
| `3` | Cancelación del usuario. |
| `4` | Precondición incumplida, dependencia ausente o formato de versión inválido. |
| `5` | Bloqueo de seguridad, destino existente, divergencia o conflicto. |

El instalador conserva el código del componente e identifica cuál falló.

## Interfaz planificada

Se prevé añadir `--repo-dir RUTA` al instalador, seleccionar herramientas
fuera de perfiles y ofrecer `--uninstall` en modo interactivo o con selección
explícita y confirmación para automatizarlo.
[Política de restauración](OVERVIEW.md#diseño-planificado)
