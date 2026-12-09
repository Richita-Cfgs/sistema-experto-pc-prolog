%% =====================================================================
%% Pruebas del proyecto DiagnoPC
%%
%% Ejecutar con:
%%   make test
%%
%% Cobertura:
%%   - metaintérprete vainilla;
%%   - preguntas al usuario y caché de respuestas;
%%   - comandos de ayuda durante las preguntas;
%%   - árbol de prueba y contexto de las preguntas;
%%   - explicaciones del árbol de prueba, los pasos y el contexto;
%%   - base de conocimiento con cuatro diagnósticos;
%%   - interfaz de consola.
%% =====================================================================

:- use_module(library(plunit)).

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/../src/metainterprete.pl'], Motor),
   ensure_loaded(Motor),
   atomic_list_concat([Directorio, '/../src/conocimiento.pl'], Conocimiento),
   ensure_loaded(Conocimiento),
   atomic_list_concat([Directorio, '/../src/explicador.pl'], Explicador),
   ensure_loaded(Explicador),
   atomic_list_concat([Directorio, '/../src/main.pl'], Principal),
   ensure_loaded(Principal).

%% ---------------------------------------------------------------------
%% Base de conocimiento de juguete
%%
%% Sirve para probar el motor sin depender todavía de la base de
%% conocimiento del dominio.
%% ---------------------------------------------------------------------

padre(juan, maria).
padre(maria, ana).
padre(ana, luis).

abuelo(X, Z) :-
    padre(X, Y),
    padre(Y, Z).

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

:- begin_tests(diagnopc).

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

%% --- Árbol de prueba y contexto --------------------------------------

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

test(arbol_diagnostico_contiene_respuesta,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(Falla), [], Arbol)),
    Falla == fuente_defectuosa,
    once(sub_term(respuesta(pc_no_enciende, si), Arbol)).

test(arbol_diagnostico_contiene_regla,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(_), [], Arbol)),
    once(sub_term(regla(diagnostico(fuente_defectuosa), _, _), Arbol)).

test(contexto_de_pregunta, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(_), [], _Arbol)),
    pregunta_hecha(pc_no_enciende, si, Contexto),
    Contexto = [marco(_, _, _, _) | _],
    member(marco(diagnostico(_), _, 1, 3), Contexto).

test(pregunta_cacheada_un_solo_registro,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(pc_no_enciende, si),
    metaV(preguntar(pc_no_enciende), [], _),
    metaV(preguntar(pc_no_enciende), [], _),
    findall(Contexto, pregunta_hecha(pc_no_enciende, si, Contexto), Contextos),
    length(Contextos, 1).

test(preguntas_sin_duplicados, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(_), [], _Arbol)),
    findall(Pregunta, pregunta_hecha(Pregunta, _, _), Preguntas),
    sort(Preguntas, Unicas),
    length(Preguntas, Total),
    length(Unicas, Total).

test(guardar_resultado, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(Falla), [], Arbol)),
    guardar_resultado(Falla, Arbol),
    ultimo_diagnostico(fuente_defectuosa),
    ultima_explicacion(Arbol).

test(reiniciar_limpia_la_sesion,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    fijar_respuesta(pc_no_enciende, si),
    assertz(pregunta_hecha(pc_no_enciende, si, [])),
    assertz(ultima_explicacion(arbol)),
    assertz(ultimo_diagnostico(fuente_defectuosa)),
    reiniciar,
    \+ respuesta(_, _),
    \+ pregunta_hecha(_, _, _),
    \+ ultima_explicacion(_),
    \+ ultimo_diagnostico(_).

test(pregunta_no_instanciada,
     [throws(error(instantiation_error, metaV/3))]) :-
    metaV(preguntar(_), [], _).

%% --- Normalización de la respuesta -----------------------------------

test(normaliza_si) :-
    normalizar_respuesta('SI', si).

test(normaliza_no_se_con_espacio) :-
    normalizar_respuesta('no se', no_se).

test(normaliza_con_punto_final) :-
    normalizar_respuesta('si.', si).

test(normaliza_desconocida, [fail]) :-
    normalizar_respuesta('quiza', _).

%% --- Base de conocimiento del dominio --------------------------------

test(diagnostico_fuente, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == fuente_defectuosa.

test(diagnostico_ram, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(enciende_sin_video, si),
    fijar_respuesta(pitidos_memoria, si),
    fijar_respuesta(otro_modulo_ram_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == ram_defectuosa.

test(diagnostico_ram_reasentada, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(enciende_sin_video, si),
    fijar_respuesta(ram_reasentada_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == ram_defectuosa.

test(diagnostico_sobrecalentamiento, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(se_reinicia_solo, si),
    fijar_respuesta(temperatura_alta, si),
    fijar_respuesta(limpieza_termica_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == sobrecalentamiento.

test(diagnostico_sobrecalentamiento_ventilador,
     [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(se_reinicia_solo, si),
    fijar_respuesta(ventilador_obstruido, si),
    fijar_respuesta(limpieza_termica_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == sobrecalentamiento.

test(diagnostico_red_wifi, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(sin_red, si),
    fijar_respuesta(otros_dispositivos_red_ok, si),
    fijar_respuesta(cable_ethernet_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == red_wifi.

test(diagnostico_cable_alimentacion, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(cable_alimentacion_danado, si),
    fijar_respuesta(otro_toma_cable_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == cable_alimentacion_defectuoso.

test(diagnostico_boton_encendido, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_encendido, si),
    fijar_respuesta(puente_pines_enciende, si),
    once(metaV(diagnostico(Falla))),
    Falla == boton_encendido_defectuoso.

test(diagnostico_gpu, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(enciende_sin_video, si),
    fijar_respuesta(video_onboard_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == gpu_defectuosa.

test(diagnostico_monitor, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(enciende_sin_video, si),
    fijar_respuesta(monitor_no_funciona_otro_equipo, si),
    once(metaV(diagnostico(Falla))),
    Falla == monitor_o_cable_video.

test(diagnostico_cable_video, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(enciende_sin_video, si),
    fijar_respuesta(cable_video_danado, si),
    once(metaV(diagnostico(Falla))),
    Falla == monitor_o_cable_video.

test(diagnostico_fuente_insuficiente, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(se_reinicia_solo, si),
    fijar_respuesta(reinicio_bajo_carga, si),
    fijar_respuesta(fuente_generica_baja, si),
    once(metaV(diagnostico(Falla))),
    Falla == fuente_insuficiente.

test(diagnostico_disco, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(no_arranca_so, si),
    fijar_respuesta(ruido_disco, si),
    fijar_respuesta(smart_errores, si),
    once(metaV(diagnostico(Falla))),
    Falla == disco_defectuoso.

test(diagnostico_disco_pantalla_azul, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pantalla_azul, si),
    fijar_respuesta(smart_errores, si),
    once(metaV(diagnostico(Falla))),
    Falla == disco_defectuoso.

test(diagnostico_so_corrupto, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(no_arranca_so, si),
    fijar_respuesta(disco_detectado_bios, si),
    fijar_respuesta(reparacion_inicio_falla, si),
    once(metaV(diagnostico(Falla))),
    Falla == so_corrupto.

test(diagnostico_malware, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(va_lento, si),
    fijar_respuesta(uso_cpu_alto, si),
    fijar_respuesta(antivirus_detecta, si),
    once(metaV(diagnostico(Falla))),
    Falla == malware.

test(diagnostico_ram_insuficiente, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(va_lento, si),
    fijar_respuesta(ram_menor_8gb, si),
    fijar_respuesta(muchas_pestanas_programas, si),
    once(metaV(diagnostico(Falla))),
    Falla == ram_insuficiente.

test(diagnostico_disco_mecanico_lento, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(va_lento, si),
    fijar_respuesta(disco_hdd, si),
    fijar_respuesta(ssd_mejora, si),
    once(metaV(diagnostico(Falla))),
    Falla == disco_mecanico_lento.

test(diagnostico_driver_red, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(sin_red, si),
    fijar_respuesta(adaptador_red_error, si),
    fijar_respuesta(driver_red_ok, si),
    once(metaV(diagnostico(Falla))),
    Falla == driver_red.

test(diagnostico_usb_controlador, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(perifericos_fallan, si),
    fijar_respuesta(usb_varios_puertos_fallan, si),
    fijar_respuesta(usb_error_sistema, si),
    once(metaV(diagnostico(Falla))),
    Falla == usb_controlador.

test(diagnostico_ventilador_defectuoso, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(ruido_anormal, si),
    fijar_respuesta(ruido_ventilador, si),
    fijar_respuesta(ventilador_no_gira, si),
    once(metaV(diagnostico(Falla))),
    Falla == ventilador_defectuoso.

test(sin_diagnostico, [setup(reiniciar), cleanup(reiniciar), fail]) :-
    responder_todo(no),
    metaV(diagnostico(_)).

test(preguntar_fuera_del_metainterprete,
     [throws(error(preguntar_fuera_del_metainterprete, preguntar/1))]) :-
    preguntar(pc_no_enciende).

test(preguntas_definidas) :-
    forall(( clause(sintoma(_), CuerpoSintoma),
             sub_term(preguntar(Sintoma), CuerpoSintoma),
             ground(Sintoma)
           ),
           pregunta(Sintoma, _)),
    forall(( clause(prueba(_), CuerpoPrueba),
             sub_term(preguntar(Prueba), CuerpoPrueba),
             ground(Prueba)
           ),
           pregunta(Prueba, _)).

test(etiquetas_definidas) :-
    forall(( clause(diagnostico(Falla), _),
             ground(Falla)
           ),
           etiqueta(Falla, _)).

test(recomendaciones_definidas) :-
    forall(( clause(diagnostico(Falla), _),
             ground(Falla)
           ),
           recomendacion(Falla, _)).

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

%% --- Interfaz de consola ----------------------------------------------

test(iniciar_concluye_diagnostico,
     [setup(preparar_entrada("si\nsi\nsi\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto), iniciar),
    ultimo_diagnostico(cable_alimentacion_defectuoso),
    ultima_explicacion(_),
    contiene(Texto, "DiagnoPC: sistema experto de diagnóstico de PC"),
    contiene(Texto, "DIAGNÓSTICO PROBABLE"),
    contiene(Texto, "Cable o toma de alimentación defectuosa"),
    contiene(Texto, "Revise y reemplace el cable o la toma de alimentación").

test(iniciar_sin_diagnostico_con_no_se,
     [setup(preparar_entrada("no_se\nno\nno\nno\n")),
      cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto), iniciar),
    contiene(Texto, "NO SE PUDO DETERMINAR UN DIAGNÓSTICO"),
    contiene(Texto, "Hubo respuestas \"no_se\" en:"),
    contiene(Texto, "¿La PC no enciende al presionar el botón de encendido?").

test(iniciar_sin_diagnostico_sin_no_se,
     [setup(preparar_entrada("no\nno\nno\nno\n")),
      cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto), iniciar),
    contiene(Texto, "NO SE PUDO DETERMINAR UN DIAGNÓSTICO"),
    \+ contiene(Texto, "Hubo respuestas").

test(iniciar_muestra_el_menu,
     [setup(preparar_entrada("si\nsi\nsi\n")), cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto), iniciar),
    contiene(Texto, "Comandos disponibles:"),
    contiene(Texto, "explicar."),
    contiene(Texto, "preguntas_hechas.").

test(ayuda_general, [setup(reiniciar), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), ayuda),
    contiene(Texto, "AYUDA"),
    contiene(Texto, "iniciar."),
    contiene(Texto, "demo."),
    contiene(Texto, "explicar(Objetivo)."),
    contiene(Texto, "reiniciar.").

test(demo_muestra_el_diagnostico, [setup(reiniciar), cleanup(reiniciar)]) :-
    with_output_to(string(Texto), demo),
    ultimo_diagnostico(fuente_defectuosa),
    ultima_explicacion(_),
    contiene(Texto, "DIAGNÓSTICO PROBABLE"),
    contiene(Texto, "Fuente de alimentación defectuosa"),
    contiene(Texto, "CÓMO LLEGUÉ A LA CONCLUSIÓN").

:- end_tests(diagnopc).
