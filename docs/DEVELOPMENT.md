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

## Comprobaciones automáticas

```bash
make lint
make test
```

| Comando | Comprobación |
| --- | --- |
| `make lint` | ShellCheck y `bash -n` sobre los `.sh` del checkout, incluidos ocultos y no versionados, excepto `.git/`. |
| `make test` | Construye la imagen y ejecuta el entrypoint en un contenedor efímero con terminal virtual para mostrar colores. |
| `make run` | Abre el instalador sin argumentos en un contenedor efímero con terminal interactiva. |
| `make shell` | Abre Bash en la imagen para diagnóstico manual, sin ejecutar el entrypoint. |

El [Makefile](../Makefile) mantiene los comandos concretos.
El checkout se monta en `/workspace` en solo lectura y el contexto de construcción
se limita a `.docker/` para reutilizar las capas de dependencias.

El [entrypoint](../.docker/entrypoint.sh) hace únicamente dos instalaciones del
perfil `terminal`. Cada componente verifica su resultado. Entre ejecuciones,
compara el log de dpkg y el listado con fechas de `/usr/local/bin` para detectar
reinstalaciones o reescrituras de binarios.

Las instalaciones y comprobaciones se realizan dentro del contenedor. Se elimina al terminar, incluso si falla. No se ejecutan instalaciones
en el sistema anfitrión.

## Revisión manual

Para revisar menús, mensajes y confirmación, ejecutar `make run` o el
[instalador](INSTALLATION.md#instalación-desde-el-checkout) en un entorno soportado.
Cancelar antes de confirmar el plan si solo se quiere revisar la interfaz.
No se automatiza la interacción con la terminal.

Los argumentos inválidos, los perfiles vacíos, la importación de módulos y los
conflictos con instalaciones preexistentes tampoco se prueban en el entrypoint.

La descarga inicial del bootstrap y la actualización del clon requieren una
máquina o contenedor desechable y una release publicada. Revisar los escenarios de su
[contrato funcional](INSTALLATION.md):

- Primera instalación y rechazo de destinos existentes.
- Avance entre releases sin incorporar cambios sin publicar.
- Conservación de modificaciones compatibles y bloqueo ante conflictos o divergencia.
- Autorización y renovación de sudo bajo la política del equipo.

Estos escenarios no tienen cobertura automática. No hay servidor Git/HTTPS de
pruebas, cambios locales de DNS o certificados, ni automatización de terminal.

## Publicación

1. Fijar `BOOTSTRAP_RELEASE` y la versión del instalador antes de etiquetar.
2. Ejecutar las comprobaciones y la revisión manual aplicables.
3. Etiquetar ese commit y publicar una release estable.
4. Adjuntar su `bootstrap.sh` para habilitar la descarga descrita en la guía.

Las pruebas no publican nada. No reescribir tags ya publicados.

## Pendiente

- Ampliar las comprobaciones al implementar nuevos componentes no gráficos.
- Definir instalación y comandos de Incus, QEMU y Virt Viewer para validar
  sistema y escritorio por separado.
