# SB-025.1 — Web Foundation — Integration Report

**Rama objetivo:** `develop/mvp-v0.2`
**Rama integrada:** `feature/sb-025-web-foundation`
**Commits integrados:** `0445152` (implementación) + `71c2372` (auditoría)
**Base previa:** `f111152` (docs: complete SB-024 integration)
**Merge:** `61fecff` `feat: integrate SB-025.1 web foundation` (`--no-ff`, sin conflictos)
**Fecha:** 2026-08-17

## Proceso

- Verificación previa: `71c2372` es ancestro de `feature/sb-025-web-foundation`
  (merge-base OK), worktree de la rama limpio.
- Integración desde worktree limpio de `develop/mvp-v0.2` en
  `C:\Users\pablo\AppData\Local\Temp\opencode\sb0251-integrate` (sin cambios
  ajenos en el árbol de trabajo).
- Baseline pre-merge en el worktree limpio: analyze 0 errores/0 warnings
  (114 infos); **367/367 tests OK**.
- Backup local del HEAD de develop: `backup/develop-mvp-v0.2-pre-sb0251` = `f111152`.
- Merge `--no-ff` sin conflictos: `61fecff`.

## Contenido integrado (conservado intacto)

- `web/`: index.html (viewport/metadata), manifest.json, favicon + iconos PWA,
  `_redirects` (SPA fallback `/* /index.html 200`).
- Estrategia URL path (default GoRouter) para refresh/deep links.
- `AppErrorPage` + `errorBuilder` en `app_router.dart` (404 y errores sin stack
  traces al usuario).
- Guards existentes de auth/tenant/módulos/forbidden sin cambios (sin bypass web).
- Config de entornos dev/stg/prod (`--dart-define=ENV`) y `.env.example` sin secretos.
- Tests web (`web_config_test`, `app_error_page_test`, `deep_links_test`).
- Docs SB-025.1 (`SB-025_1_WEB_FOUNDATION_REPORT`, `SB025_WEB_ARCHITECTURE`,
  `SB-025_2_BACKEND_AUTH_READINESS`, `SB-025_1_WEB_AUDIT_REPORT`).

## Resultado de integración (validación post-merge)

- `flutter analyze`: **0 errores / 0 warnings** (116 infos).
- `flutter test --reporter compact`: **386/386 OK, 0 failed, 0 skipped**.
- `flutter build web --release`: **√ Built build/web**.
- `git diff --check`: limpio.
- `git status`: limpio (tras restaurar churn de `.dart_tool`).

## No se reintrodujo

- secretos, service role, tokens reales;
- bypass web de guards;
- `dart:io` en `lib/`;
- stack traces al usuario.

## Pendiente hacia SB-025.2

- Conectar Supabase (SDK + anon key), Auth real, persistencia priorizada,
  migraciones V3–V6/RLS, cerrar refactor ajeno de `tenant_context_service` y
  settings por tenant.