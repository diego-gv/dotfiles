# Visión general

Repositorio de archivos de configuración y automatización del entorno personal.
Origen oficial: <https://github.com/diego-gv/dotfiles>.

## Documentación

| Necesito consultar… | Fuente responsable |
| --- | --- |
| Uso, argumentos y actualización | [Instalación](INSTALLATION.md) |
| Perfiles, herramientas y su estado | [Catálogo](COMPONENTS.md) |
| Entorno de desarrollo, pruebas y publicación | [Desarrollo](DEVELOPMENT.md) |
| Nombres y estilo del código | [Convenciones](CONVENTIONS.md) |
| Qué documento actualizar | [Gobernanza documental](DOCUMENTATION.md) |
| Protocolo para agentes | [AGENTS](../AGENTS.md) |

## Alcance

- Plataforma soportada: Ubuntu 26.04 `amd64` (x64/x86_64).
- Otras distribuciones, incluido Linux Mint, necesitan una ruta propia antes de
  considerarse soportadas.
- Solo se gestionan los recursos seleccionados y atribuidos al proyecto.
- La configuración compartida debe ser válida para todos los equipos soportados.

Las funcionalidades disponibles se describen en sus fuentes de la tabla anterior;
este documento mantiene el diseño y las políticas generales.

## Arquitectura

| Parte | Responsabilidad | Límite |
| --- | --- | --- |
| [bootstrap.sh](../bootstrap.sh) | Preparar el clon y arrancar la instalación. | Autónomo: no puede importar archivos que todavía no se han descargado. |
| [install.sh](../install.sh) | Descubrir perfiles, interpretar la CLI, confirmar la instalación y ordenar las fases. | Delega la descripción y la ejecución a los perfiles. |
| [Perfiles](../scripts/profiles/) | Aportar su descripción al menú y ejecutar sus pasos en orden. | El instalador solo descubre archivos `.sh` del primer nivel. |
| [Componentes](../scripts/components/) | Instalar o configurar herramientas que requieren pasos propios. | No interpretan el menú ni seleccionan perfiles. |
| [core/common.sh](../core/common.sh) | Diagnósticos, comprobación de comandos y descargas verificadas. | Sin reglas específicas de herramientas. |
| [core/system.sh](../core/system.sh) | Comprobaciones iniciales, privilegios e instalación agrupada por APT. | Sin catálogo de perfiles ni listas de paquetes. |
| [core/resources.sh](../core/resources.sh) | Registro privado, bloqueo, enlaces y respaldos. | Los componentes deciden qué rutas gestionar. |
| [core/ui.sh](../core/ui.sh) | Presentación en terminal. | Sin operaciones de instalación. |
| [scripts/update.sh](../scripts/update.sh) | Actualizar el clon. | Separado de la instalación de componentes. |

El bootstrap prepara el clon y abre el instalador. El instalador comprueba el
entorno, pide a los perfiles sus etiquetas, muestra dónde se guardan los
respaldos y confirma la instalación.
Ejecuta la fase de instalación de todos los perfiles antes de iniciar la de
configuración. Después les delega el cierre de la sesión. Cada perfil y cada
componente se ejecuta con `bash` en un proceso separado, con sus propias opciones,
variables y manejadores de señales y errores.

Añadir una herramienta empieza en el perfil que la necesita. Si basta con APT,
se añade al componente que administra el lote de ese perfil. El componente
instala y verifica los paquetes.
Si una herramienta requiere pasos propios, su componente reúne esos detalles
y el perfil registra las acciones que utiliza. Un enlace sencillo puede
gestionarse en el perfil si usa el registro y respaldo comunes e identifica
el recurso gestionado.
Un cambio de método de instalación se resuelve en el perfil y sus componentes.
El orquestador cambia cuando cambia el flujo general.

El core reúne comprobaciones generales y mecanismos reutilizables; los
componentes comprueban los requisitos y resultados de su propia operación.
El [contrato interno de acciones](CONVENTIONS.md#acciones-y-verificación)
define los nombres y cómo tratar acciones que aún no se realizan.

### Organización

```text
bootstrap.sh          entrada autónoma
install.sh            orquestación pública
core/                 mecanismos compartidos
scripts/profiles/     presentación y ejecución de perfiles disponibles
scripts/components/   ciclo de vida por herramienta
scripts/update.sh     actualización interna
.docker/              entorno y comprobaciones aisladas
Makefile              comandos de desarrollo
docs/                fuentes documentales
```

La lista muestra responsabilidades actuales, no un inventario de componentes.
No se crean directorios o módulos vacíos para completar una estructura futura.

## Seguridad

- Instalar software desde fuentes oficiales y siguiendo sus guías.
- Identificar las versiones de fuentes externas y aplicar su verificación oficial.
  La excepción actual para el bootstrap se explica en la
  [guía de instalación](INSTALLATION.md#descarga-inicial).
- Elevar privilegios solo para los comandos que los necesitan.
- No versionar claves, credenciales de acceso, contraseñas, sesiones, perfiles VPN, credenciales
  en la nube, certificados privados, archivos `.env` ni datos personales.
- No registrar secretos, contenido de plantillas locales ni argumentos sensibles.

## Recursos gestionados

- Registrar recursos creados o modificados y el estado necesario para revertirlos.
- Respaldar antes de reemplazar recursos y verificar que pueden atribuirse al proyecto.
- Repetir operaciones sin reinstalar paquetes conformes ni recrear enlaces correctos.

El registro actual pertenece al core y cubre los enlaces de configuración y la
shell anterior, no los paquetes instalados. Usa archivos de texto en un directorio
privado versionado como `v1` y bloqueo exclusivo mediante `flock` durante cada
componente de configuración. No se interpreta el registro como código.
Su ubicación, conflictos y límites se describen en
[Instalación](INSTALLATION.md#configuración-y-entrada-en-zsh).
Timeshift guarda los [respaldos de su configuración](INSTALLATION.md#instantáneas-del-sistema)
junto a los archivos que sustituye bajo `/etc`.

## Configuración compartida y local

- Enlazar la configuración versionada desde su ubicación en el clon cuando la
  herramienta admite el enlace. Cuando necesita una copia local con valores
  del equipo, generarla a partir de la plantilla versionada.
- Admitir extensiones locales solo cuando la herramienta pueda cargarlas.
- Mantener las extensiones y los archivos sensibles fuera del repositorio.
- El usuario crea y mantiene las plantillas sensibles; no hay enlaces inversos
  que introduzcan su contenido en el clon.

La configuración compartida de Zsh carga `~/.zshrc.local`
si es legible. No se crea ese archivo ni se inventan variantes
`.local` para herramientas que no las soportan.

## Diseño planificado

La desinstalación deberá actuar únicamente sobre recursos registrados y restaurar
respaldos válidos. Todavía no está implementada.
Las herramientas concretas y sus decisiones abiertas se mantienen en el
[catálogo](COMPONENTS.md).

### Ampliaciones

- Directorios de trabajo y proyectos requeridos por los componentes seleccionados.
- Archivos de configuración, aplicaciones de escritorio y configuración de agentes.
- Archivos específicos de agentes bajo su directorio y definiciones portables
  compartidas bajo `agents/shared/`, adaptadas solo cuando el destino lo admita.
- Instalación de herramientas adicionales y desinstalación mediante la
  [interfaz prevista](INSTALLATION.md#interfaz-planificada).

Las validaciones futuras se mantienen en [Desarrollo](DEVELOPMENT.md#pendiente).
