%% =====================================================================
%% Módulo de explicaciones
%%
%% Responde, a partir del árbol de prueba y del diagnóstico guardados
%% por el metaintérprete:
%%
%%   - ¿cómo llegaste a esa conclusión?   -> explicar/0, explicar/1
%%
%% El árbol de prueba es el término que construye metaV/3. Cada nodo
%% se presenta en función de su tipo:
%%
%%   hecho(Objetivo)                hecho conocido
%%   builtin(Objetivo)              predicado built-in verificado
%%   respuesta(Pregunta, Respuesta) pregunta al usuario
%%   regla(Objetivo, Cuerpo, Hijos) regla aplicada
%%   conj(ArbolA, ArbolB)           conjunción de objetivos
%%
%% =====================================================================

:- use_module(library(lists)).

%% ---------------------------------------------------------------------
%% ¿Cómo llegué a la conclusión?
%% ---------------------------------------------------------------------

%% explicar
%
%  Muestra el árbol de prueba de la última consulta exitosa, junto con
%  el diagnóstico al que se llegó.

explicar :-
    (   ultima_explicacion(Arbol)
    ->  linea,
        format('~nCÓMO LLEGUÉ A LA CONCLUSIÓN~n', []),
        linea,
        (   ultimo_diagnostico(Falla)
        ->  format('Diagnóstico: ~w~n', [Falla]),
            (   etiqueta(Falla, Texto)
            ->  format('  ~w~n', [Texto])
            ;   true
            )
        ;   true
        ),
        nl,
        imprimir_arbol(Arbol, 0)
    ;   format('~nTodavía no hay una consulta exitosa. Ejecute iniciar.~n', [])
    ).

%% explicar(+Objetivo)
%
%  Muestra el subárbol de un objetivo dentro de la última explicación.

explicar(Objetivo) :-
    (   ultima_explicacion(Arbol)
    ->  (   subarbol(Arbol, Objetivo, Subarbol)
        ->  linea,
            format('~nEXPLICACIÓN DE: ', []),
            imprimir_objetivo(Objetivo),
            nl,
            linea,
            imprimir_arbol(Subarbol, 0)
        ;   format('No se encontró ~w en la explicación.~n', [Objetivo])
        )
    ;   format('Todavía no hay una consulta exitosa.~n', [])
    ).

%% ---------------------------------------------------------------------
%% Búsqueda de un subárbol
%% ---------------------------------------------------------------------

%% subarbol(+Arbol, +Objetivo, -Subarbol)
%
%  Encuentra el subárbol cuya raíz corresponde a Objetivo.

subarbol(Arbol, Objetivo, Arbol) :-
    nodo_objetivo(Arbol, ObjetivoNodo),
    ObjetivoNodo == Objetivo.

subarbol(regla(_, _, Hijos), Objetivo, Subarbol) :-
    member(Hijo, Hijos),
    subarbol(Hijo, Objetivo, Subarbol).

subarbol(conj(A, B), Objetivo, Subarbol) :-
    (   subarbol(A, Objetivo, Subarbol)
    ;   subarbol(B, Objetivo, Subarbol)
    ).

%% nodo_objetivo(+Nodo, -Objetivo)
%
%  Objetivo que representa un nodo del árbol. En las respuestas, el
%  objetivo original es preguntar(Pregunta).

nodo_objetivo(regla(Objetivo, _, _), Objetivo).
nodo_objetivo(hecho(Objetivo), Objetivo).
nodo_objetivo(builtin(Objetivo), Objetivo).
nodo_objetivo(respuesta(Pregunta, _), preguntar(Pregunta)).

%% ---------------------------------------------------------------------
%% Impresión del árbol de prueba
%% ---------------------------------------------------------------------

imprimir_arbol(true, _) :- !.

imprimir_arbol(hecho(Objetivo), Nivel) :-
    sangria(Nivel),
    format('- Hecho conocido: ', []),
    imprimir_objetivo(Objetivo),
    nl.

imprimir_arbol(builtin(Objetivo), Nivel) :-
    sangria(Nivel),
    format('- Verificado: ', []),
    imprimir_objetivo(Objetivo),
    nl.

imprimir_arbol(respuesta(Pregunta, Respuesta), Nivel) :-
    sangria(Nivel),
    (   pregunta(Pregunta, Texto)
    ->  true
    ;   Texto = Pregunta
    ),
    format('- Pregunta: ~w~n', [Texto]),
    sangria(Nivel),
    format('  Respuesta: ~w~n', [Respuesta]).

imprimir_arbol(regla(Objetivo, Cuerpo, Hijos), Nivel) :-
    sangria(Nivel),
    format('- Conclusión: ', []),
    imprimir_objetivo(Objetivo),
    (   etiqueta_objetivo(Objetivo, Texto)
    ->  format('  (~w)', [Texto])
    ;   true
    ),
    nl,
    sangria(Nivel),
    format('  Regla: ', []),
    imprimir_objetivo(Objetivo),
    format(' :- ', []),
    imprimir_objetivo(Cuerpo),
    nl,
    Nivel0 is Nivel + 1,
    imprimir_hijos(Hijos, Nivel0).

imprimir_arbol(conj(A, B), Nivel) :-
    imprimir_arbol(A, Nivel),
    imprimir_arbol(B, Nivel).

imprimir_hijos([], _).

imprimir_hijos([Hijo | Hijos], Nivel) :-
    imprimir_arbol(Hijo, Nivel),
    imprimir_hijos(Hijos, Nivel).

%% etiqueta_objetivo(+Objetivo, -Texto)
%
%  Texto legible para los objetivos que lo tienen: los diagnósticos
%  usan etiqueta/2 y los síntomas y pruebas usan pregunta/2.

etiqueta_objetivo(diagnostico(Falla), Texto) :- !,
    etiqueta(Falla, Texto).

etiqueta_objetivo(sintoma(Id), Texto) :- !,
    pregunta(Id, Texto).

etiqueta_objetivo(prueba(Id), Texto) :- !,
    pregunta(Id, Texto).

%% ---------------------------------------------------------------------
%% Utilidades de impresión
%% ---------------------------------------------------------------------

%% imprimir_objetivo(+Termino)
%
%  Imprime un objetivo renombrando sus variables como A, B, C, ...

imprimir_objetivo(Termino) :-
    copy_term(Termino, Copia),
    numbervars(Copia, 0, _),
    write_term(Copia, [numbervars(true), quoted(false)]).

%% sangria(+Nivel)
%
%  Imprime dos espacios por nivel de profundidad.

sangria(0) :- !.

sangria(Nivel) :-
    format('  ', []),
    Nivel0 is Nivel - 1,
    sangria(Nivel0).

%% linea
%
%  Línea separadora de secciones.

linea :-
    format('============================================================~n', []).
