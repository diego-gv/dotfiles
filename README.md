# dotfiles

Automatización del entorno personal para Ubuntu 26.04 amd64.
El perfil terminal instala Zsh y Starship sin configurarlos.
Los perfiles system, developer, desktop y agents todavía no tienen componentes.

## Instalación

Ejecutar con el usuario propietario del entorno. El instalador comprueba Git y
APT/dpkg, permite seleccionar perfiles y pide confirmar el plan antes de instalar.

### Desde un checkout

```bash
git clone https://github.com/diego-gv/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
bash install.sh
```

Sin interacción, indicar perfiles y confirmación explícitos:

```bash
bash install.sh --non-interactive --profile terminal --yes
```

## Validación

- `make lint`: análisis estático y sintaxis local.
- `make test`: instalación e idempotencia en Docker.
- `make shell`: diagnóstico manual en Docker.

## Documentación

- [Visión general](docs/OVERVIEW.md).
- [Componentes](docs/CURATED-SYSTEM-BASELINE.md).
- [Desarrollo](docs/DEVELOPMENT.md).

## Licencia

[MIT](LICENSE).
