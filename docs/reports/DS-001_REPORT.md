# DS-001 — Design System Foundations

## Estado

Implementación funcional completada en `design/ds-001-foundations`.

## Entregables

- Foundations semánticas: color, tipografía, espaciado, radio, breakpoints,
  elevación y movimiento.
- Temas Material 3 claro y oscuro.
- Componentes: cuatro botones, card, badge, tres fields, tres estados de
  feedback, diálogo, filter bar, section header y responsive container.
- Barrel público en `lib/core/design_system/design_system.dart`.
- Catálogo no público en `/internal/design-system`.
- Documentación operativa en `docs/design-system/`.

## Integración y migración

`AppTheme` delega en `SbTheme`, manteniendo la API existente. No se migraron
pantallas ni widgets legacy: la adopción queda definida por componente y
feature en `MIGRATION_PLAN.md`.

No se modificaron Convocatorias, `MatchDetailPage`, `AppShell` ni reglas de
negocio. El router sólo recibió la ruta interna del catálogo.

## Calidad

Los tests cubren ThemeData light/dark, tokens principales, botones disabled y
loading, badge, empty state, responsive container y catálogo completo en ambos
temas.

- `dart format .`: 191 archivos revisados; cambios DS-001 formateados.
- `flutter analyze`: 0 errores, 0 warnings y 39 infos preexistentes fuera del
  alcance.
- `flutter test --reporter expanded`: 45 tests aprobados.

## Deuda y riesgos

- Conviven temporalmente `core/theme`, `shared/widgets` y el nuevo sistema.
- No hay golden tests ni auditoría automatizada de contraste.
- La migración masiva aumentaría riesgo de regresión; debe mantenerse
  incremental.
- El catálogo es una ruta interna sin autenticación específica y no debe
  enlazarse desde la navegación de producto.
