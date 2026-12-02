%% =====================================================================
%% Base de conocimiento: DiagnoPC
%%
%% Sistema experto para diagnóstico de fallas de PC.
%%
%% Todo se carga en el módulo `user` para que clause/2 y el
%% metaintérprete trabajen sin complicaciones de módulos.
%%
%% Convenciones:
%%   - sintoma(X):     síntoma principal observado por el usuario.
%%   - prueba(X):      prueba o verificación adicional.
%%   - diagnostico(X): conclusión del sistema.
%%   - pregunta(X, Texto): texto que se muestra al usuario.
%%
%% El predicado preguntar/1 es un meta-objetivo: lo intercepta el
%% metaintérprete para preguntar, registrar la respuesta y reutilizarla.
%% =====================================================================

%% Si alguien llama preguntar/1 fuera del metaintérprete, se avisa.
preguntar(_) :-
    throw(error(preguntar_fuera_del_metainterprete, preguntar/1)).

%% ---------------------------------------------------------------------
%% Preguntas
%% ---------------------------------------------------------------------

% Síntomas principales (punto de entrada al diagnóstico)
pregunta(pc_no_enciende,
         '¿La PC no enciende al presionar el botón de encendido?').
pregunta(enciende_sin_video,
         '¿La PC enciende (luces o ventiladores) pero no muestra imagen?').
pregunta(se_reinicia_solo,
         '¿La PC se reinicia o se apaga sola después de un tiempo?').
pregunta(sin_red,
         '¿No hay conexión a Internet o la red falla?').

% Energía
pregunta(led_placa_apagado,
         '¿El LED de la placa madre permanece apagado?').
pregunta(fuente_sustituta_ok,
         '¿Al probar con otra fuente, la PC enciende?').

% Video
pregunta(pitidos_memoria,
         '¿Escucha pitidos repetidos al encender?').
pregunta(otro_modulo_ram_ok,
         '¿Al probar otro módulo de RAM, aparece imagen?').
pregunta(ram_reasentada_ok,
         '¿Al limpiar y reasentar la RAM, aparece imagen?').

% Estabilidad térmica
pregunta(temperatura_alta,
         '¿La temperatura del CPU supera los 80 °C?').
pregunta(limpieza_termica_ok,
         '¿Al limpiar y cambiar la pasta térmica, el equipo se estabiliza?').
pregunta(ventilador_obstruido,
         '¿El ventilador del CPU está lleno de polvo o no gira bien?').

% Red
pregunta(otros_dispositivos_red_ok,
         '¿Otros dispositivos se conectan bien a la misma red?').
pregunta(cable_ethernet_ok,
         '¿Con cable Ethernet la conexión funciona?').

%% ---------------------------------------------------------------------
%% Síntomas principales
%% ---------------------------------------------------------------------

sintoma(pc_no_enciende) :- preguntar(pc_no_enciende).
sintoma(enciende_sin_video) :- preguntar(enciende_sin_video).
sintoma(se_reinicia_solo) :- preguntar(se_reinicia_solo).
sintoma(sin_red) :- preguntar(sin_red).

%% ---------------------------------------------------------------------
%% Pruebas y verificaciones
%% ---------------------------------------------------------------------

prueba(led_placa_apagado) :- preguntar(led_placa_apagado).
prueba(fuente_sustituta_ok) :- preguntar(fuente_sustituta_ok).

prueba(pitidos_memoria) :- preguntar(pitidos_memoria).
prueba(otro_modulo_ram_ok) :- preguntar(otro_modulo_ram_ok).
prueba(ram_reasentada_ok) :- preguntar(ram_reasentada_ok).

prueba(temperatura_alta) :- preguntar(temperatura_alta).
prueba(limpieza_termica_ok) :- preguntar(limpieza_termica_ok).
prueba(ventilador_obstruido) :- preguntar(ventilador_obstruido).

prueba(otros_dispositivos_red_ok) :- preguntar(otros_dispositivos_red_ok).
prueba(cable_ethernet_ok) :- preguntar(cable_ethernet_ok).

%% ---------------------------------------------------------------------
%% Diagnósticos
%%
%% El orden de las cláusulas importa: Prolog las prueba de arriba a
%% abajo. Las preguntas ya respondidas se reutilizan, por lo que el
%% usuario no tiene que contestar dos veces lo mismo.
%% ---------------------------------------------------------------------

% --- Energía ---------------------------------------------------------

diagnostico(fuente_defectuosa) :-
    sintoma(pc_no_enciende),
    prueba(led_placa_apagado),
    prueba(fuente_sustituta_ok).

% --- Video -----------------------------------------------------------

diagnostico(ram_defectuosa) :-
    sintoma(enciende_sin_video),
    prueba(pitidos_memoria),
    prueba(otro_modulo_ram_ok).
diagnostico(ram_defectuosa) :-
    sintoma(enciende_sin_video),
    prueba(ram_reasentada_ok).

% --- Estabilidad térmica ---------------------------------------------

diagnostico(sobrecalentamiento) :-
    sintoma(se_reinicia_solo),
    prueba(temperatura_alta),
    prueba(limpieza_termica_ok).
diagnostico(sobrecalentamiento) :-
    sintoma(se_reinicia_solo),
    prueba(ventilador_obstruido),
    prueba(limpieza_termica_ok).

% --- Red -------------------------------------------------------------

diagnostico(red_wifi) :-
    sintoma(sin_red),
    prueba(otros_dispositivos_red_ok),
    prueba(cable_ethernet_ok).

%% ---------------------------------------------------------------------
%% Etiquetas legibles para los diagnósticos
%% ---------------------------------------------------------------------

etiqueta(fuente_defectuosa,
         'Fuente de alimentación defectuosa').
etiqueta(ram_defectuosa,
         'Memoria RAM defectuosa o mal asentada').
etiqueta(sobrecalentamiento,
         'Sobrecalentamiento del CPU').
etiqueta(red_wifi,
         'Problema del adaptador o de la configuración WiFi').

%% ---------------------------------------------------------------------
%% Recomendaciones
%% ---------------------------------------------------------------------

recomendacion(fuente_defectuosa,
              'Reemplace la fuente por una certificada 80 Plus y de potencia suficiente.').
recomendacion(ram_defectuosa,
              'Limpie los contactos, pruebe módulo por módulo y reemplace el defectuoso.').
recomendacion(sobrecalentamiento,
              'Limpie ventiladores y disipadores, cambie la pasta térmica y mejore el flujo de aire.').
recomendacion(red_wifi,
              'Revise la configuración inalámbrica, la señal y el adaptador WiFi.').
