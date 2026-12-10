# Ejemplo de sesión

Estas transcripciones se generaron ejecutando el sistema real con la entrada
indicada en cada caso; la salida no fue editada. En una terminal interactiva la
respuesta tecleada aparece después del indicador `Respuesta (...)`; en estas
transcripciones, capturadas con entrada simulada, el indicador se muestra
vacío.

Para reproducirlas: `make run` y contestar con la misma secuencia.

---

## 1. Consulta completa con “¿por qué me preguntas esto?”

Entrada: `si`, `porque`, `si`, `si`.

```text
============================================================

DiagnoPC: sistema experto de diagnóstico de PC
Programación Declarativa - SWI-Prolog
============================================================

Responda las preguntas con:
  si. / no. / no_se.
  porque.  para saber por qué se le pregunta
  ayuda.   para ver las opciones


¿La PC no enciende al presionar el botón de encendido?
  Respuesta (si/no/no_se/porque/ayuda): 
¿El cable de alimentación está flojo, dañado o huele a quemado?
  Respuesta (si/no/no_se/porque/ayuda): ============================================================

¿POR QUÉ TE PREGUNTO ESTO?
============================================================

1. La pregunta es la condición 1 de 1 de la regla:
     prueba(cable_alimentacion_danado) :-
       - preguntar(cable_alimentacion_danado)

2. El objetivo anterior es la condición 2 de 3 de la regla:
     diagnostico(cable_alimentacion_defectuoso) :-
       - sintoma(pc_no_enciende)
       - prueba(cable_alimentacion_danado)
       - prueba(otro_toma_cable_ok)

diagnostico(cable_alimentacion_defectuoso) es el objetivo principal de la consulta.

¿El cable de alimentación está flojo, dañado o huele a quemado?
  Respuesta (si/no/no_se/porque/ayuda): 
¿Al cambiar de toma o cable de alimentación, la PC enciende?
  Respuesta (si/no/no_se/porque/ayuda): ============================================================

DIAGNÓSTICO PROBABLE
============================================================
  cable_alimentacion_defectuoso
  Cable o toma de alimentación defectuosa

Recomendación:
  Revise y reemplace el cable o la toma de alimentación.

Comandos disponibles:
  explicar.           ¿cómo llegué al diagnóstico?
  pasos.              secuencia de pasos
  por_que_ultima.     ¿por qué se hizo la última pregunta?
  preguntas_hechas.   preguntas y respuestas
  reiniciar.          nueva consulta
  ayuda.              esta ayuda
```

---

## 2. Explicaciones después del diagnóstico

Entrada: `si`, `si`, `si`; después de la consulta, `explicar.`, `pasos.` y
`preguntas_hechas.`.

```text
============================================================

DiagnoPC: sistema experto de diagnóstico de PC
Programación Declarativa - SWI-Prolog
============================================================

Responda las preguntas con:
  si. / no. / no_se.
  porque.  para saber por qué se le pregunta
  ayuda.   para ver las opciones


¿La PC no enciende al presionar el botón de encendido?
  Respuesta (si/no/no_se/porque/ayuda): 
¿El cable de alimentación está flojo, dañado o huele a quemado?
  Respuesta (si/no/no_se/porque/ayuda): 
¿Al cambiar de toma o cable de alimentación, la PC enciende?
  Respuesta (si/no/no_se/porque/ayuda): ============================================================

DIAGNÓSTICO PROBABLE
============================================================
  cable_alimentacion_defectuoso
  Cable o toma de alimentación defectuosa

Recomendación:
  Revise y reemplace el cable o la toma de alimentación.

Comandos disponibles:
  explicar.           ¿cómo llegué al diagnóstico?
  pasos.              secuencia de pasos
  por_que_ultima.     ¿por qué se hizo la última pregunta?
  preguntas_hechas.   preguntas y respuestas
  reiniciar.          nueva consulta
  ayuda.              esta ayuda
============================================================

CÓMO LLEGUÉ A LA CONCLUSIÓN
============================================================
Diagnóstico: cable_alimentacion_defectuoso
  Cable o toma de alimentación defectuosa

- Conclusión: diagnostico(cable_alimentacion_defectuoso)  (Cable o toma de alimentación defectuosa)
  Regla: diagnostico(cable_alimentacion_defectuoso) :- sintoma(pc_no_enciende),prueba(cable_alimentacion_danado),prueba(otro_toma_cable_ok)
  - Conclusión: sintoma(pc_no_enciende)  (¿La PC no enciende al presionar el botón de encendido?)
    Regla: sintoma(pc_no_enciende) :- preguntar(pc_no_enciende)
    - Pregunta: ¿La PC no enciende al presionar el botón de encendido?
      Respuesta: si
  - Conclusión: prueba(cable_alimentacion_danado)  (¿El cable de alimentación está flojo, dañado o huele a quemado?)
    Regla: prueba(cable_alimentacion_danado) :- preguntar(cable_alimentacion_danado)
    - Pregunta: ¿El cable de alimentación está flojo, dañado o huele a quemado?
      Respuesta: si
  - Conclusión: prueba(otro_toma_cable_ok)  (¿Al cambiar de toma o cable de alimentación, la PC enciende?)
    Regla: prueba(otro_toma_cable_ok) :- preguntar(otro_toma_cable_ok)
    - Pregunta: ¿Al cambiar de toma o cable de alimentación, la PC enciende?
      Respuesta: si
============================================================

PASOS DE LA INFERENCIA
============================================================
1. Se aplica la regla:
     diagnostico(cable_alimentacion_defectuoso) :-
       - sintoma(pc_no_enciende)
       - prueba(cable_alimentacion_danado)
       - prueba(otro_toma_cable_ok)
2. Se aplica la regla:
     sintoma(pc_no_enciende) :-
       - preguntar(pc_no_enciende)
3. Se pregunta: ¿La PC no enciende al presionar el botón de encendido?
     Respuesta: si
4. Se aplica la regla:
     prueba(cable_alimentacion_danado) :-
       - preguntar(cable_alimentacion_danado)
5. Se pregunta: ¿El cable de alimentación está flojo, dañado o huele a quemado?
     Respuesta: si
6. Se aplica la regla:
     prueba(otro_toma_cable_ok) :-
       - preguntar(otro_toma_cable_ok)
7. Se pregunta: ¿Al cambiar de toma o cable de alimentación, la PC enciende?
     Respuesta: si
============================================================

PREGUNTAS Y RESPUESTAS
============================================================
1. ¿La PC no enciende al presionar el botón de encendido?
   Respuesta: si
2. ¿El cable de alimentación está flojo, dañado o huele a quemado?
   Respuesta: si
3. ¿Al cambiar de toma o cable de alimentación, la PC enciende?
   Respuesta: si
```

---

## 3. Consulta sin diagnóstico

Entrada: `no_se` para la primera pregunta y `no` para el resto de los síntomas.
El sistema lo informa y lista la pregunta respondida con `no_se`.

```text
============================================================

DiagnoPC: sistema experto de diagnóstico de PC
Programación Declarativa - SWI-Prolog
============================================================

Responda las preguntas con:
  si. / no. / no_se.
  porque.  para saber por qué se le pregunta
  ayuda.   para ver las opciones


¿La PC no enciende al presionar el botón de encendido?
  Respuesta (si/no/no_se/porque/ayuda): 
¿La PC enciende (luces o ventiladores) pero no muestra imagen?
  Respuesta (si/no/no_se/porque/ayuda): 
¿La PC se reinicia o se apaga sola después de un tiempo?
  Respuesta (si/no/no_se/porque/ayuda): 
¿La PC enciende pero no carga el sistema operativo?
  Respuesta (si/no/no_se/porque/ayuda): 
¿Aparece pantalla azul (BSOD) o errores de Windows?
  Respuesta (si/no/no_se/porque/ayuda): 
¿La PC funciona pero va notablemente lenta?
  Respuesta (si/no/no_se/porque/ayuda): 
¿No hay conexión a Internet o la red falla?
  Respuesta (si/no/no_se/porque/ayuda): 
¿Fallan el teclado, mouse, USB o audio?
  Respuesta (si/no/no_se/porque/ayuda): 
¿Escucha un ruido anormal (clic, zumbido o ventilador)?
  Respuesta (si/no/no_se/porque/ayuda): ============================================================

NO SE PUDO DETERMINAR UN DIAGNÓSTICO
============================================================
Con las respuestas dadas no se confirmó ninguna regla.
Puede ejecutar reiniciar. y probar otra combinación.

Hubo respuestas "no_se" en:
  - ¿La PC no enciende al presionar el botón de encendido?

Comandos disponibles:
  explicar.           ¿cómo llegué al diagnóstico?
  pasos.              secuencia de pasos
  por_que_ultima.     ¿por qué se hizo la última pregunta?
  preguntas_hechas.   preguntas y respuestas
  reiniciar.          nueva consulta
  ayuda.              esta ayuda
```
