# SB-004: Configuration

## Objetivo

Definir el sistema de configuración multi-entorno y flavors para la aplicación.

## Entornos

| Entorno | Propósito | URL Base |
|---------|-----------|----------|
| `development` | Desarrollo local | `http://localhost:8080` |
| `staging` | Pruebas | `https://staging.api.streambasquet.com` |
| `production` | Producción | `https://api.streambasquet.com` |

## Flavors

La aplicación soporta los siguientes flavors:

| Flavor | Descripción |
|--------|-------------|
| `dev` | Desarrollo con logging y herramientas debug |
| `stg` | Staging para QA |
| `prod` | Producción optimizada |

### Configuración por flavor

Cada flavor define:

- `baseUrl` — URL del backend
- `appName` — Nombre visible de la app
- `enableLogging` — Activar/desactivar logs
- `enableCrashlytics` — Activar/desactivar reporte de errores
- `connectTimeout` — Timeout de conexión HTTP
- `receiveTimeout` — Timeout de recepción HTTP

## Archivos de configuración

```
lib/core/config/
├── app_config.dart        # Config actual según entorno
├── app_environment.dart   # Tipos de entorno
├── config.dart            # Barrel export
├── config_provider.dart   # Riverpod provider para la config
├── environment.dart       # Lógica de detección de entorno
└── flavors.dart           # Definición de flavors
```

## Proveedor de configuración

```dart
final configProvider = Provider<AppConfig>((ref) {
  return AppConfig.current;
});
```

## Criterios de aceptación

- [ ] La app detecta el flavor automáticamente
- [ ] Cada entorno tiene su URL base configurada
- [ ] El logging se desactiva en producción
- [ ] `AppConfig.current` devuelve la configuración correcta
- [ ] Los flavors compilan para Android, iOS y Web
