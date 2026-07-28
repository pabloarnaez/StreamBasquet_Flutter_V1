# SB-013: Matches

## Objetivo

Gestión de partidos: programación, resultados, estadísticas en vivo y post-partido.

## Estado

📝 **Pendiente de implementación**

## Rutas

| Ruta | Página |
|------|--------|
| `/partidos` | Calendario de partidos |
| `/partidos/nuevo` | Crear partido |
| `/partidos/:id` | Detalle del partido |
| `/partidos/:id/editar` | Editar partido |
| `/partidos/:id/estadisticas` | Estadísticas del partido |

## Componentes planeados

### Calendario

- Vista por mes/semana
- Filtro por equipo, torneo, estado
- Indicador de estado (programado, en vivo, finalizado)

### Detalle del partido

- Marcador en tiempo real
- Alineaciones iniciales
- Eventos del partido (puntos, faltas, cambios)
- Estadísticas por jugador
- Línea de tiempo de eventos

### Estadísticas

- Tabla comparativa (local vs visitante)
- Porcentajes de tiro
- Rebotes, asistencias, robos, bloqueos
- Mejor jugador del partido (MVP)

## Flujo de evento en vivo

```
Inicio del partido
  → Período 1 (10 min)
  → Descanso
  → Período 2 (10 min)
  → Descanso medio (15 min)
  → Período 3 (10 min)
  → Descanso
  → Período 4 (10 min)
  → ¿Empate?
    ├── Sí → Tiempo extra (5 min)
    └── No → Fin del partido
```

## Criterios de aceptación

- [ ] CRUD de partidos
- [ ] Calendario con filtros
- [ ] Registro de eventos en vivo
- [ ] Estadísticas en tiempo real
- [ ] Línea de tiempo de eventos
- [ ] MVP del partido
