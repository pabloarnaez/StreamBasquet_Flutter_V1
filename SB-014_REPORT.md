# SB-014 — Temporadas y Planteles

**Fecha:** 2026-07-28  
**Estado:** Implementación local completada; validación Flutter pendiente  
**Rama:** `feature/sb-006-seasons-rosters`

## 1. Resumen ejecutivo

Se completó el modelo mínimo de Season, Roster y RosterMembership sobre la
base parcial existente. La pertenencia temporal se resuelve mediante
RosterMembership y deja de consultarse desde `Player.teamId` en las vistas de
equipo y jugador. Se agregaron reglas de dominio, bajas lógicas, providers
reactivos, listado de planteles, integración en TeamDetailPage y tests
unitarios de las reglas críticas.

La rama conserva SB-006 por trazabilidad de la autorización inicial. El
identificador oficial del sprint y del reporte es SB-014.

## 2. Objetivo

Representar temporadas, planteles y pertenencias temporales sin eliminar la
compatibilidad existente y sin incorporar persistencia Drift ni nuevas
dependencias.

## 3. Archivos creados

- `SB-014_DIAGNOSIS.md`
- `SB-014_REPORT.md`
- `SB-014_PR_BODY.md`
- `lib/features/tournaments/domain/services/roster_rules.dart`
- `lib/features/tournaments/presentation/pages/roster_list_page.dart`
- `test/features/tournaments/domain/roster_rules_test.dart`

## 4. Archivos modificados

- `CURRENT_PROJECT_STATE.md`
- `docs/DECISION_LOG.md`
- `docs/DOCS_STRATEGIC_REVIEW_REPORT.md`
- `docs/DOMAIN_MODEL.md`
- `lib/core/router/app_router.dart`
- `lib/features/clubs/presentation/pages/team_detail_page.dart`
- `lib/features/players/presentation/pages/player_detail_page.dart`
- `lib/features/players/presentation/pages/players_page.dart`
- Data sources de Season, Roster y RosterMembership.
- Entidades Season, Roster y RosterMembership.
- `lib/features/tournaments/domain/domain.dart`
- Páginas de detalle de Season y Roster.
- `lib/features/tournaments/presentation/providers/tournament_providers.dart`
- `lib/features/tournaments/presentation/widgets/season_form.dart`

## 5. Modelo de dominio

- Season expone validación del rango de fechas y si acepta nuevas altas.
- Roster expone si está bloqueado y si es el plantel activo actual.
- RosterMembership valida sus fechas, identifica membresía actual y genera su
  propia baja lógica.
- RosterRules centraliza reglas que necesitan colecciones o entidades
  relacionadas.
- `Player.teamId` permanece en el contrato como campo legado. RosterMembership
  es la fuente de verdad actual e histórica.

## 6. Navegación

Se verificaron y configuraron las rutas:

- `/temporadas`
- `/temporadas/nueva`
- `/temporadas/:seasonId`
- `/temporadas/:seasonId/editar`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/nuevo`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/:rosterId`
- `/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/:rosterId/editar`

Las rutas de planteles están anidadas bajo TeamDetailPage dentro del branch de
clubes del shell actual.

## 7. Providers

- `seasonListProvider`
- `rosterListProvider`
- `rosterMembershipListProvider`
- `rostersByTeamProvider`
- `rostersBySeasonProvider`
- `activeRosterByTeamAndSeasonProvider`
- `rosterMembersProvider`
- `activeRosterMembersProvider`
- `availablePlayersForRosterProvider`
- `activeTeamIdForPlayerProvider`, agregado para la transición desde
  `Player.teamId`.

Los providers derivados observan los AsyncNotifiers base y se recalculan
después de altas, ediciones, cierres, archivados y bajas lógicas.

## 8. Reglas de negocio

- `startDate` debe ser anterior a `endDate`.
- Solo puede existir un roster activo por Team y Season.
- No se permite repetir Player dentro de un Roster.
- El dorsal es único dentro del Roster.
- `leftAt` no puede ser anterior a `joinedAt`.
- Una Season completada o archivada no acepta nuevas altas.
- Un Roster cerrado o archivado no acepta modificaciones.
- La baja de RosterMembership conserva el registro y completa su historial.
- El archivado de Season y Roster es lógico.

## 9. Tests

Se escribieron tests para:

- fechas inválidas de Season;
- jugador duplicado;
- dorsal duplicado;
- baja lógica con conservación del registro;
- fecha de baja inválida;
- bloqueo de altas en Season completada;
- bloqueo de modificaciones en Roster cerrado;
- selección del roster activo;
- duplicidad de roster activo.

Estado: **pendientes de ejecución en un entorno con Flutter**.

## 10. Resultado de flutter analyze

**No ejecutado.** El comando `flutter` no está instalado o no está disponible
en `PATH` en el entorno actual. No se afirma ningún resultado.

## 11. Resultado de flutter test

**No ejecutado.** El comando `flutter` no está instalado o no está disponible
en `PATH` en el entorno actual. No se afirma ningún resultado.

Comandos pendientes:

```sh
flutter pub get
dart format .
flutter analyze
flutter test
```

## 12. Riesgos

- No fue posible compilar ni ejecutar tests localmente.
- La numeración SB-014 colisiona con el spec histórico de Live Center; se
  documentó sin renombrar archivos históricos.
- Los datos continúan siendo volátiles porque los data sources son en memoria.
- La regla de dorsal único se aplica a todo el historial del roster; una
  flexibilización futura requeriría decisión explícita de producto.

## 13. Deuda técnica

- Migrar consumidores restantes y eliminar `Player.teamId` en un sprint
  coordinado con persistencia.
- Normalizar la numeración histórica de Live Center.
- Ejecutar pruebas de widgets y navegación con Flutter disponible.
- Migrar memory data sources a Drift en el sprint autorizado correspondiente.

## 14. Decisiones pendientes

- Definir si un dorsal histórico puede reutilizarse dentro del mismo roster.
- Definir el sprint documental que renumerará Live Center.
- Definir estrategia de migración de datos para retirar `Player.teamId`.

## 15. Próximo sprint recomendado

Ejecutar una validación técnica corta en un entorno con Flutter, corregir
cualquier hallazgo de análisis/tests y luego continuar con persistencia local
cuando Drift sea autorizado. No se recomienda eliminar `Player.teamId` antes
de contar con migración de datos.
