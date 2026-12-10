%% =====================================================================
%% Pruebas del explicador
%%
%% Ejecutar con:
%%   make test
%%
%% Cobertura:
%%   - explicar/0 y explicar/1;
%%   - pasos/0;
%%   - por_que/1 y por_que_ultima/0;
%%   - preguntas_hechas/0;
%%   - comandos de ayuda durante las preguntas.
%% =====================================================================

:- use_module(library(plunit)).

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/../src/metainterprete.pl'], Motor),
   ensure_loaded(Motor),
   atomic_list_concat([Directorio, '/../src/conocimiento.pl'], Conocimiento),
   ensure_loaded(Conocimiento),
   atomic_list_concat([Directorio, '/../src/explicador.pl'], Explicador),
   ensure_loaded(Explicador),
   atomic_list_concat([Directorio, '/utiles.pl'], Utiles),
   ensure_loaded(Utiles).

:- begin_tests(explicaciones).

%% --- Explicaciones ----------------------------------------------------

test(explicar_sin_consulta_previa, [setup(reiniciar), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), explicar),
    contiene(Texto, "Todavía no hay una consulta exitosa").

test(explicar_muestra_la_conclusion, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), explicar),
    contiene(Texto, "CÓMO LLEGUÉ A LA CONCLUSIÓN"),
    contiene(Texto, "fuente_defectuosa"),
    contiene(Texto, "Fuente de alimentación defectuosa").

test(explicar_muestra_las_preguntas, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), explicar),
    contiene(Texto,
             "¿La PC no enciende al presionar el botón de encendido?"),
    contiene(Texto, "Respuesta: si").

test(explicar_subarbol_de_una_pregunta,
     [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), explicar(preguntar(pc_no_enciende))),
    contiene(Texto, "EXPLICACIÓN DE"),
    contiene(Texto, "Respuesta: si").

test(explicar_subarbol_del_diagnostico,
     [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), explicar(diagnostico(fuente_defectuosa))),
    contiene(Texto, "EXPLICACIÓN DE"),
    contiene(Texto, "prueba(fuente_sustituta_ok)").

test(explicar_objetivo_inexistente,
     [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), explicar(no_existe(x))),
    contiene(Texto, "No se encontró").

test(subarbol_encuentra_la_respuesta,
     [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    ultima_explicacion(Arbol),
    once(subarbol(Arbol, preguntar(pc_no_enciende),
                  respuesta(pc_no_enciende, si))).

%% --- Pasos de la inferencia -------------------------------------------

test(pasos_sin_consulta_previa, [setup(reiniciar), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), pasos),
    contiene(Texto, "Todavía no hay una consulta exitosa").

test(pasos_muestra_las_reglas, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), pasos),
    contiene(Texto, "PASOS DE LA INFERENCIA"),
    contiene(Texto, "Se aplica la regla"),
    contiene(Texto, "diagnostico(fuente_defectuosa)").

test(pasos_muestra_las_preguntas, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), pasos),
    contiene(Texto,
             "Se pregunta: ¿La PC no enciende al presionar el botón de encendido?"),
    contiene(Texto, "Respuesta: si").

test(pasos_numera_sin_saltos, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    ultima_explicacion(Arbol),
    pasos_aux(Arbol, 1, Siguiente),
    Siguiente == 8.

%% --- Por qué se preguntó ----------------------------------------------

test(por_que_por_id, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), por_que(led_placa_apagado)),
    contiene(Texto, "POR QUÉ SE PREGUNTÓ"),
    contiene(Texto, "¿El LED de la placa madre permanece apagado?"),
    contiene(Texto, "Respuesta: si"),
    contiene(Texto, "diagnostico(fuente_defectuosa)"),
    contiene(Texto, "es el objetivo principal de la consulta").

test(por_que_por_texto, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto),
                   por_que("¿Al probar con otra fuente, la PC enciende?")),
    contiene(Texto, "POR QUÉ SE PREGUNTÓ"),
    contiene(Texto, "fuente_sustituta_ok").

test(por_que_pregunta_no_hecha, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), por_que(sin_red)),
    contiene(Texto, "No se preguntó").

test(por_que_ultima, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), por_que_ultima),
    contiene(Texto, "POR QUÉ SE PREGUNTÓ"),
    contiene(Texto, "¿Al probar con otra fuente, la PC enciende?").

test(por_que_sin_preguntas, [setup(reiniciar), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), por_que_ultima),
    contiene(Texto, "Todavía no se ha hecho ninguna pregunta").

test(preguntas_hechas_lista, [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), preguntas_hechas),
    contiene(Texto, "PREGUNTAS Y RESPUESTAS"),
    contiene(Texto,
             "1. ¿La PC no enciende al presionar el botón de encendido?"),
    contiene(Texto,
             "4. ¿Al probar con otra fuente, la PC enciende?").

test(preguntas_hechas_sin_preguntas, [setup(reiniciar), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), preguntas_hechas),
    contiene(Texto, "Todavía no se ha hecho ninguna pregunta").

test(contexto_de_la_ultima_condicion,
     [setup(consultar_fuente(_)), cleanup(reiniciar)]) :-
    pregunta_hecha(fuente_sustituta_ok, si, Contexto),
    Contexto = [marco(prueba(fuente_sustituta_ok), _, 1, 1),
                marco(diagnostico(fuente_defectuosa), _, 3, 3)].

%% --- Comandos durante las preguntas -----------------------------------

test(comando_porque_durante_la_consulta,
     [setup(preparar_entrada("si\nno\nporque\nsi\nsi\n")),
      cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto), once(metaV(diagnostico(Falla), [], _))),
    Falla == fuente_defectuosa,
    contiene(Texto, "¿POR QUÉ TE PREGUNTO ESTO?"),
    contiene(Texto, "¿El LED de la placa madre permanece apagado?"),
    contiene(Texto, "es el objetivo principal de la consulta").

test(comando_ayuda_durante_la_pregunta,
     [setup(preparar_entrada("ayuda\nsi\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto), metaV(preguntar(pc_no_enciende))),
    contiene(Texto, "Respuestas válidas:"),
    contiene(Texto, "porque.   explica por qué se hace esta pregunta"),
    \+ contiene(Texto, "como."),
    respuesta(pc_no_enciende, si).

test(comando_acepta_variantes,
     [setup(preparar_entrada("POR QUE.\nSI\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(_), metaV(preguntar(pc_no_enciende))),
    respuesta(pc_no_enciende, si).

:- end_tests(explicaciones).
