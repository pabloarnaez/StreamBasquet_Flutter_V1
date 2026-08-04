# PRD SB-023 — Organizaciones multi-tenant

## Objetivo

Permitir que una misma instalación atienda varias organizaciones y que un usuario pueda pertenecer a una o más sin mezclar información.

## Alcance MVP

- Organización, configuración, branding básico, módulos y slug global.
- Membresías y permisos resueltos dentro del tenant activo.
- Selección, cambio, creación y configuración de organización.
- Aislamiento en entidades/datasources Memory y endurecimiento SQL incremental.
- Estados de carga, vacío, acceso denegado y organización archivada.

## Seguridad

La UI nunca es la barrera definitiva. El backend valida membresía, tenant, permiso, estado y relaciones; RLS deniega por defecto. El `organizationId` de un recurso no puede cambiar mediante una actualización ordinaria.

## Fuera de alcance

Pagos, alta de `superAdmin`, despliegue remoto de la migración y validación server-side contra una instancia Supabase real.
