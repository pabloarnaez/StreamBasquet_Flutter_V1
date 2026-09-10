# SB-025.1 — Web Foundation — Report

**Rama:** `feature/sb-025-web-foundation`
**Base:** `develop/mvp-v0.2` (`f111152`)
**Fecha:** 2026-08-17

## Resumen

Preparación de Stream Básquet como producto web desplegable: habilitación de la
plataforma Flutter Web, configuración de `web/`, estrategia de URL para
refresh/deep links, configuración por entorno sin secretos, auditoría de
compatibilidad web del camino MVP, manejo de rutas desconocidas y errores de
navegación, y build release reproducible.

## Entregables

### Plataforma web
- `web/` habilitado (`flutter create --platforms web .`) sin tocar `lib/`.
- `web/index.html`: viewport responsive, `lang="es"`, título y descripción
  "Stream Básquet", meta de theme-color, favicon y manifest.
- `web/manifest.json`: `name`/`short_name` "Stream Básquet", `start_url "/"`,
  `scope "/"`, `display standalone`, `orientation any`.
- `web/_redirects`: SPA fallback (`/* /index.html 200`) para refresh y deep
  links en hosts estáticos compatibles.
- Favicon e iconos PWA mínimos (`favicon.png`, `icons/Icon-*`).

### Router / deep links / errores
- Estrategia URL: path strategy (por defecto de GoRouter), documentada en
  `docs/architecture/SB025_WEB_ARCHITECTURE.md` junto con el requisito de
  SPA-fallback en el host.
- `errorBuilder` en `appRouter` → `AppErrorPage` (`lib/core/router/app_error_page.dart`):
  ruta desconocida (404) o error de navegación/inicialización, sin stack traces
  para el usuario, con acción "Volver al inicio".
- Deep links estables vía `AppRoutes` (contrato cubierto por test).
- Guards existentes (auth, tenant, módulos, forbidden) sin cambios y revalidados
  por la suite completa.

### Entornos
- Flavors existentes validados: `development` / `staging` / `production` vía
  `--dart-define=ENV=...` (`AppConfig.current`).
- `.env.example` actualizado: sin secretos, documenta el mecanismo por flavor y
  deja pendiente explícito Supabase (anon key) para SB-025.2.
- Sin service role, sin claves reales, sin Supabase conectado.

### Compatibilidad web
- Auditoría del camino MVP: sin `dart:io`, sin APIs nativas, sin paths locales,
  sin plugins incompatibles (shared_preferences/dio/google_fonts/flutter_svg
  soportan web), `Timer.periodic` de Mesa de Control correctamente cancelado.
- No se requirieron imports condicionales; no se encontraron incompatibilidades
  reales que corregir.

## Tests

- Nuevos: **19** tests en:
  - `test/core/config/web_config_test.dart` (archivos `web/`, entornos/flavors, sin secretos).
  - `test/core/router/app_error_page_test.dart` (estado 404, error genérico sin
    stack trace, responsive 320px, text scale 1.6).
  - `test/core/router/deep_links_test.dart` (contrato de rutas para refresh/deep links).

## Validación

- `dart format .`: aplicado.
- `flutter analyze`: **0 errores / 0 warnings** (116 infos, baseline 114).
- `flutter test`: **386/386 OK** (baseline 367 + 19 nuevos), 0 skipped.
- `flutter build web --release`: **√ Built build/web** (main.dart.js 4.0 MB,
  assets, canvaskit/skwasm, manifest, favicon e icons presentes).
- `git diff --check`: limpio.

## Riesgos / pendientes hacia SB-025.2

- Verificar SPA-fallback en el hosting elegido (Netlify `_redirects`, etc.).
- Confirmar deep links `/internal/*` en el entorno desplegado.
- Agregar backend real (Supabase) solo en SB-025.2 (dependencia ya declarada).