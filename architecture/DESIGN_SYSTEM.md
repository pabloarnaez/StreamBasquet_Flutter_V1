# Design System Architecture

## Visión general

El sistema de diseño de Stream Básquet sigue Material 3 y se implementa mediante tokens reutilizables.

## Tokens

### Colores

- **Paleta plana** — Colores fijos definidos en `AppColors`
- **ColorScheme** — Generado por `colorSchemeSeed` en `AppTheme`
- **Uso**: Los widgets compartidos usan `AppColors.primary` directamente

### Tipografía

- **Fuente**: Inter (Google Fonts)
- **Estilos**: `headlineLarge`, `headlineMedium`, `title`, `body`, `caption`
- **Uso**: `AppTypography.estilo` donde se necesita

### Espaciado

- **Escala**: 4, 8, 12, 16, 24, 32, 48, 64
- **Helpers**: `AppSpacing.all()`, `symmetric()`, `horizontal()`, `vertical()`
- **Uso**: `AppSpacing.md` en lugar de números mágicos

### Radios

- **Escala**: 4, 8, 12, 16, 24, 999
- **Helpers**: `AppRadius.all()`, `top()`, `bottom()`
- **Uso**: `AppRadius.md` en lugar de `Radius.circular(16)`

### Sombras

- **Escala**: `small`, `medium`, `large`
- **Uso**: `AppShadows.medium` en cards y modales

### Duraciones

- **Escala**: 100ms, 200ms, 350ms, 500ms, 700ms, 2s
- **Uso**: `AppDuration.medium` en animaciones

## Widgets compartidos

Todos los widgets compartidos están en `lib/shared/widgets/` y usan el prefijo `SB`.

### Principios de diseño

1. **Consistencia** — Todos los widgets usan los tokens definidos
2. **Personalización** — Los widgets aceptan parámetros para adaptarse
3. **Reutilización** — No crear nuevos widgets si uno existente sirve
4. **Composición** — Widgets complejos se construyen a partir de widgets simples

### Catálogo

| Widget | Archivo | Parámetros clave |
|--------|---------|-----------------|
| `SBAppBar` | `sb_app_bar.dart` | `title`, `actions`, `leading` |
| `SBAvatar` | `sb_avatar.dart` | `imageUrl`, `size`, `name` |
| `SBButton` | `sb_button.dart` | `label`, `icon`, `onPressed`, `variant` |
| `SBCard` | `sb_card.dart` | `child`, `padding`, `onTap` |
| `SBChip` | `sb_chip.dart` | `label`, `color`, `icon` |
| `SBDivider` | `sb_divider.dart` | `thickness`, `indent` |
| `SBInput` | `sb_input.dart` | `label`, `controller`, `validator` |
| `SBLoading` | `sb_loading.dart` | `size`, `color` |
| `SBLogo` | `sb_logo.dart` | `size`, `showText` |
| `SBScaffold` | `sb_scaffold.dart` | `title`, `body`, `actions` |
