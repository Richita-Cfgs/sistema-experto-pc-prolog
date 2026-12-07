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
%% Extensiones:
%%   - preguntar/1 es interceptado para preguntar al usuario y guardar
%%     la respuesta en caché;
%%   - se construye un árbol de prueba con la rama exitosa;
%%   - se registra el contexto de cada pregunta para poder explicar
%%     en qué regla y en qué condición se hizo;
%%   - durante una pregunta se aceptan los comandos porque, como y
%%     ayuda, que explican y luego repiten la pregunta.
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

:- dynamic respuesta/2.          % respuesta(Pregunta, si | no | no_se)
:- dynamic pregunta_hecha/3.     % pregunta_hecha(Pregunta, Respuesta, Contexto)
:- dynamic ultima_explicacion/1. % árbol de la última consulta exitosa
:- dynamic ultimo_diagnostico/1. % diagnóstico de la última consulta exitosa

%% ---------------------------------------------------------------------
%% Metaintérprete
%% ---------------------------------------------------------------------

%% metaV(+Objetivo)
%
%  Punto de entrada compatible con el metaintérprete vainilla. Descarta
%  el árbol y el contexto.

metaV(Objetivo) :-
    metaV(Objetivo, [], _Arbol).

%% metaV(+Objetivo, +Contexto, -Arbol)
%
%  Demuestra Objetivo y construye su árbol de prueba.
%
%  Contexto: lista de marcos marco(Regla, Cuerpo, Indice, Total).
%  Arbol:    regla(Objetivo, Cuerpo, Hijos) | hecho(Objetivo)
%            | builtin(Objetivo) | respuesta(Pregunta, Respuesta)
%            | conj(ArbolA, ArbolB) | true

metaV(true, _, true) :- !.

metaV((Objetivo1, Objetivo2), Contexto, conj(Arbol1, Arbol2)) :- !,
    metaV(Objetivo1, Contexto, Arbol1),
    metaV(Objetivo2, Contexto, Arbol2).

metaV(preguntar(Pregunta), Contexto, respuesta(Pregunta, Respuesta)) :- !,
    (   ground(Pregunta)
    ->  true
    ;   throw(error(instantiation_error, metaV/3))
    ),
    hacer_pregunta(Pregunta, Contexto, Respuesta),
    Respuesta == si.

metaV(Objetivo, _, builtin(Objetivo)) :-
    functor(Objetivo, Predicado, Aridad),
    functor(ObjetivoN, Predicado, Aridad),
    predicate_property(ObjetivoN, built_in), !,
    call(Objetivo).

metaV(Objetivo, Contexto, regla(Objetivo, Cuerpo, Hijos)) :-
    clause(Objetivo, Cuerpo),
    Cuerpo \== true,
    conjuncion_lista(Cuerpo, Lista),
    length(Lista, Total),
    metaV_lista(Lista, 1, Total, Objetivo, Cuerpo, Contexto, Hijos).

metaV(Objetivo, _, hecho(Objetivo)) :-
    clause(Objetivo, true).

%% metaV_lista(+Objetivos, +Indice, +Total, +Regla, +Cuerpo, +Contexto,
%%            -Arboles)
%
%  Evalúa las condiciones de una regla con el marco correspondiente.

metaV_lista([], _, _, _, _, _, []).

metaV_lista([Objetivo | Resto], Indice, Total, Regla, Cuerpo, Contexto,
            [Arbol | Arboles]) :-
    metaV(Objetivo,
          [marco(Regla, Cuerpo, Indice, Total) | Contexto],
          Arbol),
    Indice1 is Indice + 1,
    metaV_lista(Resto, Indice1, Total, Regla, Cuerpo, Contexto, Arboles).

%% conjuncion_lista(+Cuerpo, -Lista)
%
%  Convierte una conjunción en una lista de objetivos.

conjuncion_lista((Objetivo1, Objetivo2), Lista) :- !,
    conjuncion_lista(Objetivo1, Lista1),
    conjuncion_lista(Objetivo2, Lista2),
    append(Lista1, Lista2, Lista).

conjuncion_lista(true, []) :- !.

conjuncion_lista(Objetivo, [Objetivo]).

%% ---------------------------------------------------------------------
%% Preguntas al usuario
%% ---------------------------------------------------------------------

%% hacer_pregunta(+Pregunta, +Contexto, -Respuesta)
%
%  Devuelve la respuesta del usuario para Pregunta. Si la pregunta ya
%  fue contestada, reutiliza la respuesta cacheada. Registra la primera
%  vez que se hizo, junto con su contexto.

hacer_pregunta(Pregunta, Contexto, Respuesta) :-
    (   respuesta(Pregunta, RespuestaGuardada)
    ->  Respuesta = RespuestaGuardada,
        (   pregunta_hecha(Pregunta, _, _)
        ->  true
        ;   assertz(pregunta_hecha(Pregunta, Respuesta, Contexto))
        )
    ;   pregunta(Pregunta, Texto)
    ->  leer_respuesta(Texto, Contexto, Respuesta),
        assertz(respuesta(Pregunta, Respuesta)),
        assertz(pregunta_hecha(Pregunta, Respuesta, Contexto))
    ;   throw(error(existencia_error(pregunta, Pregunta), metaV/3))
    ).

%% ---------------------------------------------------------------------
%% Lectura y normalización de la respuesta
%% ---------------------------------------------------------------------

%% leer_respuesta(+Texto, +Contexto, -Respuesta)
%
%  Muestra la pregunta y lee la respuesta. Además de si, no y no_se,
%  acepta los comandos porque, como y ayuda: muestran la explicación
%% correspondiente y repiten la pregunta.

leer_respuesta(Texto, Contexto, Respuesta) :-
    format('~n~w~n', [Texto]),
    format('  Respuesta (si/no/no_se/porque/como/ayuda): '),
    flush_output(user_output),
    read_linea(Linea),
    (   Linea == end_of_file
    ->  fail
    ;   linea_comando(Linea, Comando)
    ->  ejecutar_comando(Comando, Contexto),
        leer_respuesta(Texto, Contexto, Respuesta)
    ;   normalizar_respuesta(Linea, Respuesta)
    ->  true
    ;   format('  No entendí. Escriba si, no, no_se, porque, como o ayuda.~n', []),
        leer_respuesta(Texto, Contexto, Respuesta)
    ).

%% linea_comando(+Linea, -Comando)
%
%  Reconoce una línea como un comando. Ignora el punto final y las
%  mayúsculas.

linea_comando(Linea, Comando) :-
    quitar_punto_final(Linea, Limpio),
    downcase_atom(Limpio, Minusculas),
    comando(Minusculas, Comando).

%% comando(+Palabra, -Comando)
%
%  Tabla de comandos aceptados durante una pregunta.

comando('porque', porque).
comando('por que', porque).
comando('por qué', porque).
comando('why', porque).
comando('?', porque).
comando('como', como).
comando('cómo', como).
comando('how', como).
comando('ayuda', ayuda).
comando('help', ayuda).

%% ejecutar_comando(+Comando, +Contexto)
%
%  Muestra la explicación pedida. mostrar_porque/1, mostrar_como/1 y
%  mostrar_ayuda_pregunta/0 están definidos en explicador.pl.

ejecutar_comando(porque, Contexto) :-
    mostrar_porque(Contexto).

ejecutar_comando(como, Contexto) :-
    mostrar_como(Contexto).

ejecutar_comando(ayuda, _) :-
    mostrar_ayuda_pregunta.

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

%% guardar_resultado(+Diagnostico, +Arbol)
%
%  Guarda el diagnóstico y el árbol de la última consulta exitosa.

guardar_resultado(Diagnostico, Arbol) :-
    retractall(ultimo_diagnostico(_)),
    retractall(ultima_explicacion(_)),
    assertz(ultimo_diagnostico(Diagnostico)),
    assertz(ultima_explicacion(Arbol)).

%% reiniciar
%
%  Limpia el estado de la sesión.

reiniciar :-
    retractall(respuesta(_, _)),
    retractall(pregunta_hecha(_, _, _)),
    retractall(ultima_explicacion(_)),
    retractall(ultimo_diagnostico(_)).
