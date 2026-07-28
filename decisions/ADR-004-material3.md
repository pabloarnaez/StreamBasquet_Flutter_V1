# ADR-004: Material 3

## Status

✅ **Accepted**

## Context

Necesitamos un sistema de diseño consistente que funcione en múltiples plataformas (Android, iOS, Web, Windows, macOS, Linux) y que permita personalización para la marca.

## Decision

Usar **Material Design 3** (Material You) con personalización mediante `colorSchemeSeed`.

## Consequences

**Positive:**
- Consistencia visual en todas las plataformas
- Temas claro/oscuro automáticos
- Componentes accesibles por defecto
- Animaciones y transiciones integradas
- `colorSchemeSeed` genera paletas armónicas

**Negative:**
- Personalización limitada comparado con diseño 100% custom
- Dependencia de la evolución del estándar

## Alternatives considered

- **Diseño 100% custom** — Descartado por alto costo de mantenimiento
- **Material 2** — Descartado en favor de M3
- **Cupertino** — Solo para iOS, no cross-platform
