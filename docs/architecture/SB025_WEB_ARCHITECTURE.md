# SB-025.1 — Web Architecture

**Rama:** `feature/sb-025-web-foundation`
**Fecha:** 2026-08-17

## 1. Objetivo

Convertir Stream Básquet en una app web desplegable con la menor superficie de
cambio sobre el camino MVP, manteniendo el modelo de capas (Feature First,
Repository Pattern, Riverpod, GoRouter) ya establecido.

## 2. Plataforma y assets

- Flutter Web habilitado (`web/`) sin regenerar `lib/`.
- `web/index.html`: SPA con `flutter_bootstrap.js`, base href `$FLUTTER_BASE_HREF`
  (sustituido por `--base-href`), viewport responsive y metadata "Stream Básquet".
- `web/manifest.json` + favicon: PWA básica (standalone, `start_url "/"`).
- `web/_redirects`: regla SPA-fallback para hosts Netlify-compatibles.

## 3. Estrategia de URL (refresh / deep links)

Se usa la **path strategy** (default de GoRouter). La app nunca depende del hash.

Consecuencia: al refrescar o abrir un deep link en una ruta no raíz
(e.g. `/dashboard`, `/partidos/abc`), el host debe servir `index.html` para
cualquier path (SPA-fallback) y dejar que GoRouter resuelva. Opciones por host:

- **Netlify**: `web/_redirects` con `/*  /index.html  200` (ya provisto).
- **GitHub Pages**: archivo `404.html` que redirija a `index.html` (SPA fallback).
- **Nginx**: `try_files $uri $uri/ /index.html;`.
- **Vercel**: `rewrites` en `vercel.json` hacia `/index.html`.

El `base href` se fija con `flutter build web --base-href` cuando la app se
sirva desde un subdirectorio (no es el caso raíz del MVP).

## 4. Configuración por entorno

Selección en tiempo de compilación (`--dart-define=ENV`):

- `development` → `https://dev.api.streambasquet.com` (logs on).
- `staging` → `https://staging.api.streambasquet.com` (logs on).
- `production` → `https://api.streambasquet.com` (logs off).

Comandos:

```
flutter run   --dart-define=ENV=development
flutter build web --release --dart-define=ENV=staging
flutter build web --release --dart-define=ENV=production
```

`.env.example` documenta las variables sin incluir secretos. Supabase (solo
anon key) queda pendiente para SB-025.2. Nunca compilar con service role.

## 5. Navegación y guards

- `appRouter` (GoRouter) con `refreshListenable` + `redirect` centralizado
  (`resolveAuthRedirect`): auth guard, tenant guard, módulos, forbidden.
- `errorBuilder` → `AppErrorPage`: cubre rutas desconocidas (404) y errores de
  navegación/inicialización sin stack traces.
- Rutas públicas (`/en-vivo`, `/streaming/:id`) y rutas `/internal/*` protegidas
  por los guards existentes (verificado por la suite).
- Deep links: los paths de `AppRoutes` son estables y testeables.

## 6. Compatibilidad web del camino MVP

Auditoría (SB-025.1):

- Sin `dart:io`, `dart:ffi`, `dart:isolate`, `dart:mirrors` en `lib/`.
- Sin paths locales ni APIs nativas.
- Plugins: `shared_preferences` (localStorage), `dio` (XHR), `google_fonts`,
  `flutter_svg` — todos compatibles web.
- `Timer.periodic` (Mesa de Control) cancelado en `dispose`.
- Sin imports condicionales requeridos.

## 7. Estados de error en web

| Escenario | Manejo |
|---|---|
| Configuración inválida | `SupabaseConfig.hasValidConfig == false` (pendiente SB-025.2) |
| Sesión expirada | `SessionExpiredPage` (ruta existente) |
| Sin conexión | errores de datasource → estados `SbErrorState` por feature |
| Ruta desconocida | `AppErrorPage` (404) vía `errorBuilder` |
| Error de inicialización | `AppErrorPage` genérica (sin stack trace) |

## 8. Construcción

- `flutter build web --release` produce `build/web/` con `main.dart.js`
  (~4 MB), `flutter_service_worker.js`, canvaskit/skwasm, assets y manifest.

## 9. Limitaciones SB-025.1

- No hay backend real (pendiente SB-025.2).
- El SPA-fallback depende de la configuración del hosting elegido.
- La observabilidad y el error-reporting web quedan para SB-025.2+.