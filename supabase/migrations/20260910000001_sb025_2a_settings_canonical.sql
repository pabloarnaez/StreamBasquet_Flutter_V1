-- Stream Básquet — SB-025.2A: settings canónicos por tenant
-- Migration V7 (incremental, non destructive). Applies after 20260808000006.
--
-- Canoniza la fila única de organization_settings introducida en la V3:
--   a) la columna legacy key/value (V1: setting_key/setting_value) deja de ser
--      obligatoria; la fila canónica ya vive en las columnas tenant de la V3;
--   b) se agrega updated_at para equivalencia con el modelo de la app.
--
-- No se modifican migraciones anteriores, no se eliminan datos legacy y no se
-- introduce ningún USING(true).

ALTER TABLE public.organization_settings
  ALTER COLUMN setting_key DROP NOT NULL;

ALTER TABLE public.organization_settings
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ;

COMMENT ON COLUMN public.organization_settings.setting_key IS
  'Legacy key/value (V1). La fila canónica por tenant usa las columnas de la V3.';

COMMENT ON COLUMN public.organization_settings.updated_at IS
  'Última actualización de la fila canónica de settings (SB-025.2A).';