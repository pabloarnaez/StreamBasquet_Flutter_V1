# SB-002: Design System

## Objetivo

Definir los tokens de diseño que garantizan consistencia visual en toda la aplicación.

## Tokens

### Colores

Definidos en `lib/core/theme/app_colors.dart`.

| Token | Valor | Uso |
|-------|-------|-----|
| `primary` | `#0066FF` | Acciones principales, enlaces |
| `secondary` | `#FF7A00` | Acentos, badges |
| `success` | `#2ECC71` | Estados positivos |
| `warning` | `#F39C12` | Alertas |
| `error` | `#E74C3C` | Errores |
| `black` | `#121212` | Fondo oscuro |
| `white` | `#FFFFFF` | Fondo claro |
| `grey50–900` | Escala de grises | Fondos, bordes, textos secundarios |

El tema se construye usando `colorSchemeSeed: AppColors.primary`.

### Tipografía

Definida en `lib/core/theme/app_typography.dart`.

| Estilo | Font Size | Weight | Uso |
|--------|-----------|--------|-----|
| `headlineLarge` | 32px | Bold | Títulos de página |
| `headlineMedium` | 24px | W700 | Subtítulos |
| `title` | 18px | W600 | Títulos de sección |
| `body` | 15px | Normal | Texto corriente |
| `caption` | 13px | Normal | Texto secundario |

Fuente: **Inter** (Google Fonts).

### Espaciados

Definidos en `lib/core/theme/app_spacing.dart`.

| Token | Valor |
|-------|-------|
| `xxs` | 4px |
| `xs` | 8px |
| `sm` | 12px |
| `md` | 16px |
| `lg` | 24px |
| `xl` | 32px |
| `xxl` | 48px |
| `xxxl` | 64px |

Helpers: `AppSpacing.all(value)`, `symmetric()`, `horizontal()`, `vertical()`.

### Radios

Definidos en `lib/core/theme/app_radius.dart`.

| Token | Valor |
|-------|-------|
| `xxs` | 4px |
| `xs` | 8px |
| `sm` | 12px |
| `md` | 16px |
| `lg` | 24px |
| `full` | 999px |

Helpers: `AppRadius.all(radius)`, `top(radius)`, `bottom(radius)`.

### Sombras

Definidas en `lib/core/theme/app_shadows.dart`.

| Token | Blur | Offset | Uso |
|-------|------|--------|-----|
| `small` | 6px | (0, 2) | Cards elevadas |
| `medium` | 12px | (0, 6) | Modales |
| `large` | 24px | (0, 12) | Diálogos |

### Duraciones

Definidas en `lib/core/theme/app_duration.dart`.

| Token | Valor | Uso |
|-------|-------|-----|
| `fastest` | 100ms | Micro-interacciones |
| `fast` | 200ms | Hover, focus |
| `medium` | 350ms | Transiciones estándar |
| `slow` | 500ms | Page transitions |
| `slower` | 700ms | Splash, loaders |
| `splash` | 2s | Duración de splash screen |

## Widgets compartidos

Los widgets compartidos están en `lib/shared/widgets/` y usan el prefijo `SB`.

- `SBAppBar` — AppBar personalizada
- `SBAvatar` — Avatar de usuario
- `SBButton` — Botón principal con icono
- `SBCard` — Tarjeta genérica
- `SBChip` — Chip de estado
- `SBDivider` — Divisor temático
- `SBInput` — Campo de texto
- `SBLoading` — Indicador de carga
- `SBLogo` — Logotipo de la aplicación
- `SBScaffold` — Scaffold base con AppBar integrada

## Criterios de aceptación

- [x] Todos los tokens están definidos y documentados
- [x] El tema claro y oscuro se genera correctamente
- [x] Los widgets compartidos usan los tokens definidos
- [x] Los helpers de espaciado y radio son funcionales
