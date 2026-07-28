# ADR-002: GoRouter

## Status

✅ **Accepted**

## Context

Necesitamos un sistema de navegación que soporte:

- Rutas anidadas con bottom navigation
- Protección de rutas por autenticación
- Deep linking
- Transiciones personalizadas
- Parámetros de ruta

## Decision

Usar **GoRouter 16.x** como solución de routing declarativo.

## Consequences

**Positive:**
- API declarativa y limpia
- `StatefulShellRoute.indexedStack` mantiene el estado de cada branch
- `redirect` para autenticación
- Deep linking nativo
- Transiciones configurables

**Negative:**
- Dependencia externa
- La sintaxis cambia entre versiones mayores

## Alternatives considered

- **Navigator 2.0** — Demasiado boilerplate
- **AutoRoute** — Descartado por generación de código
- **Fluro** — Descartado por falta de mantenimiento
