%% =====================================================================
%% Interfaz de consola de DiagnoPC
%%
%% Carga la base de conocimiento, el metaintérprete y el explicador,
%% y ofrece los puntos de entrada:
%%
%%   - iniciar/0: consulta interactiva completa;
%%   - demo/0:    consulta de ejemplo sin interacción;
%%   - ayuda/0:   lista de los comandos disponibles.
%%
%% Tras el diagnóstico, el menú permite revisar el razonamiento con
%% los comandos del explicador y comenzar una consulta nueva.
%% =====================================================================

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/metainterprete.pl'], Metainterprete),
   atomic_list_concat([Directorio, '/conocimiento.pl'], Conocimiento),
   atomic_list_concat([Directorio, '/explicador.pl'], Explicador),
   ensure_loaded(Metainterprete),
   ensure_loaded(Conocimiento),
   ensure_loaded(Explicador).

%% ---------------------------------------------------------------------
%% Consulta interactiva
%% ---------------------------------------------------------------------

%% iniciar
%
%  Ejecuta una consulta completa: limpia la sesión, hace las
%  preguntas, informa el diagnóstico y muestra el menú de
%  explicaciones.

iniciar :-
    reiniciar,
    mostrar_bienvenida,
    (   once(metaV(diagnostico(Falla), [], Arbol))
    ->  guardar_resultado(Falla, Arbol),
        mostrar_diagnostico(Falla),
        mostrar_menu
    ;   mostrar_sin_diagnostico,
        mostrar_menu
    ).

%% ---------------------------------------------------------------------
%% Demostración automática
%% ---------------------------------------------------------------------

%% demo
%
%  Ejecuta una consulta de ejemplo sin interacción del usuario: fija
%  las respuestas de una falla de fuente de alimentación, muestra el
%  diagnóstico y su explicación.

demo :-
    reiniciar,
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    (   once(metaV(diagnostico(Falla), [], Arbol))
    ->  guardar_resultado(Falla, Arbol),
        mostrar_diagnostico(Falla),
        explicar
    ;   format('~nDemo: no se encontró un diagnóstico.~n', [])
    ).

%% ---------------------------------------------------------------------
%% Mensajes de la interfaz
%% ---------------------------------------------------------------------

mostrar_bienvenida :-
    linea,
    format('~nDiagnoPC: sistema experto de diagnóstico de PC~n', []),
    format('Programación Declarativa - SWI-Prolog~n', []),
    linea,
    format('~nResponda las preguntas con:~n', []),
    format('  si. / no. / no_se.~n', []),
    format('  porque.  para saber por qué se le pregunta~n', []),
    format('  como.    para ver la cadena de objetivos~n', []),
    format('  ayuda.   para ver las opciones~n~n', []).

mostrar_diagnostico(Falla) :-
    linea,
    format('~nDIAGNÓSTICO PROBABLE~n', []),
    linea,
    format('  ~w~n', [Falla]),
    (   etiqueta(Falla, Texto)
    ->  format('  ~w~n', [Texto])
    ;   true
    ),
    (   recomendacion(Falla, Recomendacion)
    ->  format('~nRecomendación:~n  ~w~n', [Recomendacion])
    ;   true
    ).

mostrar_sin_diagnostico :-
    linea,
    format('~nNO SE PUDO DETERMINAR UN DIAGNÓSTICO~n', []),
    linea,
    format('Con las respuestas dadas no se confirmó ninguna regla.~n', []),
    format('Puede ejecutar reiniciar. y probar otra combinación.~n', []),
    (   findall(Pregunta, pregunta_hecha(Pregunta, no_se, _), Preguntas),
        Preguntas \== []
    ->  format('~nHubo respuestas "no_se" en:~n', []),
        imprimir_lista_preguntas(Preguntas)
    ;   true
    ).

imprimir_lista_preguntas([]).

imprimir_lista_preguntas([Pregunta | Resto]) :-
    (   pregunta(Pregunta, Texto)
    ->  true
    ;   Texto = Pregunta
    ),
    format('  - ~w~n', [Texto]),
    imprimir_lista_preguntas(Resto).

mostrar_menu :-
    format('~nComandos disponibles:~n', []),
    format('  explicar.           ¿cómo llegué al diagnóstico?~n', []),
    format('  pasos.              secuencia de pasos~n', []),
    format('  por_que_ultima.     ¿por qué se hizo la última pregunta?~n', []),
    format('  preguntas_hechas.   preguntas y respuestas~n', []),
    format('  reiniciar.          nueva consulta~n', []),
    format('  ayuda.              esta ayuda~n', []).

%% ---------------------------------------------------------------------
%% Ayuda general
%% ---------------------------------------------------------------------

ayuda :-
    linea,
    format('~nAYUDA~n', []),
    linea,
    format('iniciar.            comienza una consulta nueva~n', []),
    format('demo.               ejecuta una consulta de ejemplo~n', []),
    format('explicar.           muestra cómo se llegó al diagnóstico~n', []),
    format('explicar(Objetivo). muestra el subárbol de un objetivo~n', []),
    format('pasos.              muestra la secuencia de pasos~n', []),
    format('por_que_ultima.     explica la última pregunta~n', []),
    format('por_que(Pregunta).  explica una pregunta concreta~n', []),
    format('preguntas_hechas.   lista preguntas y respuestas~n', []),
    format('reiniciar.          limpia la sesión~n', []).
