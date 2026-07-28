# SPRINT 0 — ESTABILIZACIÓN

**Fecha:** 28 de julio de 2026
**Objetivo:** Dejar Stream Básquet en estado "Ready for Development"

---

## Estado Final

| Métrica | Antes | Después |
|---------|-------|---------|
| Errores de compilación | 5 | **0** |
| Warnings | 0 | **0** |
| Infos de estilo | — | 26 |
| `flutter analyze` | ❌ No ejecutable | **✅ Pasa (0 errores, 0 warnings)** |
| Archivos modificados | — | **9** |
| Archivos creados | — | **5** |

---

## Archivos Modificados

| # | Archivo | Cambio |
|---|---------|--------|
| 1 | `lib/core/config/app_environment.dart` | Agregado `import 'environment.dart'` para resolver `Environment` undefined |
| 2 | `lib/core/providers/core_providers.dart` | `config.baseUrl` → `config.apiBaseUrl`, `config.enableLogging` → `config.enableLogs` |
| 3 | `lib/shared/widgets/logo/sb_logo.dart` | Import corregido (`../../` → `../../../`) y eliminado import no usado de `app_spacing.dart` |
| 4 | `lib/shared/widgets/scaffold/sb_scaffold.dart` | Import corregido (`../../widgets/` → `../appbar/`) |
| 5 | `lib/features/authentication/presentation/presentation.dart` | Agregado `export 'pages/login_page.dart'` (barrel vacío) |
| 6 | `lib/core/router/app_router.dart` | Eliminado import no usado de `home_page.dart` (HomePage no referenciado) |
| 7 | `lib/core/errors/app_exception.dart` | Corregido `duplicate_named_argument` en `NetworkException` y `ServerException` (super params duplicados) |
| 8 | `lib/core/theme/app_typography.dart` | Eliminado `}` extra al final del archivo (`expected_executable`) |
| 9 | `lib/shared/widgets/buttons/sb_button.dart` | Agregado `}` faltante para cerrar la clase `SBButton` |

---

## Archivos Creados

| # | Archivo | Propósito |
|---|---------|-----------|
| 1 | `.gitignore` | Excluir `.dart_tool/`, `build/`, `.idea/`, etc. |
| 2 | `analysis_options.yaml` | Linting con `flutter_lints ^6.0.0`, reglas `prefer_const`, `avoid_print`, etc. |
| 3 | `assets/images/` | Carpeta para imágenes (declarada en pubspec.yaml) |
| 4 | `assets/icons/` | Carpeta para iconos SVG (declarada en pubspec.yaml) |
| 5 | `assets/flags/` | Carpeta para banderas (declarada en pubspec.yaml) |

---

## Errores Corregidos (detalle)

### 1. `baseUrl` → `apiBaseUrl` (2 archivos)
- **`app_config.dart`** define la propiedad como `apiBaseUrl`, pero `app_environment.dart` y `core_providers.dart` referenciaban `baseUrl` (inexistente).
- **Fix:** `app_environment.dart:14` y `core_providers.dart:24`.

### 2. `enableLogging` → `enableLogs` (1 archivo)
- **`app_config.dart`** define la propiedad como `enableLogs`, pero `core_providers.dart:26` referenciaba `enableLogging`.
- **Fix:** Cambiado a `config.enableLogs`.

### 3. Imports rotos (2 archivos)
- **`sb_logo.dart`** usaba `../../core/theme/app_spacing.dart` desde `shared/widgets/logo/` — la ruta correcta es `../../../core/theme/app_spacing.dart`.
- **`sb_scaffold.dart`** usaba `../../widgets/appbar/sb_app_bar.dart` desde `shared/widgets/scaffold/` — la ruta correcta es `../appbar/sb_app_bar.dart`.

### 4. Barrel file vacío (1 archivo)
- **`presentation.dart`** de `authentication` no exportaba nada, por lo que el barrel principal `authentication.dart` exportaba un barrel vacío.
- **Fix:** Agregado `export 'pages/login_page.dart'`.

### 5. `Environment` no importado (1 archivo)
- **`app_environment.dart`** usaba el enum `Environment` sin importar `environment.dart`.
- **Fix:** Agregado `import 'environment.dart'`.

### 6. `duplicate_named_argument` (1 archivo, 2 ocurrencias)
- **`NetworkException`** y **`ServerException`** en `app_exception.dart` usaban `super.statusCode` y luego lo repetían en `: super(message, statusCode: statusCode)`.
- **Fix:** Eliminado el argumento duplicado en la llamada a super.

### 7. `expected_executable` (1 archivo)
- **`app_typography.dart`** tenía una llave `}` extra al final del archivo.
- **Fix:** Eliminado el `}` redundante.

### 8. `expected_token` — falta `}` (1 archivo)
- **`sb_button.dart`** no cerraba la clase `SBButton` (faltaba `}` al final).
- **Fix:** Agregado `}` al final del archivo.

### 9. Unused import (1 archivo)
- **`app_router.dart`** importaba `home_page.dart` pero `HomePage` no se usaba en ninguna ruta.
- **Fix:** Eliminada la línea de import.

---

## Resultado de `flutter analyze`

```
Analyzing StreamBasquet_Flutter_V1...

26 issues found. (0 errores, 0 warnings, 26 infos)
```

Las 26 infos son sugerencias de estilo (`dangling_library_doc_comments`, `use_super_parameters`, `prefer_const_constructors`, `prefer_single_quotes`, `use_build_context_synchronously`). No bloquean compilación ni análisis.

---

## Riesgos Pendientes

| # | Riesgo | Tipo | Recomendación |
|---|--------|------|---------------|
| 1 | `AuthUser` no extiende `Equatable` | Inconsistencia | Agregar `extends Equatable` con `props` |
| 2 | `Notification` como nombre de clase | Conflicto | Renombrar para evitar colisión con `dart:core` |
| 3 | `cupertino_icons`, `flutter_svg`, `shared_preferences`, `intl` declaradas pero no usadas | Dependencias muertas | Eliminar o documentar uso futuro |
| 4 | Features en inglés (`players`, `settings`, `streaming`) | Inconsistencia UX | Unificar a español como el resto del proyecto |
| 5 | `use_build_context_synchronously` en `splash_page.dart` | Riesgo runtime | Agregar guard `if (!mounted) return;` |
| 6 | Sin tests automatizados | Cobertura 0% | Agregar tests unitarios para entidades de dominio |
| 7 | `home_page.dart` existe pero no se usa en rutas | Dead code | Evaluar si eliminar o mantener como alias |
| 8 | 26 infos de estilo en `flutter analyze` | Deuda técnica | Corregir en sprints futuros para mantener calidad |

---

## Resumen

El proyecto ha pasado de **no compilar (5 bugs críticos)** a **0 errores, 0 warnings en `flutter analyze`**. Se corrigieron 9 archivos, se crearon 5 archivos/carpetas de infraestructura, y se eliminaron imports no usados. El proyecto está listo para comenzar desarrollo de funcionalidades.
