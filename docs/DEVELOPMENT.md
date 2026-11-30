# Desarrollo y validación

Esta guía describe cómo preparar y ejecutar las comprobaciones del repositorio.
Las herramientas de desarrollo de este proyecto no se seleccionan mediante sus
perfiles de instalación. El [catálogo](CURATED-SYSTEM-BASELINE.md) distingue el
software que el instalador gestionará para el usuario.

## Requisitos actuales

El desarrollo requiere un checkout, Bash y `make` instalados localmente. Para
`make lint` también se necesita ShellCheck. En Ubuntu, ShellCheck está disponible como paquete `shellcheck` de
APT. Para `make test` y `make shell` también se necesita Docker operativo,
con acceso al daemon, a la imagen oficial `ubuntu:26.04` y a los repositorios APT
de Ubuntu. Estas herramientas se preparan fuera del instalador; el perfil
`developer` no es un requisito y aún no está implementado.

## Comprobaciones actuales

Desde la raíz del checkout:

```bash
make lint
make test
```

`make lint` ejecuta ShellCheck y `bash -n` localmente sobre todos los archivos
`.sh` del checkout, incluidos los directorios ocultos como `.docker/`, excepto
`.git/`. También comprueba archivos que todavía no estén versionados.
`make test` construye una imagen Ubuntu y ejecuta el instalador dos veces en un
contenedor efímero, de forma independiente de `make lint`. El checkout se
monta en solo lectura. El script `.docker/entrypoint.sh`, copiado a
`/usr/local/bin/entrypoint`, ejecuta el perfil `base` y comprueba `curl`, `wget` y
`git` explícitamente tras la primera instalación. Copia `/var/log/dpkg.log`
a `/tmp/dpkg-before-base.log` antes de la segunda instalación. En esta segunda
ejecución, la comprobación del entrypoint se limita a verificar que el registro
no cambia, para detectar instalaciones o reinstalaciones.
La copia permanece únicamente en el contenedor efímero.
`make shell` abre una terminal en esa imagen. Los objetivos comprueban que ShellCheck o Docker
estén disponibles según corresponda; Docker también requiere un daemon accesible.

Incus, QEMU y Virt Viewer son dependencias previstas para validaciones de sistema
y escritorio; su instalación, configuración y comandos aún no están definidos ni
implementados. Se documentarán y validarán al implementar ese flujo.
