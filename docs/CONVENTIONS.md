# Convenciones para scripts de automatización

Este documento contiene reglas de programación y nomenclatura. No describe qué
funcionalidades están implementadas ni el inventario de archivos. Para ello,
consultar la [arquitectura](OVERVIEW.md#arquitectura), el
[contrato funcional](INSTALLATION.md) y el [catálogo](COMPONENTS.md).
Solo se modifica cuando cambia una convención.

## Simplicidad y responsabilidades

- Escribir el flujo directo con los comandos del sistema y las funciones de
  `core/` que ya resuelvan la operación. Los perfiles ordenan los pasos y cada
  componente reúne los detalles de su herramienta.
- Mantener en `core/` los mecanismos que comparten varios consumidores, como
  APT, privilegios y gestión de archivos. Extraer código cuando separe una
  responsabilidad concreta o elimine una duplicación real.
- Apoyarse en el resultado del comando que realiza la operación. Añadir una
  comprobación separada solo si detecta un fallo concreto que el comando o el
  mecanismo compartido dejarían pasar. Comprobar cada precondición en el
  punto donde se usa.
- Añadir archivos de estado, bloqueos o recuperación propia solo si el
  contrato actual los necesita. Antes de cerrar un cambio, revisar qué
  comprobaciones, funciones y archivos pueden quitarse conservando el
  comportamiento pedido y la protección de los datos existentes.

## Lenguaje y nombres

- Escribir los comentarios y la documentación en español, aplicando las
  [excepciones de idioma](DOCUMENTATION.md#idioma-y-excepciones).
- Escribir scripts en Bash y ejecutarlos explícitamente con `bash`.
- Usar nombres de archivos descriptivos en minúsculas, separados por guiones.
- Nombrar funciones por su acción y responsabilidad, con `snake_case`.
  No añadir prefijos de módulo por defecto; usar contexto cuando evite ambigüedades
  o colisiones con otras funciones o comandos del sistema.
- Usar mayúsculas para constantes y variables globales. Prefijar las del código
  compartido con `CORE_` y las específicas con el nombre del ejecutable cuando
  puedan confundirse con otras. Usar `local` dentro de funciones.
- Evitar archivos genéricos como `utils.sh` o `helpers.sh`: el nombre del módulo
  debe delimitar su responsabilidad.

## Estructura y lectura

Los ejecutables comienzan con `#!/usr/bin/env bash` y `set -Eeuo pipefail`.
Incluyen un encabezado breve con propósito, dependencias, efectos secundarios e
interfaz. Terminan con `main "$@"`.

Mantener en `main` la selección de la acción y los mensajes generales de la
interfaz. Delegar las operaciones en funciones con nombres explícitos, como
`install`, `configure`, `verify` o `update`. Una llamada directa a `core/`
basta cuando resuelve el paso completo. Pasar como argumentos el modo, las
rutas y las demás entradas que necesitan las funciones. Reservar las variables
de estado compartido para operaciones que las necesiten, como la limpieza al
salir. Los puntos de entrada de pruebas pueden ser secuencias lineales cuando
eso resulte más claro.

Usar dos espacios de indentación, líneas en blanco entre funciones y entre
fases distintas, y bloques `if` y `case` legibles. No acumular asignaciones,
comandos y retornos en una línea. Separar declaraciones locales cuando ayude a
entender su propósito. Los comentarios explican decisiones o particularidades
de Bash; no repiten sintaxis evidente.

## Argumentos, rutas y errores

- Validar los argumentos de los puntos de entrada públicos antes de modificar
  el sistema. Usar los [códigos de salida](INSTALLATION.md#códigos-de-salida)
  del proyecto.
- Calcular rutas desde `BASH_SOURCE`, no desde el directorio de trabajo.
- Pasar argumentos entre comillas y usar arrays para listas de argumentos.
  No construir comandos para `eval`.
- Representar fallos esperados con `if` o `case`, sin depender del manejador de errores.
  No silenciar fallos salvo que se explique por qué son inocuos.
- Emitir diagnósticos breves por la salida de errores, sin secretos ni argumentos sensibles.
- Evitar cambios globales de directorio; usar una subshell o restaurarlo.

## Módulos importables

Los módulos importables definen funciones, constantes y el estado que necesitan.
No llaman a `main`, autorizan privilegios, cambian opciones de shell ni registran
manejadores de señales y errores al cargarse. El ejecutable configura explícitamente su entorno y limpieza.

Usar `source` para importar definiciones; ejecutar perfiles y componentes como procesos
separados. Añadir las directivas de ShellCheck necesarias para resolver importaciones
relativas, sin desactivar advertencias de forma general.

## Acciones y verificación

El instalador llama al script del perfil con la acción como primer argumento y
el modo no interactivo como segundo (`true` o `false`). El perfil devuelve con
`info` una etiqueta que describe su propósito y con `finish` aplica el cierre
que corresponda. En modo no interactivo no debe solicitar entrada ni abrir una
sesión interactiva.

El perfil llama a cada componente con la acción como primer argumento.
Las acciones comunes son `install`, `configure`, `verify`, `update` y `uninstall`.
Cada componente declara las cinco en su `case` de entrada. Las acciones aún sin
implementar pueden compartir una rama.
El perfil decide el orden de los componentes. Si `install` o `configure` no
requieren trabajo en un componente, esa acción puede terminar correctamente
sin salida. Cada rama de `main` muestra los títulos, subtítulos y confirmaciones
generales de éxito alrededor de las llamadas que ejecutan la acción. Las
funciones emiten los mensajes que dependen de lo que sucede durante la
ejecución, como errores, respaldos creados o resultados de una selección.
Si un perfil todavía no tiene pasos, su etiqueta lo indica y las fases de
instalación, configuración y cierre terminan sin cambios. Las demás acciones
del contrato que todavía no están implementadas devuelven `2` con un diagnóstico.
El contrato interno no añade opciones públicas al instalador.

El instalador valida el entorno común antes de ejecutar perfiles. El despacho
interno utiliza las acciones declaradas en el repositorio. Cada componente
valida las precondiciones de su acción y verifica los cambios que realiza.
Si el comando o el mecanismo compartido ya ofrece esa garantía, su resultado
basta. Una acción `verify` independiente permite consultar el estado sin
modificarlo.
La idempotencia se aplica a operaciones repetibles y las excepciones quedan
descritas en el contrato funcional. Evitar módulos sin consumidores y
abstracciones para necesidades hipotéticas.

Antes de cerrar cambios de scripts, aplicar las
[validaciones de desarrollo](DEVELOPMENT.md#comprobaciones-automáticas).
