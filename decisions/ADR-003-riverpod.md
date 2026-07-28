# ADR-003: Riverpod

## Status

✅ **Accepted**

## Context

Necesitamos un sistema de manejo de estado que sea:

- Tipado y seguro en compilación
- Reactivo (cambios → UI actualizada automáticamente)
- Testeable (fácil mock de dependencias)
- Independiente del widget tree
- Escalable para cientos de providers

## Decision

Usar **Riverpod 2.x** con `flutter_riverpod`.

## Consequences

**Positive:**
- Providers tipados (compile-time safety)
- No necesita `BuildContext` para acceder a providers
- Fácil testing con `ProviderContainer` y overrides
- `autoDispose` libera recursos automáticamente
- `family` para providers parametrizados

**Negative:**
- Sintaxis verbosa en algunos casos
- Estado efímero vs estado global requiere decisión consciente

## Alternatives considered

- **Bloc** — Descartado por exceso de boilerplate
- **Provider** — Descartado en favor de su sucesor (Riverpod)
- **GetX** — Descartado por falta de tipado seguro
- **MobX** — Descartado por generación de código
