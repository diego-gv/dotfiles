# Mantenimiento de la documentación

Las guías técnicas ayudan a los agentes a localizar el código y a entender
decisiones, contratos, riesgos y procedimientos que requieren contexto. El
[índice de guías](OVERVIEW.md#documentación) identifica dónde mantener cada tema.

El [README](../README.md) es la presentación para personas que llegan por
primera vez. Explica qué problema resuelve el proyecto, qué ofrece hoy y cómo
probarlo, instalarlo y dar los primeros pasos. Puede resumir información de las
guías si ayuda a empezar. Usa ejemplos o recursos visuales cuando aclaren qué
esperar y enlaza las guías para los detalles.

Al revisarlo, conserva la voz del autor, el formato y los apartados que ayudan
a orientarse. Justifica qué gana el lector con cada incorporación o retirada
de contenido y con los cambios de presentación.

## Qué documentar

- Toma los scripts, la configuración y las pruebas como fuente del comportamiento
  actual. Enlaza al punto de entrada que lo define. Remite a `--help` para las
  opciones y a las plantillas para sus valores exactos.
- Mantén en [COMPONENTS.md](COMPONENTS.md) la vista de seguimiento de perfiles,
  herramientas y plugins. Actualiza la tabla del perfil cuando cambie qué se
  instala, cómo se obtiene, qué se ha validado o qué queda pendiente. Sigue la
  leyenda del catálogo y enlaza a los scripts y manifiestos para versiones,
  sumas de comprobación y detalles de ejecución.
- Conserva las garantías, límites, motivos de diseño y pasos manuales que el
  lector necesita para usar o cambiar el proyecto con seguridad.
- Mantén una fuente por tema y enlázala desde las demás. Distingue lo
  **actual**, lo **planificado** y lo que está **por decidir**.

## Cómo modificar o crear una guía

1. Actualiza la fuente responsable en el mismo cambio que altera su contrato.
   Revisa otros documentos si contienen afirmaciones afectadas o enlaces rotos.
2. Crea una guía solo si tiene una responsabilidad propia. Enlázala desde la
   visión general. Al mover o retirar texto, conserva las decisiones vigentes
   y comprueba quién enlaza a los apartados afectados.
3. Comprueba los enlaces y encabezados locales, y contrasta lo editado con el
   código o la configuración. Las comprobaciones de software corresponden a
   los cambios de comportamiento.

## Idioma y excepciones

Escribe en español la documentación, los comentarios y el texto de los
recursos visuales. Conserva la escritura original de comandos, rutas,
identificadores y nombres propios. Usa términos técnicos en inglés cuando
resulten más claros. La ayuda de la CLI puede estar en inglés y `LICENSE`
conserva su texto original.

Usa nombres de documentos en inglés y mayúsculas, con guiones si hace falta.
Mantén `README.md` y `AGENTS.md` en la raíz y los recursos visuales en
`docs/assets/`.
