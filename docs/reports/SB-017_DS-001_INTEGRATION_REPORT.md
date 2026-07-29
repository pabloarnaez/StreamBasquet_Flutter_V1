# SB-017 + DS-001 — Reporte de integración

## Estado

DS-001 y SB-017 se integraron localmente sobre `develop/mvp-v0.2`, sin push ni
merge a `main`. La rama funcional fue rebasada sobre la base que contiene
DS-001 antes de adaptar su presentación.

## Commits integrados

- Base estable SB-016: `5ffcd79`.
- DS-001: `5a209b2` (`feat: add DS-001 design system foundations`).
- Merge DS-001 en develop: `2727d81`.
- SB-017 original: `f484f28`; su hash cambió por el rebase solicitado.

## Conflictos

El merge de DS-001 y el rebase de SB-017 finalizaron sin conflictos textuales.
Se verificaron especialmente `app_router.dart`, `app_shell.dart`,
`match_detail_page.dart`, temas, barrels y documentación. Se conservaron la
ruta interna `/design-system`, las rutas de convocatorias y la integración
desde el detalle del partido.

## Componentes DS reutilizados

- `SbPrimaryButton` y `SbSecondaryButton`.
- `SbCard`.
- `SbStatusBadge`.
- `SbSearchField`.
- `SbEmptyState`, `SbErrorState` y `SbLoadingIndicator`.
- `SbConfirmationDialog`.
- `SbTextButton`.
- `SbResponsiveContainer`.
- Tokens `SbSpacing` y `SbBreakpoints`.

## Componentes locales conservados

El selector mediante `CheckboxListTile`, la designación visual de capitán y la
composición de acciones por estado continúan dentro de Convocatorias. Su
semántica es específica del flujo y no justifica una abstracción global.

## Migraciones y responsive

Las páginas de listado y editor dejaron de duplicar botones, cards, búsqueda y
estados de feedback. El contenido se limita con `SbResponsiveContainer`; los
tokens cubren móvil, tablet y escritorio. El catálogo DS cuenta con pruebas de
renderizado a 390, 800 y 1440 píxeles.

## Validación

Se ejecutaron `flutter pub get`, `dart format .`, `flutter analyze` y
`flutter test --reporter expanded`:

- dependencias resueltas sin cambios de versión;
- formato: 206 archivos revisados, 0 cambios pendientes;
- analyze: 0 errores, 0 warnings y 39 infos históricos;
- tests: 46/46 aprobados.

No se generaron capturas ni golden tests porque el repositorio no dispone de
infraestructura golden.

## Deuda técnica

- Permanecen infos históricos del analyzer fuera del alcance de integración.
- Los widgets heredados de `lib/shared/widgets` requieren migración gradual.
- Convocatorias necesita pruebas widget end-to-end cuando exista un harness de
  navegación y providers para flujos completos.
- El datasource en memoria deberá evolucionar dentro de la estrategia
  offline-first sin cambiar contratos de dominio.

## Readiness SB-018

La convocatoria bloqueada conserva una fuente única de jugadores, dorsales y
capitán, y queda disponible para que SB-018 implemente Mesa de Control. SB-018
debe consumir el dominio y providers existentes, sin duplicar elegibilidad ni
usar `Player.teamId`.
