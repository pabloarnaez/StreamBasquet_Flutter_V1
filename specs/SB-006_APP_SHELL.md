# SB-006: App Shell

## Objetivo

Implementar el shell de navegación principal con bottom navigation y soporte para rutas anidadas.

## Arquitectura

Usamos `StatefulShellRoute.indexedStack` de GoRouter para mantener el estado de cada rama de navegación.

## Rutas del Shell

| Ruta | Página | Icono |
|------|--------|-------|
| `/inicio` | `InicioPage` | `home` |
| `/clubes` | `ClubesPage` | `groups` |
| `/equipos` | `EquiposPage` | `people_alt` |
| `/partidos` | `PartidosPage` | `event` |
| `/en-vivo` | `EnVivoPage` | `live_tv` |
| `/perfil` | `PerfilPage` | `person` |

## Componentes

### AppShell (`lib/shared/widgets/navigation/app_shell.dart`)

- `StatefulNavigationShell` para mantener el estado de cada branch
- `NavigationBar` con 6 destinos
- Etiquetas visibles siempre (`NavigationDestinationLabelBehavior.alwaysShow`)
- Indicador de color con opacidad 12% del color primario
- Fondo blanco con elevación 3

### Navegación

```dart
navigationShell.goBranch(
  index,
  initialLocation: index == navigationShell.currentIndex,
);
```

- `initialLocation: true` cuando ya está en ese índice → mantiene la posición actual
- `initialLocation: false` cuando cambia de índice → va a la ruta inicial del branch

## Rutas fuera del shell

| Ruta | Página | Propósito |
|------|--------|-----------|
| `/` | `SplashPage` | Pantalla de inicio |
| `/login` | `LoginPage` | Autenticación |
| `/dashboard` | Redirect a `/inicio` | Alias inglés |
| `/jugadores` | `PlayersPage` | Gestión de jugadores |
| `/streaming` | `StreamingPage` | Streaming |
| `/configuracion` | `SettingsPage` | Ajustes |

## Criterios de aceptación

- [x] Bottom navigation con 6 destinos
- [x] Cada branch mantiene su estado al navegar
- [x] Transiciones suaves entre páginas
- [x] Las rutas fuera del shell funcionan independientemente
- [ ] La shell es responsive (adaptación a tablet/desktop)
