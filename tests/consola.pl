%% =====================================================================
%% Pruebas de la interfaz de consola
%%
%% Ejecutar con:
%%   make test
%%
%% Cobertura:
%%   - iniciar/0: diagnóstico, caso sin diagnóstico y menú;
%%   - demo/0;
%%   - ayuda/0.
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
   ensure_loaded(Principal),
   atomic_list_concat([Directorio, '/utiles.pl'], Utiles),
   ensure_loaded(Utiles).

:- begin_tests(consola).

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

%% --- Invariantes de sesión --------------------------------------------

test(dos_consultas_consecutivas,
     [setup(preparar_entrada("si\nsi\nsi\nno_se\nno\nno\nno\n")),
      cleanup(restaurar_entrada)]) :-
    with_output_to(string(Texto1), iniciar),
    ultimo_diagnostico(cable_alimentacion_defectuoso),
    contiene(Texto1, "Cable o toma de alimentación defectuosa"),
    with_output_to(string(Texto2), iniciar),
    \+ ultimo_diagnostico(_),
    contiene(Texto2, "NO SE PUDO DETERMINAR UN DIAGNÓSTICO").

:- end_tests(consola).
