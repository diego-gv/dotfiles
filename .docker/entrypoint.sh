#!/usr/bin/env bash
# Verify the base installer in an ephemeral Ubuntu 26.04 container.
# Requires the checkout mounted read-only at /root/.dotfiles.
# Refreshes APT indexes and installs missing base packages in the container.
# Copies the dpkg log to /tmp to check the second installation makes no changes.
# Invoked by Docker without arguments.
set -Eeuo pipefail

readonly REPO_DIR='/root/.dotfiles'

if (( $# != 0 )); then
  printf '%s\n' 'usage: entrypoint.sh' >&2
  exit 2
fi

bash "$REPO_DIR/install.sh" --non-interactive --profile base --yes
command -v curl >/dev/null
command -v wget >/dev/null
command -v git >/dev/null
curl --version >/dev/null
wget --version >/dev/null
git --version >/dev/null

# The second installation must not install or reinstall packages.
cp /var/log/dpkg.log /tmp/dpkg-before-base.log
bash "$REPO_DIR/install.sh" --non-interactive --profile base --yes

if ! cmp -s /tmp/dpkg-before-base.log /var/log/dpkg.log; then
  printf '%s\n' 'entrypoint: the second base installation changed the dpkg log' >&2
  exit 1
fi
