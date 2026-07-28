# SB-001: Foundation

## Objetivo

Establecer la base del proyecto con la estructura de carpetas, dependencias esenciales, y configuración inicial.

## Alcance

- Estructura de carpetas Feature First
- Dependencias base (Riverpod, GoRouter, Dio, Google Fonts, etc.)
- Entry point (`main.dart`) y widget raíz (`StreamBasquetApp`)
- Configuración de Material 3
- Localización (español, inglés, portugués)
- Providers globales (tema, locale)

## Estructura de carpetas

```
lib/
├── main.dart
├── app/
│   └── app.dart
├── core/
│   ├── config/
│   ├── errors/
│   ├── l10n/
│   ├── network/
│   ├── providers/
│   ├── router/
│   └── theme/
├── features/
│   ├── authentication/
│   ├── clubs/
│   ├── equipos/
│   ├── home/
│   ├── live/
│   ├── matches/
│   ├── players/
│   ├── profile/
│   ├── settings/
│   ├── splash/
│   ├── streaming/
│   └── tournaments/
└── shared/
    └── widgets/
        ├── appbar/
        ├── avatar/
        ├── buttons/
        ├── cards/
        ├── chip/
        ├── divider/
        ├── inputs/
        ├── loading/
        ├── logo/
        ├── navigation/
        └── scaffold/
```

## Dependencias base

Ver `pubspec.yaml` para la lista completa.

## Convenciones

- Feature First: cada feature tiene sus propias capas `data/`, `domain/`, `presentation/`
- Los widgets compartidos van en `shared/widgets/` con prefijo `SB`
- Las rutas usan nombres en español (ej. `/inicio`, `/clubes`, `/partidos`)
- El tema usa `colorSchemeSeed` para generar paletas consistentes

## Criterios de aceptación

- [x] `flutter analyze` pasa sin errores
- [x] La app arranca y muestra la pantalla de splash
- [x] La navegación funciona entre splash, login y las rutas del shell
- [x] El tema claro y oscuro se aplica correctamente
- [x] La localización cambia entre español, inglés y portugués
