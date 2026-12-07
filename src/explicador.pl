%% =====================================================================
%% Módulo de explicaciones
%%
%% Responde, a partir del árbol de prueba, del contexto de las
%% preguntas y del diagnóstico guardados por el metaintérprete:
%%
%%   - ¿cómo llegaste a esa conclusión?   -> explicar/0, explicar/1
%%   - ¿qué pasos seguiste?               -> pasos/0
%%   - ¿por qué me preguntas esto?        -> porque. durante la pregunta
%%   - ¿por qué se preguntó X?            -> por_que/1, por_que_ultima/0
%%   - ¿qué preguntas me hiciste?         -> preguntas_hechas/0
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
%% ¿Por qué se preguntó algo?
%%
%% El contexto de una pregunta es la lista de marcos que el
%% metaintérprete registró cuando la hizo:
%%
%%   marco(Regla, Cuerpo, Indice, Total)
%%
%% Cada marco dice en qué condición, de qué regla, se estaba
%% evaluando. La lista, leída de arriba hacia abajo, forma la cadena
%% de objetivos que llega hasta la consulta principal.
%% ---------------------------------------------------------------------

%% por_que(+Entrada)
%
%  Explica por qué se preguntó Entrada, que puede ser el
%  identificador de la pregunta o su texto exacto.

por_que(Entrada) :-
    (   resolver_pregunta(Entrada, Id, Respuesta, Contexto)
    ->  linea,
        format('~nPOR QUÉ SE PREGUNTÓ~n', []),
        linea,
        (   pregunta(Id, Texto)
        ->  true
        ;   Texto = Id
        ),
        format('Pregunta: ~w~n', [Texto]),
        format('Respuesta: ~w~n~n', [Respuesta]),
        mostrar_contexto(Contexto)
    ;   format('No se preguntó ~w en esta sesión.~n', [Entrada])
    ).

%% resolver_pregunta(+Entrada, -Id, -Respuesta, -Contexto)
%
%  Resuelve la entrada de por_que/1 a la pregunta registrada. La
%  entrada puede ser el identificador o el texto de la pregunta, como
%  átomo o como cadena.

resolver_pregunta(Entrada, Id, Respuesta, Contexto) :-
    (   pregunta_hecha(Entrada, Respuesta0, Contexto0)
    ->  Id = Entrada,
        Respuesta = Respuesta0,
        Contexto = Contexto0
    ;   pregunta(Id0, Texto0),
        a_cadena(Texto0, CadenaTexto),
        a_cadena(Entrada, CadenaEntrada),
        CadenaTexto == CadenaEntrada,
        pregunta_hecha(Id0, Respuesta0, Contexto0)
    ->  Id = Id0,
        Respuesta = Respuesta0,
        Contexto = Contexto0
    ).

%% a_cadena(+Texto, -Cadena)
%
%  Convierte un texto, átomo o cadena, a una cadena.

a_cadena(Texto, Cadena) :-
    (   string(Texto)
    ->  Cadena = Texto
    ;   atom_string(Texto, Cadena)
    ).

%% por_que_ultima
%
%  Explica por qué se hizo la última pregunta de la sesión.

por_que_ultima :-
    findall(Pregunta, pregunta_hecha(Pregunta, _, _), Preguntas),
    (   Preguntas == []
    ->  format('Todavía no se ha hecho ninguna pregunta.~n', [])
    ;   reverse(Preguntas, [Ultima | _]),
        por_que(Ultima)
    ).

%% mostrar_contexto(+Contexto)
%
%  Muestra la cadena de reglas y condiciones que llevó a una
%% pregunta, desde el marco más cercano hasta el objetivo principal.

mostrar_contexto(Contexto) :-
    mostrar_contexto(Contexto, 1).

mostrar_contexto([], _) :-
    format('Esta pregunta es el objetivo principal de la consulta.~n', []).

mostrar_contexto([marco(Padre, Cuerpo, Indice, Total) | Resto], Numero) :-
    (   Numero =:= 1
    ->  format('~n~w. La pregunta es la condición ~w de ~w de la regla:~n',
               [Numero, Indice, Total])
    ;   format('~n~w. El objetivo anterior es la condición ~w de ~w de la regla:~n',
               [Numero, Indice, Total])
    ),
    imprimir_regla(Padre, Cuerpo),
    Numero0 is Numero + 1,
    (   Resto == []
    ->  nl,
        imprimir_objetivo(Padre),
        format(' es el objetivo principal de la consulta.~n', [])
    ;   mostrar_contexto(Resto, Numero0)
    ).

%% ---------------------------------------------------------------------
%% Comandos durante una pregunta
%%
%% El metaintérprete acepta porque, como y ayuda como respuestas. Al
%% recibir uno, llama aquí para mostrar la explicación y vuelve a
%% preguntar.
%% ---------------------------------------------------------------------

%% mostrar_porque(+Contexto)
%
%  Responde "¿por qué me preguntas esto?" para la pregunta actual.

mostrar_porque(Contexto) :-
    linea,
    format('~n¿POR QUÉ TE PREGUNTO ESTO?~n', []),
    linea,
    mostrar_contexto(Contexto).

%% mostrar_como(+Contexto)
%
%  Responde "¿cómo llegué hasta esta pregunta?".

mostrar_como(Contexto) :-
    linea,
    format('~n¿CÓMO LLEGUÉ HASTA ESTA PREGUNTA?~n', []),
    linea,
    mostrar_contexto(Contexto).

%% mostrar_ayuda_pregunta
%
%  Lista las respuestas y comandos válidos durante una pregunta.

mostrar_ayuda_pregunta :-
    format('~nRespuestas válidas:~n', []),
    format('  si.       la condición se cumple~n', []),
    format('  no.       la condición no se cumple~n', []),
    format('  no_se.    no está seguro; se trata como no confirmada~n', []),
    format('  porque.   explica por qué se hace esta pregunta~n', []),
    format('  como.     muestra la cadena de objetivos hasta esta pregunta~n', []),
    format('  ayuda.    muestra esta ayuda~n', []).

%% ---------------------------------------------------------------------
%% ¿Qué preguntas me hiciste?
%% ---------------------------------------------------------------------

%% preguntas_hechas
%
%  Lista las preguntas que se hicieron en la sesión y las respuestas
%% que dio el usuario.

preguntas_hechas :-
    findall(Pregunta-Respuesta,
            pregunta_hecha(Pregunta, Respuesta, _),
            Pares),
    (   Pares == []
    ->  format('Todavía no se ha hecho ninguna pregunta.~n', [])
    ;   linea,
        format('~nPREGUNTAS Y RESPUESTAS~n', []),
        linea,
        preguntas_hechas_aux(Pares, 1)
    ).

preguntas_hechas_aux([], _).

preguntas_hechas_aux([Pregunta-Respuesta | Resto], Numero) :-
    (   pregunta(Pregunta, Texto)
    ->  true
    ;   Texto = Pregunta
    ),
    format('~w. ~w~n   Respuesta: ~w~n', [Numero, Texto, Respuesta]),
    Numero0 is Numero + 1,
    preguntas_hechas_aux(Resto, Numero0).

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
