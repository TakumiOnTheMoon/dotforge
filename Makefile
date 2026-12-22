# Minimal developer entry points. No automatic dependency installation.
.PHONY: lint test check doctor help setup setup-vim uninstall-vim init-local

help:
	@printf 'Targets: init-local, setup, setup-vim, uninstall-vim, lint, test, check, doctor\n'

init-local:
	./bootstrap/init-local.sh

setup:
	./bootstrap/setup.sh

setup-vim:
	./bootstrap/install-vim.sh

uninstall-vim:
	./bootstrap/uninstall-vim.sh

lint:
	./scripts/lint.sh

test:
	./scripts/test.sh

check: lint test
	./scripts/check.sh

doctor:
	./scripts/doctor.sh
