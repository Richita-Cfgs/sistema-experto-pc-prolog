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

> **Estado:** en construcción. El metaintérprete vainilla ya está implementado
> y probado sobre una base de conocimiento de juguete. Los siguientes hitos
> agregan la base de conocimiento del dominio y las explicaciones.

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

## Hoja de ruta

| Hito | Contenido |
|---|---|
| 0 | Estructura inicial del repositorio |
| 1 | Metaintérprete vainilla |
| 2 | Primeros 4 diagnósticos y preguntas interactivas |
| 3 | Árbol de prueba y contexto de explicación |
| 4 | Explicador (`explicar`, `por_que`, `pasos`) |
| 5 | Interfaz de consola |
| 6 | Base de conocimiento completa (17 diagnósticos) |
| 7 | Cobertura de pruebas e invariantes |
| 8 | Documentación de diseño y uso |
| 9 | Informe final |

