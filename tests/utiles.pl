%% =====================================================================
%% Utilidades compartidas por los módulos de pruebas
%%
%% Debe cargarse después de los módulos de src/: aquí solo se definen
%% predicados de apoyo para las pruebas, sin casos de prueba.
%% =====================================================================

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

%% ---------------------------------------------------------------------
%% Consulta de ejemplo
%%
%% Ejecuta una consulta que concluye fuente_defectuosa y guarda el
%% resultado, para usar en las pruebas de las explicaciones.
%% ---------------------------------------------------------------------

consultar_fuente(Arbol) :-
    reiniciar,
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(Falla), [], Arbol)),
    Falla == fuente_defectuosa,
    guardar_resultado(Falla, Arbol).

%% ---------------------------------------------------------------------
%% Verificación de texto
%%
%% Verdadero si Frase aparece dentro de Texto.
%% ---------------------------------------------------------------------

contiene(Texto, Frase) :-
    once(sub_string(Texto, _, _, _, Frase)).
