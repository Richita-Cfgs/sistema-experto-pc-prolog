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
- [ ] Interfaz de consola.
- [ ] Base de conocimiento completa (17 diagnósticos).
- [ ] Cobertura de pruebas e invariantes.
- [ ] Documentación de diseño y uso.
- [ ] Informe final.

## Requisitos

- [SWI-Prolog](https://www.swi-prolog.org/) 9 o superior.
- En macOS: `brew install swi-prolog`.
- `make` para los atajos de desarrollo.

Probado con SWI-Prolog 11.0.1.

## Estructura prevista

```text
sistema-experto-pc-prolog/
├── README.md
├── Makefile
├── .gitignore
├── src/
│   ├── main.pl              # interfaz de consola
│   ├── conocimiento.pl      # base de conocimiento
│   ├── metainterprete.pl    # motor de inferencia
│   └── explicador.pl        # explicaciones
├── tests/
│   └── pruebas.pl           # pruebas con plunit
└── docs/
    ├── diseno.md
    └── ejemplo_sesion.md
```

## Pruebas

```bash
make test
```

