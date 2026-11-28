%% =====================================================================
%% Pruebas del proyecto DiagnoPC
%%
%% Ejecutar con:
%%   make test
%%
%% En este primer hito solo hay un test de humo: verifica que plunit
%% está disponible y que el entorno de SWI-Prolog responde.
%% =====================================================================

:- use_module(library(plunit)).

:- begin_tests(diagnopc).

test(entorno_swipl) :-
    X is 2 + 2,
    X =:= 4.

:- end_tests(diagnopc).
