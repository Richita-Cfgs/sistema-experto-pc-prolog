SWIPL ?= swipl

.PHONY: help run demo test

help:
	@echo "Objetivos disponibles:"
	@echo "  make run    Ejecuta el sistema de forma interactiva"
	@echo "  make demo   Ejecuta la demostración automática"
	@echo "  make test   Ejecuta las pruebas con plunit"

run:
	$(SWIPL) src/main.pl

demo:
	$(SWIPL) -q -g "consult('src/main.pl'), demo, halt" -t halt

test:
	$(SWIPL) -q -g "(consult('tests/metainterprete.pl'), consult('tests/conocimiento.pl'), consult('tests/explicador.pl'), consult('tests/consola.pl') -> (run_tests -> halt(0) ; halt(1)) ; halt(1))" -t halt
