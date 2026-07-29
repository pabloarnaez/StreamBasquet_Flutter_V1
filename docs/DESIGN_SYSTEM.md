# Stream Básquet — Design System

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  

---

## Tabla de Contenidos

1. [Introducción](#1-introducción)
2. [Colores](#2-colores)
3. [Tipografía](#3-tipografía)
4. [Espaciados](#4-espaciados)
5. [Radios](#5-radios)
6. [Sombras](#6-sombras)
7. [Duraciones](#7-duraciones)
8. [Componentes](#8-componentes)
9. [Iconografía](#9-iconografía)
10. [Grid y Layouts](#10-grid-y-layouts)
11. [Responsive](#11-responsive)
12. [Dark Mode](#12-dark-mode)
13. [Accesibilidad](#13-accesibilidad)

---

# 1. Introducción

## 1.1 Propósito

Este documento define el sistema de diseño de Stream Básquet. Es la fuente única de verdad para todos los tokens visuales, componentes y patrones de la aplicación. Cualquier diseñador o desarrollador debe consultar este documento antes de crear nuevas pantallas o componentes.

## 1.2 Principios del Design System

| Principio | Descripción |
|-----------|-------------|
| **Consistencia** | Todos los componentes usan los mismos tokens. No hay valores hardcodeados. |
| **Composición** | Los componentes complejos se construyen a partir de componentes simples. |
| **Reutilización** | No crear un nuevo componente si uno existente puede adaptarse. |
| **Tematicidad** | El sistema soporta temas claro y oscuro con los mismos tokens base. |
| **Escalabilidad** | Los tokens y componentes están diseñados para funcionar en 6 plataformas. |

## 1.3 Stack Tecnológico

| Capa | Tecnología |
|------|-----------|
| Framework UI | Flutter 3.x + Material 3 |
| Fuentes | Google Fonts (Inter) |
| Iconos | Material Icons + SVG |
| Tema | `colorSchemeSeed` con paleta personalizada |

---

# 2. Colores

## 2.1 Paleta Base

Los colores están definidos en `lib/core/theme/app_colors.dart`.

### Colores de Marca

| Token | Valor Hex | Muestra | Uso |
|-------|-----------|---------|-----|
| `primary` | `#0066FF` | 🟦 | Acciones principales, enlaces, elementos activos, botones primarios |
| `secondary` | `#FF7A00` | 🟧 | Acentos, badges, elementos destacados, botones secundarios |

### Colores Semánticos

| Token | Valor Hex | Muestra | Uso |
|-------|-----------|---------|-----|
| `success` | `#2ECC71` | 🟩 | Estados positivos, activo, completado, en vivo |
| `warning` | `#F39C12` | 🟨 | Advertencias, pendiente, por confirmar |
| `error` | `#E74C3C` | 🟥 | Errores, eliminación, peligro, campos inválidos |

### Escala de Grises

| Token | Valor Hex | Muestra | Uso |
|-------|-----------|---------|-----|
| `grey50` | `#F8F9FA` | ⬜ | Fondo de pantalla (light) |
| `grey100` | `#F1F3F5` | ⬜ | Fondo de secciones, hover sutil |
| `grey200` | `#E9ECEF` | ⬜ | Bordes de inputs, dividers |
| `grey300` | `#DEE2E6` | ⬜ | Bordes de cards |
| `grey400` | `#CED4DA` | ⬜ | Bordes deshabilitados |
| `grey500` | `#ADB5BD` | ⬜ | Iconos deshabilitados |
| `grey600` | `#6C757D` | ⬛ | Texto secundario, metadatos |
| `grey700` | `#495057` | ⬛ | Texto corporal |
| `grey800` | `#343A40` | ⬛ | Títulos |
| `grey900` | `#212529` | ⬛ | Texto principal |

### Negro y Blanco

| Token | Valor Hex | Uso |
|-------|-----------|-----|
| `black` | `#121212` | Fondo oscuro (dark mode) |
| `dark` | `#1E1E1E` | Fondo de surface en dark mode |
| `white` | `#FFFFFF` | Fondo claro (light mode), texto sobre colores primarios |

## 2.2 Paleta Generada (ColorScheme)

El tema se construye usando `colorSchemeSeed: AppColors.primary`. Esto genera automáticamente:

| ColorScheme Token | Fuente | Uso típico |
|-------------------|--------|-----------|
| `primary` | `AppColors.primary` | Botones, enlaces, active tab |
| `onPrimary` | Derivado | Texto sobre primary |
| `primaryContainer` | Derivado (12% primary) | Background de chips seleccionados |
| `onPrimaryContainer` | Derivado | Texto sobre primaryContainer |
| `secondary` | `AppColors.secondary` | Badges, acentos |
| `onSecondary` | Derivado | Texto sobre secondary |
| `surface` | Blanco / `#1E1E1E` | Fondo de cards y pantallas |
| `onSurface` | `grey900` / Blanco | Texto principal |
| `surfaceVariant` | `grey50` / `#2D2D2D` | Fondo de secciones alternativo |
| `onSurfaceVariant` | `grey600` / `grey400` | Texto secundario |
| `outline` | `grey200` / `grey700` | Bordes de inputs |
| `outlineVariant` | `grey100` / `grey800` | Dividers, bordes sutiles |
| `error` | `AppColors.error` | Errores, campos inválidos |
| `onError` | Blanco | Texto sobre error |

## 2.3 Reglas de Uso de Color

### Contraste

| Elemento | Ratio mínima | Excepción |
|----------|-------------|-----------|
| Texto normal ( < 18sp ) | 4.5:1 | Logo, texto decorativo |
| Texto grande ( >= 18sp ) | 3:1 | — |
| Componentes UI | 3:1 | Disabled |

### Combinaciones válidas

| Texto | Fondo | Ratio | Uso |
|-------|-------|-------|-----|
| `white` | `primary` | 4.6:1 | Botón primario |
| `primary` | `white` | 4.6:1 | Link en texto |
| `grey900` | `white` | 15.3:1 | Texto principal |
| `grey700` | `white` | 4.8:1 | Texto secundario |
| `white` | `black` | 15.3:1 | Texto en dark mode |
| `error` | `white` | 4.0:1 | Mensaje de error |

### Combinaciones NO válidas

| Texto | Fondo | Ratio | Alternativa |
|-------|-------|-------|-------------|
| `grey400` | `white` | 2.1:1 | Usar `grey600` |
| `secondary` | `white` | 2.8:1 | Usar secondary como fondo, no como texto |
| `warning` | `white` | 2.3:1 | Usar warning como badge de fondo |

### Reglas semánticas

- El rojo solo para acciones destructivas o errores. No usar para decoración.
- El verde para estado activo, completado o "en vivo". No para navegación.
- El azul (primary) para enlaces y botones principales. Un solo CTA por pantalla.
- No usar color como único diferenciador. Acompañar siempre con texto o icono.

---

# 3. Tipografía

## 3.1 Familia Tipográfica

**Inter** (Google Fonts) es la única familia tipográfica del sistema.

```dart
import 'package:google_fonts/google_fonts.dart';
```

## 3.2 Escala Tipográfica

Los estilos están definidos en `lib/core/theme/app_typography.dart`.

### Tokens de Texto

| Token | Class | Size | Weight | Letter Spacing | Line Height | Uso |
|-------|-------|------|--------|----------------|-------------|-----|
| `displayLarge` | `headlineLarge` | 32sp | Bold (W700) | -0.5 | 40px | Título de página (nombre de club, equipo) |
| `displayMedium` | `headlineMedium` | 24sp | W700 | 0 | 32px | Título secundario, detalle |
| `titleLarge` | `title` | 18sp | W600 | 0 | 28px | Título de sección |
| `bodyLarge` | `body` | 15sp | Normal (W400) | 0.15 | 24px | Texto corriente |
| `bodySmall` | `caption` | 13sp | Normal (W400) | 0.25 | 20px | Metadatos, fechas, ayudas |

### Tokens Adicionales (uso en componentes)

| Token | Size | Weight | Uso |
|-------|------|--------|-----|
| `labelLarge` | 14sp | W500 | Botones |
| `labelMedium` | 12sp | W500 | Chips, badges |
| `labelSmall` | 11sp | W500 | Timestamps pequeños |

## 3.3 Jerarquía Tipográfica

```
Página: Club Stream Básquet
┌───────────────────────────────────────┐
│                                       │
│  displayLarge (32sp, Bold)            │  ← Solo 1 por página
│  Stream Básquet Club                   │
│                                       │
│  bodyLarge (15sp, Normal)             │
│  SBC · Buenos Aires · Argentina       │
│                                       │
├───────────────────────────────────────┤
│                                       │
│  titleLarge (18sp, W600)              │
│  Categorías                           │  ← Títulos de sección
│                                       │
│  bodyLarge (15sp, Normal)             │
│  Primera División                     │
│  bodySmall (13sp, Normal)             │
│  Masculino · 18-35 años               │
│                                       │
├───────────────────────────────────────┤
│                                       │
│  titleLarge (18sp, W600)              │
│  Información                          │
│                                       │
│  bodySmall (13sp, Normal)             │
│  ID        12345                      │  ← Metadatos
│  Ciudad    Buenos Aires               │
│                                       │
└───────────────────────────────────────┘
```

### Reglas tipográficas

- **Una página, un `displayLarge`**. Si hay más compiten por atención.
- **Los `titleLarge` tienen 12px de padding inferior** para separar del contenido.
- **Los `bodySmall` siempre en color secundario** (`grey600` o `onSurfaceVariant`).
- **No usar `bodySmall` para contenido principal** (solo metadatos).
- **En dark mode, los textos usan `Colors.white` con opacidad** (87% para principal, 60% para secundario).

---

# 4. Espaciados

## 4.1 Escala

Definida en `lib/core/theme/app_spacing.dart`.

| Token | Valor | Uso |
|-------|-------|-----|
| `xxs` | 4px | Entre icono y texto en botón |
| `xs` | 8px | Entre elementos relacionados en una card |
| `sm` | 12px | Entre label e input, entre título y contenido |
| `md` | 16px | Padding interno de cards, entre secciones relacionadas |
| `lg` | 24px | Entre secciones no relacionadas |
| `xl` | 32px | Padding de pantalla (lados) |
| `xxl` | 48px | Separación de bloques grandes |
| `xxxl` | 64px | Separación de bloques principales |

## 4.2 Helpers

```dart
AppSpacing.all(16)                    // EdgeInsets.all(16)
AppSpacing.symmetric(h: 16, v: 8)    // EdgeInsets.symmetric
AppSpacing.horizontal(16)            // EdgeInsets.horizontal
AppSpacing.vertical(8)               // EdgeInsets.vertical
AppSpacing.horizontalSpace(16)       // SizedBox(width: 16)
AppSpacing.verticalSpace(8)          // SizedBox(height: 8)
```

## 4.3 Reglas de Espaciado

| Contexto | Regla |
|----------|-------|
| Padding de pantalla | `AppSpacing.md` (16px) izquierda y derecha |
| Entre secciones en scroll | `AppSpacing.lg` (24px) |
| Padding interno de cards | `AppSpacing.md` (16px) |
| Entre cards en lista | `AppSpacing.sm` (12px) |
| Entre inputs en formulario | `AppSpacing.md` (16px) |
| Entre label e input | `AppSpacing.sm` (12px) |
| Entre título de sección y contenido | `AppSpacing.sm` (12px) |
| Entre icono y texto en botón | `AppSpacing.xxs` (4px) |

---

# 5. Radios

## 5.1 Escala

Definida en `lib/core/theme/app_radius.dart`.

| Token | Valor | Uso |
|-------|-------|-----|
| `xxs` | 4px | — |
| `xs` | 8px | Botones outline, inputs pequeños |
| `sm` | 12px | Cards, inputs, botones filled |
| `md` | 16px | Diálogos, modales, bottom sheets |
| `lg` | 24px | Cards destacadas |
| `full` | 999px | Chips, avatares, badges |

## 5.2 Helpers

```dart
AppRadius.all(12)              // BorderRadius.circular(12)
AppRadius.top(12)              // BorderRadius.vertical(top: ...)
AppRadius.bottom(12)           // BorderRadius.vertical(bottom: ...)
```

## 5.3 Reglas de Radio

- **Cards de lista:** `AppRadius.sm` (12px).
- **Botones:** `AppRadius.sm` (12px) para filled, `AppRadius.xs` (8px) para outline.
- **Inputs:** `AppRadius.sm` (12px).
- **Diálogos:** `AppRadius.md` (16px).
- **Chips y badges:** `AppRadius.full` (999px).
- **Sin radio en AppBar ni NavigationBar.**

---

# 6. Sombras

## 6.1 Escala

Definida en `lib/core/theme/app_shadows.dart`.

| Token | Blur | Offset | Opacidad | Uso |
|-------|------|--------|----------|-----|
| `small` | 6px | (0, 2) | 12% | Cards en reposo |
| `medium` | 12px | (0, 6) | 16% | Modales, bottom sheets |
| `large` | 24px | (0, 12) | 20% | Diálogos |

## 6.2 Reglas de Sombra

- **Cards en reposo:** `AppShadows.small`.
- **Cards en hover/pressed:** `AppShadows.medium`.
- **Modales:** `AppShadows.medium`.
- **Diálogos:** `AppShadows.large`.
- **AppBar y BottomNav:** Sin sombra (plano, elevación 0).
- **FloatingActionButton:** Sombra propia de Material 3.

---

# 7. Duraciones

## 7.1 Escala

Definida en `lib/core/theme/app_duration.dart`.

| Token | Valor | Uso |
|-------|-------|-----|
| `fastest` | 100ms | Micro-interacciones, hover, focus |
| `fast` | 200ms | Feedback de acciones, checkmarks |
| `medium` | 350ms | Transiciones estándar, expansión de cards |
| `slow` | 500ms | Transiciones de página, modales |
| `slower` | 700ms | Loadings iniciales |
| `splash` | 2000ms | Duración de splash screen |

## 7.2 Curvas de Easing

| Curva | Uso |
|-------|-----|
| `fastOutSlowIn` | Transiciones de página, movimiento de elementos |
| `linear` | Opacity, color changes |
| `emphasizedDecelerate` | Entrada de elementos (cards, modales) |
| `emphasizedAccelerate` | Salida de elementos |

---

# 8. Componentes

## 8.1 SBAppBar

```
┌──────────────────────────────────────────┐
│  ←        Título (displayMedium)     ⚙️ 🐾 │
└──────────────────────────────────────────┘
   leading          title            actions
```

| Propiedad | Especificación |
|-----------|---------------|
| Altura | 64dp (56dp + 8dp safe area) |
| Background | `surface` (light), `surfaceVariant` (dark) |
| Título | `displayMedium` (24sp, W700) |
| Leading | `IconButton(Icons.arrow_back)` en subpáginas |
| Actions | Máximo 2 icon buttons, >2 usar overflow |
| Elevación | 0 (plana) |

### Variantes

| Variante | Cuándo usarla |
|----------|--------------|
| **Default** | Pantallas estándar con título y back opcional |
| **Con búsqueda** | Transformar icono de búsqueda en SearchBar al tap |
| **Con tabs** | AppBar + TabBar debajo (para vistas con pestañas) |
| **Sin título** | Solo iconos (raro, solo en streaming full-screen) |

## 8.2 SBButton

```
┌──────────────────────┐  ┌──────────┐  ┌──────────┐
│  ➕ Agregar            │  │    ✏️    │  │ Cancelar │
└──────────────────────┘  └──────────┘  └──────────┘
   FilledButton           IconButton     OutlinedButton
```

### Variantes

| Variante | Clase Flutter | Altura | Radius | Uso |
|----------|--------------|--------|--------|-----|
| Primary | `FilledButton` | 48dp | 12px | Acción principal |
| Secondary | `FilledButton.tonal` | 48dp | 12px | Acción secundaria |
| Outline | `OutlinedButton` | 48dp | 8px | Alternativa, cancelar |
| Text | `TextButton` | 48dp | — | Link, acción menos importante |
| Icon | `IconButton` | 48dp | — | Acción sin label |
| Icon+Text | `.icon()` constructor | 48dp | 12px | Acción con icono + label |

### Estados visuales

| Estado | Primary | Outline | Text | Icon |
|--------|---------|---------|------|------|
| Default | bg primary, text white | border primary, text primary | text primary | icon primary |
| Hover | tint 8% white | tint 8% primary bg | tint 8% primary bg | tint 8% primary bg |
| Focus | ring primary 2px | ring primary 2px | ring primary 2px | ring primary 2px |
| Pressed | scale 0.98 | scale 0.98 | scale 0.98 | scale 0.95 |
| Disabled | bg disabled, text disabled | border disabled, text disabled | text disabled | icon disabled |
| Loading | spinner white 20px | spinner primary 20px | spinner primary 20px | spinner primary 20px |

## 8.3 SBCard

```
┌──────────────────────────────────────────┐
│                                          │
│   Nombre del equipo                  ✏️ 🗑️│
│   Primera · Masculino                    │
│   15 jugadores                           │
│                                          │
└──────────────────────────────────────────┘
```

| Propiedad | Especificación |
|-----------|---------------|
| Padding | 16px (AppSpacing.md) |
| Radius | 12px (AppRadius.sm) |
| Elevación | 1 (reposo), 3 (hover/pressed) |
| Background | `surface` (light), `surfaceVariant` (dark) |
| Borde | Ninguno |

### Variantes

| Variante | Uso | Características |
|----------|-----|-----------------|
| **List card** | Items en listas (clubs, categorías, equipos) | Tappable, max 3 líneas, acciones a la derecha |
| **Detail card** | Información en página de detalle | No tappable, contenido extenso |
| **Stat card** | Tarjetas de estadísticas | Fondo semántico, números grandes |
| **Empty card** | Grid vacío (futuro) | Borde dashed, icono grande, placeholder |

## 8.4 SBInput

```
┌──────────────────────────────────────────┐
│  Nombre del equipo                       │  ← label (bodySmall)
│                                          │
│  ┌────────────────────────────────────┐  │
│  │ Primera División                   │  │  ← field (bodyMedium, 16sp)
│  └────────────────────────────────────┘  │
│                                          │
│  El nombre es obligatorio                │  ← error (bodySmall, error color)
└──────────────────────────────────────────┘
```

| Propiedad | Especificación |
|-----------|---------------|
| Altura del field | 48dp |
| Radius | 12px (AppRadius.sm) |
| Border width | 1.5px (default), 2px (focus/error) |
| Label | `bodySmall` (13sp), color `onSurfaceVariant`, encima del field (no floating) |
| Texto | `bodyMedium` (16sp) |
| Padding interno | 16px horizontal, 14px vertical |

### Estados

| Estado | Borde | Label | Texto |
|--------|-------|-------|-------|
| Default | `outline` | `onSurfaceVariant` | `onSurface` |
| Focused | `primary` (2px) | `primary` | `onSurface` |
| Error | `error` (2px) | `error` | `onSurface` |
| Disabled | `outlineVariant` | `disabled` | `disabled` |
| Success | `success` (2px) | `success` | `onSurface` |

## 8.5 SBChip

```
┌──────────────┐  ┌──────────┐  ┌──────────┐
│  En Vivo 🟢  │  │ Activo   │  │ U21      │
└──────────────┘  └──────────┘  └──────────┘
```

| Propiedad | Especificación |
|-----------|---------------|
| Altura | 32dp |
| Padding horizontal | 12dp |
| Radius | `full` (999px) |
| Background | Color semántico con opacidad 12% |
| Text | `labelMedium` (12sp), color semántico completo |

### Colores por estado

| Estado | Background | Text |
|--------|-----------|------|
| En Vivo | success 12% | success |
| Programado | primary 12% | primary |
| Finalizado | grey 12% | grey700 |
| Suspendido | warning 12% | warning |
| Cancelado | error 12% | error |
| Activo | success 12% | success |
| Inactivo | grey 12% | grey500 |

## 8.6 SBConfirmDialog

```
┌──────────────────────────────────────────┐
│                                          │
│           ⚠️ (48px)                       │
│                                          │
│     Eliminar Equipo                      │  ← headlineMedium
│                                          │
│     ¿Estás seguro de eliminar            │
│     "SBC Primera"? Esta acción           │  ← bodyMedium
│     no se puede deshacer.                │
│                                          │
│         [Cancelar]    [Eliminar]         │
│                                          │
└──────────────────────────────────────────┘
```

| Propiedad | Especificación |
|-----------|---------------|
| Ancho | 90% (mobile, max 400px), 50% (desktop, max 500px) |
| Radius | 16px (AppRadius.md) |
| Icon | Contextual (warning/error/info) de 48px |
| Botones | Outlined (Cancelar) + Filled (Confirmar) |
| Color confirmar | `error` para destructivo, `primary` para informativo |

### Variantes

| Tipo | Icono | Color Confirmar | Uso |
|------|-------|----------------|------|
| Destructivo | `Icons.warning_amber_rounded` | `error` | Eliminar entidad |
| Informativo | `Icons.info_outline` | `primary` | Confirmar no destructiva |
| Salir sin guardar | `Icons.exit_to_app` | `warning` | Abandonar formulario |

## 8.7 SBLoading

| Propiedad | Especificación |
|-----------|---------------|
| Indicador | `CircularProgressIndicator`, 48px |
| Color | `primary` |
| Texto opcional | "Cargando {entidad}..." `bodyMedium` centrado |

### Variantes

| Variante | Tamaño | Uso |
|----------|--------|-----|
| **Page loading** | 48px + texto | Carga inicial de pantalla |
| **Inline** | 20px | Operaciones en botones |
| **Skeleton** | N/A | Listas y cards (shimmer) |
| **Pull-to-refresh** | Nativo | Recarga de listas |

## 8.8 SBEmptyState

| Propiedad | Especificación |
|-----------|---------------|
| Icono | 80px, color `disabled`, contextual |
| Título | `headlineMedium` (24sp), centrado |
| Subtítulo | `bodyMedium` (15sp), color `disabled`, centrado |
| Botón | Opcional, primary, label contextual |

## 8.9 SBFormSection

```
───────────────────────────────────────────
Título de Sección (titleLarge, 18sp, W600)
Descripción de la sección (bodySmall, disabled)
───────────────────────────────────────────

[Contenido]

───────────────────────────────────────────
```

## 8.10 SBDivider

| Propiedad | Especificación |
|-----------|---------------|
| Altura | 1px |
| Color | `outlineVariant` |
| Margin vertical | 8px (AppSpacing.xs) |

---

# 9. Iconografía

## 9.1 Fuente de Iconos

**Material Icons** es la fuente principal de iconos. Para iconos deportivos específicos no cubiertos por Material, usar **SVG** importados como `Widget` en `shared/widgets/icons/`.

## 9.2 Catálogo de Iconos

### Navegación (Bottom Nav)

| Destino | Icono | Variante |
|---------|-------|----------|
| Inicio | `Icons.home` | `home` |
| Clubes | `Icons.groups` | `groups` |
| Equipos | `Icons.people_alt` | `people_alt` |
| Partidos | `Icons.event` | `event` |
| En Vivo | `Icons.live_tv` | `live_tv` |
| Perfil | `Icons.person` | `person` |

### Acciones

| Acción | Icono | Tamaño |
|--------|-------|--------|
| Agregar / Crear | `Icons.add` | 24px |
| Editar | `Icons.edit` / `Icons.edit_outlined` | 20px |
| Eliminar | `Icons.delete_outline` | 20px |
| Guardar | `Icons.check` | 24px |
| Cancelar | `Icons.close` | 24px |
| Atrás | `Icons.arrow_back` | 24px |
| Búsqueda | `Icons.search` | 24px |
| Compartir | `Icons.share` | 24px |
| Más opciones | `Icons.more_vert` | 24px |
| Cerrar | `Icons.close` | 24px |
| Refresh | `Icons.refresh` | 24px |

### Entidades

| Entidad | Icono | Tamaño |
|---------|-------|--------|
| Club | `Icons.groups` | 36-72px |
| Categoría | `Icons.category` | 36-72px |
| Equipo | `Icons.people_alt` | 36-72px |
| Jugador | `Icons.person` | 36-48px |
| Partido | `Icons.event` / `Icons.sports_basketball` | 36-48px |
| Torneo | `Icons.emoji_events` | 36-48px |
| Streaming | `Icons.live_tv` | 36-48px |

### Estados

| Estado | Icono | Color |
|--------|-------|-------|
| Error | `Icons.error_outline` | `error` |
| Advertencia | `Icons.warning_amber_rounded` | `warning` |
| Éxito | `Icons.check_circle_outline` | `success` |
| Información | `Icons.info_outline` | `primary` |
| Offline | `Icons.wifi_off` | `warning` |
| Vacío | `Icons.inbox_outlined` / `Icons.search_off` | `disabled` |
| En Vivo | `Icons.fiber_manual_record` | `success` |

## 9.3 Tamaños de Icono

| Contexto | Tamaño |
|----------|--------|
| AppBar actions | 24px |
| Bottom navigation | 24px |
| List card actions | 20px |
| Empty state | 80px |
| Avatar de entidad | 36-72px |
| Chips | 16px |
| Botones con icono | 18-20px |
| Badge "En Vivo" | 12px (punto) |

---

# 10. Grid y Layouts

## 10.1 Grid Base

| Propiedad | Mobile | Tablet | Desktop |
|-----------|--------|--------|---------|
| Columnas | 4 | 8 | 12 |
| Gutter | 16px | 16px | 16px |
| Margin | 16px | 24px | 32-64px |
| Max width | — | — | 1200px |

## 10.2 Layouts de Página

### Layout: Lista (single column)

```
┌──────────────────────────────────────────┐
│  AppBar                                  │
├──────────────────────────────────────────┤
│  [Search bar] (opcional)                 │
├──────────────────────────────────────────┤
│  ┌────────────────────────────────────┐  │
│  │ Card 1                             │  │
│  ├────────────────────────────────────┤  │
│  │ Card 2                             │  │
│  ├────────────────────────────────────┤  │
│  │ Card 3                             │  │
│  └────────────────────────────────────┘  │
└──────────────────────────────────────────┘
```

### Layout: Detalle (scroll)

```
┌──────────────────────────────────────────┐
│  ← AppBar (title)                    ✏️  │
├──────────────────────────────────────────┤
│  ┌────────────────────────────────────┐  │
│  │ Card: Info principal               │  │
│  └────────────────────────────────────┘  │
│                                          │
│  ┌────────────────────────────────────┐  │
│  │ Card: Información adicional        │  │
│  └────────────────────────────────────┘  │
│                                          │
│  Section Title                [＋]       │
│  ┌────────────────────────────────────┐  │
│  │ Sub-card 1                     ✏️ 🗑️│  │
│  ├────────────────────────────────────┤  │
│  │ Sub-card 2                     ✏️ 🗑️│  │
│  └────────────────────────────────────┘  │
│                                          │
│  [Destructive action]                    │
└──────────────────────────────────────────┘
```

### Layout: Formulario

```
┌──────────────────────────────────────────┐
│  ← AppBar (title)                        │
├──────────────────────────────────────────┤
│  [Scroll]                                 │
│  ┌────────────────────────────────────┐  │
│  │ SBFormSection 1                    │  │
│  │ ┌─ SBInput ──────────────────────┐ │  │
│  │ │                                │ │  │
│  │ └────────────────────────────────┘ │  │
│  │ ┌─ SBInput ──────────────────────┐ │  │
│  │ │                                │ │  │
│  │ └────────────────────────────────┘ │  │
│  └────────────────────────────────────┘  │
│                                          │
│  ┌────────────────────────────────────┐  │
│  │ SBFormSection 2                    │  │
│  │ ┌─ SBInput ──┐ ┌─ SBInput ──┐    │  │
│  │ │            │ │            │    │  │
│  │ └────────────┘ └────────────┘    │  │
│  └────────────────────────────────────┘  │
├──────────────────────────────────────────┤
│  [Cancelar]                    [Guardar] │  ← Fixed bottom
└──────────────────────────────────────────┘
```

### Layout: Two-panel (tablet/desktop)

```
┌──────────────────────────────────────────┐
│  ← AppBar                                │
├─────────────────────┬────────────────────┤
│                     │                    │
│  ┌───────────────┐  │  ┌──────────────┐  │
│  │ Club 1        │  │  │              │  │
│  ├───────────────┤  │  │  Detail       │  │
│  │ Club 2        │  │  │  Content      │  │
│  ├───────────────┤  │  │              │  │
│  │ Club 3        │  │  │              │  │
│  └───────────────┘  │  │              │  │
│                     │  │              │  │
│  List panel         │  │  Detail panel │  │
│  (30-40% width)     │  │  (60-70%)    │  │
│                     │  │              │  │
└─────────────────────┴────────────────────┘
```

---

# 11. Responsive

## 11.1 Breakpoints

| Categoría | Ancho | Target |
|-----------|-------|--------|
| Mobile | < 600px | Teléfonos |
| Tablet | 600px - 1024px | Tablets plegables |
| Desktop | > 1024px | Laptops, monitores |

## 11.2 Adaptaciones por Componente

| Componente | Mobile | Tablet | Desktop |
|-----------|--------|--------|---------|
| Bottom Nav | ✅ 6 destinos | ✅ o NavigationRail | ❌ → NavigationRail |
| AppBar | Título + back + 2 actions | Igual | Igual |
| Cards (lista) | 1 columna, full width | 2 columnas | 3-4 columnas |
| Cards (grid) | 1 columna | 2 columnas | 3-4 columnas |
| Listas | Full width | 50-60% width | 30-40% (panel) |
| Detalle | Full width | 40-50% width | 60-70% (panel) |
| Formularios | 1 columna | 1-2 columnas | 2-3 columnas |
| Diálogos | 90% width | 70% width | 50% (max 600px) |
| Tablas | Cards | Tabla resumida | Tabla completa |
| Padding pantalla | 16px | 24px | 32-64px |

## 11.3 Implementación

```dart
Widget build(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width < 600) return _MobileLayout();
  if (width < 1024) return _TabletLayout();
  return _DesktopLayout();
}
```

---

# 12. Dark Mode

## 12.1 Principios

- El dark mode usa la misma paleta base con ajustes de luminosidad.
- Los colores semánticos (success, warning, error) mantienen su tono pero ajustan luminosidad.
- Las sombras se reemplazan por overlays de luz (elevation con color blanco).
- Los textos usan opacidades: 87% para principal, 60% para secundario, 38% para disabled.

## 12.2 Mapeo de Colores

| Token (Light) | Token (Dark) |
|--------------|--------------|
| `surface` → white | `surface` → `#1E1E1E` |
| `surfaceVariant` → `grey50` | `surfaceVariant` → `#2D2D2D` |
| `onSurface` → `grey900` | `onSurface` → white 87% |
| `onSurfaceVariant` → `grey600` | `onSurfaceVariant` → white 60% |
| `outline` → `grey200` | `outline` → `grey700` |
| `outlineVariant` → `grey100` | `outlineVariant` → `grey800` |
| `scaffoldBackgroundColor` → white | `scaffoldBackgroundColor` → `#121212` |

## 12.3 Reglas de Dark Mode

- **No usar blanco puro como fondo** en dark mode. Usar `#121212` (black) o `#1E1E1E` (dark).
- **No usar negro puro** para texto en dark mode. Usar blanco con opacidad.
- **Los iconos** en dark mode usan blanco 87%.
- **Los botones primarios** mantienen su color `primary` en dark mode.
- **Las cards** en dark mode usan `#1E1E1E` con borde sutil `grey800` (1px) en lugar de sombra.
- **El modo oscuro** se activa automáticamente según la configuración del sistema.

---

# 13. Accesibilidad

## 13.1 Contraste Mínimo

| Elemento | Ratio | Estándar |
|----------|-------|----------|
| Texto normal (< 18sp) | 4.5:1 | WCAG AA |
| Texto grande (>= 18sp) | 3:1 | WCAG AA |
| Componentes UI | 3:1 | WCAG AA |

## 13.2 Target Size Mínimo

| Elemento | Mínimo |
|----------|--------|
| Botones | 44x44dp |
| Iconos tappables | 44x44dp (hit area) |
| Inputs | 44dp altura |
| Items de lista | 44dp altura |
| Bottom nav | 48x48dp |

## 13.3 Semantic Labels

Todos los elementos interactivos deben tener `Semantics` label:

```dart
Semantics(
  label: 'Editar equipo SBC Primera',
  button: true,
  child: IconButton(icon: Icon(Icons.edit), onPressed: () {}),
)
```

## 13.4 Reduced Motion

```dart
final reduceMotion = MediaQuery.of(context).disableAnimations;
if (reduceMotion) {
  // Deshabilitar animaciones decorativas
  // Reducir transiciones a 100ms
  // Reemplazar shimmer por spinner estático
}
```

## 13.5 Font Scaling

- Todos los textos usan unidades `sp`.
- Los layouts deben ser flexibles para acomodar escalado hasta 200%.
- No usar `FittedBox` para forzar texto en espacio fijo.

---

*Este documento es la fuente única de verdad para el sistema de diseño. Cualquier discrepancia entre este documento y el código debe resolverse actualizando el código para que coincida con este documento.*

## 14. Implementación DS-001

La API funcional vive en `lib/core/design_system/` y se consume mediante
`design_system.dart`. `AppTheme` delega en `SbTheme` para conservar
compatibilidad. El catálogo interno está disponible en
`/internal/design-system` y no aparece en la navegación principal.

La referencia operativa y el plan de migración viven en
`docs/design-system/`.

*Stream Básquet — 2026*
