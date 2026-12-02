# Gobernanza de la documentación

Esta política define dónde mantener la información y cuándo actualizarla.
Se aplica a la documentación de la raíz y de `docs/`.

## Una fuente por responsabilidad

| Documento | Contenido que mantiene | Cuándo cambia |
| --- | --- | --- |
| [README.md](../README.md) | Presentación, identidad visual, instalación básica y acceso a las guías. | Cambia la presentación, el arranque básico o la navegación. |
| [OVERVIEW.md](OVERVIEW.md) | Alcance, arquitectura, organización y políticas generales del producto. | Cambia alguno de esos acuerdos. |
| [INSTALLATION.md](INSTALLATION.md) | Contrato funcional de instalación, CLI y actualización. | Cambia el comportamiento público de esos flujos. |
| [COMPONENTS.md](COMPONENTS.md) | Todo el software instalado, sus condiciones, perfiles y componentes planificados. | Cambia cualquier instalación, incluso una dependencia fuera de perfiles. |
| [DEVELOPMENT.md](DEVELOPMENT.md) | Entorno de desarrollo, comandos de validación, cobertura y publicación. | Cambian los procesos, sus requisitos o sus límites. |
| [CONVENTIONS.md](CONVENTIONS.md) | Nombres, estilo y reglas de programación. | Cambia una convención de programación. |
| [AGENTS.md](../AGENTS.md) | Protocolo de trabajo y lectura para agentes. | Cambia el protocolo, no una funcionalidad. |
| [DOCUMENTATION.md](DOCUMENTATION.md) | Responsabilidades y mantenimiento documental. | Cambia la política documental. |

La implementación, las pruebas y la configuración versionada son la evidencia
del comportamiento efectivo. Los documentos explican sus contratos y decisiones,
sin presentar intenciones como funcionalidades existentes.

## Nombres y presentación

- Conservar los nombres de archivo documentales como identificadores técnicos
  en inglés y mayúsculas, con extensión `.md`.
- Preferir nombres cortos que describan la responsabilidad; usar guiones si
  necesitan varias palabras. Mantener `README.md` y `AGENTS.md` en la raíz.
- Escribir en español los títulos, explicaciones, comentarios y textos de los
  recursos visuales, con las [excepciones de idioma](#idioma-y-excepciones).
- En la tabla de responsabilidades, usar el nombre exacto del archivo como enlace.
- Guardar los recursos visuales de las guías en `docs/assets/`.

## Idioma y excepciones

El español es el idioma de la documentación y los comentarios. Se permite inglés
en los siguientes casos:

- Términos consolidados en ingeniería informática, como shell, prompt, software
  o bootstrap, cuando resulten más claros o concisos que su traducción. No forzar
  traducciones ni sustituir expresiones españolas que ya sean claras.
- Nombres de funciones y variables: al citarlos, conservar su escritura exacta
  tal como aparecen en el código.
  Si el significado no es evidente, la traducción resulta ambigua o el nombre
  requiere inglés avanzado, mantener el identificador y explicar su significado
  en español.
- Textos de uso y ayuda (`usage` o `help`), que pueden escribirse en inglés.
- Rutas, comandos, nombres propios y directivas técnicas, que conservan su
  sintaxis original.
- El archivo `LICENSE`, que conserva el texto legal original de la licencia MIT
  en inglés.

## Enlaces en lugar de copias

Mantener cada descripción en su fuente responsable. Los demás documentos enlazan
al apartado correspondiente, sin copiar inventarios ni tablas de argumentos.

- **README:** presentación y comandos mínimos para empezar.
- **Guía de instalación:** contrato detallado, variantes de CLI y límites.
- **Guía de desarrollo:** comandos y procedimientos de desarrollo.

La guía de instalación enlaza el inicio rápido del README, sin duplicarlo.

Una referencia puede necesitar un título descriptivo; no necesita resumir toda
la funcionalidad. Preferir enlaces relativos a documentos y secciones estables.
No copiar inventarios de código: enlazar al directorio o archivo cuando sea
suficiente para encontrar el detalle vigente.

## Inventario de software

Todo programa o paquete que el proyecto instale explícitamente debe figurar en
[COMPONENTS.md](COMPONENTS.md), incluidos el arranque, el menú y las dependencias
técnicas sin perfil. Indicar nombre del paquete, origen, responsable y condición.

Las tablas del catálogo son la fuente documental de las herramientas de cada
perfil, sus métodos y su estado. La tabla de perfiles describe únicamente sus
responsabilidades. Los plugins y extensiones figuran en una tabla propia que
indica el componente al que pertenecen. Los demás apartados y guías enlazan
las tablas sin repetir el inventario; el texto adicional se reserva para
contratos, condiciones y decisiones que no estén ya recogidos en ellas.

- No retirar una entrada por mover su instalación a otro script o fuera de un perfil.
- Diferenciar instalado, requerido previamente y planificado.
- Explicar las dependencias resueltas por el gestor de paquetes y los límites
  del registro real por equipo, sin presentar una lista parcial como completa.
- Actualizar el inventario junto con cualquier cambio que añada, quite o cambie
  software instalado por el proyecto.

## Actualización por impacto

Actualizar la fuente responsable dentro del mismo cambio que altera su contrato.
Revisar los enlaces y los consumidores afectados, pero modificar otros documentos
solo si contienen información que deja de ser correcta o enlaces que se rompen.
No existe la obligación de tocar README, AGENTS, OVERVIEW o las convenciones en
cada cambio funcional.

Ejemplos:

- Añadir una herramienta a un perfil actualiza el catálogo. Las convenciones no
  cambian por ello. La guía de desarrollo solo cambia si cambia el procedimiento
  de pruebas o su cobertura declarada.
- Añadir una opción pública actualiza la guía de instalación. El catálogo no
  necesita repetirla.
- Cambiar una regla de nombres actualiza las convenciones, no la descripción
  funcional de la instalación.

Leer la documentación aplicable antes de actuar, siguiendo el protocolo de
[AGENTS.md](../AGENTS.md). Corregir discrepancias verificables dentro del alcance;
si requieren una decisión no autorizada, informar y solicitar dirección.

## Estado y documentos nuevos

Distinguir **Actual** (implementado), **Planificado** (acordado pero pendiente)
y **Por decidir** (alternativa abierta). Un documento puede agrupar el contenido
por estado sin repetir la etiqueta en cada frase.

Crear otro documento solo cuando tenga una responsabilidad propia. Definir su
alcance, enlazarlo desde [OVERVIEW.md](OVERVIEW.md) y añadir su responsabilidad a la
tabla anterior. Mover la información y sustituir las copias por enlaces; no
mantener dos versiones del mismo contrato. Antes de retirar una sección o
archivo, revisar sus referencias y conservar las decisiones todavía vigentes.

## Verificación

En cambios documentales, comprobar enlaces, destinos de secciones y coherencia
con el código o configuración afectados. Revisar que no se han perdido decisiones
al mover contenido. No ejecutar instalaciones por reorganizar texto: las pruebas
de software corresponden cuando cambia su comportamiento. Indicar qué se revisó
y qué comprobaciones no se ejecutaron.
