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

- Validar argumentos antes de modificar el sistema. Aceptar solo las acciones
  documentadas y usar los [códigos de salida](INSTALLATION.md#códigos-de-salida)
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

Usar `source` para importar definiciones; ejecutar otros componentes como procesos
separados. Añadir las directivas de ShellCheck necesarias para resolver importaciones
relativas, sin desactivar advertencias de forma general.

## Acciones y verificación

Implementar solo las acciones que tengan trabajo real. No añadir acciones vacías,
módulos sin consumidores ni abstracciones para necesidades hipotéticas.
Validar precondiciones, inspeccionar el estado antes de modificarlo y comprobar
el resultado observable. La idempotencia se aplica a operaciones repetibles;
las excepciones deben quedar descritas en su contrato funcional.

Antes de cerrar cambios de scripts, aplicar las
[validaciones de desarrollo](DEVELOPMENT.md#comprobaciones-automáticas).
