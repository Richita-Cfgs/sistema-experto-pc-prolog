%% =====================================================================
%% Módulo de explicaciones
%%
%% Responde, a partir del árbol de prueba y del diagnóstico guardados
%% por el metaintérprete:
%%
%%   - ¿cómo llegaste a esa conclusión?   -> explicar/0, explicar/1
%%   - ¿qué pasos seguiste?               -> pasos/0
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
%% ¿Qué pasos siguió?
%% ---------------------------------------------------------------------

%% pasos
%
%  Muestra la secuencia numerada de los pasos de la inferencia que
%  condujo a la última conclusión exitosa.

pasos :-
    (   ultima_explicacion(Arbol)
    ->  linea,
        format('~nPASOS DE LA INFERENCIA~n', []),
        linea,
        pasos_aux(Arbol, 1, _)
    ;   format('~nTodavía no hay una consulta exitosa.~n', [])
    ).

%% pasos_aux(+Nodo, +Numero, -Siguiente)
%
%  Describe un nodo del árbol como un paso numerado. Siguiente es el
%  número que corresponde al paso posterior.

pasos_aux(regla(Objetivo, Cuerpo, Hijos), Numero, Siguiente) :-
    format('~w. Se aplica la regla:~n', [Numero]),
    imprimir_regla(Objetivo, Cuerpo),
    Numero0 is Numero + 1,
    pasos_hijos(Hijos, Numero0, Siguiente).

pasos_aux(hecho(Objetivo), Numero, Siguiente) :-
    format('~w. Hecho conocido: ', [Numero]),
    imprimir_objetivo(Objetivo),
    nl,
    Siguiente is Numero + 1.

pasos_aux(builtin(Objetivo), Numero, Siguiente) :-
    format('~w. Se verifica: ', [Numero]),
    imprimir_objetivo(Objetivo),
    nl,
    Siguiente is Numero + 1.

pasos_aux(respuesta(Pregunta, Respuesta), Numero, Siguiente) :-
    (   pregunta(Pregunta, Texto)
    ->  true
    ;   Texto = Pregunta
    ),
    format('~w. Se pregunta: ~w~n', [Numero, Texto]),
    format('     Respuesta: ~w~n', [Respuesta]),
    Siguiente is Numero + 1.

pasos_aux(true, Numero, Numero) :- !.

pasos_aux(conj(A, B), Numero, Siguiente) :-
    pasos_aux(A, Numero, Numero0),
    pasos_aux(B, Numero0, Siguiente).

%% pasos_hijos(+Hijos, +Numero, -Siguiente)
%
%  Numera los hijos de una regla a partir de Numero.

pasos_hijos([], Numero, Numero).

pasos_hijos([Hijo | Hijos], Numero, Siguiente) :-
    pasos_aux(Hijo, Numero, Numero0),
    pasos_hijos(Hijos, Numero0, Siguiente).

%% ---------------------------------------------------------------------
%% Impresión de reglas
%% ---------------------------------------------------------------------

%% imprimir_regla(+Cabeza, +Cuerpo)
%
%  Imprime una regla en formato Cabeza :- Cuerpo, con una condición
%% por línea.

imprimir_regla(Cabeza, Cuerpo) :-
    format('     ', []),
    imprimir_objetivo(Cabeza),
    format(' :-~n', []),
    imprimir_cuerpo(Cuerpo, '       ').

%% imprimir_cuerpo(+Cuerpo, +Sangria)
%
%  Imprime las condiciones de un cuerpo, una por línea.

imprimir_cuerpo((A, B), Sangria) :- !,
    imprimir_cuerpo(A, Sangria),
    imprimir_cuerpo(B, Sangria).

imprimir_cuerpo(true, _) :- !.

imprimir_cuerpo(Objetivo, Sangria) :-
    format('~w- ', [Sangria]),
    imprimir_objetivo(Objetivo),
    nl.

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
