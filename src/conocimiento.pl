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
pregunta(cable_alimentacion_danado,
         '¿El cable de alimentación está flojo, dañado o huele a quemado?').
pregunta(otro_toma_cable_ok,
         '¿Al cambiar de toma o cable de alimentación, la PC enciende?').
pregunta(led_placa_encendido,
         '¿El LED de la placa madre está encendido aunque la PC no arranque?').
pregunta(puente_pines_enciende,
         '¿Al puentear los pines de encendido de la placa, la PC arranca?').

% Video
pregunta(pitidos_memoria,
         '¿Escucha pitidos repetidos al encender?').
pregunta(otro_modulo_ram_ok,
         '¿Al probar otro módulo de RAM, aparece imagen?').
pregunta(ram_reasentada_ok,
         '¿Al limpiar y reasentar la RAM, aparece imagen?').
pregunta(video_onboard_ok,
         '¿Al conectar el monitor a la salida de video de la placa madre, hay imagen?').
pregunta(monitor_no_funciona_otro_equipo,
         '¿El monitor tampoco funciona en otro equipo?').
pregunta(cable_video_danado,
         '¿El cable de video está flojo o dañado?').

% Estabilidad térmica y eléctrica
pregunta(temperatura_alta,
         '¿La temperatura del CPU supera los 80 °C?').
pregunta(limpieza_termica_ok,
         '¿Al limpiar y cambiar la pasta térmica, el equipo se estabiliza?').
pregunta(ventilador_obstruido,
         '¿El ventilador del CPU está lleno de polvo o no gira bien?').
pregunta(reinicio_bajo_carga,
         '¿Se reinicia al jugar o ejecutar programas exigentes?').
pregunta(fuente_generica_baja,
         '¿La fuente es genérica o de baja potencia para los componentes?').

% Arranque y almacenamiento
pregunta(no_arranca_so,
         '¿La PC enciende pero no carga el sistema operativo?').
pregunta(pantalla_azul,
         '¿Aparece pantalla azul (BSOD) o errores de Windows?').
pregunta(ruido_disco,
         '¿El disco hace clics o ruidos metálicos?').
pregunta(smart_errores,
         '¿La herramienta SMART del disco reporta errores?').
pregunta(disco_detectado_bios,
         '¿La BIOS detecta el disco?').
pregunta(reparacion_inicio_falla,
         '¿La reparación de inicio de Windows falla o no termina?').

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
sintoma(no_arranca_so) :- preguntar(no_arranca_so).
sintoma(pantalla_azul) :- preguntar(pantalla_azul).
sintoma(sin_red) :- preguntar(sin_red).

%% ---------------------------------------------------------------------
%% Pruebas y verificaciones
%% ---------------------------------------------------------------------

prueba(led_placa_apagado) :- preguntar(led_placa_apagado).
prueba(fuente_sustituta_ok) :- preguntar(fuente_sustituta_ok).
prueba(cable_alimentacion_danado) :- preguntar(cable_alimentacion_danado).
prueba(otro_toma_cable_ok) :- preguntar(otro_toma_cable_ok).
prueba(led_placa_encendido) :- preguntar(led_placa_encendido).
prueba(puente_pines_enciende) :- preguntar(puente_pines_enciende).

prueba(pitidos_memoria) :- preguntar(pitidos_memoria).
prueba(otro_modulo_ram_ok) :- preguntar(otro_modulo_ram_ok).
prueba(ram_reasentada_ok) :- preguntar(ram_reasentada_ok).
prueba(video_onboard_ok) :- preguntar(video_onboard_ok).
prueba(monitor_no_funciona_otro_equipo) :-
    preguntar(monitor_no_funciona_otro_equipo).
prueba(cable_video_danado) :- preguntar(cable_video_danado).

prueba(temperatura_alta) :- preguntar(temperatura_alta).
prueba(limpieza_termica_ok) :- preguntar(limpieza_termica_ok).
prueba(ventilador_obstruido) :- preguntar(ventilador_obstruido).
prueba(reinicio_bajo_carga) :- preguntar(reinicio_bajo_carga).
prueba(fuente_generica_baja) :- preguntar(fuente_generica_baja).

prueba(ruido_disco) :- preguntar(ruido_disco).
prueba(smart_errores) :- preguntar(smart_errores).
prueba(disco_detectado_bios) :- preguntar(disco_detectado_bios).
prueba(reparacion_inicio_falla) :- preguntar(reparacion_inicio_falla).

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

diagnostico(cable_alimentacion_defectuoso) :-
    sintoma(pc_no_enciende),
    prueba(cable_alimentacion_danado),
    prueba(otro_toma_cable_ok).

diagnostico(fuente_defectuosa) :-
    sintoma(pc_no_enciende),
    prueba(led_placa_apagado),
    prueba(fuente_sustituta_ok).

diagnostico(boton_encendido_defectuoso) :-
    sintoma(pc_no_enciende),
    prueba(led_placa_encendido),
    prueba(puente_pines_enciende).

% --- Video -----------------------------------------------------------

diagnostico(ram_defectuosa) :-
    sintoma(enciende_sin_video),
    prueba(pitidos_memoria),
    prueba(otro_modulo_ram_ok).
diagnostico(ram_defectuosa) :-
    sintoma(enciende_sin_video),
    prueba(ram_reasentada_ok).

diagnostico(gpu_defectuosa) :-
    sintoma(enciende_sin_video),
    prueba(video_onboard_ok).

diagnostico(monitor_o_cable_video) :-
    sintoma(enciende_sin_video),
    prueba(monitor_no_funciona_otro_equipo).
diagnostico(monitor_o_cable_video) :-
    sintoma(enciende_sin_video),
    prueba(cable_video_danado).

% --- Estabilidad térmica y eléctrica ---------------------------------

diagnostico(sobrecalentamiento) :-
    sintoma(se_reinicia_solo),
    prueba(temperatura_alta),
    prueba(limpieza_termica_ok).
diagnostico(sobrecalentamiento) :-
    sintoma(se_reinicia_solo),
    prueba(ventilador_obstruido),
    prueba(limpieza_termica_ok).

diagnostico(fuente_insuficiente) :-
    sintoma(se_reinicia_solo),
    prueba(reinicio_bajo_carga),
    prueba(fuente_generica_baja).

% --- Arranque y almacenamiento ---------------------------------------

diagnostico(disco_defectuoso) :-
    sintoma(no_arranca_so),
    prueba(ruido_disco),
    prueba(smart_errores).
diagnostico(disco_defectuoso) :-
    sintoma(pantalla_azul),
    prueba(smart_errores).

diagnostico(so_corrupto) :-
    sintoma(no_arranca_so),
    prueba(disco_detectado_bios),
    prueba(reparacion_inicio_falla).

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
etiqueta(cable_alimentacion_defectuoso,
         'Cable o toma de alimentación defectuosa').
etiqueta(boton_encendido_defectuoso,
         'Botón o circuito de encendido defectuoso').
etiqueta(gpu_defectuosa,
         'Tarjeta gráfica defectuosa').
etiqueta(monitor_o_cable_video,
         'Monitor o cable de video defectuoso').
etiqueta(ram_defectuosa,
         'Memoria RAM defectuosa o mal asentada').
etiqueta(sobrecalentamiento,
         'Sobrecalentamiento del CPU').
etiqueta(fuente_insuficiente,
         'Fuente de alimentación insuficiente').
etiqueta(disco_defectuoso,
         'Disco duro o SSD defectuoso').
etiqueta(so_corrupto,
         'Sistema operativo corrupto o mal configurado').
etiqueta(red_wifi,
         'Problema del adaptador o de la configuración WiFi').

%% ---------------------------------------------------------------------
%% Recomendaciones
%% ---------------------------------------------------------------------

recomendacion(fuente_defectuosa,
              'Reemplace la fuente por una certificada 80 Plus y de potencia suficiente.').
recomendacion(cable_alimentacion_defectuoso,
              'Revise y reemplace el cable o la toma de alimentación.').
recomendacion(boton_encendido_defectuoso,
              'Revise el botón de encendido y los pines del panel frontal.').
recomendacion(gpu_defectuosa,
              'Pruebe la tarjeta gráfica en otro equipo o use video integrado mientras la reemplaza.').
recomendacion(monitor_o_cable_video,
              'Pruebe con otro monitor y otro cable de video.').
recomendacion(ram_defectuosa,
              'Limpie los contactos, pruebe módulo por módulo y reemplace el defectuoso.').
recomendacion(sobrecalentamiento,
              'Limpie ventiladores y disipadores, cambie la pasta térmica y mejore el flujo de aire.').
recomendacion(fuente_insuficiente,
              'Use una fuente de mayor potencia y calidad; evite fuentes genéricas.').
recomendacion(disco_defectuoso,
              'Haga una copia de seguridad inmediata y reemplace el disco; considere un SSD.').
recomendacion(so_corrupto,
              'Repare el arranque de Windows o reinstale el sistema operativo.').
recomendacion(red_wifi,
              'Revise la configuración inalámbrica, la señal y el adaptador WiFi.').
