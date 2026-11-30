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

El desarrollo requiere `make`. Para probar el instalador en Docker, con el
checkout montado en solo lectura, ejecuta:

```bash
make test
```

Para ejecutar de forma independiente el análisis estático y sintáctico local,
con ShellCheck instalado:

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

Para preparar el entorno de desarrollo y conocer las dependencias y límites de
estas pruebas, consulta [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md). Los perfiles
y componentes previstos están en [docs/CURATED-SYSTEM-BASELINE.md](docs/CURATED-SYSTEM-BASELINE.md).
