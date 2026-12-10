# Diseño de DiagnoPC

## 1. Objetivo

DiagnoPC es un sistema experto de diagnóstico de fallas de PC escrito en
SWI-Prolog. Su particularidad es que no solo emite un diagnóstico: también
explica el razonamiento que lo produjo.

Las preguntas que el sistema debe poder responder son:

- **¿Cómo llegaste a esa conclusión?**
- **¿Por qué me preguntas esto?**
- **¿Qué pasos seguiste?**
- **¿Qué preguntas me hiciste y qué respondí?**

El motor está basado en el metaintérprete “vainilla” de la Conferencia 6,
extendido para construir un árbol de prueba y un contexto de explicación.

---

## 2. Arquitectura

```text
┌─────────────────────────────────────────────────────────────┐
│                        Interfaz (main.pl)                   │
│  iniciar/0 · demo/0 · ayuda/0 · mensajes de consola         │
└──────────────────────────────┬──────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────┐
│              Metaintérprete (metainterprete.pl)             │
│  metaV/3 · preguntar/1 · caché de respuestas · sesión       │
└───────────────┬──────────────────────────────┬──────────────┘
                │                              │
┌───────────────▼──────────────┐  ┌────────────▼──────────────┐
│ Base de conocimiento         │  │ Explicador                │
│ (conocimiento.pl)            │  │ (explicador.pl)           │
│ sintoma/1 · prueba/1         │  │ explicar/0 · pasos/0      │
│ diagnostico/1 · pregunta/2   │  │ por_que/1 · contexto      │
└──────────────────────────────┘  └───────────────────────────┘
```

Responsabilidades:

| Archivo | Responsabilidad |
|---|---|
| `src/conocimiento.pl` | Hechos y reglas del dominio, textos de preguntas, etiquetas y recomendaciones. |
| `src/metainterprete.pl` | Motor de inferencia, construcción del árbol, preguntas al usuario y estado de la sesión. |
| `src/explicador.pl` | Presentación del árbol, de los pasos y del contexto de cada pregunta. |
| `src/main.pl` | Interfaz de consola: bienvenida, diagnóstico, menú y demostración. |

Todo se carga en el módulo `user`. No se usa `:- module(...)` para que
`clause/2` encuentre las cláusulas de la base de conocimiento sin necesidad de
calificar módulos.

---

## 3. Flujo de una consulta

```text
iniciar/0
   │
   ├── reiniciar/0              limpia respuestas y explicaciones anteriores
   ├── metaV(diagnostico(F), [], Arbol)
   │      │
   │      ├── clause/2 selecciona una regla de diagnóstico
   │      ├── evalúa sus condiciones
   │      │      ├── sintoma/1 → preguntar/1
   │      │      ├── prueba/1  → preguntar/1
   │      │      └── guarda respuesta y contexto
   │      └── construye el árbol de la rama exitosa
   ├── guardar_resultado(F, Arbol)
   └── mostrar_diagnostico/1 + menú de explicaciones
```

Si ninguna regla se confirma, se muestra un mensaje y se listan las preguntas
respondidas con `no_se`.

Durante la consulta el usuario puede responder con `si`, `no`, `no_se`, o usar
los comandos `porque` y `ayuda`, que muestran la explicación y repiten la
pregunta.

---

## 4. Del metaintérprete vainilla al explicativo

### 4.1. Versión de la Conferencia 6

```prolog
metaV((Obj1, Obj2)) :- !, metaV(Obj1), metaV(Obj2).
metaV(Obj) :-
    functor(Obj, Predicado, Aridad),
    functor(ObjN, Predicado, Aridad),
    predicate_property(ObjN, built_in), !, call(Obj).
metaV(Obj) :- clause(Obj, Cuerpo), metaV(Cuerpo).
```

### 4.2. Versión de DiagnoPC

```prolog
metaV(true, _, true) :- !.

metaV((A, B), Contexto, conj(ArbolA, ArbolB)) :- !,
    metaV(A, Contexto, ArbolA),
    metaV(B, Contexto, ArbolB).

metaV(preguntar(Pregunta), Contexto, respuesta(Pregunta, Respuesta)) :- !,
    hacer_pregunta(Pregunta, Contexto, Respuesta),
    ( Respuesta == si -> true ; fail ).

metaV(Objetivo, _, builtin(Objetivo)) :-
    functor(Objetivo, Predicado, Aridad),
    functor(ObjetivoN, Predicado, Aridad),
    predicate_property(ObjetivoN, built_in), !,
    call(Objetivo).

metaV(Objetivo, Contexto, regla(Objetivo, Cuerpo, Hijos)) :-
    clause(Objetivo, Cuerpo),
    Cuerpo \== true,
    conjuncion_lista(Cuerpo, Lista),
    length(Lista, Total),
    metaV_lista(Lista, 1, Total, Objetivo, Cuerpo, Contexto, Hijos).

metaV(Objetivo, _, hecho(Objetivo)) :-
    clause(Objetivo, true).
```

Las diferencias esenciales son:

1. **`Contexto`**: una lista de marcos que describe la regla y la condición que
   se está evaluando.
2. **`Arbol`**: un término que representa la prueba. Se construye al mismo
   tiempo que se evalúa el objetivo, y solo contiene la rama exitosa.
3. **`preguntar/1`**: un meta-objetivo interceptado para pedir datos al usuario
   y registrar la respuesta.
4. **`metaV_lista/7`**: evalúa las condiciones de una regla pasando a cada una
   el marco correspondiente.

`metaV/1` se conserva como punto de entrada compatible:

```prolog
metaV(Objetivo) :-
    metaV(Objetivo, [], _Arbol).
```

---

## 5. Árbol de prueba

El árbol se representa con estos nodos:

| Nodo | Significado |
|---|---|
| `true` | Un cuerpo vacío. |
| `conj(A, B)` | Conjunción de dos objetivos. |
| `hecho(Objetivo)` | Hecho de la base de conocimiento. |
| `builtin(Objetivo)` | Predicado built-in verificado. |
| `respuesta(Pregunta, Respuesta)` | Pregunta hecha al usuario. |
| `regla(Objetivo, Cuerpo, Hijos)` | Regla aplicada y sus condiciones. |

Ejemplo: para el diagnóstico de la fuente defectuosa, el árbol tiene esta
forma:

```prolog
regla(diagnostico(fuente_defectuosa), Cuerpo, Hijos)
  ├── regla(sintoma(pc_no_enciende), preguntar(pc_no_enciende),
  │         [respuesta(pc_no_enciende, si)])
  ├── regla(prueba(led_placa_apagado), preguntar(led_placa_apagado),
  │         [respuesta(led_placa_apagado, si)])
  └── regla(prueba(fuente_sustituta_ok), preguntar(fuente_sustituta_ok),
            [respuesta(fuente_sustituta_ok, si)])
```

El árbol se construye como término, sin `assertz`/`retractall`. Así el
retroceso de Prolog no deja pasos de ramas fallidas en la traza: si una regla
no se confirma, el árbol parcial se descarta con ella.

---

## 6. Contexto de las preguntas

Cada pregunta se registra la primera vez que se hace, junto con su contexto:

```prolog
pregunta_hecha(Pregunta, Respuesta, Contexto)
```

El contexto es una lista de marcos:

```prolog
marco(Regla, Cuerpo, IndiceCondicion, TotalCondiciones)
```

La lista, leída de arriba hacia abajo, forma la cadena de reglas y condiciones
que lleva de la pregunta al objetivo principal. Con eso el sistema responde
“¿por qué me preguntas esto?”: si el usuario escribe `porque` durante una
pregunta, se muestra la cadena y la pregunta se repite.

```text
¿El LED de la placa madre permanece apagado?
  Respuesta (si/no/no_se/porque/ayuda): porque

¿POR QUÉ TE PREGUNTO ESTO?
1. La pregunta es la condición 1 de 1 de la regla:
     prueba(led_placa_apagado) :- ...
2. El objetivo anterior es la condición 2 de 3 de la regla:
     diagnostico(fuente_defectuosa) :- ...
diagnostico(fuente_defectuosa) es el objetivo principal de la consulta.
```

El registro se hace **una sola vez por pregunta**: sirve para explicar por qué
se preguntó, no para duplicar historial. Las respuestas también se guardan en
una caché (`respuesta/2`), de modo que el sistema nunca hace la misma pregunta
dos veces.

---

## 7. La base de conocimiento

Estructura de cada pieza:

| Predicado | Rol |
|---|---|
| `pregunta(Id, Texto)` | Catálogo: qué se puede preguntar y con qué texto. |
| `sintoma(Id)` | Punto de entrada: el problema principal que nota el usuario. |
| `prueba(Id)` | Verificación adicional que distingue entre fallas posibles. |
| `diagnostico(Id)` | Conclusión: se confirma cuando todas sus condiciones se cumplen. |
| `etiqueta(Id, Texto)` | Nombre legible del diagnóstico. |
| `recomendacion(Id, Texto)` | Acción sugerida al usuario. |

Cifras de la versión completa:

```text
9 síntomas principales
44 preguntas
17 diagnósticos en 21 cláusulas (cinco fallas tienen más de una variante)
17 etiquetas y 17 recomendaciones
```

Los nueve síntomas de entrada, con sus diagnósticos posibles:

| Síntoma | Diagnósticos |
|---|---|
| `pc_no_enciende` | `cable_alimentacion_defectuoso`, `fuente_defectuosa`, `boton_encendido_defectuoso` |
| `enciende_sin_video` | `ram_defectuosa`, `gpu_defectuosa`, `monitor_o_cable_video` |
| `se_reinicia_solo` | `sobrecalentamiento`, `fuente_insuficiente` |
| `no_arranca_so` | `disco_defectuoso`, `so_corrupto` |
| `pantalla_azul` | `disco_defectuoso` |
| `va_lento` | `malware`, `ram_insuficiente`, `disco_mecanico_lento` |
| `sin_red` | `red_wifi`, `driver_red` |
| `perifericos_fallan` | `usb_controlador` |
| `ruido_anormal` | `ventilador_defectuoso` |

Cada diagnóstico se confirma con una combinación de preguntas distinta a la de
los demás, para que dos fallas nunca se confirmen con las mismas respuestas.

---

## 8. Decisiones de diseño

### 8.1. Sin módulos

Todo se carga en el módulo `user`. El metaintérprete usa `clause/2` sobre las
cláusulas cargadas, y de esta forma no hay que calificar módulos ni exportar
predicados.

### 8.2. Caché de respuestas

`respuesta/2` guarda lo que el usuario contestó. Antes de preguntar, el motor
consulta la caché: la misma pregunta nunca se hace dos veces, ni siquiera cuando
dos reglas comparten condiciones.

### 8.3. Contexto en el primer encuentro

El contexto de una pregunta se registra la primera vez que se hace. Si una
misma condición se evalúa de nuevo dentro de otra regla, la respuesta viene de
la caché y el contexto original se conserva.

### 8.4. `porque` como único comando de explicación

Durante una pregunta se ofrecen dos explicaciones posibles: la cadena de
condiciones que llevan a ella (para “¿por qué me preguntas esto?”) y la
derivación completa desde el objetivo principal. Ambas usan la misma cadena de
marcos, así que se mantuvo `porque` como único comando interactivo; la
derivación completa queda cubierta por `pasos` y `explicar` al terminar el
diagnóstico.

### 8.5. Guardas del sistema

- Si se llama `preguntar/1` fuera del metaintérprete, la base lanza el error
  `preguntar_fuera_del_metainterprete`: la única forma correcta de preguntar es
  a través de `metaV/3`.
- Si una regla usa un identificador sin texto en el catálogo, `hacer_pregunta/3`
  lanza `existencia_error(pregunta, Id)`. Las invariantes de las pruebas
  garantizan que esta situación no ocurre con la base entregada.

Los términos de error son propios del proyecto (en español), coherentes con el
resto de los mensajes, y no forman parte del protocolo estándar ISO.

### 8.6. Invariantes verificadas

La suite de pruebas verifica propiedades globales que deben cumplirse siempre:

- toda pregunta declarada se usa en alguna regla (no hay preguntas huérfanas);
- toda pregunta usada tiene texto en el catálogo;
- todo diagnóstico tiene etiqueta y recomendación;
- el diagnóstico es determinista para las mismas respuestas;
- el árbol de prueba no conserva ramas fallidas;
- dos consultas consecutivas no se contaminan;
- `reiniciar/0` limpia todo el estado de la sesión.

---

## 9. Limitaciones

- El metaintérprete no reinterpreta `!`, `\+/1`, `;/2`, `->/2` ni `call/1`
  dentro de los cuerpos de las reglas. La base de conocimiento se formula sin
  esas construcciones.
- `no_se` se registra y se informa al final (se listan las preguntas
  respondidas con `no_se`), pero para las reglas equivale a una condición no
  confirmada: no encadena preguntas alternativas ni pondera certezas.
- El orden de las cláusulas de `diagnostico/1` determina cuál falla se
  reporta cuando dos reglas matchean con las mismas respuestas. Las pruebas
  fijan ese orden.

---

## 10. Pruebas

Las pruebas se dividen en cuatro suites:

```text
tests/metainterprete.pl   motor: vainilla, preguntas, caché, árbol, sesión
tests/conocimiento.pl     base: alcanzabilidad de los 17 diagnósticos e invariantes
tests/explicador.pl       explicaciones: explicar, pasos, por_que, preguntas_hechas
tests/consola.pl          consola: iniciar, demo, ayuda
tests/utiles.pl           utilidades compartidas (entrada simulada, verificación de texto)
```

Se ejecutan con `make test` y también pueden correrse por separado. Las 91
pruebas incluyen las invariantes de la sección 8.6 y cubren el camino
interactivo con entrada simulada.
