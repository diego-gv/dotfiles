# Desarrollo y validación

Fuente de los requisitos de desarrollo, comandos de comprobación y publicación.
Las herramientas de desarrollo no son componentes de los perfiles del usuario.

## Requisitos

- Bash y `make`.
- ShellCheck local para el análisis estático.
- Docker operativo y acceso a la imagen, repositorios APT y fuentes oficiales
  de los componentes para las pruebas de instalación.

La imagen y sus dependencias se definen en el
[Dockerfile](../.docker/Dockerfile.ubuntu). No se preparan mediante el instalador.
La imagen usa `LANG=C.UTF-8` para que Zsh interprete correctamente los caracteres
Unicode y su ancho en el prompt, también durante las revisiones interactivas.

## Comprobaciones antes de cada commit

Con `pre-commit` disponible, instala el hook una vez por clon con
`pre-commit install`. La [configuración versionada](../.pre-commit-config.yaml)
comprueba los archivos preparados para el commit. Corrige espacios al final de
línea y el salto de línea final, y detecta marcadores de conflicto. Si corrige un
archivo, revisa el cambio y vuelve a añadirlo al índice antes de repetir el commit.
La primera ejecución necesita acceso a GitHub para descargar los hooks.

## Comprobaciones automáticas

```bash
make lint
make test
```

| Comando | Comprobación |
| --- | --- |
| `make lint` | ShellCheck y `bash -n` sobre los `.sh` de la copia de trabajo, incluidos ocultos y no versionados, excepto `.git/`. |
| `make test` | Construye la imagen y ejecuta el punto de entrada en un contenedor efímero con terminal virtual para mostrar colores. |
| `make run` | Abre el instalador sin argumentos en un contenedor efímero con terminal interactiva. |
| `make shell` | Abre Bash en la imagen para diagnóstico manual, sin ejecutar el punto de entrada. |

El [Makefile](../Makefile) mantiene los comandos concretos.
En la shell de Docker, la flecha arriba recupera del historial el comando
`bash /workspace/install.sh --all --yes` para probar todos los perfiles.
`make test`, `make run` y `make shell` usan la cuenta `dotfiles` del contenedor,
con directorio personal en `/home/dotfiles`. La imagen autoriza `sudo` sin
contraseña para esta cuenta, de modo que el modo no interactivo pueda instalar
paquetes y configurar su shell.
La copia de trabajo se monta en `/workspace` en solo lectura y el contexto de construcción
se limita a `.docker/` para reutilizar las capas de dependencias.

El [punto de entrada](../.docker/entrypoint.sh) hace dos instalaciones de los
perfiles `terminal` y `system`. Cada componente verifica su resultado. Entre
ejecuciones, compara el registro de dpkg y el listado con fechas de
`/usr/local/bin` para detectar reinstalaciones o reescrituras de binarios.
Ambas ejecuciones también pasan por la fase de configuración del instalador,
pero no hay comprobaciones automáticas específicas de enlaces, respaldos,
shell predeterminada, comportamiento de Zsh o configuración de Timeshift.

Las instalaciones y comprobaciones se realizan dentro del contenedor. Se elimina al terminar, incluso si falla. No se ejecutan instalaciones
en el sistema anfitrión.

### Evolución del entrypoint

Su alcance se limita a ejecutar la instalación y comprobar su idempotencia.
Mantener los cuatro pasos señalados en el script: primera instalación, captura
del estado, segunda instalación con la misma selección y comparación del estado.

Al incorporar un perfil a la prueba, añadir su argumento `--profile NOMBRE` a
ambas invocaciones del instalador. Incluir únicamente perfiles que puedan
ejecutarse en el contenedor; no duplicar el flujo por perfil o componente.

No añadir escenarios específicos, configuraciones de ejemplo, simulaciones de
errores ni comprobaciones de funcionalidad de cada herramienta al entrypoint.
Estas revisiones son manuales y se describen en el apartado siguiente.
Los indicadores actuales cubren operaciones registradas en `dpkg.log` y cambios
en el listado y fechas de `/usr/local/bin`; no acreditan la idempotencia de todos
los recursos del sistema ni de otros métodos de instalación.

## Revisión manual

Para revisar el menú, el aviso de respaldo y la confirmación, ejecutar `make run` o el
[instalador](INSTALLATION.md#instalación-desde-la-copia-de-trabajo) en un entorno soportado.
Cancelar antes de confirmar la instalación si solo se quiere revisar la interfaz.
No se automatiza la interacción con la terminal.

Los argumentos inválidos, los perfiles sin pasos, la importación de módulos y los
conflictos con binarios preexistentes tampoco se prueban en el punto de entrada.
La apertura interactiva final de Zsh se revisa manualmente con `make run`;
`make test` usa el modo no interactivo para poder terminar.

Para revisar la configuración, usar `make run` para el flujo completo o `make shell`
para preparar cada escenario dentro de un contenedor desechable y ejecutar
`bash /workspace/install.sh --profile terminal`. Comprobar manualmente:

- Primera instalación con destinos ausentes, archivos existentes y enlaces colgantes:
  enlaces correctos, respaldos conservados y cambio de shell predeterminada.
- Segunda instalación: enlaces y respaldos sin cambios.
- Protección ante enlaces gestionados modificados, directorios como destino o el
  propio archivo fuente como destino; no deben sobrescribirse.
- Bloqueo concurrente y recuperación de una configuración interrumpida después
  de respaldar el original, según el [contrato](INSTALLATION.md#configuración-y-entrada-en-zsh).
- Arranque de Zsh con Starship, completado, atajos, persistencia del historial y
  navegación; Vim como editor por defecto, respetando un `EDITOR` previo.
- Sugerencias de `zsh-autosuggestions` al escribir el comienzo de un comando del
  historial. Comprobar que aparecen también al abrir otra shell sin red.
- Resaltado al escribir un comando inexistente y búsqueda con arriba y abajo al
  escribir un fragmento que aparezca en varios comandos del historial.
- Completado de opciones con Tab para una herramienta cubierta por `zsh-completions`.
  Por ejemplo, con `pre-commit` disponible, escribir `pre-commit run --show-d` y
  pulsar Tab para completar `--show-diff-on-failure`.
- Selector de `fzf-tab` al completar con Tab una ruta con varias coincidencias.
  Escribir parte de un nombre para filtrar, elegirlo con las flechas y pulsar Intro
  para insertarlo en la línea de comandos.
- Atajo del plugin `sudo`. Escribir `id` y pulsar Esc dos veces para obtener
  `sudo id`. Repetir el atajo para volver a `id`.
- Alias de Zsh para eza y bat. Comprobar el listado de `ls`, `la`, `lt` y `ll`
  y abrir un archivo con `bat` para comprobar los números de línea y el resaltado.
- Alias de Zsh para btop. Ejecutar `top --version` y comprobar que muestra la
  versión de btop.
- Ejecutar `fastfetch` y comprobar que muestra el logotipo compacto y el resumen
  del entorno y los recursos del sistema.
- Carga opcional de `~/.secrets.local` y después de `~/.zshrc.local`, usando
  valores de prueba sin credenciales reales.

Estos escenarios de configuración no tienen cobertura automática.

Para revisar el perfil `system`, comprobar que `--non-interactive` instala
Timeshift y omite la configuración con un aviso. En una terminal, ejecutar el
perfil sin `--non-interactive` y revisar que se puede omitir la selección y
que la raíz no aparece. En una instalación limpia, elegir una partición y
comprobar que el JSON contiene su UUID, que cron ejecuta la comprobación de
Timeshift y que una segunda aplicación con la misma partición conserva los
archivos.
Con un JSON o una tarea previos, comprobar que se conservan al rechazar la
configuración y que se respalda cada archivo sustituido al aceptarla.
BTRFS se revisa desde Timeshift.

Para revisar el perfil `fonts`, ejecutar
`bash /workspace/install.sh --profile fonts --non-interactive --yes` desde
`make shell`. Usar `fc-match` para comprobar que Fontconfig encuentra
`MesloLGS Nerd Font Mono`, `Monaspace Krypton Var` y `Fira Code iScript`.
Repetir la instalación y verificar que se reutilizan los archivos descargados
y que los enlaces y los respaldos se conservan.

La descarga del bootstrap y la actualización del clon requieren una
máquina o contenedor desechable y una versión publicada. Revisar los escenarios de su
[contrato funcional](INSTALLATION.md):

- Primera instalación y rechazo de destinos existentes.
- Avance entre versiones publicadas sin incorporar cambios sin publicar.
- Conservación de modificaciones compatibles y bloqueo ante conflictos o divergencia.
- Autorización y renovación de sudo bajo la política del equipo.

Estos escenarios no tienen cobertura automática. No hay servidor Git/HTTPS de
pruebas, cambios locales de DNS o certificados, ni automatización de terminal.

## Publicación

1. Fijar `BOOTSTRAP_RELEASE` y la versión del instalador antes de etiquetar.
2. Ejecutar las comprobaciones y la revisión manual aplicables.
3. Etiquetar ese commit y publicar una versión estable.
4. Adjuntar su `bootstrap.sh` para habilitar la descarga descrita en la guía.

Las pruebas no publican nada. No reescribir etiquetas ya publicadas.

## Pendiente

- Incorporar perfiles aptos para el contenedor conforme se implementen, conservando
  el flujo de instalación e idempotencia descrito arriba.
- Definir instalación y comandos de Incus, QEMU y Virt Viewer para validar
  sistema y escritorio por separado.
