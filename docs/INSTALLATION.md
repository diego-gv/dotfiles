# Instalación y actualización

Fuente del contrato funcional de los puntos de entrada. Consultar el
[alcance soportado](OVERVIEW.md#alcance) y el
[catálogo de perfiles](COMPONENTS.md) antes de instalar.

## Descarga inicial

Los comandos de arranque y la disponibilidad de esta vía se mantienen en el
[README](../README.md#opción-1-instalación-rápida-en-una-línea). La descarga corresponde al
archivo `bootstrap.sh` de una versión publicada estable; el procedimiento de publicación
está en [Desarrollo](DEVELOPMENT.md#publicación).

- Se confía en HTTPS y en el origen oficial; no hay verificación SHA-256 previa
  ni autoverificación del script.
- La ejecución puede comenzar antes de completar la descarga. Para exigir su
  éxito completo, descargar a un archivo temporal y ejecutarlo después con `&&`.
- Se necesita Bash, APT/dpkg, sudo y uno de los descargadores con certificados
  HTTPS válidos. No es necesario instalar ambos.

## Preparación del clon

Ejecutar el bootstrap con el usuario propietario del entorno, sin `sudo`.

1. Comprueba plataforma y destino; rechaza la ejecución como administrador y cualquier destino existente,
   incluidos archivos, carpetas y enlaces colgantes.
2. Si faltan [paquetes del bootstrap](COMPONENTS.md#instalaciones-fuera-de-perfiles), autoriza sudo y los instala.
3. Clona la versión publicada fijada en `BOOTSTRAP_RELEASE`, conserva el origen oficial y
   crea `main` en ese commit.
4. Abre el instalador interactivo desde el clon.

El destino predeterminado es `~/.dotfiles`. Su directorio padre debe existir.
Si el clon falla, se conserva el destino parcial para inspección manual; una
segunda ejecución no lo reutiliza ni sobrescribe.

| Opción del bootstrap | Efecto |
| --- | --- |
| `--repo-dir RUTA` | Cambia el destino del clon. |
| `--help` | Muestra la ayuda. |

Los perfiles y las opciones de automatización pertenecen al instalador.

## Instalación desde la copia de trabajo

El [inicio rápido del README](../README.md#opción-2-clonar-y-ejecutar-manualmente) muestra cómo obtener la
copia de trabajo y ejecutar el instalador. Esta sección define sus requisitos y opciones.

El instalador comprueba una vez la plataforma mediante `dpkg`, la disponibilidad
de Git y las rutas `XDG_CONFIG_HOME`, `XDG_DATA_HOME` y `XDG_STATE_HOME` antes
de ejecutar perfiles. Los valores XDG no vacíos deben ser absolutos. Cuando
faltan o están vacíos, se usan las rutas predeterminadas del usuario. Los pasos
que usan APT comprueban `apt-get` y `dpkg-query` al ejecutarse.

La instalación muestra un logotipo ASCII inspirado en el del README.
Usa color solo en terminal; definir `NO_COLOR` lo desactiva.
Los títulos usan azul y negrita; los subtítulos, negrita; la información, cian;
los éxitos, verde; los avisos, amarillo; y los errores, rojo y negrita.
La sangría organiza los mensajes y los símbolos distinguen información (`›`),
éxito (`✓`), aviso (`!`) y error (`✗`), también sin color.
Avisos y errores se emiten por la salida de errores; los demás mensajes, por la salida estándar.
La salida de los comandos se muestra con intensidad tenue cuando hay color.
Durante la instalación y la configuración, los comandos de los componentes
muestran su salida y sus diagnósticos juntos, con la sangría del componente.
Los separadores distinguen las secciones de perfiles, instalación, configuración
y finalización. Cada perfil anuncia su nombre al instalarse, aunque aún no tenga
pasos. Una línea en blanco separa los mensajes de cierre de instalación y
configuración de la salida anterior.
Los paquetes APT del perfil se instalan en conjunto: se actualizan los índices
y se instalan los que falten. Cuando todos están instalados, se omiten ambos
comandos APT.
Los errores conservan el nombre del script como contexto. Tras instalar todos los
perfiles seleccionados, el instalador les pide que apliquen su configuración.

Sin selección explícita, dibuja las casillas debajo del logotipo en la misma terminal,
sin cambiar de pantalla ni borrar la salida anterior. No hay preselecciones ni
paquetes adicionales para el menú. Aparecen los perfiles disponibles en el orden
del [catálogo](COMPONENTS.md#perfiles). `--all` usa el mismo orden y las selecciones
explícitas con `--profile` siguen el orden de los argumentos.
Cada etiqueta describe el propósito del perfil y señala si aún no tiene pasos.
El foco se resalta en cian y las opciones marcadas se muestran en magenta.
El puntero y las casillas también distinguen ambos estados sin color.

- Flechas arriba/abajo: mover el indicador entre opciones.
- Espacio: marcar o desmarcar.
- Intro: continuar a la confirmación.
- Escape, `q` o fin de entrada: cancelar.

Requiere una terminal compatible con ANSI. El menú acorta las etiquetas que no
caben en una fila. `TERM` vacío o `dumb` devuelve `4`; se puede evitar el selector
mediante los argumentos de selección explícita.

### Argumentos del instalador

| Opción | Efecto |
| --- | --- |
| `--profile NOMBRE` | Selecciona un perfil sin menú. Se puede repetir para combinar perfiles; los duplicados se ejecutan una sola vez. |
| `--all` | Selecciona todos los perfiles disponibles. |
| `--non-interactive` | No pregunta; exige selección explícita y `--yes`. |
| `--yes` | Confirma la instalación sin preguntar. |
| `--update` | Actualiza el clon sin instalar componentes. No admite otras opciones. |
| `--help` / `--version` | Muestra ayuda o versión sin requisitos adicionales. |

Un perfil desconocido falla con `2` antes de instalar, incluso si se indicó antes
otro válido. El antiguo nombre `base` ya no se admite.

Ejemplo sin menú ni preguntas:

```bash
bash install.sh --non-interactive --all --yes
```

Cancelar devuelve `3`; aceptar el menú sin seleccionar devuelve `2`.
Antes de instalar, incluso con `--yes`, un aviso naranja indica que los archivos de
configuración que necesiten reemplazo se respaldan y se muestra la ruta
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/v1/<recurso>/original`.
Seleccionar solo perfiles sin pasos no solicita sudo ni modifica el sistema.
La salida muestra el progreso en consola. El registro privado de recursos descrito
abajo conserva los respaldos y metadatos de configuración; no es un log de ejecución.

### Privilegios

- El bootstrap autoriza sudo si necesita instalar paquetes.
- Después de confirmar la instalación, `terminal` autoriza sudo al instalar
  paquetes y al configurar la shell. `system` lo autoriza si falta Timeshift y
  también al confirmar una escritura de su configuración inicial. `fonts` lo
  autoriza solo si faltan sus paquetes APT.
- En modo no interactivo se requiere autorización previa o ejecución como administrador.
  El bootstrap, a diferencia del instalador, siempre rechaza la ejecución como administrador.
- Los comandos privilegiados usan `sudo -n` después de que se autorice sudo.
- Se renueva la autorización cada 30 segundos durante la fase que la necesita.
  La tarea se detiene al salir de la fase. El bootstrap detiene la suya al
  terminar de instalar los paquetes.
  La política local puede impedir reutilizarla: no se garantiza una sola pregunta
  con cualquier configuración de sudo.

## Configuración y entrada en Zsh

Las herramientas y sus métodos se mantienen en la tabla de
[software por perfil](COMPONENTS.md#software-por-perfil).
Al seleccionar `terminal`, la configuración del entorno interactivo realiza estas acciones:

- Enlaza `~/.zshrc` con `config/zsh/zshrc` del clon.
- Enlaza `${XDG_CONFIG_HOME:-$HOME/.config}/starship/starship.toml` con la
  configuración versionada de Starship. La configuración de Zsh activa el prompt.
- Enlaza `${XDG_CONFIG_HOME:-$HOME/.config}/bat/config` con la configuración
  versionada de bat.
- Enlaza `${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/config.jsonc` con la
  configuración versionada de Fastfetch.
- Prepara los plugins de Zsh en `${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/antidote`.
  Zsh carga `plugins-pre-compinit.zsh` y `plugins-post-compinit.zsh` cuando están
  disponibles. Abrir la shell no descarga plugins.
- Establece Zsh como shell predeterminada del usuario mediante `chsh`, usando
  privilegios solo para ese comando. Conserva la shell anterior en el registro.
- En la sección de finalización, el modo interactivo abre Zsh. `exit` vuelve a la shell desde la que
  se lanzó el instalador; el proceso padre no puede sustituirse desde el instalador.
  En modo no interactivo no abre ninguna shell.

Ejecutar como propietario del entorno, sin `sudo`, con `HOME` igual al directorio
de la cuenta. La ejecución directa como administrador configura la cuenta de
administrador, como en las pruebas; ejecutar mediante `sudo` se rechaza al configurar.
La configuración requiere `flock`, `getent`, `chsh` y utilidades básicas ya presentes
en Ubuntu; no instala paquetes adicionales para obtenerlas.
No se admite un `ZDOTDIR` diferente de `HOME`, ni configuraciones previas de
`zshenv` que redirijan los archivos de inicio.

Los archivos existentes y enlaces, incluidos los colgantes, se mueven a un respaldo
antes de reemplazarlos. Un directorio en el destino bloquea con `5`.
El estado privado se guarda en `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/v1`,
con permisos `700`. Cada recurso enlazado contiene un archivo
`metadata` y el respaldo `original` si existía algo. `shell-before` conserva la
shell anterior, fuera de esas carpetas.

`metadata` contiene exactamente cuatro pares `clave=valor`, uno por línea:

```text
source=/ruta/del/clon/config/starship/starship.toml
destination=/home/usuario/.config/starship/starship.toml
previous=absent
complete=true
```

`previous` guarda `absent` o el dispositivo e inodo del destino anterior;
`complete` admite `true` o `false`. Los valores son literales: se conservan
espacios, barras y signos `=`, sin comillas, expansión de variables ni ejecución
del contenido. No se admiten valores con saltos de línea, claves desconocidas,
duplicadas o ausentes. Las actualizaciones usan un archivo temporal y renombrado.
Los registros del formato anterior con archivos separados se rechazan con `5`,
sin migrarlos automáticamente ni modificar sus respaldos.

Los respaldos permanecen fuera del clon y no se muestra su contenido.

Repetir la instalación conserva los enlaces y respaldos. Un enlace correcto que
ya existiera se deja intacto sin atribuirse su creación. Un recurso gestionado
modificado manualmente o perteneciente a otra ruta del clon bloquea con `5`.
No mover ni borrar el clon, el estado o los respaldos mientras se utilicen.

El bloqueo evita dos configuraciones simultáneas sobre el mismo registro.
Una interrupción tras guardar el respaldo permite reanudar el enlace pendiente;
si la identidad del original cambia antes de respaldarlo, se bloquea.
No hay reversión automática de todo el perfil si falla un componente: se conservan
las acciones completadas, los respaldos y los metadatos para inspección.
La desinstalación y restauración automáticas siguen pendientes. Los directorios
contenedores creados no se registran para su eliminación; tampoco se eliminan
directorios existentes. No se permite usar el propio archivo versionado como destino.

Para actualizar un plugin compartido, se revisa el cambio de commit en la
[lista anterior a `compinit`](../config/antidote/plugins-pre-compinit.txt) o en la
[lista posterior a `compinit`](../config/antidote/plugins-post-compinit.txt). Para actualizar Antidote, se cambia
la versión y el commit fijados en su [componente](../scripts/components/antidote.sh).
Tras actualizar el clon, vuelve a ejecutar `bash install.sh --profile terminal`
para aplicar esas referencias. Las copias del gestor de versiones anteriores se conservan.

## Instantáneas del sistema

Ejecutar `bash install.sh --profile system` para instalar Timeshift y, en modo
interactivo, aplicar su configuración inicial. Si hay un JSON o una tarea de
Timeshift previos, el perfil pide permiso para aplicar la configuración del
repositorio. Cada archivo que sustituye se respalda junto al original con
un sufijo numerado, por ejemplo `timeshift.json.~1~`. Al rechazar el cambio,
se conserva la configuración existente.

El selector ofrece particiones Linux accesibles en modo escritura, con UUID
y distintas de la raíz. Se recomienda un disco separado. La opción `Skip`
omite la configuración. Si falta un destino compatible, el perfil avisa y
termina.

Elegir una partición aplica la [plantilla versionada](../config/timeshift/timeshift.json)
en modo rsync con 7 instantáneas diarias, 4 semanales y 2 mensuales. El perfil
inserta el UUID elegido en
`/etc/timeshift/timeshift.json`. También instala
`/etc/cron.d/timeshift-hourly`. El servicio de cron debe estar activo para
ejecutar esa tarea.

Los ajustes posteriores y la configuración para BTRFS se gestionan desde
Timeshift.

En modo no interactivo no se pregunta: se instala Timeshift y se omite la
configuración con un aviso. `--yes` no sustituye esas preguntas; solo confirma la
instalación. Para completar la configuración, ejecutar el perfil sin
`--non-interactive` o usar Timeshift manualmente.

Las instantáneas no sustituyen respaldos de datos fuera de su alcance. La
restauración es manual y explícita.

## Fuentes de usuario

Ejecutar `bash install.sh --profile fonts` para instalar las familias del
[catálogo](COMPONENTS.md#software-por-perfil). El perfil verifica el SHA-256 de
cada descarga antes de instalar sus archivos. Guarda los archivos por versión o commit en
`${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/fonts` y crea los enlaces que usa
Fontconfig en `${XDG_DATA_HOME:-$HOME/.local/share}/fonts/dotfiles`.

Los enlaces usan el [registro de recursos](#configuración-y-entrada-en-zsh), con
un identificador `font-` por archivo. En ejecuciones sucesivas se comprueba la
integridad de la copia local antes de reutilizarla. Una copia modificada produce
el código de salida `5` y se conserva para inspección. Fontconfig actualiza la
caché del usuario y verifica la disponibilidad de las tres familias.

La selección de la fuente se hace en las preferencias del emulador de terminal
o del editor. Para los iconos de Starship, elegir `MesloLGS Nerd Font Mono`.

## Revisión manual de Zsh

La [configuración versionada](../config/zsh/zshrc) también puede probarse desde la raíz del clon en
una shell hija, sin reemplazar los archivos de inicio existentes:

```zsh
zsh -df
source ./config/zsh/zshrc
```

`-d` omite los archivos globales de inicio posteriores al `zshenv` del sistema y `-f`
omite los archivos de inicio del usuario. La configuración cargada manualmente
sí inicializa el completado y carga `~/.secrets.local` y `~/.zshrc.local`
si son legibles. Ambos contienen código Zsh y deben ser archivos de confianza
mantenidos por el usuario, fuera del repositorio; el instalador no los crea.
La prueba usa el historial `~/.zsh_history` y la caché normal del completado de Zsh;
no es un entorno aislado. Ejecutar `exit` vuelve a la shell anterior.

Starship se inicializa si está disponible. Después se cargan los secretos y,
por último, `~/.zshrc.local`, que puede ajustar el entorno y sobrescribir valores.

## Actualización

```bash
bash ~/.dotfiles/install.sh --update
```

Opera sobre el clon que contiene al script, sin sudo. Requiere:

- Raíz de un repositorio Git, rama `main` y ninguna operación Git inconclusa.
- `origin` igual a `https://github.com/diego-gv/dotfiles.git` o
  `git@github.com:diego-gv/dotfiles.git`.
- curl o wget para consultar la redirección HTTPS de GitHub `releases/latest`.

No necesita seguir `origin/main`: avanza solo hasta versiones publicadas estables con etiquetas
`vMAJOR.MINOR.PATCH`, sin versiones preliminares ni commits posteriores sin publicar.
Obtiene la etiqueta explícitamente desde el remoto. Las etiquetas publicadas no se reescriben.

- Lista y conserva los cambios locales.
- Solo admite avance rápido. Las versiones publicadas sucesivas deben mantener ascendencia.
- Bloquea con `5` ante divergencia o archivos que se sobrescribirían, incluidos
  los ignorados. Los diagnósticos identifican archivos o commits afectados.
- No hace `stash`, `rebase`, fusiones con commit, `reset`, descartes ni solicitudes
  de integración automáticas.
- Muestra los archivos cambiados y recomienda revisar los scripts antes de
  volver a instalar. Nunca ejecuta componentes durante la actualización.

Conservar cambios locales puede producir una configuración distinta de la versión publicada;
un avance rápido no garantiza su compatibilidad funcional.

## Códigos de salida

| Código | Significado |
| ---: | --- |
| `0` | Operación correcta, incluido un estado ya conforme. |
| `1` | Error operativo, de red o fallo no clasificado. |
| `2` | Argumentos o selección inválidos. |
| `3` | Cancelación del usuario. |
| `4` | Precondición incumplida, dependencia ausente o versión publicada con formato no admitido. |
| `5` | Bloqueo de seguridad, destino existente, divergencia o conflicto. |

El instalador conserva el código del componente e identifica cuál falló.

## Interfaz planificada

Estas opciones aún no están implementadas:

- Componentes pendientes de los perfiles y selección de herramientas fuera de perfiles.
- `--repo-dir RUTA` en el instalador, además del soporte actual en el bootstrap.
- Desinstalación interactiva mediante `--uninstall`.
- Desinstalación automatizada con selección explícita:

```text
install.sh --uninstall --profile NOMBRE --non-interactive --yes
install.sh --uninstall --all --non-interactive --yes
```

Se aplicará la [política de recursos gestionados](OVERVIEW.md#recursos-gestionados).
