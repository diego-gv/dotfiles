<p align="center">
  <img src="docs/assets/logo.svg" alt="dotfiles" width="420"/>
</p>

<p align="center">
  <strong>Un equipo nuevo. Un entorno familiar.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Ubuntu-26.04%20amd64-E95420?logo=ubuntu&amp;logoColor=white" alt="Ubuntu 26.04 amd64"/>
  <img src="https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&amp;logoColor=white" alt="Bash"/>
  <img src="https://img.shields.io/badge/Pruebas-Docker-2496ED?logo=docker&amp;logoColor=white" alt="Pruebas en Docker"/>
  <img src="https://img.shields.io/badge/Estado-Desarrollo%20continuo-f59e0b" alt="Desarrollo continuo"/>
  <img src="https://img.shields.io/badge/Licencia-MIT-334155" alt="Licencia MIT"/>
</p>

Este repositorio reúne los scripts con los que preparo mis equipos Ubuntu.
Aquí dejo por escrito qué herramientas uso y cómo las instalo, para no tener
que reconstruir el entorno de memoria cada vez que cambio de máquina.

La instalación se organiza por perfiles. El menú describe para qué sirve cada
uno y el instalador avisa dónde guarda los respaldos antes de empezar.
El clon puede actualizarse entre versiones publicadas, conservando los cambios locales
compatibles.

El proyecto está en continuo desarrollo.

> [!CAUTION]
> **NO ejecutes estos scripts si no entiendes exactamente qué hacen.
> ¡En serio, NO lo hagas!**
>
> - Están hechos para mi entorno personal y **modifican tu sistema**, instalando
>   software con privilegios de administrador cuando hace falta. Un error puede
>   dejar la instalación incompleta.
> - **Lee el código antes de ejecutarlo:** revisa el [bootstrap](bootstrap.sh),
>   el [instalador](install.sh) y el [catálogo de software](docs/COMPONENTS.md).
> - **NO guardes credenciales, claves ni secretos en este repositorio.**

## 🧩 Compatibilidad

- 🐧 **Ubuntu 26.04 amd64** (x64/x86_64).
- Otras distribuciones y arquitecturas todavía no están soportadas.
- 🐳 Docker se utiliza para las pruebas; no es necesario para instalar los archivos de configuración.

Consulta los [requisitos de instalación](docs/INSTALLATION.md) antes de empezar.

## ✨ Dotfiles: qué son y por qué usarlos

Los **archivos de configuración ocultos** (o _dotfiles_) definen cómo se comportan
tus herramientas: la shell, el editor o Git, entre otras.
El punto inicial de su nombre suele ocultarlos en Linux, como `.zshrc` o `.gitconfig`.

Mantenerlos en Git permite conservar tus ajustes, consultar su historial y
reproducir tu entorno al cambiar de equipo o reinstalar el sistema.

## 🚀 Instalación

El proceso consiste en:

- Comprobar que el equipo utiliza Ubuntu 26.04 amd64.
- Preparar los requisitos si faltan y clonar una versión publicada en
  `~/.dotfiles`, mediante el bootstrap de la instalación rápida.
- Elegir los perfiles desde el menú de la terminal y confirmar la instalación.
- Instalar y verificar los componentes seleccionados.

Ejecuta los comandos con tu usuario. Se solicitarán privilegios cuando hagan
falta. La opción manual requiere Git. [Guía de instalación](docs/INSTALLATION.md)

**¿Qué perfil elijo?** Empieza con `terminal` si quieres recuperar mi
entorno de consola (Zsh, Starship y herramientas de terminal). Añade `fonts`
para las fuentes del editor y los iconos del prompt, o `system` si quieres
configurar instantáneas con Timeshift. Los perfiles `developer`, `desktop`
y `agents` todavía no tienen pasos de instalación.
[Perfiles y componentes](docs/COMPONENTS.md#software-por-perfil)

### Opción 1: instalación rápida (one-liner)

Con **wget**:

```bash
bash <(wget -qO- https://github.com/diego-gv/dotfiles/releases/download/v0.1.0/bootstrap.sh)
```

Con **curl**:

```bash
bash <(curl -fsSL https://github.com/diego-gv/dotfiles/releases/download/v0.1.0/bootstrap.sh)
```

### Opción 2: clonar y ejecutar manualmente

```bash
git clone https://github.com/diego-gv/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
bash install.sh
```

### 🖥️ Ejemplo de instalación

Ejemplo abreviado desde el bootstrap en Ubuntu 26.04, con los perfiles `system`
y `terminal`.
La salida real depende del equipo y del idioma de cada herramienta.

![Vista previa de la instalación, desde el bootstrap hasta la apertura de Zsh](docs/assets/install-preview.svg)

## 🛠️ Configuración local

El instalador aplica la configuración de los componentes seleccionados. Consulta
el [catálogo](docs/COMPONENTS.md#software-por-perfil) para las herramientas y sus métodos,
y la [guía de configuración](docs/INSTALLATION.md#configuración-y-entrada-en-zsh)
para el despliegue y la entrada en el nuevo entorno.
Puedes añadir ajustes personales en `~/.zshrc.local`.
Si instalaste el perfil `fonts`, elige **MesloLGS Nerd Font Mono** en las
preferencias de tu terminal para ver los iconos de Starship.

Las credenciales y los secretos deben permanecer fuera del repositorio.

## ⚡ Comandos útiles

Desde el clon, puedes consultar la ayuda o actualizar el repositorio:

```bash
bash install.sh --help
bash install.sh --update
```

La actualización del clon avanza entre versiones publicadas estables y conserva
los cambios locales compatibles. Si la nueva versión requiere instalar paquetes
o volver a aplicar la configuración, ejecuta el perfil correspondiente.
[Condiciones de actualización](docs/INSTALLATION.md#actualización)

## 🧪 Pruebas y validación

- `make run`: abre el instalador interactivo en Docker para revisar el flujo.
- `make test`: instala `terminal` y `system` en Docker y los repite para
  comprobar que no se reinstalan paquetes ni se reescriben binarios en
  `/usr/local/bin`.
- `make lint`: ejecuta ShellCheck y la comprobación de sintaxis de Bash localmente.

`make run` y `make test` utilizan contenedores efímeros; las instalaciones se
realizan dentro del contenedor. Consulta los requisitos y límites de estas
comprobaciones en la [guía de desarrollo](docs/DEVELOPMENT.md).

## 📘 Documentación

- [Visión general](docs/OVERVIEW.md): alcance, arquitectura y organización.
- [Instalación](docs/INSTALLATION.md): requisitos, argumentos y actualización.
- [Componentes](docs/COMPONENTS.md): perfiles, herramientas y estado de implementación.
- [Desarrollo](docs/DEVELOPMENT.md): pruebas y publicación de versiones.
- [Convenciones](docs/CONVENTIONS.md): nombres y estilo de programación.
- [Documentación](docs/DOCUMENTATION.md): responsabilidades y mantenimiento documental.

## ⚖️ Licencia

Código disponible bajo la [licencia MIT](LICENSE).
