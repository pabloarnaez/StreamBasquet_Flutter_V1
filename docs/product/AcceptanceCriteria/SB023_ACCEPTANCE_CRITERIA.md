# SB-023 — Criterios de aceptación

- Slugs normalizados, únicos y sin palabras reservadas.
- Tenant activo validado contra membresía activa; selección inválida denegada sin fallback.
- Entidades institucionales preservan `organizationId` en igualdad, JSON y copias.
- Datasources Memory filtran por tenant y no exponen colecciones mutables.
- Selector, creación, settings, denied y archived son navegables y responsive.
- Migración incremental agrega índices, inmutabilidad, integridad cross-tenant y RLS sin `USING (true)` institucional.
- Tests previos y SB-023 pasan sin skipped; analyze queda sin warnings.
- La validación remota de Supabase queda explícitamente pendiente.
