# Live Engine Architecture

## Estado

📝 **Pendiente de implementación**

## Visión general

El Live Engine es el núcleo de tiempo real del sistema. Gestiona eventos de partido, actualizaciones de marcador, y comunicación bidireccional con el servidor.

## Componentes

```
LiveEngine
├── WebSocketConnection    # Conexión persistente con el servidor
├── EventProcessor         # Procesa eventos entrantes
├── StateManager           # Mantiene el estado actual del partido
└── SyncService            # Sincroniza eventos offline
```

## WebSocket

### Conexión

- Endpoint: `wss://api.streambasquet.com/live/{matchId}`
- Autenticación: Token JWT en query param
- Heartbeat: cada 30 segundos
- Reconexión: backoff exponencial (1s, 2s, 4s, 8s, max 30s)

### Mensajes

```json
// Evento de partido
{
  "type": "match_event",
  "data": {
    "matchId": "abc123",
    "eventType": "point",
    "playerId": "player456",
    "points": 2,
    "timestamp": "2026-07-28T20:00:00Z"
  }
}

// Actualización de marcador
{
  "type": "score_update",
  "data": {
    "matchId": "abc123",
    "localScore": 68,
    "visitorScore": 72,
    "period": 4,
    "timeRemaining": "03:45"
  }
}

// Cambio de período
{
  "type": "period_change",
  "data": {
    "matchId": "abc123",
    "period": 5,
    "periodType": "overtime",
    "duration": "05:00"
  }
}
```

## Procesamiento de eventos

Los eventos se procesan en orden y se aplican al estado actual del partido:

```
WebSocket → EventQueue (FIFO) → EventProcessor → StateManager → Riverpod StreamProvider → UI
```

### Tipos de eventos

| Evento | Descripción | Impacto |
|--------|-------------|---------|
| `point` | Punto anotado | Actualiza marcador y estadísticas del jugador |
| `foul` | Falta cometida | Actualiza contador de faltas |
| `substitution` | Cambio de jugador | Actualiza alineación actual |
| `timeout` | Tiempo muerto | Pausa el reloj |
| `periodStart` | Inicio de período | Actualiza período actual |
| `periodEnd` | Fin de período | Actualiza marcador, pausa reloj |
| `statUpdate` | Actualización de estadística | Refresca estadísticas |

## Estado del partido

```dart
class LiveMatchState {
  final MatchScore score;
  final int period;
  final Duration timeRemaining;
  final MatchStatus status;
  final List<MatchEvent> recentEvents;
  final Map<String, PlayerStatistic> statistics;
  final List<String> currentLineup;
}
```

## Offline support

Cuando no hay conexión:

1. Los eventos se encolan localmente
2. Al reconectar, se envían los eventos pendientes
3. El servidor resuelve conflictos (last-write-wins)
4. El estado se actualiza con la respuesta del servidor

## Riverpod providers

```dart
final liveMatchProvider = StreamProvider.family<LiveMatchState, String>(
  (ref, matchId) => ref.watch(liveEngineProvider).matchStream(matchId),
);

final matchEventsProvider = StreamProvider.family<List<MatchEvent>, String>(
  (ref, matchId) => ref.watch(liveEngineProvider).eventStream(matchId),
);
```
