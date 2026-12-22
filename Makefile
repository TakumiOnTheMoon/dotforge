# Minimal developer entry points. No automatic dependency installation.
.PHONY: lint test check doctor help setup

help:
	@printf 'Targets: setup, lint, test, check, doctor\n'

setup:
	./bootstrap/setup.sh

lint:
	./scripts/lint.sh

test:
	./scripts/test.sh

check: lint test
	./scripts/check.sh

doctor:
	./scripts/doctor.sh
