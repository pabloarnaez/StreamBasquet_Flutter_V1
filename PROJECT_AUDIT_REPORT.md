# Auditoría Técnica — Stream Básquet

> **Fecha:** 28 de julio de 2026
> **Auditor:** OpenCode AI — Staff Flutter Engineer
> **Propósito:** Diagnóstico completo del proyecto previo a definir el siguiente Sprint.

---

## 1. Resumen Ejecutivo

Stream Básquet es un proyecto Flutter en etapa temprana de desarrollo. Tiene una **arquitectura excelente en papel** (Clean Architecture, Feature First, Riverpod, GoRouter, Material 3) pero **no compila en su estado actual** debido a 5 bugs críticos de compilación.

El proyecto tiene 79 archivos Dart, de los cuales **9 son placeholders**, **1 está vacío**, y **5 tienen errores que rompen `flutter analyze`**. No existe `.gitignore`, `analysis_options.yaml`, tests, ni assets reales.

**Score general: 3.5/10** — Bien conceptualizado pero no funcional.

---

## 2. Estado General

| Métrica | Valor |
|---------|-------|
| Archivos Dart | 79 |
| Archivos con bugs críticos | 5 |
| Archivos vacíos | 1 (`app_constants.dart`) |
| TODO/FIXME en código | 0 |
| Tests | 0 |
| Assets reales | 0 |
| `.gitignore` | ❌ No existe |
| `analysis_options.yaml` | ❌ No existe |
| ¿Compila? | ❌ No |
| ¿`flutter analyze` pasa? | ❌ No |

---

## 3. Arquitectura

| Aspecto | Estado | Detalle |
|---------|--------|---------|
| Feature First | ✅ Correcto | Features organizadas por funcionalidad |
| Clean Architecture | ⚠️ Mejorable | Capas `domain/`/`data/`/`presentation/` creadas pero incompletas |
| Single Responsibility | ⚠️ Mejorable | `app_router.dart` importa 13 features — acoplamiento alto |
| Barrel files | ✅ Correcto | Cada feature tiene barrel exports |
| Dependencias circulares | ❓ No detectado | No se encontraron dependencias circulares |
| Nomenclatura consistente | ⚠️ Mejorable | Mezcla inglés/español en features y páginas |

**Problema detectado:** Las features nuevas (`players`, `streaming`, `settings`) usan nombres y UI en inglés, mientras que el resto del proyecto está en español. Esto crea inconsistencia.

---

## 4. Estructura del Proyecto

### Árbol de directorios `lib/`

```
lib/
├── main.dart                         ✅ OK
├── app/
│   └── app.dart                      ✅ OK
├── core/
│   ├── config/                       ⚠️ 1 bug (ver sección 13)
│   ├── errors/                       ✅ OK
│   ├── l10n/                         ⚠️ Solo 1 string traducido
│   ├── network/                      ✅ OK
│   ├── providers/                    ⚠️ 1 bug (ver sección 13)
│   ├── router/                       ✅ OK
│   └── theme/                        ⚠️ 1 archivo vacío
├── features/
│   ├── authentication/               ⚠️ Presentación sin barrel, AuthUser sin Equatable
│   ├── clubs/                        ✅ Esqueleto listo
│   ├── equipos/                      ⚠️ Duplicado parcial de clubs
│   ├── home/                         ✅ InicioPage + HomePage (alias)
│   ├── live/                         ✅ Esqueleto listo
│   ├── matches/                      ✅ Dominio completo, presentación placeholder
│   ├── players/                      ⚠️ Placeholder en inglés (inconsistente)
│   ├── profile/                      ✅ Esqueleto listo
│   ├── settings/                     ⚠️ Placeholder en inglés
│   ├── splash/                       ✅ OK (usa SBLogo + SBLoading)
│   ├── streaming/                    ⚠️ Placeholder en inglés
│   └── tournaments/                  ⚠️ Solo dominio, sin UI
└── shared/
    └── widgets/                       ⚠️ 2 bugs de import (ver sección 13)
```

### Archivos críticos faltantes

| Archivo | Impacto |
|---------|---------|
| `.gitignore` | Archivos generados trackeados por Git |
| `analysis_options.yaml` | Sin linting activo |
| `assets/images/` | No existe (declarado en pubspec.yaml) |
| `assets/icons/` | No existe |
| `assets/flags/` | No existe |

---

## 5. Dependencias

### Dependencias directas (`pubspec.yaml`)

| Paquete | Versión | Estado | Uso real |
|---------|---------|--------|----------|
| `flutter` | SDK | ✅ | En toda la app |
| `flutter_localizations` | SDK | ✅ | i18n delegates |
| `cupertino_icons` | ^1.0.8 | ⚠️ No usada | No se importa en ningún archivo Dart |
| `flutter_riverpod` | ^2.6.1 | ✅ | ProviderScope, StateProvider, Provider |
| `go_router` | ^16.0.0 | ✅ | appRouter, StatefulShellRoute |
| `google_fonts` | ^6.3.0 | ✅ | AppTypography (Inter) |
| `intl` | ^0.20.2 | ⚠️ No usada | No se usa `Intl.*` en ningún archivo |
| `flutter_svg` | ^2.2.0 | ❌ No usada | Sin assets SVG en el proyecto |
| `equatable` | ^2.0.7 | ✅ | Entidades de dominio (User, Club, Match, etc.) |
| `dio` | ^5.9.0 | ✅ | Cliente HTTP, interceptors |
| `shared_preferences` | ^2.5.3 | ❌ No usada | Declarada pero nunca importada |
| `logger` | ^2.6.1 | ✅ | LoggerInterceptor |
| `flutter_test` | SDK | ❌ No usada | Sin tests escritos |
| `flutter_lints` | ^6.0.0 | ⚠️ Sin config | No hay `analysis_options.yaml` |

### Dependencias no usadas (candidatas a eliminar)

1. **`cupertino_icons`** — Sin importaciones, sin iconos Cupertino en UI
2. **`intl`** — No se usa `Intl.plural`, `Intl.message`, ni `DateFormat`
3. **`flutter_svg`** — Sin assets SVG
4. **`shared_preferences`** — Sin almacenamiento local implementado

### Dependencias faltantes

| Paquete | Para qué |
|---------|----------|
| `drift` | Base de datos local (pendiente SB-007) |
| `web_socket_channel` | Live Center (WebSocket) |
| `video_player` | Streaming (pendiente SB-015) |
| `flutter_secure_storage` | Almacenar token JWT |
| `cached_network_image` | Imágenes de perfil/logos |
| `mocktail` o `mockito` | Testing |

---

## 6. Router

### Rutas configuradas en `appRouter`

| Ruta | Página | Tipo | Estado |
|------|--------|------|--------|
| `/` | `SplashPage` | Pública | ✅ |
| `/login` | `LoginPage` | Pública | ✅ |
| `/dashboard` | Redirect → `/inicio` | Alias | ✅ |
| `/inicio` | `InicioPage` | Shell (branch 0) | ✅ |
| `/clubes` | `ClubesPage` | Shell (branch 1) | ✅ |
| `/equipos` | `EquiposPage` | Shell (branch 2) | ✅ |
| `/partidos` | `PartidosPage` | Shell (branch 3) | ✅ |
| `/en-vivo` | `EnVivoPage` | Shell (branch 4) | ✅ |
| `/perfil` | `PerfilPage` | Shell (branch 5) | ✅ |
| `/jugadores` | `PlayersPage` | Standalone | ⚠️ Placeholder |
| `/streaming` | `StreamingPage` | Standalone | ⚠️ Placeholder |
| `/configuracion` | `SettingsPage` | Standalone | ⚠️ Placeholder |

### Rutas declaradas en `AppRoutes` pero no en el router

| Ruta | ¿En router? |
|------|-------------|
| `/home` | ❌ No (es un redirect a `/inicio`) |

### Rutas sin protección de autenticación

Ninguna ruta tiene guard de autenticación. El `splash_page.dart` navega directamente a `/login` sin verificar token.

---

## 7. Features

### Estado por feature

| Feature | Capa Domain | Capa Data | Capa UI | Estado general |
|---------|-------------|-----------|---------|----------------|
| `splash` | — | — | SplashPage ✅ | **Completo** |
| `authentication` | ✅ User, Role, AuthUser, Notification, Subscription, AuthRepository, LoginUseCase, LogoutUseCase | ⚠️ AuthRemoteDataSource (abstract), AuthUserModel, AuthRepositoryImpl (todo null) | ⚠️ LoginPage (solo botón, sin campos) | **Parcial** |
| `home` | — | — | ✅ InicioPage + HomePage | **Completo** |
| `clubs` | ✅ Club, Team | — | ⚠️ ClubesPage ("Próximamente") | **Esqueleto** |
| `equipos` | — | — | ⚠️ EquiposPage ("Próximamente") | **Placeholder** |
| `matches` | ✅ Match, Player, Event, Coach, Lineup, Referee, Statistic, Venue | — | ⚠️ PartidosPage ("Próximamente") | **Esqueleto** |
| `live` | — | — | ⚠️ EnVivoPage ("Próximamente") | **Placeholder** |
| `profile` | — | — | ⚠️ PerfilPage ("Próximamente") | **Placeholder** |
| `players` | — | — | ⚠️ PlayersPage (Text placeholder) | **Placeholder** |
| `streaming` | — | — | ⚠️ StreamingPage (Text placeholder) | **Placeholder** |
| `settings` | — | — | ⚠️ SettingsPage (Text placeholder) | **Placeholder** |
| `tournaments` | ✅ Competition, Season, Tournament | — | — | **Domain only** |
| `statistics` | — | — | — | **No iniciado** |
| `notifications` | — | — | — | **No iniciado** |

### Duplicaciones detectadas

| Archivo A | Archivo B | Problema |
|-----------|-----------|----------|
| `clubs/domain/entities/team.dart` | — | `Team` existe solo en clubs, pero `matches/domain` también necesita equipos. Posible duplicación de concepto. |
| `players_page.dart` (inglés) | — | No hay versión en español. Inconsistencia con el estándar del proyecto. |
| `settings_page.dart` (inglés) | — | Igual que arriba. |
| `streaming_page.dart` (inglés) | — | Igual que arriba. |

---

## 8. Design System

| Token | Archivo | Valores | Estado |
|-------|---------|---------|--------|
| Colores | `app_colors.dart` | 17 colores fijos (primary #0066FF) | ✅ |
| Tipografía | `app_typography.dart` | 5 estilos (Inter, Google Fonts) | ✅ |
| Espaciado | `app_spacing.dart` | 8 valores (4→64) + 6 helpers | ✅ |
| Radio | `app_radius.dart` | 6 valores + 3 presets + 3 helpers | ✅ |
| Sombras | `app_shadows.dart` | 3 niveles (small, medium, large) | ✅ |
| Duración | `app_duration.dart` | 6 valores (100ms→2s) | ✅ |
| Tema | `app_theme.dart` | Light + Dark (Material 3) | ✅ |
| Constantes | `app_constants.dart` | — | ❌ Vacío |

### Widgets compartidos (`shared/widgets/`)

| Widget | Archivo | Estado |
|--------|---------|--------|
| `SBAppBar` | `sb_app_bar.dart` | ✅ |
| `SBAvatar` | `sb_avatar.dart` | ✅ |
| `SBButton` | `sb_button.dart` | ✅ |
| `SBCard` | `sb_card.dart` | ✅ |
| `SBChip` | `sb_chip.dart` | ✅ |
| `SBDivider` | `sb_divider.dart` | ✅ |
| `SBInput` | `sb_input.dart` | ✅ |
| `SBLoading` | `sb_loading.dart` | ✅ |
| `SBLogo` | `sb_logo.dart` | ⚠️ Bug de import |
| `SBScaffold` | `sb_scaffold.dart` | ⚠️ Bug de import |
| `AppShell` | `app_shell.dart` | ✅ |

---

## 9. Estado del MVP

**No. La aplicación NO puede considerarse un MVP.**

Razones:

1. **No compila** — 5 errores de compilación impiden ejecutar la app
2. **Sin autenticación real** — Login simulado sin campos de email/contraseña
3. **Sin funcionalidad de negocio** — Todas las pantallas muestran "Próximamente"
4. **Sin conexión al backend** — `AuthRepositoryImpl` retorna `null` en todos los métodos
5. **Sin datos reales** — Sin base de datos local ni persistencia
6. **Sin assets** — Las carpetas `assets/` no existen
7. **Sin tests** — Cobertura 0%
8. **Sin linting** — Sin `analysis_options.yaml`

Lo que SÍ tiene valor de MVP potencial:
- Arquitectura sólida y bien pensada
- Design System completo
- Router con 12 rutas funcionales
- Navegación shell con bottom nav
- Shared widgets reutilizables

---

## 10. Riesgos

### Críticos (bloquean compilación)

| # | Archivo | Línea | Error | Severidad |
|---|---------|-------|-------|-----------|
| 1 | `lib/core/config/app_environment.dart` | 14 | `AppConfig.current.baseUrl` → `baseUrl` no existe en `AppConfig`. Debe ser `apiBaseUrl` | 🔴 |
| 2 | `lib/core/providers/core_providers.dart` | 23 | `config.baseUrl` → `baseUrl` no existe en `AppConfig`. Debe ser `apiBaseUrl` | 🔴 |
| 3 | `lib/core/providers/core_providers.dart` | 24 | `config.enableLogging` → `enableLogging` no existe en `AppConfig`. Debe ser `enableLogs` | 🔴 |
| 4 | `lib/shared/widgets/logo/sb_logo.dart` | 2 | Import `../../core/theme/app_spacing.dart` → ruta incorrecta. Debe ser `../../../core/theme/app_spacing.dart` | 🔴 |
| 5 | `lib/shared/widgets/scaffold/sb_scaffold.dart` | 2 | Import `../../widgets/appbar/sb_app_bar.dart` → ruta incorrecta. Debe ser `../appbar/sb_app_bar.dart` | 🔴 |

### Altos

| # | Riesgo | Detalle |
|---|--------|---------|
| 6 | `equatable` no usado en `AuthUser` | Inconsistente con el resto de entidades (User, Role, Club, Match, etc.) |
| 7 | `Notification` como nombre de clase | Choca con `dart:core` Notification de Flutter. Puede causar conflictos. |
| 8 | `presentation.dart` sin exports | El barrel de presentación de authentication no exporta `login_page.dart` |
| 9 | Assets declarados pero inexistentes | `pubspec.yaml` declara 3 carpetas de assets que no existen. Error en tiempo de compilación. |
| 10 | Sin `.gitignore` | Archivos como `.dart_tool/`, `.flutter-plugins-dependencies` están trackeados |

### Medios

| # | Riesgo | Detalle |
|---|--------|---------|
| 11 | `cupertino_icons` declarada pero no usada | Dependencia innecesaria que aumenta el bundle |
| 12 | `intl` declarado pero no usado | Sin `Intl.*` en ningún archivo |
| 13 | `flutter_svg` declarado pero no usado | Sin assets SVG en el proyecto |
| 14 | `shared_preferences` declarado pero no usado | Sin almacenamiento local implementado |
| 15 | Mezcla inglés/español en features | PlayersPage, SettingsPage, StreamingPage en inglés vs español del resto |

---

## 11. Prioridades

### Inmediatas (Sprint actual)

| # | Acción | Archivos afectados |
|---|--------|-------------------|
| 1 | 🔴 Corregir `baseUrl` → `apiBaseUrl` en `app_environment.dart` | 1 |
| 2 | 🔴 Corregir `baseUrl` → `apiBaseUrl` en `core_providers.dart` | 1 |
| 3 | 🔴 Corregir `enableLogging` → `enableLogs` en `core_providers.dart` | 1 |
| 4 | 🔴 Corregir import en `sb_logo.dart` (`../../` → `../../../`) | 1 |
| 5 | 🔴 Corregir import en `sb_scaffold.dart` (`../../widgets` → `../appbar`) | 1 |
| 6 | 🔴 Crear carpetas `assets/images/`, `assets/icons/`, `assets/flags/` | — |
| 7 | Crear `.gitignore` | 1 |
| 8 | Crear `analysis_options.yaml` con `flutter_lints` | 1 |

### Corto plazo (Sprint +1)

| # | Acción |
|---|--------|
| 9 | Implementar AuthProvider real con login/password |
| 10 | Agregar guard de autenticación en GoRouter |
| 11 | Eliminar dependencias no usadas (`cupertino_icons`, `intl`, `flutter_svg`, `shared_preferences`) o documentar su uso futuro |
| 12 | Renombrar features en inglés a español para consistencia |
| 13 | Agregar `Equatable` a `AuthUser` |

### Mediano plazo

| # | Acción |
|---|--------|
| 14 | Implementar base de datos local (Drift) |
| 15 | Escribir tests unitarios para entidades de dominio |
| 16 | Implementar Dashboard con datos reales |
| 17 | Conexión con backend |

---

## 12. Próximos Pasos — Roadmap al MVP

Ordenados por prioridad:

1. **Corregir bugs críticos** — 5 errores de compilación (estimar 2h)
2. **Crear infrastructure faltante** — `.gitignore`, `analysis_options.yaml`, carpetas `assets/` (1h)
3. **Autenticación funcional** — Login con email/password, guard en router, token persistente (8h)
4. **Conectar Dio al backend real** — Configurar endpoints reales en el repository (4h)
5. **Dashboard con datos** — InicioPage con resumen de actividad del usuario (8h)
6. **CRUD de Clubs** — Listado, detalle, crear/editar club (12h)
7. **CRUD de Equipos** — Asociados a clubs (10h)
8. **CRUD de Jugadores** — Perfiles con datos y estadísticas básicas (10h)
9. **CRUD de Partidos** — Programación, resultados, estadísticas (16h)
10. **Live Center** — Partidos en vivo con WebSocket + marcador (20h)

**Total estimado para MVP funcional: ~91 horas de desarrollo.**

---

## 13. Score del Proyecto

| Categoría | Puntaje (1-10) | Comentario |
|-----------|---------------|------------|
| **Arquitectura** | 8/10 | Clean Architecture bien implementada. Capas claras, barrel files, separación de responsabilidades. |
| **Escalabilidad** | 7/10 | Feature First permite agregar módulos sin romper existentes. Pero el router central es un cuello de botella. |
| **Calidad del código** | 4/10 | Buena intención pero 5 bugs de compilación y código placeholder dominan el proyecto. |
| **Mantenibilidad** | 6/10 | Documentación en specs + ADRs es ejemplar. Pero la mezcla inglés/español y código placeholder reducen el score. |
| **Preparación para MVP** | 2/10 | Arquitectura lista pero sin funcionalidad real que mostrar. No compila. |
| **Testing** | 0/10 | Sin tests. |
| **Documentación** | 9/10 | 33 documentos en specs/, architecture/, decisions/. Ejemplar. |

### Score Global: **3.5/10**

El proyecto tiene **la arquitectura y documentación de un proyecto profesional**, pero **el código no compila y no tiene funcionalidad de negocio implementada**. Es un esqueleto perfectamente diseñado que necesita ser llenado con músculo.

---

## 14. Sprint Recomendado

**Sprint 1.2 — "Hacer que compile y autenticar"**

Objetivos:
1. Corregir los 5 bugs críticos de compilación
2. Crear infrastructure faltante (`.gitignore`, `analysis_options.yaml`, `assets/`)
3. Implementar autenticación funcional (login con email/password + guard de rutas)
4. Eliminar dependencias no usadas o justificar su presencia
5. Unificar nomenclatura (español) en todas las features

Duración estimada: **25 horas**.

---

*Reporte generado el 28 de julio de 2026. Sin modificaciones al código.*
