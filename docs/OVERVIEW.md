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
| [scripts/profiles.sh](../scripts/profiles.sh) | Nombres de perfiles y componentes ordenados. | Una única definición para menú, plan y ejecución. |
| [install.sh](../install.sh) | Interpretar la CLI, seleccionar perfiles y orquestar acciones. | No contiene los detalles de instalación de cada herramienta. |
| [Componentes](../scripts/components/) | Instalar y verificar cada herramienta. | No interpretan el menú ni seleccionan perfiles. |
| [core/common.sh](../core/common.sh) | Diagnósticos y comprobación de comandos. | Sin reglas específicas de herramientas. |
| [core/system.sh](../core/system.sh) | Plataforma y privilegios. | Sin catálogo de perfiles ni listas de paquetes. |
| [core/resources.sh](../core/resources.sh) | Registro privado, bloqueo, enlaces y respaldos. | Los componentes deciden qué rutas gestionar. |
| [core/ui.sh](../core/ui.sh) | Presentación en terminal. | Sin operaciones de instalación ni dependencias externas. |
| [scripts/update.sh](../scripts/update.sh) | Actualizar el clon. | Separado de la instalación de componentes. |

El orquestador importa módulos de `core/` y ejecuta componentes con `bash` en
procesos separados. Pasa solo los datos que necesitan, sin exportar su estado
interno. Las opciones, variables y manejadores de señales y errores quedan aislados por proceso.

Un componente reúne su ciclo de vida en un único script. Implementa solo acciones
aplicables: instalación, configuración, verificación o desinstalación. El
orquestador no ejecuta instalación y configuración a ciegas si una ya incluye la otra.

La lógica específica —paquete, fuente, versión, rutas y condición de conformidad—
pertenece al componente. El core comparte mecanismos usados por varios consumidores
o necesarios para seguridad e idempotencia; no es un framework de instalación.

### Organización

```text
bootstrap.sh          entrada autónoma
install.sh            orquestación pública
core/                 mecanismos compartidos
scripts/profiles.sh   definición de perfiles y componentes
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

## Configuración compartida y local

- Enlazar la configuración versionada desde su ubicación en el clon.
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
