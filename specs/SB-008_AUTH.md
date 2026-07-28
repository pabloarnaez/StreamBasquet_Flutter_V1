# SB-008: Authentication

## Objetivo

Implementar el flujo completo de autenticación: login, logout, manejo de sesión, y protección de rutas.

## Flujo

```
Splash (2s) → ¿Token válido?
  ├── No → Login → Ingresa credenciales → API → ¿OK?
  │   ├── Sí → Guardar token → Dashboard
  │   └── No → Mostrar error
  └── Sí → Dashboard
```

## Arquitectura

### Capa de dominio

- **`AuthRepository`** — Contrato con métodos `login()`, `logout()`, `getCurrentUser()`
- **`LoginUseCase`** — Caso de uso para login
- **`LogoutUseCase`** — Caso de uso para logout
- **`AuthUser`** — Entidad de usuario autenticado

### Capa de datos

- **`AuthRemoteDataSource`** — Llamadas a la API de autenticación
- **`AuthRepositoryImpl`** — Implementación del repositorio
- **`AuthUserModel`** — Modelo con `fromJson`/`toJson`

### Capa de presentación

- **`LoginPage`** — Pantalla de inicio de sesión
- **`authProvider`** — StateProvider para el token

## Protección de rutas

El `GoRouter` debe redirigir a `/login` si el usuario no está autenticado y trata de acceder a rutas protegidas.

## Estados

| Estado | Descripción |
|--------|-------------|
| `unknown` | Cargando (splash) |
| `authenticated` | Token válido |
| `unauthenticated` | Sin token o expirado |

## Pendiente

- [ ] Integración con API real
- [ ] Refresh token automático
- [ ] Biometric authentication (huella/face ID)
- [ ] Magic link / OAuth (Google, Apple)
- [ ] Registro de nuevo usuario
- [ ] Recuperación de contraseña
