![dotfiles](docs/assets/logo.svg)

# dotfiles

Automatización del entorno personal para Ubuntu 26.04 amd64.
El perfil terminal instala Zsh y Starship sin configurarlos.
Los perfiles system, developer, desktop y agents todavía no tienen componentes.

## Instalación

Ejecutar con el usuario propietario del entorno. El instalador comprueba Git y
APT/dpkg, permite seleccionar perfiles y pide confirmar el plan antes de instalar.

### Opción 1: instalación rápida (one-liner)

```bash
bash <(wget -qO- https://github.com/diego-gv/dotfiles/releases/download/v0.1.0/bootstrap.sh)
# O con curl:
bash <(curl -fsSL https://github.com/diego-gv/dotfiles/releases/download/v0.1.0/bootstrap.sh)
```

El bootstrap prepara Git y certificados si faltan y obtiene el clon. Rechaza
cualquier destino existente. Confía en HTTPS, sin autoverificación SHA del script.

### Opción 2: clonar y ejecutar manualmente

```bash
git clone https://github.com/diego-gv/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
bash install.sh
```

Sin interacción, indicar perfiles y confirmación explícitos:

```bash
bash install.sh --non-interactive --profile terminal --yes
```

## Actualización

```bash
bash ~/.dotfiles/install.sh --update
```

Avanza solo entre releases estables, preservando cambios locales compatibles;
bloquea conflictos y divergencias. No instala componentes automáticamente.

## Validación

- `make lint`: análisis estático y sintaxis local.
- `make test`: instalación e idempotencia en Docker.
- `make shell`: diagnóstico manual en Docker.
- `make run`: instalador interactivo en Docker.

## Documentación

- [Visión general](docs/OVERVIEW.md).
- [Componentes](docs/CURATED-SYSTEM-BASELINE.md).
- [Desarrollo](docs/DEVELOPMENT.md).

## Licencia

[MIT](LICENSE).
