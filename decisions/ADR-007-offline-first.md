# ADR-007: Offline First

## Status

✅ **Accepted**

## Context

La aplicación se usará en canchas de básquet donde la conectividad puede ser limitada. Los usuarios necesitan acceder a datos de partidos, estadísticas y perfiles incluso sin conexión.

## Decision

Adoptar una estrategia **Offline First**:

1. Los datos se almacenan localmente (SQLite vía Drift)
2. Las operaciones de escritura se persisten primero en local
3. Una cola de sincronización envía los cambios al servidor cuando hay conexión
4. La UI refleja el estado de sincronización

## Consequences

**Positive:**
- Funcionalidad completa sin conexión
- Mejor experiencia de usuario (sin pantallas de carga)
- Menor consumo de datos
- Resiliencia ante fallos de red

**Negative:**
- Mayor complejidad de implementación
- Posibles conflictos de sincronización
- Mayor uso de almacenamiento local

## Implementación

```dart
abstract class SyncService {
  Future<void> syncAll();
  Future<void> pushChanges();
  Future<void> pullChanges();
  Stream<SyncStatus> status;
}
```

## Alternatives considered

- **Online Only** — Descartado por mala experiencia en zonas sin conectividad
- **Cache HTTP** — Descartado por limitaciones en operaciones de escritura
- **GraphQL + Cache** — Considerado pero sobreingeniería para el alcance actual
