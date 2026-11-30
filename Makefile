.DEFAULT_GOAL := test
.PHONY: lint test shell build check-shellcheck check-docker

# Configuration
TEST_IMAGE := dotfiles-test
CHECKOUT_MOUNT := --mount type=bind,src="$(CURDIR)",dst=/root/.dotfiles,readonly

# Requirements
check-shellcheck:
	@command -v shellcheck >/dev/null 2>&1 || { echo 'Error: ShellCheck is required for lint. See docs/DEVELOPMENT.md.' >&2; exit 1; }

check-docker:
	@command -v docker >/dev/null 2>&1 || { echo 'Error: Docker is required for test and shell. See docs/DEVELOPMENT.md.' >&2; exit 1; }

# Static analysis
lint: check-shellcheck
	find . -path './.git' -prune -o -type f -name '*.sh' -exec shellcheck {} +
	find . -path './.git' -prune -o -type f -name '*.sh' -exec bash -c 'for script do bash -n "$$script" || exit; done' -- {} +

# Docker tests and interactive shell
build: check-docker
	docker build --tag $(TEST_IMAGE) --file .docker/Dockerfile.ubuntu .docker

test: build
	docker run --rm $(CHECKOUT_MOUNT) $(TEST_IMAGE)

shell: build
	docker run --rm --interactive --tty --entrypoint bash $(CHECKOUT_MOUNT) $(TEST_IMAGE)
