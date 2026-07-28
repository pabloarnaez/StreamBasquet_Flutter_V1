# SB-014: Live Center

## Objetivo

Centro de partidos en vivo con actualizaciones en tiempo real, estadísticas dinámicas, y notificaciones.

## Estado

📝 **Pendiente de implementación**

## Rutas

| Ruta | Página |
|------|--------|
| `/en-vivo` | Lista de partidos en vivo |
| `/en-vivo/:id` | Partido en vivo detallado |

## Componentes planeados

### Lista de partidos en vivo

- Tarjetas con equipo local vs visitante
- Marcador actualizado en tiempo real
- Período actual y tiempo restante
- Indicador de "En Vivo" con animación

### Partido en vivo detallado

- Marcador grande con animaciones de puntos
- Estadísticas en vivo (por equipo y por jugador)
- Línea de tiempo de eventos
- Comentario play-by-play
- Streaming de video (si aplica)

### Arquitectura de tiempo real

```
WebSocket / SSE
  → Servicio de eventos
    → Riverpod StreamProvider
      → Widgets reactivos
```

### WebSocket

- Conexión persistente al servidor
- Reconexión automática con backoff exponencial
- Mensajes: `event`, `score_update`, `period_change`, `stat_update`
- Heartbeat cada 30 segundos

## Criterios de aceptación

- [ ] Lista de partidos en vivo con marcadores actualizados
- [ ] Detalle del partido con estadísticas en tiempo real
- [ ] Línea de tiempo de eventos
- [ ] Reconexión automática ante fallos de red
- [ ] Notificaciones de eventos importantes (canasta, falta, fin de período)
