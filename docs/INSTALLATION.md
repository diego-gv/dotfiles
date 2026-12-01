# Instalación y actualización

Fuente del contrato funcional de los puntos de entrada. Consultar el
[alcance soportado](OVERVIEW.md#alcance) y el
[catálogo de perfiles](COMPONENTS.md) antes de instalar.

## Descarga inicial

Los comandos de arranque y la disponibilidad de esta vía se mantienen en el
[README](../README.md#opción-1-instalación-rápida-en-una-línea). La descarga corresponde al
archivo `bootstrap.sh` de una versión publicada estable; el procedimiento de publicación
está en [Desarrollo](DEVELOPMENT.md#publicación).

- Se confía en HTTPS y en el origen oficial; no hay verificación SHA-256 previa
  ni autoverificación del script.
- La ejecución puede comenzar antes de completar la descarga. Para exigir su
  éxito completo, descargar a un archivo temporal y ejecutarlo después con `&&`.
- Se necesita Bash, APT/dpkg, sudo y uno de los descargadores con certificados
  HTTPS válidos. No es necesario instalar ambos.

## Preparación del clon

Ejecutar el bootstrap con el usuario propietario del entorno, sin `sudo`.

1. Comprueba plataforma y destino; rechaza la ejecución como administrador y cualquier destino existente,
   incluidos archivos, carpetas y enlaces colgantes.
2. Autoriza sudo y prepara Git y `ca-certificates` desde APT si faltan.
3. Clona la versión publicada fijada en `BOOTSTRAP_RELEASE`, conserva el origen oficial y
   crea `main` en ese commit.
4. Abre el instalador interactivo desde el clon.

El destino predeterminado es `~/.dotfiles`. Su directorio padre debe existir.
Si el clon falla, se conserva el destino parcial para inspección manual; una
segunda ejecución no lo reutiliza ni sobrescribe.

| Opción del bootstrap | Efecto |
| --- | --- |
| `--repo-dir RUTA` | Cambia el destino del clon. |
| `--help` | Muestra la ayuda. |

Los perfiles y las opciones de automatización pertenecen al instalador.

## Instalación desde la copia de trabajo

El [inicio rápido del README](../README.md#opción-2-clonar-y-ejecutar-manualmente) muestra cómo obtener la
copia de trabajo y ejecutar el instalador. Esta sección define sus requisitos y opciones.

El instalador comprueba la plataforma y la disponibilidad de Git y APT/dpkg.
Estas precondiciones son obligatorias, no un perfil seleccionable.

La instalación muestra un logotipo ASCII inspirado en el del README.
Usa color solo en terminal; definir `NO_COLOR` lo desactiva.
Los títulos usan azul y negrita; los subtítulos, negrita; la información, cian;
los éxitos, verde; los avisos, amarillo; y los errores, rojo y negrita.
La sangría organiza los mensajes y los símbolos distinguen información (`›`),
éxito (`✓`), aviso (`!`) y error (`✗`), también sin color.
Avisos y errores se emiten por la salida de errores; los demás mensajes, por la salida estándar.
La salida de los comandos se muestra con intensidad tenue, incluidos sus diagnósticos.
El color no modifica el resultado de los comandos ni oculta su salida.
Los separadores distinguen las secciones de perfiles (selección y plan),
instalación y configuración. Cada perfil agrupa sus componentes con un contador `[actual/total]`,
calculado desde su lista de componentes y reiniciado en cada perfil.
Los errores conservan el nombre del script como contexto. La sección de
configuración avisa de que aún no hay nada que configurar; sus acciones siguen
pendientes. Los perfiles sin componentes también usan el formato de aviso en el plan.

Sin selección explícita, dibuja las casillas debajo del logotipo en la misma terminal,
sin cambiar de pantalla ni borrar la salida anterior. No hay preselecciones ni
paquetes adicionales para el menú. Aparecen los perfiles del
[catálogo](COMPONENTS.md#perfiles), incluidos los que aún no tienen componentes.

- Flechas arriba/abajo: mover el indicador entre opciones.
- Espacio: marcar o desmarcar.
- Intro: continuar al plan y su confirmación.
- Escape, `q` o fin de entrada: cancelar.

Requiere una terminal compatible con ANSI, con espacio para mostrar las opciones
sin que se partan las líneas. `TERM` vacío o `dumb` devuelve `4`; se puede evitar
el selector mediante los argumentos de selección explícita.

### Argumentos del instalador

| Opción | Efecto |
| --- | --- |
| `--profile NOMBRE` | Selecciona un perfil sin menú. Se puede repetir para combinar perfiles; los duplicados se ejecutan una sola vez. |
| `--all` | Selecciona todos los perfiles disponibles, incluidos los vacíos. |
| `--non-interactive` | No pregunta; exige selección explícita y `--yes`. |
| `--yes` | Acepta el plan. |
| `--update` | Actualiza el clon sin instalar componentes. No admite otras opciones. |
| `--help` / `--version` | Muestra ayuda o versión sin requisitos adicionales. |

Un perfil desconocido falla con `2` antes de instalar, incluso si se indicó
antes otro válido. El antiguo nombre `base` ya no se admite.

Ejemplo sin menú ni preguntas:

```bash
bash install.sh --non-interactive --all --yes
```

El plan distingue los perfiles con acciones de los que no tienen componentes.
Estos últimos se omiten con un mensaje; seleccionarlos no instala nada.
Cancelar devuelve `3`; aceptar el menú sin seleccionar devuelve `2`.
La salida muestra el progreso en consola y no crea registros persistentes propios.

### Privilegios

- El bootstrap autoriza sudo antes de preparar Git.
- El instalador lo autoriza al ejecutar un perfil con instalaciones implementadas,
  después de confirmar el plan. Seleccionar solo perfiles vacíos no solicita sudo.
- En modo no interactivo se requiere autorización previa o ejecución como administrador.
  El bootstrap, a diferencia del instalador, siempre rechaza la ejecución como administrador.
- Los comandos privilegiados usan `sudo -n`; nunca preguntan desde un componente.
- Se renueva la autorización cada 30 segundos y se detiene esa tarea al terminar.
  El bootstrap detiene su renovación antes de abrir el instalador; este mantiene
  como máximo una tarea activa, aunque ejecute varios perfiles.
  La política local puede impedir reutilizarla: no se garantiza una sola pregunta
  con cualquier configuración de sudo.

## Registro de recursos

[core/resources.sh](../core/resources.sh) proporciona un mecanismo interno para
gestionar enlaces con respaldos. Está implementado, pero todavía no se integra
en la instalación de componentes ni modifica el entorno por sí solo.

Requiere `flock`, `getent` y utilidades básicas. Comprueba que se ejecuta con el
propietario de `HOME`, sin `sudo`. El registro se guarda en
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/v1`, con permisos `700` y bloqueo
exclusivo durante el proceso consumidor.

Cada recurso contiene `metadata` y, si había algo en el destino, `original`.
El respaldo conserva el archivo o enlace anterior mediante un movimiento;
si era un enlace, no se copia el contenido al que apuntaba.

`metadata` contiene exactamente cuatro pares `clave=valor`, uno por línea:

```text
source=/ruta/del/clon/configuracion
destination=/home/usuario/.config/aplicacion.conf
previous=absent
complete=false
```

`previous` guarda `absent` o el dispositivo e inodo del destino anterior;
`complete` admite `true` o `false`. Los valores son literales, sin expansión de
variables ni ejecución de contenido. Se conservan espacios, barras y signos `=`;
se rechazan saltos de línea, claves desconocidas, duplicadas o ausentes.
Las actualizaciones usan un archivo temporal y renombrado.

Un enlace correcto preexistente se conserva sin atribuirse su creación.
Los directorios como destino, el propio archivo fuente, los registros inválidos
y los enlaces gestionados modificados bloquean con `5`, sin sobrescribirlos.
Una interrupción después del respaldo permite reanudar el enlace pendiente si
el estado conservado sigue siendo válido. No hay restauración automática ni
registro de directorios contenedores para su eliminación.

## Actualización

```bash
bash ~/.dotfiles/install.sh --update
```

Opera sobre el clon que contiene al script, sin sudo. Requiere:

- Raíz de un repositorio Git, rama `main` y ninguna operación Git inconclusa.
- `origin` igual a `https://github.com/diego-gv/dotfiles.git` o
  `git@github.com:diego-gv/dotfiles.git`.
- curl o wget para consultar la redirección HTTPS de GitHub `releases/latest`.

No necesita seguir `origin/main`: avanza solo hasta versiones publicadas estables con etiquetas
`vMAJOR.MINOR.PATCH`, sin versiones preliminares ni commits posteriores sin publicar.
Obtiene la etiqueta explícitamente desde el remoto. Las etiquetas publicadas no se reescriben.

- Lista y conserva los cambios locales.
- Solo admite avance rápido. Las versiones publicadas sucesivas deben mantener ascendencia.
- Bloquea con `5` ante divergencia o archivos que se sobrescribirían, incluidos
  los ignorados. Los diagnósticos identifican archivos o commits afectados.
- No hace `stash`, `rebase`, fusiones con commit, `reset`, descartes ni solicitudes
  de integración automáticas.
- Muestra los archivos cambiados y recomienda revisar los scripts antes de
  volver a instalar. Nunca ejecuta componentes durante la actualización.

Conservar cambios locales puede producir una configuración distinta de la versión publicada;
un avance rápido no garantiza su compatibilidad funcional.

## Códigos de salida

| Código | Significado |
| ---: | --- |
| `0` | Operación correcta, incluido un estado ya conforme. |
| `1` | Error operativo, de red o fallo no clasificado. |
| `2` | Argumentos o selección inválidos. |
| `3` | Cancelación del usuario. |
| `4` | Precondición incumplida, dependencia ausente o versión publicada con formato no admitido. |
| `5` | Bloqueo de seguridad, destino existente, divergencia o conflicto. |

El instalador conserva el código del componente e identifica cuál falló.

## Interfaz planificada

Estas opciones aún no están implementadas:

- Componentes pendientes de los perfiles y selección de herramientas fuera de perfiles.
- `--repo-dir RUTA` en el instalador, además del soporte actual en el bootstrap.
- Desinstalación interactiva mediante `--uninstall`.
- Desinstalación automatizada con selección explícita:

```text
install.sh --uninstall --profile NOMBRE --non-interactive --yes
install.sh --uninstall --all --non-interactive --yes
```

Se aplicará la [política de recursos gestionados](OVERVIEW.md#recursos-gestionados).
