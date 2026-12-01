# Catálogo de software y perfiles

Este catálogo enumera todo el software que el proyecto instala explícitamente,
con o sin perfil, además de los componentes planificados. Una dependencia técnica
no debe desaparecer del inventario por no ser una herramienta elegida por el usuario.
El contrato de ejecución está en [Instalación](INSTALLATION.md); el alcance y las
políticas generales, en [Visión general](OVERVIEW.md).
La auditoría original se realizó en Ubuntu 24.04.4 LTS; los métodos pendientes
se deben verificar en Ubuntu 26.04 antes de automatizarlos.

## Perfiles

Todos los perfiles siguientes pueden seleccionarse, incluso combinados.
Solo se ejecutan los componentes implementados. Los perfiles vacíos se anuncian
y se omiten, sin instalar nada ni solicitar sudo por ellos.

| Perfil | Responsabilidad | Componentes actuales |
| --- | --- | --- |
| `system` | Administración y protección del sistema. | Sin componentes configurados. |
| `terminal` | Shell, prompt y herramientas de consola. | Vim; Zsh y Starship con configuración. |
| `developer` | Herramientas de desarrollo. | Sin componentes configurados. |
| `desktop` | Aplicaciones y configuración gráfica. | Sin componentes configurados. |
| `agents` | Herramientas y configuración de agentes. | Sin componentes configurados. |

Las demás herramientas de la tabla de software siguen planificadas. La selección
de un perfil no implica que esas instalaciones estén implementadas.

## Instalaciones fuera de perfiles

**Actual:** paquetes solicitados directamente a APT, además del
[software de los perfiles](#software-por-perfil).

| Programa o paquete | Quién lo instala | Cuándo | Finalidad |
| --- | --- | --- | --- |
| Git (`git`) | [Bootstrap](../bootstrap.sh) | Si el paquete falta. | Obtener el clon y permitir su actualización. |
| `ca-certificates` | [Bootstrap](../bootstrap.sh) | Si el paquete falta. | Certificados de confianza para HTTPS. |

Ambos proceden de APT de Ubuntu.
El software del perfil se indica en la tabla siguiente.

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
| `system` | Timeshift | APT de Ubuntu | Instantáneas del sistema. | | Definir comportamiento de actualización sin Timeshift. |
| `terminal` | [Zsh](../scripts/components/zsh.sh) (`zsh`) | APT de Ubuntu | Shell interactiva; configuración enlazada, con respaldo y cambio de shell predeterminada. | ✅ | |
| `terminal` | Oh My Zsh | Instalador oficial con versión fijada | Marco de configuración de Zsh. | | Archivos de configuración compartidos. |
| `terminal` | [Starship](../scripts/components/starship.sh) | Binario oficial con versión y SHA-256 fijados | Prompt de terminal; configuración enlazada y activación desde Zsh. | ✅ | Fuente Nerd Font, todavía no instalada. |
| `terminal` | [Vim](../scripts/components/vim.sh) (`vim`) | APT de Ubuntu | Editor de consola; se instala si falta y utiliza la configuración del sistema. | ✅ | |
| `terminal` | fzf | APT de Ubuntu | Búsqueda interactiva. | | Archivos de configuración compartidos. |
| `terminal` | bat | APT de Ubuntu | Visualización de archivos. | | Archivos de configuración compartidos. |
| `terminal` | btop | APT de Ubuntu | Monitor de recursos. | | |
| `terminal` | fastfetch | Fuente oficial por confirmar | Resumen de información del sistema. | | Confirmar fuente compatible con Ubuntu 26.04. |
| `terminal` | MesloLGS Nerd Font | Versión publicada de Nerd Fonts | Fuente para terminal y prompt. | | Configuración de la fuente. |
| `developer` | Docker Engine (`docker-ce`) | Repositorio oficial de Docker | Motor de contenedores. | | |
| `developer` | Docker CLI (`docker-ce-cli`) | Repositorio oficial de Docker | Cliente de Docker. | | |
| `developer` | Complemento de Docker Compose | Repositorio oficial de Docker | Orquestación de contenedores. | | |
| `developer` | VS Code (`code`) | Repositorio oficial de Microsoft | Editor de código. | | Ajustes y extensiones manuales. |
| `developer` | Postman | Por decidir | Herramienta para trabajar con APIs. | | Confirmar método oficial. |
| `developer` | Mise | Por decidir | Gestor de versiones y herramientas. | | Decidir adopción y método. |
| `developer` | Fira Code iScript | Versión publicada del repositorio original | Fuente para código. | | |
| `developer` | Monaspace | Versión publicada del repositorio original | Fuentes para desarrollo. | | |
| `desktop` | Google Chrome | Repositorio oficial de Google | Navegador web. | | Perfil, extensiones y sesión manuales. |
| `desktop` | Brave Origin (`brave-origin`) | Repositorio oficial de Brave | Navegador web; no instalar `brave-browser`. | | Perfil, extensiones y sesión manuales. |
| `desktop` | Flameshot | APT de Ubuntu | Captura y anotación de pantalla. | | Configuración si se definen atajos. |
| `desktop` | Diodon | Fuente oficial por confirmar | Historial de portapapeles. | | Confirmar fuente compatible con Ubuntu 26.04. |
| `desktop` | Spotify | Por decidir | Aplicación de música. | | Confirmar método oficial. |
| `agents` | Claude | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `agents` | Codex | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `agents` | Copilot | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |

La configuración de GNOME pertenece a `desktop`; sus ajustes concretos están
por decidir. La configuración compartida y las habilidades de agentes pertenecen a
`agents`. Las fuentes externas deben utilizar versiones identificadas y
verificación conforme a la documentación oficial, sin ejecutar instaladores
remotos sin trazabilidad.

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

[scripts/profiles.sh](../scripts/profiles.sh) mantiene las listas ordenadas de
instalación y configuración de cada perfil. Solo los componentes con una acción
de configuración propia participan en esa fase.
El instalador usa esa lista para el menú, el plan y la ejecución. El catálogo
explica su estado y métodos; no se interpreta como configuración ejecutable.

## Decisiones de componentes

**Actual — Zsh:** [configuración básica](../config/zsh/zshrc) sin plugins
ni Oh My Zsh. Activa Starship si está disponible. Define historial persistente de hasta
10 000 entradas, sin duplicados ni comandos precedidos por un espacio;
completado nativo y atajos Emacs; si Starship no está disponible, utiliza un
prompt con usuario, equipo y directorio.
El completado muestra descripciones y reutiliza `LS_COLORS` si está definido.
La búsqueda del historial omite resultados repetidos.
Permite cambiar de directorio escribiendo su ruta y conserva los directorios
visitados en la pila de Zsh.

Define Vim como `EDITOR` por defecto y respeta un valor previo.
El archivo de Zsh reserva apartados para alias, funciones y plugins.

Carga `~/.secrets.local` si es legible y después `~/.zshrc.local`, que permite
sobrescribir los valores compartidos. Ambos son archivos opcionales de código
Zsh mantenidos por el usuario; no se crean ni se incorporan al repositorio.
La [guía de instalación](INSTALLATION.md#revisión-manual-de-zsh) explica cómo probarla.

**Actual — Starship:** binario `x86_64-unknown-linux-musl` de las
[versiones publicadas oficiales](https://github.com/starship/starship/releases), como el que
selecciona el [instalador oficial](https://starship.rs/install.sh) para Linux amd64.

- Versión y SHA-256 fijados en su script; se verifica el archivo antes de extraerlo.
- Se instala en `/usr/local/bin/starship`. Si la versión exacta ya está en `PATH`,
  se conserva; una versión distinta o un destino ocupado bloquean con `5`.
- Necesita curl o wget, tar/gzip, sha256sum y utilidades básicas ya disponibles;
  el componente no instala paquetes adicionales para obtenerlos.
- Enlaza la [configuración versionada](../config/starship/starship.toml), con el
  prompt personal de dos líneas y paleta pastel. La configuración de Zsh lo activa.
  Sus iconos requieren una Nerd Font en el emulador de terminal, aún no gestionada.


**Planificado — Timeshift:** retención inicial de 7 instantáneas diarias,
4 semanales y 2 mensuales. Se prevé una instantánea antes de una actualización
gestionada del sistema; la restauración será manual y explícita.

**Por decidir:** permitir o bloquear esa actualización sin Timeshift.
Sus instantáneas no sustituyen respaldos de datos fuera de su alcance.
La actualización del clon descrita en la guía de instalación no crea instantáneas.

Para fuentes oficiales y tratamiento de secretos, aplicar las
[políticas generales](OVERVIEW.md#seguridad).
