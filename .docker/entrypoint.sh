#!/usr/bin/env bash
# Instala dos veces el perfil terminal en un contenedor efímero de Ubuntu.
# Requiere la copia de trabajo en /workspace; solo modifica el contenedor.
set -Eeuo pipefail

bash /workspace/install.sh --non-interactive --profile terminal --yes

# Registra los paquetes y binarios instalados tras la primera instalación correcta.
cp /var/log/dpkg.log /tmp/dpkg-before-repeat.log
ls -l --full-time /usr/local/bin > /tmp/binaries-before-repeat

bash /workspace/install.sh --non-interactive --profile terminal --yes

# La segunda ejecución no debe reinstalar paquetes ni reescribir binarios.
cmp /tmp/dpkg-before-repeat.log /var/log/dpkg.log
ls -l --full-time /usr/local/bin > /tmp/binaries-after-repeat
cmp /tmp/binaries-before-repeat /tmp/binaries-after-repeat

printf '%s\n' 'PASS: terminal installation and idempotence.'
