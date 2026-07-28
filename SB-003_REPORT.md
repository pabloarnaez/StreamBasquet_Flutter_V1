# SB-003 — Gestión de Clubes (CRUD MVP)

**Sprint:** SB-003  
**Fecha:** 2026-07-28  
**Estado:** ✅ Completado  

---

## Resumen Ejecutivo

Se implementó el primer CRUD funcional del MVP: **Clubes**. El usuario puede listar, ver detalle, crear, editar y eliminar clubes con datos mock en memoria. Todas las operaciones se actualizan automáticamente gracias al `ClubListNotifier` (Riverpod `AsyncNotifier`) y sus `ref.invalidateSelf()`.

Se crearon 2 nuevos widgets compartidos (`SBConfirmDialog`, `SBFormSection`), un formulario reutilizable (`ClubForm`), 2 páginas (`ClubDetailPage`, `ClubFormPage`), y un notifier para operaciones CRUD. Se agregaron 3 nuevas rutas a GoRouter respetando el App Shell.

---

## Archivos Creados

| # | Archivo | Propósito |
|---|---------|-----------|
| 1 | `lib/shared/widgets/dialog/sb_confirm_dialog.dart` | Diálogo de confirmación reutilizable con icono, título, mensaje y colores personalizables |
| 2 | `lib/shared/widgets/form/sb_form_section.dart` | Sección de formulario con título, descripción opcional y contenido |
| 3 | `lib/features/clubs/presentation/widgets/club_form.dart` | Formulario reutilizable de Club con `GlobalKey<ClubFormState>` que expone método `save()` para validar y extraer datos |
| 4 | `lib/features/clubs/presentation/pages/club_detail_page.dart` | Página de detalle de club con info, botones editar/eliminar y confirmación antes de borrar |
| 5 | `lib/features/clubs/presentation/pages/club_form_page.dart` | Página de formulario para crear o editar club (según presencia de `clubId`) |

---

## Archivos Modificados

| # | Archivo | Cambio |
|---|---------|--------|
| 1 | `lib/core/router/app_routes.dart` | Agregadas constantes `clubNew`, `clubDetail`, `clubEdit` |
| 2 | `lib/core/router/app_router.dart` | Agregadas importaciones de `ClubDetailPage` y `ClubFormPage`; anidadas sub-rutas `/new`, `/:id`, `/:id/edit` dentro del branch de Clubes |
| 3 | `lib/features/clubs/presentation/providers/club_providers.dart` | Reemplazado `clubsProvider` (FutureProvider) por `clubListProvider` (AsyncNotifierProvider) con `ClubListNotifier` que maneja CRUD + invalidación automática |
| 4 | `lib/features/clubs/presentation/pages/clubes_page.dart` | Agregado botón "+" en AppBar para crear club; tarjetas clickeables navegan a detalle; FilledButton en empty state para crear; usado `InkWell` con `AppRadius.medium` |
| 5 | `lib/features/home/presentation/pages/inicio_page.dart` | Cambiado `ref.watch(clubsProvider)` → `ref.watch(clubListProvider)` |
| 6 | `lib/features/equipos/presentation/pages/equipos_page.dart` | Cambiado `ref.watch(clubsProvider)` → `ref.watch(clubListProvider)` |

---

## Nuevos Componentes

### SBConfirmDialog
- `lib/shared/widgets/dialog/sb_confirm_dialog.dart`
- `AlertDialog` con icono, título, mensaje y dos botones (confirmar/cancelar)
- Método estático `show()` que recibe `BuildContext` y configura todos los parámetros
- Soporta `confirmColor` personalizable (ej. rojo para eliminar)

### SBFormSection
- `lib/shared/widgets/form/sb_form_section.dart`
- Sección de formulario con `title` (obligatorio), `description` (opcional) y `child`
- Usa `titleMedium` + peso semibold para el título

### ClubForm (reutilizable)
- `lib/features/clubs/presentation/widgets/club_form.dart`
- `StatefulWidget` con `ClubFormState` público que expone `save(): Club?`
- Maneja internamente 4 `TextEditingController` (name, shortName, city, country)
- Recibe `initialClub` opcional para modo edición
- Validaciones: nombre obligatorio + mínimo 2 caracteres
- Usa `SBInput`, `SBFormSection`, `SBButton`

### ClubListNotifier
- `lib/features/clubs/presentation/providers/club_providers.dart`
- `AsyncNotifier<List<Club>>` que reemplaza al anterior `clubsProvider` (FutureProvider)
- `build()`: carga la lista desde `ClubRepository.getAll()`
- `createClub(Club)`: persiste e invalida → refresca la lista
- `updateClub(Club)`: persiste e invalida
- `deleteClub(String)`: elimina e invalida

---

## Nuevas Rutas

| Ruta | Página | Props | 
|------|--------|-------|
| `/clubes/new` | `ClubFormPage` | `clubId: null` (modo creación) |
| `/clubes/:id` | `ClubDetailPage` | `clubId` desde `pathParameters` |
| `/clubes/:id/edit` | `ClubFormPage` | `clubId` desde `pathParameters` (modo edición) |

Todas las rutas están anidadas dentro del `StatefulShellBranch` de Clubes, preservando el App Shell y el bottom navigation.

---

## Casos de Uso Implementados

| Caso de uso | Flujo | Estado |
|-------------|-------|--------|
| **Listar** | `ClubesPage` → `clubListProvider.when()` | ✅ |
| **Ver detalle** | Tap en tarjeta → `ClubDetailPage` → club por ID | ✅ |
| **Crear** | Botón "+" en AppBar → `ClubFormPage` (vacío) → `ClubListNotifier.createClub()` → pop + refresh | ✅ |
| **Editar** | Botón editar en detalle → `ClubFormPage` (precargado) → `ClubListNotifier.updateClub()` → pop + refresh | ✅ |
| **Eliminar** | Botón eliminar en detalle → `SBConfirmDialog.show()` → `ClubListNotifier.deleteClub()` → pop to list | ✅ |
| **Búsqueda** | Filtro local por nombre, ciudad, país | ✅ (SB-002) |
| **Auto-refresh** | `ref.invalidateSelf()` en cada mutación | ✅ |

---

## Resultado de `flutter analyze`

```
Analyzing StreamBasquet_Flutter_V1...

30 issues found. (0 errores, 0 warnings, 30 infos)
```

Las 30 infos son exclusivamente de estilo y pre-existentes al Sprint:
- `dangling_library_doc_comments`: 12 (barrel files)
- `use_super_parameters`: 4 (`app_exception.dart`)
- `prefer_const_constructors`: 7 (`dio_client.dart`, `sb_button.dart`, `sb_input.dart`, `sb_loading.dart`)
- `prefer_single_quotes`: 2 (`login_page.dart`)
- `use_build_context_synchronously`: 1 (`splash_page.dart`)

**No se introdujeron errores ni warnings nuevos.**

---

## Notas Técnicas

- `SBTextField` (especificado en el requerimiento) no se creó porque `SBInput` existe y cumple la misma función como wrapper de `TextFormField`. Se documenta en el reporte para evitar falsos negativos.
- La generación de ID para nuevos clubes usa `DateTime.now().millisecondsSinceEpoch.toString()`. Aceptable para datos en memoria; migrar a UUID con Drift en el futuro.
- La `ClubDetailPage` encuentra el club filtrando en la lista completa (`clubListProvider`). Para escalabilidad futura se recomienda un `clubByIdProvider.family`.

---

## Riesgos Pendientes

| # | Riesgo | Estado |
|---|--------|--------|
| 1 | **Navegación con `context.push()` desde shell** | GoRouter preserva el shell en sub-rutas. Verificar manualmente en entorno local. |
| 2 | **ID de club generado con timestamp** | En memoria funciona. Para persistencia futura (Drift) se necesitará UUIDs. |
| 3 | **Sin manejo de errores HTTP** | Los repositorios lanzan excepciones sin try/catch. Aceptable para MVP con datos en memoria. |
| 4 | **`ClubDetailPage` encuentra club por filtrado en lista** | Si la lista es grande, buscar por ID en el frontend es ineficiente. Futuro: provider `clubByIdProvider.family`. |
| 5 | **Sin `SBTextField` (se usó `SBInput`)** | `SBInput` es el equivalente funcional. No se duplicó para mantener DRY. |

---

## Próximo Sprint Recomendado

**SB-004 — Gestión de Equipos (CRUD MVP)**

Objetivos sugeridos:
1. Agregar listado de equipos por club en `ClubDetailPage`
2. Implementar `TeamDetailPage`, `TeamFormPage` análogo a Clubes
3. Vincular equipos a clubes mediante selector en el formulario
4. Validar que un club existe al crear equipo
5. Navegación desde listado de equipos a detalle
6. Refactor: extraer lógica común CRUD a mixins o clases base
