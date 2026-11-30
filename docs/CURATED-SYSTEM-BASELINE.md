# Catálogo de componentes y perfiles

Este catálogo es la fuente de verdad de la asignación de software a perfiles.
[OVERVIEW.md](OVERVIEW.md) define el funcionamiento del instalador y
[DOCUMENTATION-GOVERNANCE.md](DOCUMENTATION-GOVERNANCE.md) su mantenimiento.
La auditoría original se realizó en Ubuntu 24.04.4 LTS; los métodos pendientes
se deben verificar en Ubuntu 26.04 antes de automatizarlos.

## Perfiles

Solo `base` está implementado. Los demás perfiles y sus dependencias de `base`
están planificados. Las asignaciones siguientes no implican que todos sus
métodos o configuraciones estén decididos.

| Perfil | Responsabilidad |
| --- | --- |
| `base` | Preparación técnica común y mantenimiento de los dotfiles. |
| `system` | Administración y protección del sistema. |
| `terminal` | Shell, prompt y herramientas de consola de uso general. |
| `developer` | Herramientas de desarrollo. |
| `desktop` | Aplicaciones y configuración gráfica. |
| `agents` | Herramientas y configuración de agentes. |

## Software por perfil

✅ indica instalación y verificación implementadas por el proyecto. Una celda
vacía indica que la instalación no está implementada; las decisiones abiertas
se indican en «Pendiente». La configuración y los archivos asociados forman
parte del componente, no son componentes separados.

| Perfil | Componente | Método previsto | Descripción | Estado | Pendiente |
| --- | --- | --- | --- | :---: | --- |
| `base` | Git | APT de Ubuntu | Control de versiones y mantenimiento del clon. | ✅ | Configuración de desarrollo y perfil de esa configuración. |
| `base` | curl | APT de Ubuntu | Descarga de recursos. | ✅ | Revisar si debe instalarse siempre. |
| `base` | wget | APT de Ubuntu | Descarga de recursos. | ✅ | Revisar si es necesario junto con curl. |
| `system` | Timeshift | APT de Ubuntu | Snapshots del sistema. | | Definir comportamiento de actualización sin Timeshift. |
| `terminal` | Zsh | APT de Ubuntu | Shell interactiva. | | Configuración mediante dotfiles. |
| `terminal` | Oh My Zsh | Instalador oficial con versión fijada | Marco de configuración de Zsh. | | Configuración mediante dotfiles. |
| `terminal` | Starship | Instalador oficial con versión fijada | Prompt de terminal. | | Configuración mediante dotfiles. |
| `terminal` | Vim | APT de Ubuntu | Editor de consola. | | |
| `terminal` | fzf | APT de Ubuntu | Búsqueda interactiva. | | Configuración mediante dotfiles. |
| `terminal` | bat | APT de Ubuntu | Visualización de archivos. | | Configuración mediante dotfiles. |
| `terminal` | btop | APT de Ubuntu | Monitor de recursos. | | |
| `terminal` | fastfetch | Fuente oficial por confirmar | Resumen de información del sistema. | | Confirmar fuente compatible con Ubuntu 26.04. |
| `terminal` | MesloLGS Nerd Font | Release de Nerd Fonts | Fuente para terminal y prompt. | | Configuración de la fuente. |
| `developer` | Docker Engine (`docker-ce`) | Repositorio oficial de Docker | Motor de contenedores. | | |
| `developer` | Docker CLI (`docker-ce-cli`) | Repositorio oficial de Docker | Cliente de Docker. | | |
| `developer` | Docker Compose plugin | Repositorio oficial de Docker | Orquestación de contenedores. | | |
| `developer` | VS Code (`code`) | Repositorio oficial de Microsoft | Editor de código. | | Ajustes y extensiones manuales. |
| `developer` | Postman | Por decidir | Herramienta para trabajar con APIs. | | Confirmar método oficial. |
| `developer` | Mise | Por decidir | Gestor de versiones y herramientas. | | Decidir adopción y método. |
| `developer` | Fira Code iScript | Release del repositorio upstream | Fuente para código. | | |
| `developer` | Monaspace | Release del repositorio upstream | Fuentes para desarrollo. | | |
| `desktop` | Google Chrome | Repositorio oficial de Google | Navegador web. | | Perfil, extensiones y sesión manuales. |
| `desktop` | Brave Origin (`brave-origin`) | Repositorio oficial de Brave | Navegador web; no instalar `brave-browser`. | | Perfil, extensiones y sesión manuales. |
| `desktop` | Flameshot | APT de Ubuntu | Captura y anotación de pantalla. | | Configuración si se definen atajos. |
| `desktop` | Diodon | Fuente oficial por confirmar | Historial de portapapeles. | | Confirmar fuente compatible con Ubuntu 26.04. |
| `desktop` | Spotify | Por decidir | Aplicación de música. | | Confirmar método oficial. |
| `agents` | Claude | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `agents` | Codex | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |
| `agents` | Copilot | Por decidir | Herramienta de agentes. | | Decidir instalación; configuración no sensible planificada. |

La configuración de GNOME pertenece a `desktop`; sus ajustes concretos están
por decidir. La configuración compartida y las skills de agentes pertenecen a
`agents`. Las fuentes externas deben utilizar versiones identificadas y
verificación conforme a la documentación oficial, sin ejecutar instaladores
remotos sin trazabilidad.

## Dependencias y software sin perfil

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
| `ca-certificates` | Comprobar presencia antes de depender de ellos; gestión explícita por decidir. |
| `unzip`, `zip` | Comprobar presencia antes de depender de ellos; no gestionarlos explícitamente por ahora. |
| `python3` | Comprobar presencia antes de depender de él; no gestionarlo explícitamente por ahora. |
| Azure CLI, AWS CLI | Sin perfil asignado; su inclusión y método están por decidir. |

ShellCheck es una dependencia actual de validación del repositorio; Incus, QEMU
y Virt Viewer son dependencias previstas. No son componentes de estos perfiles. Véase
[DEVELOPMENT.md](DEVELOPMENT.md).

## Seguridad

No versionar claves SSH o GPG, tokens, contraseñas, cookies, sesiones, perfiles
VPN, certificados privados, archivos `.env`, credenciales cloud ni datos de
usuario. Las plantillas sensibles no contienen valores reales; el usuario crea
y mantiene manualmente los archivos reales fuera del clon.
