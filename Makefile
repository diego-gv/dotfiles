.DEFAULT_GOAL := test
.PHONY: lint test run shell build check-shellcheck check-docker

# Configuración
TEST_IMAGE := dotfiles-test
CHECKOUT_MOUNT := --mount type=bind,src="$(CURDIR)",dst=/workspace,readonly

# Requisitos
check-shellcheck:
	@command -v shellcheck >/dev/null 2>&1 || { echo 'Error: ShellCheck is required for lint. See docs/DEVELOPMENT.md.' >&2; exit 1; }

check-docker:
	@command -v docker >/dev/null 2>&1 || { echo 'Error: Docker is required for test, run and shell. See docs/DEVELOPMENT.md.' >&2; exit 1; }

# Recorre el sistema de archivos para comprobar también los scripts ocultos y no versionados.
# El dólar duplicado permite que Make pase la variable a la shell sin modificarla.
lint: check-shellcheck
	find . -path './.git' -prune -o -type f -name '*.sh' -exec shellcheck {} +
	find . -path './.git' -prune -o -type f -name '*.sh' -exec bash -c 'for script do bash -n "$$script" || exit; done' -- {} +

# Pruebas, instalador y shell interactiva en Docker
build: check-docker
	docker build --tag $(TEST_IMAGE) --file .docker/Dockerfile.ubuntu .docker

test: build
	docker run --rm --tty $(CHECKOUT_MOUNT) $(TEST_IMAGE)

run: build
	docker run --rm --interactive --tty --entrypoint bash $(CHECKOUT_MOUNT) $(TEST_IMAGE) /workspace/install.sh

shell: build
	docker run --rm --interactive --tty --entrypoint bash $(CHECKOUT_MOUNT) $(TEST_IMAGE)
