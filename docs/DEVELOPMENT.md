# Desarrollo y validación

## Requisitos

- Bash y make.
- ShellCheck local para el análisis estático.
- Docker operativo y acceso a Ubuntu, APT y releases oficiales de Starship.

La imagen prepara Git, ca-certificates y curl como dependencias de pruebas;
no son instalaciones realizadas en el anfitrión ni un perfil del usuario.

## Comprobaciones

- `make lint`: ShellCheck y bash -n sobre los .sh, salvo .git.
- `make test`: instala terminal dos veces y comprueba su idempotencia.
- `make shell`: abre Bash en la imagen para diagnóstico manual.
- `make run`: abre el instalador sin argumentos con terminal interactiva.

Las pruebas usan una terminal virtual para mostrar los colores.

Los contenedores son efímeros y montan el checkout en /workspace en solo lectura.
El contexto de construcción se limita a .docker/. Los componentes verifican su
resultado. La segunda instalación compara el log de dpkg y el listado con fechas
de /usr/local/bin para detectar reinstalaciones o reescrituras de binarios.

## Revisión manual

El menú no tiene automatización de terminal. El bootstrap y la actualización
requieren una máquina o contenedor desechable y releases publicadas.
No se simulan servidores Git/HTTPS. Los casos de argumentos inválidos,
perfiles vacíos, conflictos y sudo no forman parte del entrypoint de Docker.

## Pendiente

Incus, QEMU y Virt Viewer requieren definir sus comandos y flujo de validación
para sistema y escritorio antes de utilizarlos.
