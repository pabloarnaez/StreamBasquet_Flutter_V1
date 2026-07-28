# Routing Architecture

## Tecnología

**GoRouter** — Router declarativo con soporte para:

- Rutas anidadas (StatefulShellRoute)
- Redirecciones condicionales (auth guards)
- Parámetros de ruta
- Transiciones personalizadas
- Deep linking

## Estructura

### Router principal (`lib/core/router/app_router.dart`)

```dart
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    // Rutas públicas (sin shell)
    GoRoute(path: '/', ...),          // Splash
    GoRoute(path: '/login', ...),     // Login

    // Alias inglés
    GoRoute(path: '/dashboard', redirect: '/inicio'),

    // Shell principal (con bottom nav)
    StatefulShellRoute.indexedStack(
      builder: AppShell.new,
      branches: [
        StatefulShellBranch([GoRoute(path: '/inicio', ...)]),
        StatefulShellBranch([GoRoute(path: '/clubes', ...)]),
        StatefulShellBranch([GoRoute(path: '/equipos', ...)]),
        StatefulShellBranch([GoRoute(path: '/partidos', ...)]),
        StatefulShellBranch([GoRoute(path: '/en-vivo', ...)]),
        StatefulShellBranch([GoRoute(path: '/perfil', ...)]),
      ],
    ),

    // Rutas standalone (sin shell)
    GoRoute(path: '/jugadores', ...),
    GoRoute(path: '/streaming', ...),
    GoRoute(path: '/configuracion', ...),
  ],
);
```

### Constantes de rutas (`lib/core/router/app_routes.dart`)

Todas las rutas se definen como constantes en `AppRoutes` para:

- Evitar strings mágicos
- Facilitar refactors
- Tener una fuente única de verdad

### Convención de nombres

| Concepto | Convención | Ejemplo |
|----------|-----------|---------|
| Rutas principales | Español, kebab-case | `/en-vivo` |
| Alias | Inglés, kebab-case | `/dashboard` |
| Parámetros | Dos puntos | `/clubes/:id` |
| Queries | Estándar URL | `?q=busqueda` |

### Protección de rutas

La protección se implementa mediante el parámetro `redirect` de GoRouter:

```dart
redirect: (context, state) {
  final token = ref.read(authProvider);
  final isAuthenticated = token != null;
  final isOnLogin = state.matchedLocation == '/login';
  
  if (!isAuthenticated && !isOnLogin) return '/login';
  if (isAuthenticated && isOnLogin) return '/inicio';
  return null;
}
```

### Deep Linking

GoRouter soporta deep linking de forma nativa. Las rutas como `/clubes/abc123` se resuelven automáticamente.
