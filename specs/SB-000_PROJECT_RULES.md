# Stream Básquet Engineering Rules

## Objetivo

Construir una plataforma profesional para la gestión integral del básquet con estadísticas y streaming.

## Principios

- **Clean Architecture** — Separación clara en capas: dominio, datos, presentación.
- **SOLID** — Cada clase tiene una responsabilidad única y bien definida.
- **DRY** — No repetir lógica. Extraer a funciones o widgets reutilizables.
- **KISS** — Preferir soluciones simples sobre abstracciones innecesarias.
- **Feature First** — Organizar el código por funcionalidad, no por tipo técnico.
- **Material 3** — Seguir el sistema de diseño de Material Design 3.
- **Riverpod** — Manejo de estado global con providers tipados y reactivos.
- **GoRouter** — Navegación declarativa con soporte para rutas anidadas y guards.
- **Offline First** — La app debe funcionar sin conexión y sincronizar cuando esté online.
- **Event Driven** — Los cambios de estado se comunican mediante eventos.
- **Mobile First** — Diseñar primero para móvil, luego escalar a tablet y desktop.
- **Responsive** — La UI debe adaptarse a todos los tamaños de pantalla.

## Reglas

| # | Regla |
|---|-------|
| 1 | Nunca romper `flutter analyze`. |
| 2 | Nunca subir código sin revisar. |
| 3 | Nunca duplicar widgets. |
| 4 | Nunca duplicar lógica. |
| 5 | Todo componente debe ser reutilizable. |
| 6 | Toda pantalla debe respetar el Design System. |
| 7 | Todo módulo debe tener documentación. |
| 8 | Todo Sprint debe terminar compilando. |
| 9 | No implementar funcionalidades fuera del alcance del Sprint. |
| 10 | Cada archivo debe tener una única responsabilidad. |

## Convenciones

### Nomenclatura

- **Archivos**: `snake_case` (ej. `auth_provider.dart`)
- **Clases**: `PascalCase` (ej. `AuthNotifier`)
- **Variables/Funciones**: `camelCase` (ej. `getCurrentUser`)
- **Constantes**: `camelCase` (ej. `primaryColor`)
- **Providers**: `camelCase` con sufijo `Provider` (ej. `authProvider`)
- **Widgets**: prefijo `SB` para shared widgets (ej. `SBButton`, `SBCard`)

### Estructura de archivos

```dart
// 1. Imports del SDK
import 'package:flutter/material.dart';

// 2. Imports de paquetes externos
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 3. Imports internos del proyecto
import '../../core/theme/app_colors.dart';

// 4. DartDoc en clases públicas
// 5. Clase
// 6. Código
```

### Commits

Formato: `tipo(alcance): descripción`

- `feat(auth): add login with email and password`
- `fix(splash): resolve navigation loop`
- `refactor(theme): extract color tokens`
- `docs(specs): add SB-001 foundation`

### Branching

- `main` — Producción
- `develop` — Integración
- `feature/SB-NNN-descripcion` — Features
- `fix/SB-NNN-descripcion` — Bugs
- `release/vX.Y.Z` — Releases

## Stack Tecnológico

| Componente | Tecnología |
|-----------|-----------|
| Lenguaje | Dart 3.7+ |
| Framework | Flutter 3.x |
| Estado | Riverpod 2.x |
| Routing | GoRouter 16.x |
| HTTP | Dio 5.x |
| Base de datos local | Drift (pendiente) |
| Streaming | WebRTC / HLS (pendiente) |
| Estilo | Material 3 |
| Fuentes | Google Fonts (Inter) |
| Iconos | Material Icons + SVG |
| Tests | flutter_test |
| Linting | flutter_lints |
