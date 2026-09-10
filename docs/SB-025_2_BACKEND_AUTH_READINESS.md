# SB-025.2 — Backend & Auth Readiness

**Fecha:** 2026-08-17
**Dependencia:** SB-025.1 (Web Foundation) **completado, auditado GO e integrado**
en `develop/mvp-v0.2` (merge `61fecff`; ver `docs/reports/SB-025_1_WEB_AUDIT_REPORT.md`
y `docs/reports/SB-025_1_INTEGRATION_REPORT.md`).

## Estado actual (lo que SB-025.1 dejó listo)

- Build web release reproducible (`flutter build web --release`).
- Entornos dev/stg/prod vía `--dart-define=ENV` (sin secretos).
- Deep links / refresh con path strategy + SPA-fallback documentado.
- Guards de auth/tenant/módulos y error page sin stack traces.
- `.env.example` sin secretos; Supabase pendiente de conexión.

## Qué falta conectar (alcance SB-025.2)

1. **SDK de Supabase**: agregar dependencia y `Supabase.initialize` solo en este
   sprint (justificado y autorizado por el sprint).
2. **Auth real**: reemplazar el auth de memoria por Auth de Supabase conectado a
   los repositories prioritarios.
3. **Persistencia real priorizada**:
   1. organizations → 2. memberships/users → 3. clubs → 4. teams → 5. players →
   6. seasons/rosters → 7. matches → 8. convocations → 9. control table → 10. live events.
4. **Migraciones SQL**: validar V3–V6 de SB-023 y nuevas en Supabase remoto;
   RLS validada server-side.
5. **Cierre de SB-023 pendiente**: migrar settings key/value a fila por tenant;
   terminar y validar el refactor de `tenant_context_service` (test en rojo del
   checkout canónico).

## Reglas de seguridad obligatorias

- Solo anon key en el bundle web; service role **nunca** en cliente ni en repo.
- Ningún secreto en `.env*` commitado.
- RLS como fuente de autorización server-side; el cliente nunca confía en la UI.

## Configuración esperada (referencia, sin valores reales)

```
# web/.env (NO commitear) — valores de relleno para referencia
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

`SupabaseConfig.hasValidConfig` ya detecta configuración inválida (defaults) y
sirve como estado de "configuración inválida" para SB-025.1 (#7).

## Criterio de listo SB-025.2

- Auth real operativo en web; persistencia real verificada en el flujo E2E del
  MVP; RLS validada server-side; migraciones aplicadas; 0 errores/0 warnings/
  0 skipped; build web release OK; sin secretos en repo.