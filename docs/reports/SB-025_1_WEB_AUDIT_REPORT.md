# SB-025.1 — Web Foundation — Audit Report

**Rama auditada:** `feature/sb-025-web-foundation`
**Commit auditado:** `0445152` (`feat: implement SB-025.1 web foundation`)
**Base:** `develop/mvp-v0.2` (`f111152`)
**Fecha auditoría:** 2026-08-17
**Resultado:** GO para integración (sin hallazgos bloqueantes)

## 1. Web build

- `flutter build web --release`: **exitoso** (`√ Built build\web`).
- `build/web/` completo: `index.html`, `manifest.json`, `_redirects`,
  `favicon.png`, `flutter_bootstrap.js`, `flutter_service_worker.js`,
  `main.dart.js`, `version.json`, `assets/` (images, icons, flags, fonts,
  shaders) y `canvaskit`/`skwasm`.
- Tamaño: **`main.dart.js` = 4.009.503 bytes (~3,82 MiB)** sin optimización
  prematura (acceptance: reportar, no optimizar en este sprint).
- Sin secretos en artefactos (escaneo de patrones en todo `build/web`).

## 2. Deep links

- Estrategia URL: **path strategy** (default de GoRouter, sin override).
- `web/_redirects`: `/*    /index.html  200` → SPA fallback correcto para
  refresh y deep links.
- Rutas GoRouter estables: `AppRoutes` (splash `/`, dashboard `/dashboard`,
  `/clubes`, `/partidos/:matchId`, `/en-vivo`, `/streaming/:id`, `/internal/*`)
  con contrato cubierto por `test/core/router/deep_links_test.dart`.
- 404 controlado: `errorBuilder` → `AppErrorPage` ("Página no encontrada").
- Ruta inválida **sin stack trace** al usuario (test verifica ausencia de
  textos de excepción y navegación "Volver al inicio").

## 3. Guards

- `resolveAuthRedirect` centraliza auth/tenant/módulos/forbidden; sin
  ramificación por plataforma (`kIsWeb`, `defaultTargetPlatform`, `Platform.`,
  `dart:html/js` ausentes en `lib/`) → **web no introduce bypass.**
- Cubierto por `test/core/router/auth_redirect_test.dart`: login, splash,
  inicio/clubes/dashboard (requieren organización), `forbidden` por permisos,
  `/streaming/:id` público con permiso, archived/denied.
- `/internal/*` (design-system, remote-sync) protegidos por módulos/permisos.
- Live públicas (`/en-vivo`, `/streaming/:id`) sin exigir organización.

## 4. Compatibilidad web

- Búsqueda en `lib/`: **sin `dart:io`, `dart:ffi`, `dart:isolate`**; sin
  filesystem local, sin APIs nativas, sin `dart:html/js`.
- Plugins del MVP: `shared_preferences` (localStorage), `dio` (XHR),
  `google_fonts`, `flutter_svg` — todos compatibles web.
- Sin imports condicionales requeridos.
- Sin incompatibilidades reales que corregir en el camino MVP.

## 5. UX responsive

| Pantalla | Validación |
|---|---|
| Error page | Test widget: 320 px y text scale 1.6 sin overflow |
| Login | Responsiva por construcción (SafeArea + SingleChildScrollView + ConstrainedBox 420) |
| Selector de organización | `organizations_pages_test` (suite verde) |
| Dashboard | Test widget: mobile 320 px, tablet, desktop, text scaling 1.6 sin overflow |
| Partidos | Layout scrollable DS-001; suite verde (sin overflow reportado) |
| Convocatorias | Ídem (layout scrollable, suite verde) |
| Mesa de Control | `control_table_route_test` + controlador con timer cancelado |
| Live | Layouts scrollable/DS-001; suite verde |

Sin overflow crítico. Cobertura widget dedicada en las pantallas nuevas
(error page) y clave (dashboard); el resto se valida por patrón de layout +
suite. QA-E2E en navegador queda para SB-025.2 tras el deploy.

## 6. Configuración

- Flavors `development` / `staging` / `production` vía `--dart-define=ENV`
  (test `web_config_test.dart`).
- Sin service role; `.env.example` sin valores reales; sin claves hardcodeadas.
- Error claro si falta config futura: `SupabaseConfig.hasValidConfig == false`
  con defaults y `AuthFailureType.configurationMissing`
  ("El servicio de acceso no está configurado").

## 7. Seguridad web

- Escaneo en `web/` y `build/web`: **sin** secrets, service role, tokens reales
  ni endpoints privados (solo URLs públicas de API por flavor).

## 8. Tests y quality gate

- `flutter analyze`: **0 errores / 0 warnings** (116 infos).
- `flutter test --reporter expanded`: **386/386 OK, 0 failed, 0 skipped**.
- `flutter build web --release`: OK.
- `git diff --check`: limpio.
- `git status`: limpio.

## 9. Hallazgos

- **Ningún defecto bloqueante.** No se requirió commit de corrección.
- Residual no bloqueante: QA-E2E en navegador real (breakpoints + deep links
  server-side) pendiente para SB-025.2; cobertura widget dedicada para
  partidos/convocatorias/live no priorizada en este sprint.

## Conclusión

SB-025.1 Web Foundation cumple requirements de auditoría:
build release reproducible y completo, deep links y 404 controlados, guards sin
bypass web, compatibilidad total del camino MVP, responsive sin overflow
crítico, configuración por entornos sin secretos, seguridad web limpia y suite
386/386 verde (0 errores/0 warnings/0 skipped).

**Decisión: GO PARA INTEGRACIÓN SB-025.1**