# State Management Architecture

## Tecnología

**Riverpod 2.x** — Manejo de estado global con las siguientes características:

- Providers tipados y reactivos
- Sin dependencia del widget tree (no necesita `BuildContext`)
- Fácil testeo (sobreescritura de providers)
- Compile-time safety
- Caching automático
- Auto-dispose

## Tipos de providers

| Provider | Uso |
|----------|-----|
| `Provider` | Valores calculados, dependencias inyectadas |
| `StateProvider` | Estado simple (String, int, bool) |
| `StateNotifierProvider` | Estado complejo con lógica de negocio |
| `FutureProvider` | Datos asíncronos (API calls) |
| `StreamProvider` | Streams (WebSocket, tiempo real) |
| `ChangeNotifierProvider` | Migración desde ChangeNotifier |

## Providers globales

Definidos en `lib/core/providers/core_providers.dart`:

```dart
final authProvider = StateProvider<String?>(...);     // Token de auth
final themeProvider = StateProvider<ThemeMode>(...);  // Tema
final localeProvider = StateProvider<Locale>(...);    // Idioma
final dioProvider = Provider<Dio>(...);               // Cliente HTTP
```

## Providers por feature

Cada feature define sus propios providers dentro de su módulo:

```
features/matches/
└── presentation/
    └── providers/
        ├── matches_provider.dart
        └── match_detail_provider.dart
```

## Principios

1. **Los providers son la fuente de verdad** — No duplicar estado entre providers y widgets
2. **Providers específicos dentro de cada feature** — No contaminar el core
3. **Cada provider tiene una responsabilidad única** — Un provider = un tipo de estado
4. **Usar `ref.invalidate()` para recargar** — No mutar estado manualmente
5. **Prefiere `StateNotifier` sobre `StateProvider`** para lógica compleja

## Flujo de datos

```
Widget (ConsumerWidget)
    ↓ ref.watch(provider)
Provider<T>
    ↓
UseCase (capa de dominio)
    ↓
Repository (abstracto)
    ↓
RepositoryImpl
    ↓
DataSource (API / DB local)
```

## Testing

```dart
final container = ProviderContainer(
  overrides: [
    authProvider.overrideWithValue('test-token'),
  ],
);
container.read(authProvider); // 'test-token'
```
