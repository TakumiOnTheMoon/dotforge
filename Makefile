# Minimal developer entry points. No automatic dependency installation.
.PHONY: lint test check doctor help setup init-local apply-vim apply-vim-linux apply-zsh-colors remove-vim remove-vim-linux remove-zsh-colors

help:
	@printf 'Targets: init-local, setup, apply-vim, apply-vim-linux, apply-zsh-colors, remove-vim, remove-vim-linux, remove-zsh-colors, lint, test, check, doctor\n'

init-local:
	./bootstrap/init-local.sh

setup:
	./bootstrap/setup.sh

apply-vim:
	./bootstrap/apply-template.sh --target vim

apply-vim-linux:
	./bootstrap/apply-template.sh --target vim-linux

apply-zsh-colors:
	./bootstrap/apply-template.sh --target zsh-colors

remove-vim:
	./bootstrap/apply-template.sh --target vim --remove

remove-vim-linux:
	./bootstrap/apply-template.sh --target vim-linux --remove

remove-zsh-colors:
	./bootstrap/apply-template.sh --target zsh-colors --remove

lint:
	./scripts/lint.sh

test:
	./scripts/test.sh

check: lint test
	./scripts/check.sh

doctor:
	./scripts/doctor.sh
