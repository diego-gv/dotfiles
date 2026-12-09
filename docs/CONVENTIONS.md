# Convenciones para scripts de automatización

## Simplicidad y responsabilidades

- Usa comandos del sistema y funciones existentes de `core/` cuando resuelvan
  el paso completo. Extrae una función o módulo si separa una responsabilidad
  concreta o elimina duplicación real.
- Comprueba cada precondición donde se usa. Aprovecha el resultado del comando
  y añade una verificación separada si detecta un fallo que se escaparía.
- Añade estado, bloqueos y recuperación cuando los requiera un caso actual.
  Antes de terminar, elimina comprobaciones, funciones y archivos prescindibles
  que puedas retirar conservando el comportamiento y los datos del usuario.

## Lenguaje y nombres

- Escribe scripts en Bash y ejecútalos con `bash`. Usa minúsculas y guiones en
  los nombres de archivo. El nombre del módulo debe delimitar su responsabilidad.
- Usa `snake_case` para funciones y prefijos cuando aclaren el propósito o eviten
  colisiones. Usa `local` para variables de función y mayúsculas para constantes
  y globales. Reserva `CORE_` para las globales compartidas y usa el nombre del
  ejecutable para distinguir las suyas cuando sea necesario.
- Escribe comentarios sobre decisiones y particularidades de Bash siguiendo la
  [política de idioma](DOCUMENTATION.md#idioma-y-excepciones).

## Estructura y lectura

Los ejecutables abren con `#!/usr/bin/env bash` y `set -Eeuo pipefail`,
incluyen un comentario breve sobre interfaz, dependencias y efectos
secundarios, y terminan con `main "$@"`. Una prueba puede ser una secuencia
lineal cuando resulte más clara.

En `main`, selecciona la acción y muestra los títulos, subtítulos y mensajes
generales de éxito alrededor de sus llamadas. Delega las operaciones en
funciones explícitas como `install`, `configure`, `verify` o `update`. Las
funciones emiten mensajes que dependen del resultado, como errores, respaldos
y selecciones. Pasa el modo, las rutas y otras entradas como argumentos.
Reserva las globales de estado para operaciones como la limpieza al salir.

Usa dos espacios de indentación, líneas en blanco entre funciones y fases, y
bloques `if` y `case` legibles. Separa asignaciones, comandos y retornos.

## Argumentos, rutas y errores

- Valida los argumentos públicos antes de modificar el equipo y sigue los
  [códigos de salida](INSTALLATION.md#códigos-de-salida).
- Calcula las rutas desde `BASH_SOURCE`. Entrecomilla argumentos y usa arrays
  para sus listas. Evita `eval` y cambios globales de directorio.
- Trata los fallos esperados con `if` o `case`. Justifica los fallos que se puedan
  ignorar. Envía diagnósticos breves a la salida de errores, sin datos sensibles.

## Módulos importables

Usa `source` para importar definiciones y ejecuta perfiles y componentes en
procesos separados. Los módulos importables solo definen funciones, constantes y
su estado. El ejecutable configura las opciones de Bash, los manejadores, la
limpieza y la autorización. Resuelve importaciones relativas con directivas
específicas de ShellCheck.

## Acciones y verificación

El instalador pasa al perfil la acción y el modo no interactivo (`true` o
`false`). El perfil devuelve su etiqueta con `info` y realiza el cierre con
`finish`. Los perfiles sin pasos lo indican en su etiqueta. En modo no
interactivo se omiten las preguntas y la apertura de sesión.

Guarda los perfiles en el primer nivel de `scripts/profiles/`. El prefijo
opcional de dos dígitos y un guion ordena la selección. El resto del nombre
sin `.sh` es el identificador público.

Cada componente declara `install`, `configure`, `verify`, `update` y
`uninstall` en el `case` de `main`. El perfil elige qué acciones invocar y
en qué orden. Una fase sin trabajo puede terminar con éxito y sin salida.
Las acciones aún sin implementar devuelven `2` con diagnóstico y pueden
compartir rama. `verify` consulta el estado sin modificarlo.

El instalador valida el entorno común. Cada componente verifica las
precondiciones y el resultado que le corresponden, directamente o con la
garantía del mecanismo compartido. Aplica la
[validación pertinente](DEVELOPMENT.md#comprobaciones-automáticas) al hacer cambios.
