# Perfiles y componentes

El estado indica qué está implementado en el proyecto. Lo que se aplica en
cada equipo depende de los perfiles seleccionados y de las opciones elegidas.

- ⏳ **Planificado.** La instalación o integración está pendiente.
- 📦 **Instalado.** El perfil instala la herramienta.
- ⚙️ **Configurado.** El perfil también aplica la configuración del proyecto
  o la ofrece cuando necesita una elección del usuario.
- ✅ **Finalizado.** La instalación y la configuración, cuando aplica, superan
  las comprobaciones previstas para el alcance de la fila.
- 🛠️ **Mejoras.** Hay una mejora abierta. Acompaña al estado que ya se alcanzó.

Los métodos previstos se deben comprobar en Ubuntu 26.04 antes de
implementarlos. Los scripts y manifiestos enlazados contienen las versiones
exactas y los detalles de instalación.

<a name="software-por-perfil"></a>

## Perfiles

Puedes combinar varios perfiles en una instalación. Los que aún se muestran
sin pasos en el selector sirven para agrupar el trabajo previsto.

### System

Administración y protección del sistema. [Perfil `system`](../scripts/profiles/10-system.sh)

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⚙️ 🛠️ | [Timeshift](../scripts/components/timeshift.sh) | APT | Instantáneas del sistema. La configuración inicial se ofrece en modo interactivo. | Validar el flujo con una partición compatible en un equipo real. Decidir qué hacer si falta la configuración cuando se implemente la instantánea previa a una actualización del sistema. |

En modo no interactivo se instala el paquete. BTRFS y los destinos cifrados se
configuran manualmente. [Configuración de Timeshift](INSTALLATION.md#instantáneas-del-sistema)

### Terminal

Shell, prompt y herramientas de consola. [Perfil `terminal`](../scripts/profiles/20-terminal.sh)

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⚙️ | [Zsh](../scripts/components/zsh.sh) (`zsh`) | [Lote APT](../scripts/components/cli-packages.sh) | Shell predeterminada con [configuración compartida](../config/zsh/zshrc). | — |
| ⚙️ | [Antidote](../scripts/components/antidote.sh) | Repositorio oficial | Prepara los plugins de Zsh. | — |
| ⚙️ | [Starship](../scripts/components/starship.sh) | Binario oficial | Prompt con [configuración compartida](../config/starship/starship.toml). | Los iconos requieren seleccionar la fuente en el emulador. |
| ✅ | Vim (`vim`) | Lote APT | Editor de consola. El instalador comprueba que está disponible. | — |
| 📦 🛠️ | fzf (`fzf`) | Lote APT | Búsqueda interactiva y soporte para `fzf-tab`. | Añadir configuración compartida. |
| ⚙️ | bat (`bat`) | Lote APT | Lectura con resaltado. Usa `batcat` con [configuración compartida](../config/bat/config). | — |
| ⚙️ | eza (`eza`) | Lote APT | Listado de archivos integrado mediante alias de Zsh. | — |
| ⚙️ | btop (`btop`) | Lote APT | Monitor de recursos. Zsh lo usa como alias de `top`. | — |
| ⚙️ | Fastfetch (`fastfetch`) | Lote APT | Resumen del equipo con [configuración compartida](../config/fastfetch/config.jsonc). | — |

#### Plugins de Zsh

Antidote prepara los plugins al instalar el perfil. Los manifiestos fijan sus
commits y separan las definiciones de autocompletado que se cargan antes de
`compinit` de los plugins que se cargan después.

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⚙️ | [zsh-completions](../config/antidote/plugins-pre-compinit.txt) | Antidote | Añade definiciones de autocompletado antes de `compinit`. | — |
| ⚙️ | [fzf-tab](../config/antidote/plugins-post-compinit.txt) | Antidote | Filtra con fzf las opciones de completado de Tab. | — |
| ⚙️ | [sudo de Oh My Zsh](../config/antidote/plugins-post-compinit.txt) | Antidote | Pulsar Esc dos veces alterna el prefijo `sudo`. | — |
| ⚙️ | [zsh-autosuggestions](../config/antidote/plugins-post-compinit.txt) | Antidote | Sugiere comandos del historial mientras escribes. | — |
| ⚙️ | [zsh-syntax-highlighting](../config/antidote/plugins-post-compinit.txt) | Antidote | Resalta la sintaxis de los comandos al escribir. | — |
| ⚙️ | [zsh-history-substring-search](../config/antidote/plugins-post-compinit.txt) | Antidote | Busca fragmentos en el historial con las flechas. | — |

[Cómo actualizar Antidote o sus plugins](INSTALLATION.md#antidote)

### Developer

Herramientas de desarrollo. [Perfil `developer`](../scripts/profiles/30-developer.sh)
seleccionable sin pasos de instalación.

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⏳ | Docker Engine (`docker-ce`) | Repositorio oficial de Docker | Motor de contenedores. | — |
| ⏳ | Docker CLI (`docker-ce-cli`) | Repositorio oficial de Docker | Cliente de Docker. | — |
| ⏳ | Docker Compose | Repositorio oficial de Docker | Extensión de Docker CLI para orquestar contenedores. | — |
| ⏳ | VS Code (`code`) | Repositorio oficial de Microsoft | Editor de código. | Automatizar la instalación. Los ajustes y extensiones quedan manuales. |
| ⏳ | Postman | Por decidir | Herramienta para trabajar con APIs. | Confirmar el método oficial. |

### Desktop

Aplicaciones y configuración gráfica. [Perfil `desktop`](../scripts/profiles/40-desktop.sh)
seleccionable sin pasos de instalación.

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⏳ | Google Chrome | Repositorio oficial de Google | Navegador. | Automatizar la instalación. El perfil del navegador, las extensiones y la sesión quedan manuales. |
| ⏳ | Brave Origin (`brave-origin`) | Repositorio oficial de Brave | Navegador. | Automatizar la instalación de Origin. El perfil del navegador, las extensiones y la sesión quedan manuales. |
| ⏳ | Ghostty (`ghostty`) | APT de Ubuntu | Emulador de terminal. | Automatizar la instalación y decidir si tendrá configuración compartida. |
| ⏳ | Flameshot | APT de Ubuntu | Capturas de pantalla. | Automatizar la instalación y decidir si se gestionarán los atajos. |
| ⏳ | Diodon | Por decidir | Historial del portapapeles. | Confirmar una fuente oficial compatible. |
| ⏳ | Spotify | Por decidir | Reproductor de música. | Confirmar el método oficial. |
| ⏳ | Ajustes de GNOME | Por decidir | Configuración del escritorio. | Definir qué ajustes compartir. |

### Agents

Herramientas, ajustes y habilidades de agentes.
[Perfil `agents`](../scripts/profiles/50-agents.sh) seleccionable sin pasos de instalación.

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⏳ | Claude | Por decidir | Herramienta de agentes. | Elegir método y preparar configuración compartida sin secretos. |
| ⏳ | Codex | Por decidir | Herramienta de agentes. | Elegir método y preparar configuración compartida sin secretos. |
| ⏳ | Copilot | Por decidir | Herramienta de agentes. | Elegir método y preparar configuración compartida sin secretos. |

### Fonts

Fuentes para la terminal y el editor. [Perfil `fonts`](../scripts/profiles/60-fonts.sh)

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⚙️ | MesloLGS Nerd Font Mono | Publicación de Nerd Fonts | Fuente de terminal registrada en Fontconfig y con los iconos que usa Starship. | Seleccionar la familia en el emulador sigue siendo manual. |
| ⚙️ | Monaspace Variable | Publicación oficial | Familia variable para el editor registrada en Fontconfig. | — |
| ⚙️ | Fira Code iScript | Repositorio original | Fuente para código con variante cursiva registrada en Fontconfig. | — |
| 📦 | Fontconfig (`fontconfig`) | APT | Caché y detección de fuentes. | — |
| 📦 | `libarchive-tools` | APT | Proporciona `bsdtar` para extraer las fuentes. | — |

### Sin perfil asignado

Herramientas cuya incorporación todavía está por decidir. Si se incorporan,
queda por determinar si pertenecen a un perfil o si se instalan por separado.

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| ⏳ | Azure CLI | Por decidir | Cliente de Azure. | Decidir si se incorpora y en qué perfil. |
| ⏳ | AWS CLI | Por decidir | Cliente de AWS. | Decidir si se incorpora y en qué perfil. |

GnuPG, xclip, `build-essential`, CMake y Node.js se evalúan cuando un flujo
los necesite. El gestor de Node.js sigue abierto, incluido NVM.
`zip`, `unzip` y `python3` quedan fuera de la instalación gestionada.

## Instalaciones fuera de perfiles

El [bootstrap](../bootstrap.sh) instala estos paquetes si faltan. Para
consultar qué añadió APT en un equipo concreto, revisa los registros de
APT o dpkg. Sigue pendiente un registro propio que atribuya al proyecto los
paquetes añadidos, incluidas las dependencias.

| Estado | Componente | Método | Descripción corta | Pendiente |
| --- | --- | --- | --- | --- |
| 📦 | Git (`git`) | APT | Clonado y actualización del repositorio. | — |
| 📦 | `ca-certificates` | APT | Certificados de confianza para HTTPS. | — |
