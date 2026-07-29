# SB-017 — Reporte de Convocatorias

## Resultado

Se implementó el flujo partido → convocatoria → selección → revisión →
confirmación → bloqueo con Clean Architecture y Feature First.

## Entregables

- Entidades `Convocation` y `ConvocationPlayer`, serialización JSON y snapshots.
- Reglas centralizadas de creación, elegibilidad, capitán y transiciones.
- Repository, datasource en memoria, implementación, mocks y providers.
- Pantallas responsive de estado y edición; integración mínima con partidos.
- Rutas `/partidos/:matchId/convocatorias/:convocationId`.
- Documentación de producto y preparación de SB-018.

## Calidad

El módulo no usa `Player.teamId` ni modifica roster. No se modificaron
`lib/core/design_system`, `docs/design-system`, el tema global, el catálogo ni
foundations durante el cierre funcional de SB-017.

Componentes locales candidatos a futura promoción: resumen operativo y tarjeta
de equipo/estado, sólo después de validar reutilización.
