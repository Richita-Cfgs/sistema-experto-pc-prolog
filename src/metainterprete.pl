%% =====================================================================
%% Metaintérprete vainilla
%%
%% Basado en el metaintérprete presentado en la Conferencia 6:
%%
%%   metaV((Obj1, Obj2)) :- !, metaV(Obj1), metaV(Obj2).
%%   metaV(Obj) :-
%%       functor(Obj, Predicado, Aridad),
%%       functor(ObjN, Predicado, Aridad),
%%       predicate_property(ObjN, built_in), !,
%%       call(Obj).
%%   metaV(Obj) :- clause(Obj, Cuerpo), metaV(Cuerpo).
%%
%% Esta primera versión es intencionalmente fiel al original. En los
%% siguientes hitos se extiende con preguntas al usuario, contexto y
%% árbol de prueba.
%%
%% Limitaciones deliberadas:
%%   - No reinterpreta !/0, \+/1, ;/2, ->/2 ni call/1 dentro de los
%%     cuerpos de las reglas.
%%   - La base de conocimiento debe formularse sin esas construcciones.
%%
%% Sin :- module(...) a propósito: el metaintérprete usa clause/2 sobre
%% las cláusulas cargadas en el módulo user.
%% =====================================================================

%% metaV(+Objetivo)
%
%  Demuestra Objetivo usando las cláusulas del programa cargado.
%  El objetivo puede ser un hecho, una regla o una conjunción.

metaV((Objetivo1, Objetivo2)) :- !,
    metaV(Objetivo1),
    metaV(Objetivo2).

metaV(Objetivo) :-
    functor(Objetivo, Predicado, Aridad),
    functor(ObjetivoN, Predicado, Aridad),
    predicate_property(ObjetivoN, built_in), !,
    call(Objetivo).

metaV(Objetivo) :-
    clause(Objetivo, Cuerpo),
    metaV(Cuerpo).
