%% =====================================================================
%% Pruebas del metaintérprete
%%
%% Ejecutar con:
%%   make test
%%
%% Cobertura:
%%   - metaintérprete vainilla;
%%   - metaV/3: árbol de prueba;
%%   - preguntas al usuario y caché de respuestas;
%%   - estado de la sesión;
%%   - normalización de la respuesta.
%%
%% La base de conocimiento de juguete (padre/2, abuelo/2) sirve para
%% probar el motor sin depender de la base del dominio.
%% =====================================================================

:- use_module(library(plunit)).

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/../src/metainterprete.pl'], Motor),
   ensure_loaded(Motor),
   atomic_list_concat([Directorio, '/../src/conocimiento.pl'], Conocimiento),
   ensure_loaded(Conocimiento),
   atomic_list_concat([Directorio, '/utiles.pl'], Utiles),
   ensure_loaded(Utiles).

%% ---------------------------------------------------------------------
%% Base de conocimiento de juguete
%% ---------------------------------------------------------------------

padre(juan, maria).
padre(maria, ana).
padre(ana, luis).

abuelo(X, Z) :-
    padre(X, Y),
    padre(Y, Z).

:- begin_tests(motor).

%% --- Metaintérprete vainilla -----------------------------------------

test(hecho_simple) :-
    metaV(padre(juan, maria)).

test(hecho_inexistente, [fail]) :-
    metaV(padre(juan, ana)).

test(regla_con_conjuncion) :-
    once(metaV(abuelo(juan, ana))).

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
    fijar_respuesta(pc_no_enciende, si),
    metaV(preguntar(pc_no_enciende)).

test(pregunta_negativa, [setup(reiniciar), cleanup(reiniciar), fail]) :-
    fijar_respuesta(pc_no_enciende, no),
    metaV(preguntar(pc_no_enciende)).

test(pregunta_no_se, [setup(reiniciar), cleanup(reiniciar), fail]) :-
    fijar_respuesta(pc_no_enciende, no_se),
    metaV(preguntar(pc_no_enciende)).

test(respuesta_se_guarda,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))),
    respuesta(pc_no_enciende, si).

test(respuesta_no_se_repite,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))),
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))).

test(respuesta_unica,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))),
    findall(Respuesta, respuesta(pc_no_enciende, Respuesta), [Unica]),
    Unica == si.

test(reiniciar_limpia_respuestas, [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(pc_no_enciende, si),
    metaV(preguntar(pc_no_enciende)),
    reiniciar,
    \+ respuesta(pc_no_enciende, _).

test(pregunta_sin_texto,
      [setup(reiniciar), cleanup(reiniciar),
       throws(error(existencia_error(pregunta, sin_texto), metaV/3))]) :-
    metaV(preguntar(sin_texto)).

test(entrada_interactiva,
      [setup(preparar_entrada("si\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))).

test(entrada_no_reconocida,
      [setup(preparar_entrada("quiza\nsi\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))).

%% --- Árbol de prueba --------------------------------------------------

test(arbol_hecho) :-
    metaV(padre(juan, maria), [], Arbol),
    Arbol == hecho(padre(juan, maria)).

test(arbol_builtin) :-
    metaV(1 < 2, [], Arbol),
    Arbol == builtin(1 < 2).

test(arbol_regla) :-
    once(metaV(abuelo(juan, ana), [], Arbol)),
    Arbol = regla(abuelo(juan, ana), _, [_ | _]).

test(arbol_conjuncion) :-
    metaV((padre(juan, maria), padre(maria, ana)), [], Arbol),
    Arbol == conj(hecho(padre(juan, maria)), hecho(padre(maria, ana))).

test(pregunta_no_instanciada,
     [throws(error(instantiation_error, metaV/3))]) :-
    metaV(preguntar(_), [], _).

%% --- Estado de la sesión ---------------------------------------------

test(pregunta_cacheada_un_solo_registro,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(pc_no_enciende, si),
    metaV(preguntar(pc_no_enciende), [], _),
    metaV(preguntar(pc_no_enciende), [], _),
    findall(Contexto, pregunta_hecha(pc_no_enciende, si, Contexto), Contextos),
    length(Contextos, 1).

test(guardar_resultado, [setup(reiniciar), cleanup(reiniciar)]) :-
    once(metaV(abuelo(juan, ana), [], Arbol)),
    guardar_resultado(abuelo(juan, ana), Arbol),
    ultimo_diagnostico(abuelo(juan, ana)),
    ultima_explicacion(Arbol).

test(reiniciar_limpia_la_sesion,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(pc_no_enciende, si),
    assertz(user:pregunta_hecha(pc_no_enciende, si, [])),
    assertz(user:ultima_explicacion(arbol)),
    assertz(user:ultimo_diagnostico(abuelo(juan, ana))),
    reiniciar,
    \+ respuesta(_, _),
    \+ pregunta_hecha(_, _, _),
    \+ ultima_explicacion(_),
    \+ ultimo_diagnostico(_).

%% --- Normalización de la respuesta -----------------------------------

test(normaliza_si) :-
    normalizar_respuesta('SI', si).

test(normaliza_no_se_con_espacio) :-
    normalizar_respuesta('no se', no_se).

test(normaliza_con_punto_final) :-
    normalizar_respuesta('si.', si).

test(normaliza_desconocida, [fail]) :-
    normalizar_respuesta('quiza', _).

:- end_tests(motor).
