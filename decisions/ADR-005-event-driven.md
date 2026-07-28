# ADR-005: Event-Driven Architecture

## Status

✅ **Accepted**

## Context

Los partidos de básquet generan eventos en tiempo real (puntos, faltas, cambios, períodos). Necesitamos una arquitectura que procese estos eventos de forma predecible y escalable.

## Decision

Adoptar una arquitectura **event-driven** para el procesamiento de partidos en vivo.

Los eventos son la fuente de verdad. El estado actual del partido se deriva de la secuencia de eventos.

## Consequences

**Positive:**
- Trazabilidad completa (cada acción queda registrada)
- Reproducción de partidos (replay de eventos)
- Desacoplamiento entre generación y consumo de eventos
- Escalabilidad horizontal (múltiples consumidores)

**Negative:**
- Mayor complejidad inicial
- Los eventos deben diseñarse cuidadosamente para ser inmutables
- Requiere infraestructura de mensajería (WebSocket)

## Alternatives considered

- **Estado centralizado** — Descartado por falta de trazabilidad
- **REST polling** — Descartado por latencia
- **Server-Sent Events** — Considerado pero WebSocket ofrece comunicación bidireccional
