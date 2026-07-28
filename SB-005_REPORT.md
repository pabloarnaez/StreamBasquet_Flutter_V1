# SB-005 — Personas, Planteles y Elegibilidad (MVP)

**Fecha:** 2026-07-28  
**Duración:** 1 sprint  
**Estado:** ✅ Completado

---

## Resumen Ejecutivo

Se implementó el primer módulo del dominio "Personas" con la entidad `Person` como base y `Player` utilizando composición. Se agregaron todos los campos requeridos (nombre, apellido, documento, nacionalidad, género, dorsal, posición, altura, peso, mano dominante, licencia deportiva, estado). Se implementó CRUD completo con baja lógica, listado con búsqueda y filtros, detalle con perfil completo, formulario de alta/edición, y navegación desde el detalle de equipo.

**`flutter analyze`: 0 errores, 0 warnings, 29 infos (pre-existentes)**

---

## Archivos Creados (13)

| Archivo | Propósito |
|---------|-----------|
| `lib/features/players/domain/entities/person.dart` | Entidad Person con composición para Player |
| `lib/features/players/domain/entities/player_position.dart` | Enum de posiciones FIBA (base, escolta, alero, ala-pivot, pivot) |
| `lib/features/players/domain/entities/player_status.dart` | Enum de estado del jugador (activo, inactivo, suspendido, lesionado) |
| `lib/features/players/domain/entities/dominant_hand.dart` | Enum de mano dominante (derecha, izquierda, ambidiestro) |
| `lib/features/players/domain/repositories/person_repository.dart` | Repositorio abstracto para Person |
| `lib/features/players/data/datasources/person_memory_data_source.dart` | Data source en memoria para Person |
| `lib/features/players/data/mock/mock_persons.dart` | 8 personas mock vinculadas a los jugadores existentes |
| `lib/features/players/data/repositories/person_repository_impl.dart` | Implementación del repositorio de Person |
| `lib/features/players/presentation/providers/person_providers.dart` | Riverpod AsyncNotifier para Person CRUD |
| `lib/features/players/presentation/widgets/player_form.dart` | Formulario reutilizable con SBInput y DropdownButtonFormField |
| `lib/features/players/presentation/pages/player_form_page.dart` | Página de creación/edición de jugador con selector de equipo |
| `lib/features/players/presentation/pages/player_detail_page.dart` | Perfil completo del jugador con datos personales y deportivos |
| `lib/features/players/players.dart` | Feature barrel file |

---

## Archivos Modificados (8)

| Archivo | Cambio |
|---------|--------|
| `lib/features/players/domain/entities/player.dart` | Refactorizado: ahora usa `Person` por composición. Agregados campos: `height`, `weight`, `dominantHand`, `sportsLicense`, `medicalClearance`, `status`. Agregado `copyWith`. Baja lógica vía `status: PlayerStatus.inactivo`. |
| `lib/features/players/domain/domain.dart` | Barrel actualizado con nuevas entidades y repositorios |
| `lib/features/players/data/datasources/player_memory_data_source.dart` | Actualizado para nuevo modelo Player con composición. `delete()` implementa baja lógica (cambia status a inactivo). |
| `lib/features/players/data/mock/mock_players.dart` | Datos mock actualizados con Person, altura, peso, mano dominante, estado |
| `lib/features/players/data/repositories/player_repository_impl.dart` | Sin cambios funcionales (el CRUD ya existía) |
| `lib/features/players/data/data.dart` | Barrel actualizado con nuevas fuentes de datos |
| `lib/features/players/presentation/providers/player_providers.dart` | Migrado de `FutureProvider` a `AsyncNotifier` con `ref.invalidateSelf()` (patrón DL-018/DL-035) |
| `lib/features/players/presentation/pages/players_page.dart` | Agregados: navegación a detalle (`/jugadores/:id`), creación (`/jugadores/nuevo`), FAB, RefreshIndicator, estados loading/error/empty con acciones |
| `lib/core/router/app_routes.dart` | Agregadas rutas: `playerNew`, `playerDetail`, `playerEdit` |
| `lib/core/router/app_router.dart` | Agregadas sub-rutas anidadas bajo `/jugadores`: `nuevo`, `:id`, `:id/editar` |
| `lib/features/clubs/presentation/pages/team_detail_page.dart` | Botón "Agregar jugador" ahora navega a `/jugadores/nuevo`. Cards de jugadores tienen `onTap` que navega a `/jugadores/:id`. |

---

## Diagrama del Dominio Actualizado

```
Person (NUEVA)
├── id: String
├── firstName: String
├── lastName: String
├── fullName (getter)
├── birthDate: DateTime?
├── document: String?
├── nationality: String?
├── gender: String?
├── photoUrl: String?
├── isActive: bool (baja lógica)
└── Equatable

Player (REFACTORIZADO)
├── id: String
├── person: Person (COMPOSICIÓN)
├── number: int? (dorsal)
├── position: PlayerPosition? (enum: base/escolta/alero/alaPivot/pivot)
├── height: double?
├── weight: double?
├── dominantHand: DominantHand? (enum: derecha/izquierda/ambidiestro)
├── sportsLicense: String?
├── medicalClearance: DateTime?
├── status: PlayerStatus (enum: activo/inactivo/suspendido/lesionado)
├── teamId: String?
├── copyWith()
├── fromJson/toJson
└── Equatable
```

### Jerarquía de Navegación Actualizada

```
/jugadores (Lista con búsqueda + FAB)
├── /jugadores/nuevo (Formulario de creación)
├── /jugadores/:id (Perfil completo)
│   └── /jugadores/:id/editar (Formulario de edición)

/clubes/:id/categorias/:categoryId/equipos/:teamId
   └── Cards de jugadores → navegan a /jugadores/:id
   └── Botón "Agregar" → navega a /jugadores/nuevo
```

---

## Resultado de flutter analyze

```
0 errors
0 warnings
29 info (pre-existing style hints)
```

No se introdujeron nuevos errores ni warnings. Los 29 infos son pre-existentes al sprint (dangling_library_doc_comments, use_super_parameters, prefer_const_constructors, prefer_single_quotes, use_build_context_synchronously).

---

## Riesgos

| # | Riesgo | Estado | Nota |
|---|--------|--------|------|
| R1 | Composición Person+Player puede ser compleja de mantener | Mitigado | Se implementó composición completa. Player.person.fullName reemplaza al antiguo Player.fullName. |
| R2 | Código existente que accede a `player.fullName` puede romperse | Mitigado | Se actualizaron PlayersPage y TeamDetailPage. Cualquier otro consumidor necesita migrar a `player.person.fullName`. |
| R3 | DropdownButtonFormField `value` deprecado en Flutter 3.33+ | Mitigado | Se migró a `initialValue` con estado gestionado internamente. |

---

## Próximo Sprint Recomendado

**SB-007 — Local Database (Drift)**

**Justificación:** Con las entidades de dominio estables (Club, Category, Team, Person, Player), la migración a persistencia real con Drift/SQLite es el próximo paso crítico para dejar atrás los datos en memoria. Alternativamente:

- **SB-013 — Matches CRUD** si se prioriza funcionalidad de negocio sobre infraestructura.
- **SB-008 — Auth** si se necesita proteger rutas antes de agregar más features.

**Recomendación:** SB-007 (Local Database) — las entidades están maduras y el proyecto necesita persistencia antes de escalar.
