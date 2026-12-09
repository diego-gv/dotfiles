# Catálogo de software y perfiles

Este catálogo enumera todo el software que el proyecto instala explícitamente,
con o sin perfil, además de los componentes planificados. Una dependencia técnica
no debe desaparecer del inventario por no ser una herramienta elegida por el usuario.
El contrato de ejecución está en [Instalación](INSTALLATION.md); el alcance y las
políticas generales, en [Visión general](OVERVIEW.md).
La auditoría original se realizó en Ubuntu 24.04.4 LTS; los métodos pendientes
se deben verificar en Ubuntu 26.04 antes de automatizarlos.

## Perfiles

El instalador admite los scripts situados directamente en `scripts/profiles/`
y permite combinarlos. Un perfil sin pasos puede seleccionarse y se omite sin
modificar el equipo.

| Perfil | Responsabilidad | Estado |
| --- | --- | --- |
| `system` | Administración y protección del sistema. | Disponible |
| `terminal` | Shell, prompt y herramientas de consola. | Disponible |
| `developer` | Herramientas de desarrollo. | Disponible sin pasos |
| `desktop` | Aplicaciones y configuración gráfica. | Disponible sin pasos |
| `agents` | Herramientas y configuración de agentes. | Disponible sin pasos |
| `fonts` | Fuentes de usuario para terminal y desarrollo. | Disponible |

La tabla de [software por perfil](#software-por-perfil) indica las herramientas,
sus métodos y su estado de implementación. Los complementos de esas herramientas
figuran en [Plugins y extensiones](#plugins-y-extensiones). Seleccionar un perfil
no implica instalar sus componentes planificados.

## Instalaciones fuera de perfiles

**Actual:** paquetes solicitados explícitamente, además del
[software de los perfiles](#software-por-perfil).

| Programa o paquete | Método | Quién lo instala | Cuándo | Finalidad |
| --- | --- | --- | --- | --- |
| Git (`git`) | APT de Ubuntu | [Bootstrap](../bootstrap.sh) | Si el paquete falta. | Obtener el clon y permitir su actualización. |
| `ca-certificates` | APT de Ubuntu | [Bootstrap](../bootstrap.sh) | Si el paquete falta. | Certificados de confianza para HTTPS. |

### Dependencias automáticas de APT

APT puede añadir o actualizar otros paquetes requeridos por los anteriores. La lista depende
de la versión de Ubuntu, los repositorios y el estado previo del equipo.
Por eso las tablas enumeran peticiones directas, no una lista fija de transitivas.

- APT muestra los paquetes adicionales en la salida de cada instalación.
- Sus registros del sistema permiten revisar la transacción realizada.
- **Pendiente:** un registro propio que atribuya al proyecto todos los paquetes
  añadidos en cada equipo, incluidas las dependencias automáticas.

Este catálogo describe lo que se puede instalar; no acredita qué se añadió en
una máquina concreta ni implica que exista ya una desinstalación segura.

## Software por perfil

✅ indica instalación y verificación implementadas por el proyecto. Una celda
vacía indica que la instalación no está implementada; las decisiones abiertas
se indican en «Pendiente». La configuración y los archivos asociados forman
parte del componente, no son componentes separados.

| Perfil | Componente | Método previsto | Descripción | Estado | Pendiente |
| --- | --- | --- | --- | :---: | --- |
| `system` | [Timeshift](../scripts/components/timeshift.sh) | APT de Ubuntu | Instantáneas del sistema, con elección del destino en la configuración inicial. | ✅ | BTRFS y dispositivos cifrados, manuales. |
| `terminal` | [Zsh](../scripts/components/zsh.sh) (`zsh`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Shell interactiva; configuración enlazada, con respaldo y cambio de shell predeterminada. | ✅ | |
| `terminal` | [Antidote](../scripts/components/antidote.sh) | Git oficial, versión y commit fijados | Gestor de plugins de Zsh. Prepara la carga durante la instalación. | ✅ | |
| `terminal` | [Starship](../scripts/components/starship.sh) | [Binario oficial](https://github.com/starship/starship/releases) `x86_64-unknown-linux-musl`, con versión y SHA-256 fijados | Prompt de terminal; configuración enlazada y activación desde Zsh. | ✅ | Selección de la fuente en el emulador. |
| `terminal` | Vim (`vim`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Editor de consola; se instala si falta y utiliza la configuración del sistema. | ✅ | |
| `terminal` | fzf (`fzf`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Búsqueda interactiva. | ✅ | Archivos de configuración compartidos. |
| `terminal` | bat (`bat`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Visualización de archivos con resaltado, paginación y [configuración compartida](../config/bat/config). El ejecutable es `batcat`. | ✅ | |
| `terminal` | eza (`eza`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Listado detallado de archivos con colores, agrupación y opciones de orden. | ✅ | |
| `terminal` | btop (`btop`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Monitor de recursos. | ✅ | |
| `terminal` | Fastfetch (`fastfetch`) | [Lote APT de terminal](../scripts/components/cli-packages.sh) | Resumen compacto del entorno y los recursos del sistema con [configuración compartida](../config/fastfetch/config.jsonc). | ✅ | |
| `developer` | Docker Engine (`docker-ce`) | Repositorio oficial de Docker | Motor de contenedores. | | |
| `developer` | Docker CLI (`docker-ce-cli`) | Repositorio oficial de Docker | Cliente de Docker. | | |
| `developer` | VS Code (`code`) | Repositorio oficial de Microsoft | Editor de código. | | Ajustes y extensiones manuales. |
| `developer` | Postman | Por decidir | Herramienta para trabajar con APIs. | | Confirmar método oficial. |
| `desktop` | Google Chrome | Repositorio oficial de Google | Navegador web. | | Perfil, extensiones y sesión manuales. |
| `desktop` | Brave Origin (`brave-origin`) | Repositorio oficial de Brave | Navegador web; no instalar `brave-browser`. | | Perfil, extensiones y sesión manuales. |
| `desktop` | Ghostty (`ghostty`) | [APT de Ubuntu](https://ghostty.org/docs/install/binary#ubuntu) | Emulador de terminal. | | Configuración compartida por decidir. |
| `desktop` | Flameshot | APT de Ubuntu | Captura y anotación de pantalla. | | Configuración si se definen atajos. |
| `desktop` | Diodon | Fuente oficial por confirmar | Historial de portapapeles. | | Confirmar fuente compatible con Ubuntu 26.04. |
| `desktop` | Spotify | Por decidir | Aplicación de música. | | Confirmar método oficial. |
| `agents` | Claude | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `agents` | Codex | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `agents` | Copilot | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `fonts` | MesloLGS Nerd Font Mono | [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/releases/tag/v3.5.1), versión y SHA-256 fijados | Fuente monoespaciada para terminal e iconos de Starship. | ✅ | |
| `fonts` | Monaspace Variable | [Publicación oficial](https://github.com/githubnext/monaspace/releases/tag/v1.400), versión y SHA-256 fijados | Variantes Argon, Krypton, Neon, Radon y Xenon para código. | ✅ | |
| `fonts` | Fira Code iScript | [Repositorio original](https://github.com/kencrocken/FiraCodeiScript/tree/f87318c072f1d9c7d075b1f702c3e4dd4df76a15), commit y SHA-256 fijados | Fuente para código con estilos regular, negrita y cursiva. | ✅ | |
| `fonts` | Fontconfig (`fontconfig`) | APT de Ubuntu | Actualiza la caché y verifica que las fuentes de usuario están disponibles. | ✅ | |
| `fonts` | `libarchive-tools` | APT de Ubuntu | Proporciona `bsdtar` para extraer los archivos publicados. | ✅ | |

La configuración de GNOME pertenece a `desktop`; sus ajustes concretos están
por decidir. La configuración compartida y las habilidades de agentes pertenecen a
`agents`. Las fuentes externas deben utilizar versiones identificadas y
verificación conforme a la documentación oficial, sin ejecutar instaladores
remotos sin trazabilidad.

## Plugins y extensiones

Cada complemento se asocia a su componente principal y al perfil de ese
componente. La columna «Estado» sigue la misma convención que la tabla de
[software por perfil](#software-por-perfil).

| Componente principal | Plugin o extensión | Método previsto | Descripción | Estado |
| --- | --- | --- | --- | :---: |
| Zsh | [fzf-tab](../config/antidote/plugins-post-compinit.txt) | Antidote, commit fijado del repositorio oficial | Filtra con fzf las opciones de completado de Tab. | ✅ |
| Zsh | [sudo](../config/antidote/plugins-post-compinit.txt) | Antidote, carpeta `plugins/sudo` de un commit fijado | Pulsar Esc dos veces añade o quita `sudo` en la línea de comandos. | ✅ |
| Zsh | [zsh-autosuggestions](../config/antidote/plugins-post-compinit.txt) | Antidote, commit fijado del repositorio oficial | Sugiere comandos del historial mientras se escribe. | ✅ |
| Zsh | [zsh-syntax-highlighting](../config/antidote/plugins-post-compinit.txt) | Antidote, commit fijado del repositorio oficial | Resalta la sintaxis de los comandos al escribir. | ✅ |
| Zsh | [zsh-history-substring-search](../config/antidote/plugins-post-compinit.txt) | Antidote, commit fijado del repositorio oficial | Busca fragmentos en el historial con las flechas arriba y abajo. | ✅ |
| Zsh | [zsh-completions](../config/antidote/plugins-pre-compinit.txt) | Antidote, commit fijado del repositorio oficial | Amplía el completado con Tab a más herramientas. | ✅ |
| Docker CLI | Complemento de Docker Compose | Repositorio oficial de Docker | Orquestación de contenedores. | |

## Dependencias y software sin perfil

**Requerido no significa instalado:** Bash, sudo, APT/dpkg y uno de `curl` o
`wget` deben estar disponibles para los flujos que los necesitan; los scripts no
los instalan. El contrato de esos requisitos está en [Instalación](INSTALLATION.md).
Los paquetes técnicos que sí se instalan figuran arriba, aunque no tengan perfil.

Las dependencias no constituyen perfiles: cada componente comprobará o
instalará las que necesite según su contrato. Su gestión concreta sigue por
decidir salvo donde se indica lo contrario.

| Componente | Condición o decisión |
| --- | --- |
| GnuPG (`gnupg`) | Si se necesitan claves de repositorios APT externos. |
| xclip | Si un flujo necesita acceder al portapapeles X11. |
| `build-essential` | Si se necesita compilar código o dependencias nativas. |
| CMake | Si un proyecto o dependencia lo exige. |
| Node.js | Si un componente o proyecto lo necesita; gestor por decidir. |
| NVM | Dependencia potencial; no se migra por defecto y su uso está por decidir. |
| `unzip`, `zip` | Comprobar presencia antes de depender de ellos; no gestionarlos explícitamente por ahora. |
| `python3` | Comprobar presencia antes de depender de él; no gestionarlo explícitamente por ahora. |
| Azure CLI, AWS CLI | Sin perfil asignado; su inclusión y método están por decidir. |

Las herramientas para desarrollar y probar el repositorio se documentan en
[Desarrollo](DEVELOPMENT.md); no son componentes de los perfiles.

## Definición ejecutable de perfiles

Los [scripts de perfil](../scripts/profiles/) generan su etiqueta y
ejecutan sus pasos. Un prefijo opcional de dos dígitos seguido de un guion ordena
los perfiles. El nombre restante es el identificador, por ejemplo, `20-terminal.sh`
se selecciona como `terminal`.
El catálogo explica los métodos y el estado de cada herramienta.

## Decisiones de componentes

**Actual — Zsh:** [configuración compartida](../config/zsh/zshrc) con carga de
definiciones de completado antes de `compinit` y del resto de plugins después de
inicializar el prompt, si existen los archivos generados por Antidote.
El resaltado se carga justo antes de la búsqueda por
fragmento, como requiere ese plugin. Los ajustes locales pueden cambiar los atajos.
Activa Starship si está disponible. Define historial persistente de hasta
10 000 entradas, sin duplicados ni comandos precedidos por un espacio;
completado nativo y atajos Emacs; si Starship no está disponible, utiliza un
prompt con usuario, equipo y directorio.
El completado muestra descripciones y reutiliza `LS_COLORS` si está definido.
La búsqueda del historial omite resultados repetidos.
Permite cambiar de directorio escribiendo su ruta y conserva los directorios
visitados en la pila de Zsh.

Define Vim como `EDITOR` por defecto y respeta un valor previo.
Si eza está disponible, los alias `ls`, `la`, `lt` y `ll` ofrecen listados largos
con directorios primero y variantes para archivos ocultos u orden por fecha.
Si `batcat` está disponible, los alias `bat` y `cat` lo ejecutan con su
configuración compartida. El color se conserva también al redirigir la salida.
Si `btop` está disponible, el alias `top` lo ejecuta.
El archivo de Zsh reserva un apartado para funciones.

Carga `~/.secrets.local` si es legible y después `~/.zshrc.local`, que permite
sobrescribir los valores compartidos. Ambos son archivos opcionales de código
Zsh mantenidos por el usuario; no se crean ni se incorporan al repositorio.
La [guía de instalación](INSTALLATION.md#revisión-manual-de-zsh) explica cómo probarla.

**Actual — Starship:** el artefacto de la [tabla](#software-por-perfil) corresponde
al que selecciona el [instalador oficial](https://starship.rs/install.sh) para Linux amd64.

- Se verifica la suma de comprobación antes de extraer el archivo.
- Se instala en `/usr/local/bin/starship`. Si la versión exacta ya está en `PATH`,
  se conserva; una versión distinta o un destino ocupado bloquean con `5`.
- Necesita curl o wget, tar/gzip, sha256sum y utilidades básicas ya disponibles;
  el componente no instala paquetes adicionales para obtenerlos.
- Enlaza la [configuración versionada](../config/starship/starship.toml), con el
  prompt personal de dos líneas y paleta pastel. La configuración de Zsh lo activa.
  Para mostrar sus iconos, se puede instalar MesloLGS Nerd Font Mono con el perfil
  `fonts` y seleccionarla en el emulador de terminal.


**Actual — Timeshift:** el perfil `system` instala el paquete APT y, en modo
interactivo, permite configurar el destino y la programación de las
[instantáneas del sistema](INSTALLATION.md#instantáneas-del-sistema).
La restauración es manual y explícita.

**Planificado:** se prevé una instantánea antes de una actualización gestionada
del sistema. Esa actualización aún no existe. **Por decidir:** si se permite o se
bloquea cuando Timeshift no esté configurado. Sus instantáneas no sustituyen
respaldos de datos fuera de su alcance. La actualización del clon descrita en la
guía de instalación no crea instantáneas.

Para fuentes oficiales y tratamiento de secretos, aplicar las
[políticas generales](OVERVIEW.md#seguridad).
