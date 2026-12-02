%% =====================================================================
%% Metaintérprete
%%
%% Base: metaintérprete vainilla de la Conferencia 6.
%%
%%   metaV((Obj1, Obj2)) :- !, metaV(Obj1), metaV(Obj2).
%%   metaV(Obj) :-
%%       functor(Obj, Predicado, Aridad),
%%       functor(ObjN, Predicado, Aridad),
%%       predicate_property(ObjN, built_in), !,
%%       call(Obj).
%%   metaV(Obj) :- clause(Obj, Cuerpo), metaV(Cuerpo).
%%
%% Extensión: el meta-objetivo preguntar/1 es interceptado
%% por el metaintérprete. El sistema pregunta al usuario, guarda la
%% respuesta y la reutiliza, de modo que nunca se hace la misma
%% pregunta dos veces.
%%
%% Limitaciones deliberadas:
%%   - No reinterpreta !/0, \+/1, ;/2, ->/2 ni call/1 dentro de los
%%     cuerpos de las reglas.
%%   - La base de conocimiento debe formularse sin esas construcciones.
%%
%% Sin :- module(...) a propósito: el metaintérprete usa clause/2 sobre
%% las cláusulas cargadas en el módulo user.
%% =====================================================================

%% ---------------------------------------------------------------------
%% Estado de la sesión
%% ---------------------------------------------------------------------

:- dynamic respuesta/2.   % respuesta(Pregunta, si | no | no_se)

%% ---------------------------------------------------------------------
%% Metaintérprete
%% ---------------------------------------------------------------------

%% metaV(+Objetivo)
%
%  Demuestra Objetivo usando las cláusulas del programa cargado.
%  El objetivo puede ser un hecho, una regla, una conjunción o una
%  pregunta al usuario.

metaV((Objetivo1, Objetivo2)) :- !,
    metaV(Objetivo1),
    metaV(Objetivo2).

metaV(preguntar(Pregunta)) :- !,
    (   ground(Pregunta)
    ->  true
    ;   throw(error(instantiation_error, metaV/1))
    ),
    hacer_pregunta(Pregunta, Respuesta),
    Respuesta == si.

metaV(Objetivo) :-
    functor(Objetivo, Predicado, Aridad),
    functor(ObjetivoN, Predicado, Aridad),
    predicate_property(ObjetivoN, built_in), !,
    call(Objetivo).

metaV(Objetivo) :-
    clause(Objetivo, Cuerpo),
    metaV(Cuerpo).

%% ---------------------------------------------------------------------
%% Preguntas al usuario
%% ---------------------------------------------------------------------

%% hacer_pregunta(+Pregunta, -Respuesta)
%
%  Devuelve la respuesta del usuario para Pregunta. Si la pregunta ya
%  fue contestada, reutiliza la respuesta cacheada.

hacer_pregunta(Pregunta, Respuesta) :-
    (   respuesta(Pregunta, Respuesta)
    ->  true
    ;   pregunta(Pregunta, Texto)
    ->  leer_respuesta(Texto, Respuesta),
        assertz(respuesta(Pregunta, Respuesta))
    ;   throw(error(existencia_error(pregunta, Pregunta), metaV/1))
    ).

%% ---------------------------------------------------------------------
%% Lectura y normalización de la respuesta
%% ---------------------------------------------------------------------

leer_respuesta(Texto, Respuesta) :-
    format('~n~w~n', [Texto]),
    format('  Respuesta (si/no/no_se): '),
    flush_output(user_output),
    read_linea(Linea),
    (   Linea == end_of_file
    ->  fail
    ;   normalizar_respuesta(Linea, Respuesta)
    ->  true
    ;   format('  No entendí. Responda si, no o no_se.~n', []),
        leer_respuesta(Texto, Respuesta)
    ).

read_linea(Linea) :-
    read_string(current_input, "\n", " \r\t ", Separador, Texto),
    (   Separador =:= -1, Texto == ""
    ->  Linea = end_of_file
    ;   atom_string(Linea, Texto)
    ).

%% normalizar_respuesta(+Entrada, -Respuesta)
%
%  Traduce lo que escribió el usuario a si, no o no_se. Falla si la
%  entrada no se reconoce.

normalizar_respuesta(Entrada, Respuesta) :-
    (   atom(Entrada)
    ->  Texto = Entrada
    ;   atom_string(Texto, Entrada)
    ),
    quitar_punto_final(Texto, Limpio),
    downcase_atom(Limpio, Minusculas),
    normalizar_respuesta_min(Minusculas, Respuesta).

quitar_punto_final(Texto, Limpio) :-
    (   atom_concat(Previo, '.', Texto)
    ->  Limpio = Previo
    ;   Limpio = Texto
    ).

normalizar_respuesta_min('si', si).
normalizar_respuesta_min('sí', si).
normalizar_respuesta_min('s', si).
normalizar_respuesta_min('yes', si).
normalizar_respuesta_min('y', si).
normalizar_respuesta_min('1', si).
normalizar_respuesta_min('verdadero', si).
normalizar_respuesta_min('true', si).

normalizar_respuesta_min('no', no).
normalizar_respuesta_min('n', no).
normalizar_respuesta_min('0', no).
normalizar_respuesta_min('falso', no).
normalizar_respuesta_min('false', no).

normalizar_respuesta_min('no_se', no_se).
normalizar_respuesta_min('nose', no_se).
normalizar_respuesta_min('no se', no_se).
normalizar_respuesta_min('no sé', no_se).
normalizar_respuesta_min('ns', no_se).
normalizar_respuesta_min('unknown', no_se).
normalizar_respuesta_min('no estoy seguro', no_se).

%% ---------------------------------------------------------------------
%% Utilidades de sesión y de pruebas
%% ---------------------------------------------------------------------

%% fijar_respuesta(+Pregunta, +Respuesta)
%
%  Fija la respuesta de una pregunta sin preguntarla. Se usa en las
%  pruebas y en las demostraciones automáticas.

fijar_respuesta(Pregunta, Respuesta) :-
    retractall(respuesta(Pregunta, _)),
    assertz(respuesta(Pregunta, Respuesta)).

%% responder_todo(+Respuesta)
%
%  Responde con la misma respuesta a todas las preguntas declaradas.

responder_todo(Respuesta) :-
    forall(pregunta(Pregunta, _), fijar_respuesta(Pregunta, Respuesta)).

%% reiniciar
%
%  Limpia las respuestas de la sesión.

reiniciar :-
    retractall(respuesta(_, _)).
