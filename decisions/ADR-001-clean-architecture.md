# ADR-001: Clean Architecture

## Status

✅ **Accepted**

## Context

Necesitamos una arquitectura que permita que la aplicación crezca durante años sin degradarse. El proyecto tendrá múltiples módulos (clubs, equipos, jugadores, partidos, estadísticas, streaming) y debe ser mantenible por diferentes equipos.

## Decision

Adoptar Clean Architecture con 3 capas por feature:

- **Domain** — Entidades, casos de uso, repositorios abstractos (Dart puro)
- **Data** — Implementaciones, modelos, data sources (Dart + Flutter + Dio)
- **Presentation** — Widgets, providers (Flutter + Riverpod)

## Consequences

**Positive:**
- Separación clara de responsabilidades
- Testeabilidad (cada capa se prueba de forma aislada)
- Independencia del framework (Domain no depende de Flutter)
- Escalabilidad horizontal (nuevas features siguen el mismo patrón)

**Negative:**
- Mayor cantidad de archivos
- Curva de aprendizaje inicial

## Alternatives considered

- **MVC** — Descartado por falta de separación de responsabilidades
- **MVP** — Descartado por exceso de interfaces
- **Single-layer** — Descartado por falta de escalabilidad
