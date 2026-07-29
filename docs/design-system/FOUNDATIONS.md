# Foundations

## Color

`SbColors` conserva la identidad azul eléctrico, naranja, blanco y neutrales.
Expone `primary`, `secondary`, `surface`, `surfaceContainer`,
`surfaceElevated`, `success`, `warning`, `error`, `info`, `textPrimary`,
`textSecondary`, `textDisabled`, `border`, `borderStrong` y `disabled`.
Las variantes oscuras alimentan `ColorScheme`; los componentes deben consumir
el esquema activo y no colores literales.

## Espaciado y radios

`SbSpacing`: `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32, `xxl` 48 y
`xxxl` 64. `SbRadius`: `small` 8, `medium` 12, `large` 16,
`extraLarge` 24 y `full` 999.

## Tipografía

`SbTypography` genera el `TextTheme` con la pila local de Flutter, sin descargas
de fuentes en runtime, y ofrece
los roles `display`, `headline`, `title`, `body`, `label` y `numericDisplay`.
Este último usa cifras tabulares para marcadores y estadísticas.

## Responsive, elevación y movimiento

- `SbBreakpoints`: mobile 0–599, tablet 600–1023, desktop 1024–1439 y wide
  desde 1440.
- `SbElevation`: `none`, `low`, `medium` y `high`.
- `SbMotion`: `instant`, `fast`, `standard`, `slow` y curvas semánticas.
  `effectiveDuration` respeta la preferencia de movimiento reducido.
