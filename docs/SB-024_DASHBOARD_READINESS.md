# Preparación SB-024 — Dashboard

> **Bloqueado por auditoría SB-023:** el dashboard no debe comenzar hasta que
> las lecturas institucionales sean tenant-aware y RLS/FKs estén completas.

SB-024 puede consumir `activeOrganizationControllerProvider` y sus providers derivados para resolver organización, settings, permisos y módulos. Todo provider de dashboard deberá usar el tenant como parte de su identidad de caché y descartar resultados al cambiarlo.

Riesgos: validar la migración SB-023 en Supabase remoto, completar adapters Supabase de organizaciones y ejecutar pruebas RLS server-side antes de exponer métricas productivas. El dashboard no debe introducir consultas globales ni fallback al tenant anterior.
