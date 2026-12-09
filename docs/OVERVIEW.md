# Visión general

Configuración y automatización de un entorno personal en **Ubuntu 26.04 amd64**.
Otras distribuciones, incluido Linux Mint, requieren una ruta propia antes de
considerarse soportadas. La configuración compartida debe funcionar en todos
los equipos soportados.

## Documentación

| Si necesitas… | Consulta |
| --- | --- |
| Empezar a instalar | [README.md](../README.md) |
| Uso, respaldos, actualización y límites | [INSTALLATION.md](INSTALLATION.md) |
| Consultar perfiles, herramientas, plugins y trabajo pendiente | [COMPONENTS.md](COMPONENTS.md) |
| Validar cambios o publicar una versión | [DEVELOPMENT.md](DEVELOPMENT.md) |
| Modificar scripts y respetar sus contratos internos | [CONVENTIONS.md](CONVENTIONS.md) |
| Mantener las guías | [DOCUMENTATION.md](DOCUMENTATION.md) |

## Arquitectura

- [bootstrap.sh](../bootstrap.sh) prepara el clon desde el repositorio oficial y
  lanza el instalador. Debe ser autónomo porque se ejecuta antes de obtener el
  resto del repositorio.
- [install.sh](../install.sh) controla la CLI y ejecuta tres fases sobre los
  perfiles seleccionados: primero instala todos, luego los configura y
  finalmente les delega el cierre. Los perfiles y componentes se ejecutan en
  procesos Bash separados.
- Cada [perfil](../scripts/profiles/) ordena sus pasos. Añade un paquete APT al
  lote del perfil cuando baste con el método compartido. Usa un
  [componente](../scripts/components/) para herramientas con pasos propios.
  Un enlace sencillo puede vivir en el perfil si usa el registro y respaldo comunes.
- [core/](../core/) contiene los mecanismos compartidos de APT, privilegios,
  recursos y terminal. El [contrato interno](CONVENTIONS.md#acciones-y-verificación)
  define cómo invocar perfiles y componentes.
- [scripts/update.sh](../scripts/update.sh) actualiza el clon independientemente
  de la instalación.

## Seguridad

- Usar fuentes oficiales, fijar versiones externas y aplicar su mecanismo
  oficial de verificación. La descarga inicial tiene sus propios límites.
  [Descarga del bootstrap](INSTALLATION.md#descarga-inicial)
- Elevar privilegios solo para los comandos que los necesiten.
- Mantener claves, credenciales, sesiones, archivos `.env` y datos personales
  fuera del repositorio. Evitar que los diagnósticos expongan secretos,
  contenido de plantillas locales o argumentos sensibles.

## Recursos gestionados

Gestionar únicamente los recursos seleccionados y atribuibles al proyecto.
Respaldar los recursos antes de reemplazarlos y conservar el estado necesario
para revertirlos. Las operaciones repetibles deben conservar los recursos
conformes.

Enlazar la configuración versionada cuando la herramienta admita enlaces.
Generar una copia a partir de una plantilla si necesita valores de la máquina.
Permitir ajustes locales cuando la herramienta pueda cargarlos. El usuario
mantiene los archivos sensibles fuera del clon, sin enlaces que los incorporen
al repositorio.

## Diseño planificado

- Preparar directorios de trabajo y proyectos conforme lo requieran los perfiles.
- Incorporar aplicaciones, configuración de escritorio y de agentes, y selección
  de herramientas fuera de perfiles. Las definiciones portables de agentes
  usarían `agents/shared/` cuando el destino lo admita.
  [Seguimiento por perfil](COMPONENTS.md#perfiles)
- Limitar la futura desinstalación a recursos registrados y restaurar respaldos
  válidos. [Interfaz planificada](INSTALLATION.md#interfaz-planificada)
