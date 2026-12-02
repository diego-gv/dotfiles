# Convenciones para scripts de automatización

Este documento contiene reglas de programación y nomenclatura. No describe qué
funcionalidades están implementadas ni el inventario de archivos. Para ello,
consultar la [arquitectura](OVERVIEW.md#arquitectura), el
[contrato funcional](INSTALLATION.md) y el [catálogo](COMPONENTS.md).
Solo se modifica cuando cambia una convención.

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

El `main` permite leer las fases del proceso. Separar detalles en funciones con
una responsabilidad concreta; no crear envoltorios que solo oculten una línea
sin aportar significado. Los puntos de entrada de pruebas pueden ser secuencias
lineales cuando eso resulte más claro.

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
sin salida. Cada perfil y componente muestra los títulos y la confirmación de
éxito en la rama del `case` que ejecuta la acción. Las funciones de ejecución
emiten diagnósticos y avisos ligados a un resultado concreto, como un respaldo
creado o los paquetes que faltan.
Si un perfil todavía no tiene pasos, su etiqueta lo indica y las fases de
instalación, configuración y cierre terminan sin cambios. Las demás acciones
del contrato que todavía no están implementadas devuelven `2` con un diagnóstico.
El contrato interno no añade opciones públicas al instalador.

El instalador valida el entorno común antes de ejecutar perfiles. El despacho
interno utiliza las acciones declaradas en el repositorio. Cada componente
valida las precondiciones de su acción, inspecciona el estado antes
de modificarlo y comprueba el resultado observable. Una acción `verify`
independiente permite consultar el estado sin modificarlo. Las acciones `install`
y `configure` verifican su resultado aunque el perfil no invoque `verify`.
La idempotencia se aplica a operaciones repetibles y las excepciones quedan
descritas en el contrato funcional. Evitar módulos sin consumidores y
abstracciones para necesidades hipotéticas.

Antes de cerrar cambios de scripts, aplicar las
[validaciones de desarrollo](DEVELOPMENT.md#comprobaciones-automáticas).
