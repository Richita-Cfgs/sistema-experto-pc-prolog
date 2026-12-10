# DiagnoPC: sistema experto explicable para diagnóstico de fallas de PC

Proyecto de **Programación Declarativa** implementado en **SWI-Prolog**.

El sistema diagnostica fallas comunes de una PC mediante preguntas de sí/no y,
a diferencia de un sistema experto tradicional, explica su razonamiento:

- ¿Cómo llegaste a esa conclusión?
- ¿Por qué me preguntas esto?
- ¿Qué pasos seguiste?
- ¿Qué preguntas me hiciste y qué respondí?

El motor está basado en el **metaintérprete vainilla** de la Conferencia 6,
extendido para construir un árbol de prueba y un contexto de explicación.

## Estado del proyecto

- [x] Estructura inicial del repositorio.
- [x] Metaintérprete vainilla.
- [x] Base de conocimiento con cuatro diagnósticos.
- [x] Árbol de prueba y contexto de explicación.
- [x] Explicador (`explicar`, `por_que`, `pasos`).
- [x] Interfaz de consola.
- [x] Base de conocimiento completa (17 diagnósticos).
- [x] Cobertura de pruebas e invariantes.
- [ ] Documentación de diseño y uso.
- [ ] Informe final.

## Requisitos

- [SWI-Prolog](https://www.swi-prolog.org/) 9 o superior.
- En macOS: `brew install swi-prolog`.
- `make` para los atajos de desarrollo.

Probado con SWI-Prolog 11.0.1.

## Uso

```bash
make run
```

Inicia la consulta interactiva. El sistema hace preguntas de sí/no y, al
concluir, muestra el diagnóstico con su etiqueta y recomendación, junto con el
menú de explicaciones:

```text
?- iniciar.

¿La PC no enciende al presionar el botón de encendido?
  Respuesta (si/no/no_se/porque/ayuda): si

¿El cable de alimentación está flojo, dañado o huele a quemado?
  Respuesta (si/no/no_se/porque/ayuda): porque

¿POR QUÉ TE PREGUNTO ESTO?
1. La pregunta es la condición 1 de 1 de la regla:
     prueba(cable_alimentacion_danado) :- ...
```

Además de `si`, `no` y `no_se`, durante una pregunta se puede responder
`porque` (¿por qué me preguntas esto?) o `ayuda`.

Al terminar el diagnóstico quedan disponibles los comandos `explicar`,
`pasos`, `por_que_ultima`, `preguntas_hechas`, `reiniciar` y `ayuda`.

La demostración automática ejecuta una consulta completa sin interacción:

```bash
make demo
```

## Documentación

- [Diseño del sistema](docs/diseno.md): arquitectura, metaintérprete, árbol de
  prueba, decisiones de diseño y limitaciones.
- [Ejemplo de sesión](docs/ejemplo_sesion.md): transcripciones reales de
  consultas con explicaciones.

## Estructura del repositorio

```text
sistema-experto-pc-prolog/
├── README.md
├── Makefile
├── docs/
│   ├── diseno.md             # diseño del sistema
│   └── ejemplo_sesion.md     # transcripciones de consultas
├── src/
│   ├── main.pl               # interfaz de consola
│   ├── conocimiento.pl       # base de conocimiento
│   ├── metainterprete.pl     # motor de inferencia
│   └── explicador.pl         # explicaciones
└── tests/
    ├── utiles.pl             # utilidades compartidas de las pruebas
    ├── metainterprete.pl     # pruebas del motor
    ├── conocimiento.pl       # pruebas de la base e invariantes
    ├── explicador.pl         # pruebas de las explicaciones
    └── consola.pl            # pruebas de la interfaz
```

## Pruebas

```bash
make test
```

Ejecuta 91 pruebas organizadas en cuatro suites: motor, base de conocimiento,
explicaciones y consola. Las invariantes verifican propiedades globales del
sistema: toda pregunta declarada se usa en alguna regla, el diagnóstico es
determinista, el árbol de prueba no conserva ramas fallidas y las consultas
consecutivas están aisladas.

## Limitaciones

El metaintérprete no reinterpreta `!`, `\+/1`, `;/2`, `->/2` ni `call/1`
dentro de los cuerpos de las reglas, y `no_se` se trata como una condición no
confirmada. El detalle completo, junto con las decisiones de diseño, está en
[docs/diseno.md](docs/diseno.md).

