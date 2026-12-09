#!/usr/bin/env bash
# Instala dos veces los perfiles terminal y system en un contenedor efímero de Ubuntu.
# Requiere la copia de trabajo en /workspace; solo modifica el contenedor.
# Alcance y evolución: docs/DEVELOPMENT.md#evolución-del-entrypoint.
# Mantener este flujo común al añadir perfiles; las comprobaciones específicas son manuales.
set -Eeuo pipefail

# 1. Primera instalación de los perfiles incluidos en la prueba.
bash /workspace/install.sh --non-interactive --profile terminal --profile system --yes

# 2. Guardar el estado de referencia de paquetes y binarios.
cp /var/log/dpkg.log /tmp/dpkg-before-repeat.log
ls -l --full-time /usr/local/bin > /tmp/binaries-before-repeat

# 3. Repetir exactamente la misma selección de perfiles.
bash /workspace/install.sh --non-interactive --profile terminal --profile system --yes

# 4. Comprobar idempotencia: sin nuevas operaciones de dpkg ni cambios en /usr/local/bin.
cmp /tmp/dpkg-before-repeat.log /var/log/dpkg.log
ls -l --full-time /usr/local/bin > /tmp/binaries-after-repeat
cmp /tmp/binaries-before-repeat /tmp/binaries-after-repeat

printf '%s\n' 'PASS: terminal and system installation and idempotence.'
