# dotfiles

Automatización de los dotfiles para Ubuntu 26.04 amd64. El único punto de
entrada implementado es `install.sh`.

## Perfil base

El perfil `base` actualiza los índices de APT e instala únicamente `curl`, `wget` y
`git` cuando falten. No configura estas herramientas ni modifica archivos de
usuario.

Ejecutar la instalación:

```bash
bash install.sh --non-interactive --profile base --yes
```

Requiere Ubuntu 26.04 amd64 y privilegios de administrador para actualizar los
índices de APT e instalar paquetes. Se ejecuta como root o mediante `sudo -n`:
si sudo necesita contraseña, muestra su diagnóstico y termina sin preguntar.
Actualmente el instalador devuelve código `1` ante ese fallo.
El menú, otros perfiles,
desinstalación y actualización del clon están planificados.

Un perfil no soportado devuelve código `2` antes de instalar. Actualmente solo
se admite `base`; repetirlo no duplica su ejecución.

## Validación

La definición de la imagen y su `entrypoint` están en `.docker/`. `make`
ejecuta `docker build` y Docker reutiliza las capas sin cambios; el contexto se
limita a `.docker/`. Después monta el checkout actual en solo lectura en
`/root/.dotfiles` dentro de un contenedor efímero. El `entrypoint` invoca
exclusivamente `install.sh` dos veces y comprueba que `curl`, `wget` y `git` quedan
disponibles:

```bash
make validate
```

Para ejecutar únicamente el análisis estático y sintáctico:

```bash
make lint
```

Para abrir una terminal manual en el mismo entorno Docker:

```bash
make shell
```

Dentro del contenedor, ejecutar:

```bash
bash /root/.dotfiles/install.sh --non-interactive --profile base --yes
```
