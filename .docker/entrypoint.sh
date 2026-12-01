#!/usr/bin/env bash
# Install terminal twice in an ephemeral Ubuntu container.
# Requires the checkout at /workspace; changes only the container.
set -Eeuo pipefail

bash /workspace/install.sh --non-interactive --profile terminal --yes

# Record packages and installed binaries after the first successful installation.
cp /var/log/dpkg.log /tmp/dpkg-before-repeat.log
ls -l --full-time /usr/local/bin > /tmp/binaries-before-repeat

bash /workspace/install.sh --non-interactive --profile terminal --yes

# A second run must not reinstall packages or rewrite binaries.
cmp /tmp/dpkg-before-repeat.log /var/log/dpkg.log
ls -l --full-time /usr/local/bin > /tmp/binaries-after-repeat
cmp /tmp/binaries-before-repeat /tmp/binaries-after-repeat

printf '%s\n' 'PASS: terminal installation and idempotence.'
