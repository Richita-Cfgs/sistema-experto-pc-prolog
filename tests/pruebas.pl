%% =====================================================================
%% Pruebas del proyecto DiagnoPC
%%
%% Ejecutar con:
%%   make test
%%
%% Hito 1: metaintérprete vainilla.
%% =====================================================================

:- use_module(library(plunit)).

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/../src/metainterprete.pl'], Motor),
   ensure_loaded(Motor).

%% ---------------------------------------------------------------------
%% Base de conocimiento de juguete
%%
%% Permite probar el motor sin depender todavía de la base de
%% conocimiento del dominio.
%% ---------------------------------------------------------------------

padre(juan, maria).
padre(maria, ana).
padre(ana, luis).

abuelo(X, Z) :-
    padre(X, Y),
    padre(Y, Z).

:- begin_tests(diagnopc).

test(hecho_simple) :-
    metaV(padre(juan, maria)).

test(hecho_inexistente, [fail]) :-
    metaV(padre(juan, ana)).

test(regla_con_conjuncion) :-
    metaV(abuelo(juan, ana)).

test(regla_sin_solucion, [fail]) :-
    metaV(abuelo(juan, luis)).

test(conjuncion_de_objetivos) :-
    metaV((padre(juan, maria), padre(maria, ana))).

test(builtin_verdadero) :-
    metaV(1 < 2).

test(builtin_falso, [fail]) :-
    metaV(1 > 2).

:- end_tests(diagnopc).
