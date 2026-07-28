# Project Structure

## Árbol completo

```
lib/
├── main.dart                              # Entry point
├── app/
│   └── app.dart                           # Widget raíz (MaterialApp.router)
├── core/
│   ├── config/                            # Configuración multi-entorno
│   │   ├── app_config.dart
│   │   ├── app_environment.dart
│   │   ├── config.dart
│   │   ├── config_provider.dart
│   │   ├── environment.dart
│   │   └── flavors.dart
│   ├── errors/                            # Jerarquía de excepciones
│   │   ├── api_exception.dart
│   │   ├── app_exception.dart
│   │   └── errors.dart
│   ├── l10n/                              # Localización manual
│   │   └── app_localizations.dart
│   ├── network/                           # Cliente HTTP + interceptors
│   │   ├── dio_client.dart
│   │   ├── interceptors/
│   │   │   ├── auth_interceptor.dart
│   │   │   ├── error_interceptor.dart
│   │   │   ├── logger_interceptor.dart
│   │   │   └── retry_interceptor.dart
│   │   └── network.dart
│   ├── providers/                         # Providers globales
│   │   ├── core_providers.dart
│   │   └── providers.dart
│   ├── router/                            # GoRouter + rutas
│   │   ├── app_router.dart
│   │   └── app_routes.dart
│   └── theme/                             # Design tokens
│       ├── app_colors.dart
│       ├── app_constants.dart
│       ├── app_duration.dart
│       ├── app_radius.dart
│       ├── app_shadows.dart
│       ├── app_spacing.dart
│       ├── app_theme.dart
│       └── app_typography.dart
├── features/                              # Módulos Feature First
│   ├── authentication/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   ├── presentation/
│   │   │   └── pages/
│   │   ├── authentication.dart
│   │   └── ...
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
└── shared/                                # Widgets reutilizables
    └── widgets/
        ├── appbar/sb_app_bar.dart
        ├── avatar/sb_avatar.dart
        ├── buttons/sb_button.dart
        ├── cards/sb_card.dart
        ├── chip/sb_chip.dart
        ├── divider/sb_divider.dart
        ├── inputs/sb_input.dart
        ├── loading/sb_loading.dart
        ├── logo/sb_logo.dart
        ├── navigation/app_shell.dart
        └── scaffold/sb_scaffold.dart
```

## Principios de organización

1. **Feature First** — El código se organiza por funcionalidad, no por tipo
2. **Clean Architecture** — Cada feature tiene `data/`, `domain/`, `presentation/`
3. **Core compartido** — Lo transversal va en `core/` (tema, red, router, errores)
4. **UI compartida** — Los widgets reutilizables van en `shared/widgets/`
5. **Barrel files** — Cada feature tiene un barrel (`authentication.dart`, etc.)
