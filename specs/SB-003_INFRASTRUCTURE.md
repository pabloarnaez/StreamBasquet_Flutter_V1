# SB-003: Infrastructure

## Objetivo

Construir la capa de infraestructura que conecta la aplicación con servicios externos.

## Componentes

### Network (Dio Client)

Archivo: `lib/core/network/dio_client.dart`

Cliente HTTP configurado con:

- **Base URL** configurable por entorno
- **Timeouts**: connect (10s), receive (30s)
- **Interceptors**:
  - `AuthInterceptor` — Agrega token Bearer a las requests
  - `ErrorInterceptor` — Mapea errores HTTP a excepciones de dominio
  - `LoggerInterceptor` — Log de requests/responses en desarrollo
  - `RetryInterceptor` — Reintentos automáticos en fallos de red

### Interceptors

#### AuthInterceptor (`lib/core/network/interceptors/auth_interceptor.dart`)

- Lee el token del `authProvider`
- Lo agrega como `Authorization: Bearer <token>`
- Maneja refresh token si recibe 401

#### ErrorInterceptor (`lib/core/network/interceptors/error_interceptor.dart`)

- `400` → `ValidationException`
- `401` → `UnauthorizedException` (gatilla refresh o logout)
- `404` → `NotFoundException`
- `500` → `ServerException`
- `Sin conexión` → `NetworkException`

#### LoggerInterceptor (`lib/core/network/interceptors/logger_interceptor.dart`)

- Log de método, URL, headers (sin token), body
- Log de status code y tiempo de respuesta

#### RetryInterceptor (`lib/core/network/interceptors/retry_interceptor.dart`)

- Reintenta hasta 3 veces en errores de red
- Espera exponencial: 1s, 2s, 4s

### Providers

Archivo: `lib/core/providers/core_providers.dart`

| Provider | Tipo | Propósito |
|----------|------|-----------|
| `authProvider` | `StateProvider<String?>` | Token de autenticación |
| `themeProvider` | `StateProvider<ThemeMode>` | Tema claro/oscuro/sistema |
| `localeProvider` | `StateProvider<Locale>` | Idioma activo |
| `dioProvider` | `Provider<Dio>` | Instancia de Dio configurada |

### Config

Archivo: `lib/core/config/app_config.dart`

Configuración por entorno (development, staging, production):

| Parámetro | Desarrollo | Staging | Producción |
|-----------|-----------|---------|------------|
| `baseUrl` | `http://localhost:8080` | `https://staging.api.com` | `https://api.com` |
| `enableLogging` | `true` | `false` | `false` |
| `connectTimeout` | 10s | 10s | 10s |
| `receiveTimeout` | 30s | 30s | 30s |

### Errores

Archivo: `lib/core/errors/app_exception.dart`

Jerarquía de excepciones:

- `AppException` (base)
  - `NetworkException` — Sin conexión
  - `ServerException` — Error 500
  - `UnauthorizedException` — Error 401
  - `NotFoundException` — Error 404
  - `ValidationException` — Error 400
  - `CacheException` — Error de base de datos local

## Criterios de aceptación

- [x] Dio client configurado con interceptores
- [x] Providers globales funcionando
- [x] Config por entorno
- [x] Manejo de errores consistente
- [x] Logging condicional (solo en desarrollo)
