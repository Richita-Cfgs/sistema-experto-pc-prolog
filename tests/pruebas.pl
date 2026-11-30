%% =====================================================================
%% Pruebas del proyecto DiagnoPC
%%
%% Ejecutar con:
%%   make test
%%
%% Cobertura:
%%   - metaintérprete vainilla;
%%   - preguntas al usuario y caché de respuestas.
%% =====================================================================

:- use_module(library(plunit)).

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/../src/metainterprete.pl'], Motor),
   ensure_loaded(Motor).

%% ---------------------------------------------------------------------
%% Base de conocimiento de juguete
%%
%% Sirve para probar el motor sin depender todavía de la base de
%% conocimiento del dominio.
%% ---------------------------------------------------------------------

padre(juan, maria).
padre(maria, ana).
padre(ana, luis).

abuelo(X, Z) :-
    padre(X, Y),
    padre(Y, Z).

pregunta(prueba_simple, '¿La respuesta de prueba es afirmativa?').

%% ---------------------------------------------------------------------
%% Entrada simulada
%%
%% Permite probar el camino interactivo (preguntar/1 leyendo de la
%% entrada) sin teclear.
%% ---------------------------------------------------------------------

preparar_entrada(Texto) :-
    reiniciar,
    current_input(Anterior),
    nb_setval(entrada_anterior, Anterior),
    open_string(Texto, Stream),
    nb_setval(entrada_prueba, Stream),
    set_input(Stream).

restaurar_entrada :-
    (   nb_getval(entrada_prueba, Stream)
    ->  close(Stream)
    ;   true
    ),
    (   nb_getval(entrada_anterior, Anterior)
    ->  set_input(Anterior)
    ;   true
    ),
    reiniciar.

:- begin_tests(diagnopc).

%% --- Metaintérprete vainilla -----------------------------------------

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

%% --- Preguntas al usuario --------------------------------------------

test(pregunta_afirmativa, [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(prueba_simple, si),
    metaV(preguntar(prueba_simple)).

test(pregunta_negativa, [setup(reiniciar), cleanup(reiniciar), fail]) :-
    fijar_respuesta(prueba_simple, no),
    metaV(preguntar(prueba_simple)).

test(pregunta_no_se, [setup(reiniciar), cleanup(reiniciar), fail]) :-
    fijar_respuesta(prueba_simple, no_se),
    metaV(preguntar(prueba_simple)).

test(respuesta_se_guarda,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(prueba_simple))),
    respuesta(prueba_simple, si).

test(respuesta_no_se_repite,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(prueba_simple))),
    with_output_to(string(_), metaV(preguntar(prueba_simple))).

test(respuesta_unica,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(prueba_simple))),
    findall(Respuesta, respuesta(prueba_simple, Respuesta), [Unica]),
    Unica == si.

test(reiniciar_limpia_respuestas, [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(prueba_simple, si),
    metaV(preguntar(prueba_simple)),
    reiniciar,
    \+ respuesta(prueba_simple, _).

test(pregunta_sin_texto,
      [setup(reiniciar), cleanup(reiniciar),
       throws(error(existencia_error(pregunta, sin_texto), metaV/1))]) :-
    metaV(preguntar(sin_texto)).

test(entrada_interactiva,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(prueba_simple))).

test(entrada_no_reconocida,
      [setup(preparar_entrada("quiza\nsi\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(prueba_simple))).

%% --- Normalización de la respuesta -----------------------------------

test(normaliza_si) :-
    normalizar_respuesta('SI', si).

test(normaliza_no_se_con_espacio) :-
    normalizar_respuesta('no se', no_se).

test(normaliza_con_punto_final) :-
    normalizar_respuesta('si.', si).

test(normaliza_desconocida, [fail]) :-
    normalizar_respuesta('quiza', _).

:- end_tests(diagnopc).
