SWIPL ?= swipl

.PHONY: help test

help:
	@echo "Objetivos disponibles:"
	@echo "  make test   Ejecuta las pruebas con plunit"

test:
	$(SWIPL) -q -g "(consult('tests/pruebas.pl') -> (run_tests -> halt(0) ; halt(1)) ; halt(1))" -t halt
