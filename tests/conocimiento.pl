%% =====================================================================
%% Pruebas de la base de conocimiento
%%
%% Ejecutar con:
%%   make test
%%
%% Cobertura:
%%   - alcanzabilidad de los diecisiete diagnósticos y sus variantes;
%%   - caso sin diagnóstico;
%%   - guardas de preguntar/1;
%%   - invariantes: toda pregunta usada tiene texto, todo diagnóstico
%%     tiene etiqueta y recomendación;
%%   - el árbol de prueba contiene las reglas y respuestas del dominio;
%%   - el contexto de una pregunta se registra una sola vez.
%% =====================================================================

:- use_module(library(plunit)).

:- prolog_load_context(directory, Directorio),
   atomic_list_concat([Directorio, '/../src/metainterprete.pl'], Motor),
   ensure_loaded(Motor),
   atomic_list_concat([Directorio, '/../src/conocimiento.pl'], Conocimiento),
   ensure_loaded(Conocimiento),
   atomic_list_concat([Directorio, '/utiles.pl'], Utiles),
   ensure_loaded(Utiles).

:- begin_tests(base).

%% --- Diagnósticos -----------------------------------------------------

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

%% --- Invariantes ------------------------------------------------------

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

%% --- Árbol del dominio ------------------------------------------------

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

%% --- Invariantes de la base -------------------------------------------

test(sin_preguntas_huerfanas) :-
    forall(pregunta(Id, _),
           (   clause(sintoma(_), CuerpoSintoma),
               sub_term(preguntar(Id), CuerpoSintoma)
           ;   clause(prueba(_), CuerpoPrueba),
               sub_term(preguntar(Id), CuerpoPrueba)
           )).

test(diagnostico_determinista, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    findall(Falla, metaV(diagnostico(Falla)), Fallas),
    Fallas == [fuente_defectuosa].

test(arbol_sin_ramas_fallidas, [setup(reiniciar), cleanup(reiniciar)]) :-
    responder_todo(no),
    fijar_respuesta(pc_no_enciende, si),
    fijar_respuesta(led_placa_apagado, si),
    fijar_respuesta(fuente_sustituta_ok, si),
    once(metaV(diagnostico(_), [], Arbol)),
    \+ sub_term(respuesta(cable_alimentacion_danado, _), Arbol),
    \+ sub_term(respuesta(otro_toma_cable_ok, _), Arbol).

:- end_tests(base).
