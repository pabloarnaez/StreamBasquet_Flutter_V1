# SB-014 — Diagnóstico previo: Temporadas y Planteles

**Fecha:** 2026-07-28  
**Estado:** Aprobado para implementación  
**Rama:** `feature/sb-006-seasons-rosters`

## Identificación y trazabilidad

El alcance fue autorizado inicialmente como SB-006. Para evitar colisionar con
`specs/SB-006_APP_SHELL.md`, el identificador oficial de este sprint es
**SB-014 — Temporadas y Planteles**.

La rama conserva el nombre `feature/sb-006-seasons-rosters` por trazabilidad.
No se renombrarán archivos históricos.

## Estado de partida

- `main` y `origin/main` apuntaban a `ec67fc4` al crear la rama.
- El árbol de trabajo estaba limpio.
- Existe una implementación parcial de Season, Roster y RosterMembership en
  `features/tournaments`.
- Flutter y GitHub CLI no están disponibles en el entorno actual.

## Archivos existentes que se reutilizarán

- `lib/features/tournaments/domain/entities/season.dart`
- `lib/features/tournaments/domain/entities/roster.dart`
- `lib/features/tournaments/domain/entities/roster_membership.dart`
- `lib/features/tournaments/domain/enums/`
- `lib/features/tournaments/domain/repositories/`
- `lib/features/tournaments/data/datasources/`
- `lib/features/tournaments/data/repositories/`
- `lib/features/tournaments/data/mock/`
- `lib/features/tournaments/presentation/providers/tournament_providers.dart`
- `lib/features/tournaments/presentation/pages/`
- `lib/features/tournaments/presentation/widgets/`
- `lib/features/clubs/presentation/pages/team_detail_page.dart`
- `lib/features/players/domain/entities/player.dart`
- `lib/features/players/presentation/providers/player_providers.dart`
- `lib/core/router/app_routes.dart`
- `lib/core/router/app_router.dart`
- Design System y widgets compartidos existentes.

## Archivos previstos para modificación

- Entidades, repositorios y data sources de Season/Roster/RosterMembership.
- Providers y AsyncNotifiers de `features/tournaments`.
- Formularios y páginas de temporadas y planteles.
- `TeamDetailPage`.
- Constantes y configuración de GoRouter.
- Barrels de `features/tournaments`.
- Documentación de dominio, decisiones, roadmap y estado del proyecto cuando
  sea necesario para reflejar SB-014.

## Archivos nuevos previstos

- Servicio de dominio para validar las reglas cruzadas de planteles.
- Página de listado de planteles.
- Tests unitarios de fechas, duplicidades, baja lógica, roster cerrado y
  selección del roster activo.
- `SB-014_REPORT.md`.

## Estrategia de validación de reglas

- Las invariantes propias de una entidad se expondrán en dominio.
- Las reglas que requieren consultar colecciones o entidades relacionadas se
  centralizarán en un servicio de dominio y se aplicarán desde los
  repositorios/data sources o notifiers.
- Los widgets solo validarán formato y presentarán errores; no serán la fuente
  de verdad de las reglas.
- Las bajas serán lógicas mediante estado, `isActive`, `leftAt` y
  `updatedAt`, preservando el registro.
- Los providers derivados observarán los AsyncNotifiers base antes de calcular
  filtros, para invalidarse después de cada mutación.

## Transición de `Player.teamId`

`Player.teamId` se conserva sin cambios de contrato para compatibilidad. La
pertenencia temporal y actual se resolverá exclusivamente mediante
RosterMembership → Roster → Team. Las nuevas pantallas de planteles no
escribirán ni consultarán `Player.teamId` para determinar membresía. Su futura
eliminación se registrará como deuda técnica y requerirá un sprint de
migración independiente.

## Validación prevista

Comandos obligatorios, pendientes de ejecutar en un entorno con Flutter:

```sh
flutter pub get
dart format .
flutter analyze
flutter test
```

Mientras Flutter no esté disponible se hará revisión manual de imports, tipos,
rutas, firmas y consistencia entre contratos e implementaciones. No se
declarará ningún comando como aprobado sin ejecución real.
