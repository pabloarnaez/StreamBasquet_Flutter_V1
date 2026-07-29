# SB-017 — Convocation Readiness

**Versión:** 1.0
**Fecha:** 2026-07-29
**Propósito:** Definir el alcance del próximo sprint antes de comenzar la implementación.

---

## 1. Objetivo

Implementar el módulo de Convocatoria (MatchCall) que permita seleccionar jugadores de un roster para un partido específico.

## 2. Relación Match → Convocation

```
Match (1) ──── tiene ────> MatchCall (N)
MatchCall (1) ──── contiene ────> MatchCallEntry (N)
MatchCallEntry (1) ──── referencia ────> RosterMembership (1)
```

- Un partido puede tener múltiples convocatorias (ej: una por equipo).
- Cada convocatoria contiene una lista de jugadores convocados.
- La fuente de verdad de jugadores disponibles es `RosterMembership` (jugadores activos en el roster asociado a la temporada del partido).

## 3. Jugadores Convocables

Los jugadores convocables deben cumplir:
1. Pertenecer a un roster activo del equipo para la temporada del partido.
2. Tener membresía activa (`isCurrent == true`) en ese roster.
3. No estar ya convocado para el mismo partido (evitar duplicados).

## 4. Estados

| Estado | Descripción |
|--------|-------------|
| `draft` | Convocatoria en preparación, aún no confirmada |
| `confirmed` | Convocatoria confirmada, jugadores notificados |
| `locked` | Convocatoria cerrada, no admite más cambios (partido iniciado) |

## 5. Reglas

1. No convocar a un jugador que ya está en la convocatoria.
2. No convocar a un jugador sin membresía activa.
3. No modificar una convocatoria locked.
4. No crear convocatoria para un partido completado o cancelado.
5. No exceder el cupo máximo de jugadores (regla configurable, sugerencia: 12).
6. Cada local/visitante tiene su propia convocatoria.

## 6. Repository

```dart
abstract class MatchCallRepository {
  Future<List<MatchCall>> getByMatch(String matchId);
  Future<MatchCall?> getById(String id);
  Future<MatchCall> create(MatchCall call);
  Future<MatchCall> update(MatchCall call);
  Future<void> confirm(String id);
  Future<void> addPlayer(String callId, String membershipId);
  Future<void> removePlayer(String callId, String membershipId);
}
```

## 7. Providers

- `matchCallRepositoryProvider`
- `matchCallListProvider` (por partido)
- `matchCallByIdProvider`
- `availablePlayersForMatchProvider` (desde RosterMembership)

## 8. UX

- Sección en MatchDetailPage (reemplazar placeholder "Próximamente")
- MatchCallPage: listado de convocados por equipo
- MatchCallFormPage: selector de jugadores del roster
- MatchCallChip/SB indicador de estado

## 9. Tests

- No convocar jugador sin membresía activa
- No convocar duplicado
- No modificar convocatoria locked
- No convocar para partido completado
- Confirmar convocatoria cambia estado

## 10. Fuera de Alcance

- Notificaciones push a jugadores
- Confirmación individual de cada jugador
- Estadísticas de convocatoria
- Historial de convocatorias por jugador
- Exportación de planilla
