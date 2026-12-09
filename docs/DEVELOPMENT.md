# Desarrollo y validación

## Comprobaciones automáticas

Ejecuta estos comandos desde el clon. `make lint` necesita Bash, Make y
ShellCheck. Los demás comandos necesitan Docker y acceso a la imagen y a las
fuentes de los componentes. [Makefile](../Makefile) · [Imagen de pruebas](../.docker/Dockerfile.ubuntu)

| Comando | Uso |
| --- | --- |
| `make lint` | Análisis de ShellCheck y sintaxis Bash. |
| `make test` | Instalación no interactiva y comprobación de idempotencia. |
| `make run` | Menú e instalación interactiva en un contenedor. |
| `make shell` | Bash en un contenedor para preparar escenarios manuales. |

Los contenedores son desechables y montan el clon en `/workspace` en solo
lectura. La cuenta `dotfiles` dispone de sudo sin contraseña. Para seleccionar
todos los perfiles desde `make shell`, ejecuta
`bash /workspace/install.sh --all --non-interactive --yes`.

### Evolución del entrypoint

El [entrypoint](../.docker/entrypoint.sh) ejecuta dos veces la misma selección
y compara el registro de dpkg y el listado de `/usr/local/bin`. Eso cubre
reinstalaciones y reescrituras de binarios visibles en esos indicadores. La
configuración, los enlaces, los respaldos y la interacción requieren revisión
específica.

Al incorporar un perfil apto para Docker, añádelo a ambas invocaciones y
mantén el flujo común. Haz las pruebas específicas y de fallos fuera del
entrypoint.

## Revisión manual

Elige escenarios según el cambio. Usa `make run` para probar el menú, el
aviso de respaldo, la confirmación y la apertura de Zsh. Con `make shell`
puedes preparar conflictos sin tocar el anfitrión.

- **Terminal.** Comprueba destinos vacíos, archivos previos y enlaces colgantes.
  Repite la ejecución y prueba un directorio en destino, enlaces gestionados
  modificados y una interrupción después del respaldo. Si cambia la shell,
  revisa el arranque sin red, los plugins afectados y la prioridad de los
  ajustes locales con valores de prueba.
- **Timeshift.** Comprueba el aviso no interactivo, la omisión de la selección y
  el rechazo de la raíz. Usa una máquina desechable con una partición compatible
  para comprobar el UUID, la tarea de cron, los respaldos numerados y una
  aplicación repetida. Prueba también rechazar la sustitución de archivos previos.
- **Fuentes.** Instala el perfil `fonts`, comprueba las familias con `fc-match`
  y repite para verificar que se reutilizan las copias y se conservan los
  enlaces y respaldos.
- **Bootstrap y actualización.** Usa una máquina o contenedor desechable y
  versiones publicadas. Comprueba destinos existentes, avance entre versiones,
  divergencia y conservación de cambios locales, incluidos archivos ignorados.
- **Privilegios.** Verifica la solicitud y renovación de sudo con la política
  del equipo real. Docker cubre el caso de sudo sin contraseña.

[Contrato de instalación y actualización](INSTALLATION.md)

## Antes de cada commit

Con `pre-commit` disponible, instala el hook una vez por clon con
`pre-commit install`. La primera ejecución descarga los hooks. Si corrigen un
archivo, revisa el cambio y vuelve a añadirlo al índice.
[Configuración de pre-commit](../.pre-commit-config.yaml)

## Publicación

1. Fija `BOOTSTRAP_RELEASE` y la versión del instalador antes de etiquetar.
2. Ejecuta las comprobaciones aplicables.
3. Etiqueta ese commit y publica la versión estable con su `bootstrap.sh`
   adjunto. Conserva las etiquetas ya publicadas. Si cambia la versión ofrecida
   en el [README](../README.md#opción-1-instalación-rápida-one-liner), actualiza
   sus dos enlaces de descarga.

## Pendiente

Incorporar perfiles al flujo común conforme se implementen y definir el
uso de Incus, QEMU y Virt Viewer para validar sistema y escritorio por separado.
