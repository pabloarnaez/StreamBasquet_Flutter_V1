# feat: SB-014 — Temporadas y Planteles

## Objetivo

Implementar el modelo mínimo de Season, Roster y RosterMembership para
representar pertenencias temporales de jugadores a equipos conservando
compatibilidad.

## Alcance

- CRUD en memoria de temporadas y planteles.
- Alta, edición de dorsal y baja lógica de miembros.
- Miembros activos e históricos.
- Integración de planteles en TeamDetailPage.
- Providers reactivos y reglas críticas centralizadas.

## Cambios principales

- Se consolidó la implementación parcial existente.
- Se agregó RosterRules como servicio de dominio.
- Se reemplazó `Player.teamId` como fuente de lectura de pertenencia actual.
- Se agregaron archivado lógico, cierre de roster y baja lógica de membresía.
- Se agregó la pantalla de listado de planteles.

## Arquitectura

Mantiene Flutter, Dart, Clean Architecture, Feature First, Riverpod,
GoRouter, Material 3, Repository Pattern y DataSource Pattern. No agrega
dependencias.

## Rutas

- `/temporadas`
- `/temporadas/nueva`
- `/temporadas/:seasonId`
- `/temporadas/:seasonId/editar`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/nuevo`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/:rosterId`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/:rosterId/editar`

## Reglas implementadas

- Rango válido de fechas de Season.
- Roster activo único por equipo y temporada.
- Jugador y dorsal únicos dentro del roster.
- Fechas válidas de membresía.
- Bloqueo de altas en temporadas completadas/archivadas.
- Bloqueo de modificaciones en planteles cerrados/archivados.
- Bajas lógicas con historial.

## Tests

Se agregaron tests unitarios para fechas, duplicidades, baja lógica, cierre y
selección del roster activo.

`flutter test`: pendiente de ejecución porque Flutter no está disponible en el
entorno actual.

## Resultado de flutter analyze

Pendiente de ejecución porque Flutter no está disponible en el entorno actual.
No se afirma resultado.

## Riesgos y deuda técnica

- Validación ejecutable pendiente.
- `Player.teamId` continúa temporalmente por compatibilidad.
- Persistencia real fuera de alcance.
- Colisión histórica de numeración con `specs/SB-014_LIVE_CENTER.md`.

## Decisiones pendientes

- Reutilización de dorsales históricos.
- Renumeración futura de Live Center.
- Estrategia final de migración y eliminación de `Player.teamId`.

## Checklist manual

- [ ] Ejecutar `flutter pub get`.
- [ ] Ejecutar `dart format .`.
- [ ] Ejecutar `flutter analyze`.
- [ ] Ejecutar `flutter test`.
- [ ] Abrir `/temporadas` y recorrer alta, detalle, edición y archivado.
- [ ] Abrir un equipo y recorrer listado, alta, detalle y edición de plantel.
- [ ] Agregar jugador, editar dorsal y realizar baja lógica.
- [ ] Confirmar separación de integrantes activos e históricos.
- [ ] Confirmar bloqueo de roster cerrado y temporada completada.
- [ ] Verificar modo claro, oscuro y layout responsive.

## Capturas

No disponibles en el entorno actual.

## Trazabilidad

La rama conserva `feature/sb-006-seasons-rosters` por el identificador inicial.
El sprint oficial y este PR usan SB-014. No se renombran specs históricos.
