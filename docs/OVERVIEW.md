# OVERVIEW

Este repositorio almacena los `dotfiles` del usuario y el instalador necesario para configurar una máquina limpia.

## Alcance actual

- Plataforma soportada: Ubuntu 26.04 `amd64` (también denominada x64 o x86_64).
- Linux Mint y otras distribuciones no están soportadas actualmente. Podrán añadirse cuando exista una ruta de instalación y validación específica.
- Se instalarán y configurarán únicamente los recursos seleccionados y gestionados por el proyecto.
- No se versionarán secretos ni credenciales. Las plantillas sensibles indicarán su ubicación final y el usuario creará y actualizará manualmente el archivo real; el instalador no creará enlaces simbólicos inversos ni guardará ese contenido en el clon.

El repositorio público del proyecto es <https://github.com/diego-gv/dotfiles>.

## Documentación

Este documento es el índice funcional del repositorio. La política de
[gobernanza de la documentación](DOCUMENTATION-GOVERNANCE.md) establece cómo
mantener coherentes los documentos, la implementación y las decisiones futuras.
El catálogo y los perfiles están en
[CURATED-SYSTEM-BASELINE.md](CURATED-SYSTEM-BASELINE.md), las convenciones de
automatización en [SCRIPT-CONVENTIONS.md](SCRIPT-CONVENTIONS.md) y la guía para
desarrollar y validar en [DEVELOPMENT.md](DEVELOPMENT.md). El [README](../README.md)
describe el uso actual.

## Instalación

`bootstrap.sh` es el punto de entrada descargable y autónomo. Comprueba
Ubuntu 26.04 amd64, rechaza root y cualquier destino existente, autoriza
sudo e instala Git y ca-certificates mediante APT si faltan. Clona la release
fijada, crea main en ese commit y abre install.sh. Su destino predeterminado
es ~/.dotfiles; --repo-dir permite cambiarlo y el padre debe existir.
Si el clon falla se conserva el destino parcial para inspección.
Detiene su renovación de sudo antes de entregar el control al instalador.

La descarga inicial confía en HTTPS y el origen oficial; no se autoverifica
el script. Se necesita Bash, APT/dpkg, sudo y curl o wget con certificados
válidos. Para exigir descarga completa, descargar a un archivo y ejecutar
solo si la descarga termina correctamente. No se instalan ambos descargadores.

### Uso y perfiles

`install.sh` ofrece selección interactiva en la misma terminal, sin dependencias
adicionales para el menú. Flechas para moverse, espacio para marcar y Enter para
continuar. Esc, q o fin de entrada cancelan con código 3; una selección vacía
falla con código 2. Se necesita una terminal ANSI; TERM vacío o dumb devuelve 4.

Los perfiles son `system`, `terminal`, `developer`, `desktop` y `agents`.
Solo `terminal` tiene componentes: Zsh y Starship, sin configuración.
Los demás se omiten con un aviso y no solicitan privilegios.
El perfil `base` se ha eliminado; Git es ahora una precondición del instalador.

- `--profile NOMBRE`: selección explícita; repetible, sin duplicados.
- `--all`: selecciona todos los perfiles, incluidos los vacíos.
- `--non-interactive`: requiere selección explícita y `--yes`.
- `--yes`: confirma el plan.
- `--help` y `--version`: no exigen plataforma ni otras opciones.

Los perfiles desconocidos se rechazan con código 2 antes de instalar nada.
El instalador conserva el código del componente que falle y lo identifica.
Los códigos comunes son 0 (correcto), 1 (error operativo), 2 (uso),
3 (cancelación), 4 (precondición) y 5 (bloqueo de seguridad).

El instalador pide autorización al ejecutar el primer perfil con componentes,
después de confirmar el plan. El modo no interactivo exige autorización previa
o root. Los componentes usan sudo -n. La autorización se renueva cada 30 segundos;
se mantiene una sola tarea por proceso y se detiene al terminar.
La política local puede impedir reutilizar sudo sin volver a preguntar.

No se crean logs persistentes, configuraciones de usuario ni alias.
La desinstalación y --repo-dir en el instalador no están implementados.

### Presentación

El logo ASCII abre las secciones Profiles, Installation y Configuration.
Los componentes se numeran dinámicamente por perfil. Los mensajes distinguen
títulos, información, éxitos, avisos y errores; los comandos usan salida tenue.
NO_COLOR o la salida redirigida desactivan los colores. Avisos y errores
se emiten por stderr. Configuration solo avisa que no hay acciones configuradas.

### Actualización del clon

```bash
bash ~/.dotfiles/install.sh --update
```

Opera sobre el clon que contiene al script, sin sudo. Requiere:

- Raíz de un repositorio Git, rama `main` y ninguna operación Git inconclusa.
- `origin` igual a `https://github.com/diego-gv/dotfiles.git` o
  `git@github.com:diego-gv/dotfiles.git`.
- curl o wget para consultar la redirección HTTPS de GitHub `releases/latest`.

No necesita seguir `origin/main`: avanza solo hasta releases estables con tags
`vMAJOR.MINOR.PATCH`, sin prereleases ni commits posteriores sin publicar.
Obtiene el tag explícitamente desde el remoto. Los tags publicados no se reescriben.

- Lista y conserva los cambios locales.
- Solo admite avance rápido. Las releases sucesivas deben mantener ascendencia.
- Bloquea con `5` ante divergencia o archivos que se sobrescribirían, incluidos
  los ignorados. Los diagnósticos identifican archivos o commits implicados.
- No hace stash, rebase, merges con commit, reset, descartes ni PR automáticas.
- Muestra los archivos cambiados y recomienda revisar los scripts antes de
  volver a instalar. Nunca ejecuta componentes durante la actualización.

Conservar cambios locales puede producir una configuración distinta de la release;
un avance rápido no garantiza su compatibilidad funcional.


## Capacidades

La lista recoge el alcance objetivo. El comportamiento implementado se
describe arriba; el registro de recursos, configuración y desinstalación siguen
pendientes.

- Crear los directorios de trabajo, proyectos personales y demás rutas necesarias para los componentes seleccionados.
- Instalar herramientas de línea de comandos, fuentes, shell, prompt, aplicaciones de escritorio y configuraciones de interfaz seleccionadas.
- Gestionar configuraciones de herramientas de agentes (Claude, Codex y Copilot) sin incluir datos sensibles.
- Crear enlaces simbólicos para los archivos de configuración versionados.
- Proporcionar plantillas locales que el usuario creará y mantendrá manualmente, sin versionar ni registrar su contenido.
- Proporcionar instalación, actualización, validación y desinstalación de los recursos que gestione el proyecto.

Cada componente declarará si pertenece a un perfil y si su instalación requiere privilegios de administrador, fuentes externas o interacción adicional.

El software se instalará exclusivamente desde fuentes oficiales y siguiendo sus guías de instalación. Los componentes que requieran `sudo` lo solicitarán únicamente en el paso concreto que lo necesite; la elevación de privilegios es una operación normal, pero no debe anticiparse ni reutilizarse para pasos que no la requieren.

## Seguridad, actualización y desinstalación

**Planificado:** los respaldos, el registro de recursos y la desinstalación
aún no están implementados.

Antes de una operación potencialmente destructiva se realizarán comprobaciones de seguridad y una copia de respaldo adecuada. El proyecto debe registrar los recursos que instala, crea o modifica y el estado necesario para revertirlos.

Timeshift está planificado en el perfil opcional `system`, con una retención inicial de 7 snapshots diarios, 4 semanales y 2 mensuales. Se prevé crear una snapshot antes de una actualización gestionada; **queda por decidir** si se permitirá esa actualización sin Timeshift. La restauración será una operación manual y explícita: el instalador no revertirá el sistema automáticamente. Timeshift no sustituye las copias de seguridad específicas de archivos o datos que queden fuera del alcance de sus snapshots.

La desinstalación solo eliminará paquetes, enlaces, configuraciones y otros recursos registrados como gestionados por el proyecto. No eliminará recursos preexistentes ni recursos que no pueda atribuir de forma fiable al instalador. Cuando exista una copia de respaldo válida, restaurará el estado anterior.

La instalación debe ser idempotente: una segunda ejecución con el mismo perfil no debe crear conflictos ni repetir cambios que ya estén conformes. Los criterios verificables se concretarán en la documentación de validación.

Una segunda ejecución con la misma versión del repositorio y los mismos perfiles debe terminar correctamente, sin reinstalar paquetes ya conformes, recrear enlaces correctos ni modificar configuraciones locales. La validación en Docker ejecutará ese escenario dos veces y comprobará el estado de los recursos gestionados tras ambas ejecuciones.

## Configuración compartida y local

**Planificado:** todavía no se instalan ni enlazan dotfiles.

Los dotfiles versionados definen el estándar común y se enlazan desde su ubicación real. Sus actualizaciones se propagan a todos los equipos al actualizar el clon del repositorio.

Una configuración opcional por máquina solo se admite cuando la herramienta pueda cargarla explícitamente. Por ejemplo, `~/.zshrc` puede enlazar al fichero común `~/.dotfiles/config/zsh/zshrc`, que cargará `~/.zshrc.local` únicamente si existe. El archivo `.local` vive fuera del clon, no se crea si no hace falta y nunca se versiona.

Los dotfiles que no admitan una extensión local no tendrán una variante `.local` artificial. Sus cambios deben ser válidos para todos los equipos; si aparece una excepción real, se definirá un mecanismo específico para ese componente antes de modificarlo.

## Validación

Las validaciones se ejecutarán mediante objetivos de `make`.

- Docker validará scripts, instalación de paquetes y configuraciones no gráficas de forma no interactiva y repetible.
- Incus validará aplicaciones de escritorio, configuraciones de interfaz y otros comportamientos que requieran un entorno de sistema más completo.

La validación actual de instalación e idempotencia se mantiene en
[DEVELOPMENT.md](DEVELOPMENT.md).

**Planificado:** se ampliará esta primera validación al resto de
componentes no gráficos. Las validaciones de escritorio se añadirán de forma
independiente en Incus.

## Organización del repositorio

La siguiente estructura es **planificada e ilustrativa**, no un inventario de
archivos existentes. Busca mantener cada script centrado en un componente:

```text
install.sh
Makefile
core/
  common.sh
  system.sh
  managed-state.sh
agents/
  claude/
  codex/
  copilot/
  shared/
scripts/
  components/
    chrome.sh
    brave-origin.sh
    vscode.sh
    postman.sh
    zsh.sh
    oh-my-zsh.sh
  validation/
    *.sh
.docker/
  Dockerfile.ubuntu
  entrypoint.sh
config/
  zsh/
    zshrc
    aliases.zsh
  git/
    gitconfig
templates/
  ssh/
    config.sample
  secrets/
    secrets.sample
```

Los archivos específicos de cada herramienta de agentes vivirán bajo su directorio. Las definiciones portables, como las skills compartidas, vivirán bajo `agents/shared/` y se enlazarán o adaptarán únicamente cuando la herramienta destino lo admita.

La capa interna de `core/` comparte plataforma, privilegios y diagnósticos. Podrá incorporar la lógica repetida de detección de plataforma, privilegios, logs, enlaces, respaldos y manifiesto de instalación cuando se hayan cerrado sus contratos. No se añadirá una capa común antes de que sea necesaria. La estructura, los límites de responsabilidad y los contratos de los scripts se definen en [SCRIPT-CONVENTIONS.md](SCRIPT-CONVENTIONS.md).

## Guía de estilo

Los scripts deben respetar el principio de responsabilidad única: instalar, configurar y desinstalar un componente concreto. Pueden agruparse instalaciones simples que se resuelvan con un único comando de paquetes; cuando un componente requiera pasos propios de configuración, debe tener su script.

La adopción de Mise sigue por decidir; véase el [catálogo](CURATED-SYSTEM-BASELINE.md).

El repositorio debe incluir un `README.md` con la instalación, perfiles, componentes, configuraciones manuales, aliases, pruebas y validaciones. También mantendrá `AGENTS.md` y sus equivalentes para orientar a las herramientas de agentes; esos documentos deberán actualizarse al introducir una funcionalidad, corrección o protocolo relevante.
