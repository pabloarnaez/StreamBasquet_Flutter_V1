# Stream Básquet — Domain Model

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  

---

## Tabla de Contenidos

1. [Propósito](#1-propósito)
2. [Principios del Modelado](#2-principios-del-modelado)
   - 2.5 [Niveles del Modelo](#25-niveles-del-modelo)
3. [Mapa del Dominio](#3-mapa-del-dominio)
4. [Entidades Core](#4-entidades-core)
5. [Entidades Deportivas](#5-entidades-deportivas)
6. [Entidades de Competición y Organización](#6-entidades-de-competición-y-organización)
7. [Entidades de Infraestructura](#7-entidades-de-infraestructura)
8. [Entidades Transversales](#8-entidades-transversales)
9. [Relaciones y Reglas de Integridad](#9-relaciones-y-reglas-de-integridad)
10. [Jerarquía de Navegación](#10-jerarquía-de-navegación)
11. [Estados y Máquinas de Estado](#11-estados-y-máquinas-de-estado)
12. [Arquitectura de Datos](#12-arquitectura-de-datos)
13. [Estrategia de Implementación](#13-estrategia-de-implementación)
14. [Glosario de Términos Técnicos](#14-glosario-de-términos-técnicos)
15. [Diagramas](#15-diagramas)

---

# 1. Propósito

Este documento define el modelo de dominio de Stream Básquet: todas las entidades, sus atributos, relaciones, reglas de negocio y estado de implementación. Sirve como referencia única para desarrolladores, diseñadores y product managers.

El modelo de dominio está organizado en cinco categorías:

| Categoría | Descripción | Ejemplos |
|-----------|-------------|----------|
| **Core** | Entidades fundacionales del sistema | User, Role, Permission, AuditLog |
| **Deportivas** | Entidades del negocio del básquet | Club, Category, Team, Person, Player, Roster, RosterMembership |
| **Competición** | Entidades de organización de torneos | Competition, Season, Match, GameEvent, Convocation, GoodFaithList, Ruleset |
| **Infraestructura** | Entidades de soporte físico y organización | Venue, Federation, Country, Region, Province, Association, StaffMember, Referee, TableOfficial |
| **Transversales** | Entidades que cruzan múltiples dominios | Notification, Sanction, Lineup, Sponsor, EligibilityRecord |

---

# 2. Principios del Modelado

| Principio | Descripción |
|-----------|-------------|
| **Inmutabilidad** | Las entidades son inmutables (usando `Equatable` o `copyWith`). Nunca se modifican, solo se crean nuevas instancias. |
| **Identidad por ID** | Cada entidad tiene un `id` único (String) que la identifica. La igualdad se define por `id`, no por valor. |
| **Composición sobre herencia** | Las relaciones se modelan por composición (una entidad contiene referencias a IDs de otras entidades), no por herencia. |
| **Una fuente de verdad** | Cada atributo existe exactamente en una entidad. No hay datos duplicados entre entidades. |
| **Validación en dominio** | Las reglas de negocio se validan en la capa de dominio, no en la UI ni en la base de datos. |
| **Configurabilidad** | Todo parámetro que varía entre competencias es configurable, no hardcodeado. |

## 2.5 Niveles del Modelo

El modelo de dominio se organiza en cuatro niveles. Es clave distinguirlos para entender qué está implementado, qué se planea para Alpha y qué queda para fases posteriores.

| Nivel | Descripción | Alcance |
|-------|-------------|---------|
| **Modelo conceptual completo** | Todas las entidades identificadas del dominio del básquet, incluyendo las que no se implementarán en el corto plazo. ~39 entidades. | Este documento completo |
| **Modelo implementado actualmente** | Entidades con código en producción (domain + data + UI). | Club, Category, Team, Person, Player, User (parcial) |
| **Modelo mínimo para Alpha** | Entidades necesarias para completar el walking skeleton del MVP. | Club, Category, Team, Person, Player, User + Auth, Match, Convocation, Lineup, GoodFaithList, Roster, RosterMembership, GameEvent, TableOfficial |
| **Modelo posterior (Beta/v1/backlog)** | Entidades que se implementarán después de Alpha. | Federation, Competition, Season, Venue, Referee, StreamingSession, Sponsor, etc. |

---

# 3. Mapa del Dominio

```
┌─────────────────────────────────────────────────────────────┐
│                     CORE                                     │
│  ┌────────┐   ┌────────┐   ┌────────┐   ┌───────────┐      │
│  │  User  │   │  Role  │   │  Auth  │   │ AuditLog  │      │
│  └────┬───┘   └────┬───┘   └────────┘   └───────────┘      │
│       │            │                                         │
│       └───────┬────┘                                         │
│               │ has                                         │
└───────────────┼─────────────────────────────────────────────┘
                │
┌───────────────┼─────────────────────────────────────────────┐
│               │             DEPORTIVAS                        │
│   ┌───────────▼───────────┐                                  │
│   │         Club          │                                  │
│   │  ┌─────────────────┐  │                                  │
│   │  │ id, name,       │  │                                  │
│   │  │ shortName, city,│  │                                  │
│   │  │ country, logoUrl│  │                                  │
│   │  └────────┬────────┘  │                                  │
│   └───────────┼───────────┘                                  │
│               │ 1:N                                          │
│   ┌───────────▼───────────┐                                  │
│   │       Category        │                                  │
│   │  ┌─────────────────┐  │                                  │
│   │  │ id, clubId,     │  │                                  │
│   │  │ name, gender,   │  │                                  │
│   │  │ ageMin, ageMax, │  │                                  │
│   │  │ displayOrder,   │  │                                  │
│   │  │ isActive        │  │                                  │
│   │  └────────┬────────┘  │                                  │
│   └───────────┼───────────┘                                  │
│               │ 1:N                                          │
│   ┌───────────▼───────────┐                                  │
│   │        Team           │                                  │
│   │  ┌─────────────────┐  │                                  │
│   │  │ id, clubId,     │  │                                  │
│   │  │ categoryId,     │  │                                  │
│   │  │ name, shortName,│  │                                  │
│   │  │ branch, logoUrl │  │                                  │
│   │  └────────┬────────┘  │                                  │
│   └───────────┼───────────┘                                  │
│               │ 1:N                                          │
│   ┌───────────▼───────────┐                                  │
│   │       Player          │                                  │
│   │  ┌─────────────────┐  │                                  │
│   │  │ id, teamId,     │  │                                  │
│   │  │ number, position,│  │                                  │
│   │  │ status          │  │                                  │
│   │  └────────┬────────┘  │                                  │
│   └───────────┼───────────┘                                  │
│               │ 1:1 (composición)                             │
│   ┌───────────▼───────────┐                                  │
│   │       Person          │                                  │
│   │  ┌─────────────────┐  │                                  │
│   │  │ fullName,       │  │                                  │
│   │  │ birthDate,      │  │                                  │
│   │  │ height, weight, │  │                                  │
│   │  │ dominantHand,   │  │                                  │
│   │  │ sportsLicense,  │  │                                  │
│   │  │ medicalClearance│  │                                  │
│   │  │ email, photoUrl │  │                                  │
│   │  └─────────────────┘  │                                  │
│   └───────────────────────┘                                  │
│                                                               │
│   ┌───────────────────────────────────────────────────────┐   │
│   │ Relaciones futuras:                                    │   │
│   │ Team 1:N → StaffMember, Team N:M → Match,              │   │
│   │ Match 1:N → GameEvent, Match 1:N → Lineup,            │   │
│   │ Roster 1:N → RosterMembership, Team 1:N → Convocation │   │
│   └───────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

# 4. Entidades Core

## 4.1 User

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | Identificador único |
| `email` | String | ✅ | Email del usuario |
| `password` | String | ✅ | Hash de contraseña |
| `displayName` | String | ✅ | Nombre visible |
| `avatarUrl` | String? | ❌ | URL del avatar |
| `isActive` | bool | ✅ | Cuenta activa/inactiva |
| `roles` | List<UserRole> | ✅ | Roles del usuario en contextos |

**Estado:** ⚡ Parcial (login mock implementado en SB-001)

**Reglas:**
- El email debe ser único en el sistema
- Un usuario puede tener múltiples roles en múltiples contextos
- Un usuario inactivo no puede iniciar sesión

## 4.2 Role / UserRole

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `role` | RoleType | ✅ | superAdmin, admin, coach, captain, player, scout, fan |
| `contextType` | ContextType | ✅ | club, team, competition |
| `contextId` | String | ✅ | ID del contexto (clubId, teamId, etc.) |

**Estado:** 📝 Pendiente (diseñado en PRODUCT_BLUEPRINT.md)

**Reglas:**
- Un rol siempre tiene un contexto (no existen roles globales sin contexto, excepto superAdmin)
- superAdmin no necesita contexto
- Un usuario puede tener el rol `fan` en múltiples clubes simultáneamente
- Un usuario no puede tener el rol `player` en dos equipos de la misma temporada

## 4.3 AuditLog / AuditRecord

Registro de auditoría. AuditLog es el nombre canónico. AuditRecord es alias.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | Identificador único |
| `userId` | String | ✅ | Usuario que realizó la acción |
| `action` | String | ✅ | Tipo de operación: CREATE, UPDATE, DELETE |
| `entityType` | String | ✅ | Tipo de entidad afectada |
| `entityId` | String | ✅ | ID de la entidad afectada |
| `oldValues` | Map? | ❌ | Valores anteriores (para UPDATE) |
| `newValues` | Map? | ❌ | Valores nuevos (para CREATE y UPDATE) |
| `timestamp` | DateTime | ✅ | Momento de la acción |
| `ipAddress` | String? | ❌ | Dirección IP desde donde se realizó |

**Estado:** 📝 Pendiente
**Fase:** Beta

## 4.4 Permission — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `roleId` | String | ✅ | Rol asociado |
| `resource` | String | ✅ | Recurso protegido (ej: "match.create", "player.delete") |
| `effect` | String | ✅ | "allow" o "deny" |

**Fase:** Beta

---

# 5. Entidades Deportivas

## 5.1 Club — ✅ Implementado (SB-003)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | Nombre completo (ej: "Club Atlético Buenos Aires") |
| `shortName` | String? | ❌ | Nombre corto, máximo 6 caracteres (ej: "CABA") |
| `logoUrl` | String? | ❌ | URL del logo del club |
| `city` | String? | ❌ | Ciudad sede |
| `country` | String? | ❌ | País |

**Reglas de negocio:**
- `CLUB-001`: El nombre es único en el sistema
- `CLUB-002`: El nombre corto es opcional (máximo 6 caracteres)
- `CLUB-009`: No se puede eliminar si tiene categorías activas

**Implementación:**
- `ClubRepository` con `ClubMemoryDataSource` + `ClubRepositoryImpl`
- `ClubListNotifier` (AsyncNotifier) con CRUD completo
- Mock: 5 clubs (SBC, CABA, ADC, CSDR, SMB)

## 5.2 Category — ✅ Implementado (SB-004.5)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `clubId` | String | ✅ | Club al que pertenece (FK → Club.id) |
| `name` | String | ✅ | Nombre (ej: "Primera División", "Sub 21") |
| `gender` | String? | ❌ | Género: Masculino, Femenino, Mixto |
| `ageMin` | int? | ❌ | Edad mínima (>= 0) |
| `ageMax` | int? | ❌ | Edad máxima (> ageMin) |
| `displayOrder` | int? | ❌ | Orden de visualización (ascendente) |
| `isActive` | bool | ✅ | Activo/Inactivo |

**Reglas de negocio:**
- `CAT-001`: Pertenece exactamente a un club
- `CAT-002`: Nombre único dentro del club
- `CAT-005`: Si ageMin está definido, debe ser >= 0
- `CAT-006`: Si ageMax está definido, debe ser > ageMin
- `CAT-008`: Categorías inactivas no se muestran por defecto
- `CAT-009`: Puede tener cero o más equipos
- `CAT-010`: No se puede eliminar si tiene equipos activos

**Implementación:**
- `CategoryRepository` con `CategoryMemoryDataSource` + `CategoryRepositoryImpl`
- `CategoryListNotifier` (AsyncNotifier) con CRUD completo
- Mock: 7 categorías distribuidas en 5 clubs
- Ordenamiento por `displayOrder` ascendente (nulls al final)

## 5.3 Team — ✅ Implementado (SB-003, refactorizado en SB-004.5)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `clubId` | String | ❌ | Club al que pertenece (FK → Club.id) |
| `categoryId` | String | ❌ | Categoría a la que pertenece (FK → Category.id) |
| `name` | String | ✅ | Nombre (ej: "SBC Primera") |
| `shortName` | String? | ❌ | Nombre corto (ej: "SBC 1ra") |
| `branch` | String? | ❌ | Rama: Masculino, Femenino, Mixto. Puede diferir del género de la categoría. |
| `logoUrl` | String? | ❌ | URL del logo del equipo |

**Reglas de negocio:**
- `EQU-001`: El nombre es obligatorio
- `EQU-002`: Pertenece exactamente a una categoría
- `EQU-003`: Pertenece exactamente a un club (a través de la categoría)
- `EQU-004`: La rama puede diferir del género de la categoría (DL-022)
- `EQU-009`: No se puede eliminar si tiene jugadores activos

**Implementación:**
- `TeamRepository` con `TeamMemoryDataSource` + `TeamRepositoryImpl`
- `TeamListNotifier` (AsyncNotifier) con CRUD completo
- Mock: equipos distribuidos por categoría

## 5.4 Person — ✅ Implementado (SB-005)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID (mismo ID que el Player asociado) |
| `fullName` | String | ✅ | Nombre completo |
| `birthDate` | DateTime? | ❌ | Fecha de nacimiento |
| `height` | double? | ❌ | Altura en cm |
| `weight` | double? | ❌ | Peso en kg |
| `dominantHand` | DominantHand? | ❌ | Mano dominante (derecha, izquierda, ambidiestro) |
| `sportsLicense` | String? | ❌ | Licencia deportiva / ficha federativa |
| `medicalClearance` | String? | ❌ | Certificado de aptitud física / apto médico |
| `email` | String? | ❌ | Correo electrónico |
| `photoUrl` | String? | ❌ | URL de foto de perfil |

**Reglas de negocio:**
- `Person` y `Player` comparten el mismo `id` (relación 1:1)
- `fullName` es el único campo obligatorio
- La fecha de nacimiento se usa para calcular elegibilidad por edad

**Implementación:**
- `PersonRepository` con `PersonMemoryDataSource` + `PersonRepositoryImpl`
- `PersonListNotifier` (AsyncNotifier)
- Mock: 8 personas con datos diversos (alturas, pesos, edades)

## 5.5 Player — ✅ Implementado (SB-005)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID (mismo ID que Person asociada) |
| `teamId` | String? | ❌ | Compatibilidad transitoria; no es fuente de verdad de pertenencia |
| `position` | PlayerPosition? | ❌ | Posición en la cancha (PG, SG, SF, PF, C) |
| `number` | int? | ❌ | Número de camiseta |
| `status` | PlayerStatus | ✅ | Estado: activo, inactivo, suspendido, lesionado |

**Composición:** Player contiene una `Person` (acceso directo a `player.person.fullName`)

**Enums asociados:**

**PlayerPosition:**
| Valor | Nombre | Descripción |
|-------|--------|-------------|
| `pg` | Base (Point Guard) | Director de juego |
| `sg` | Escolta (Shooting Guard) | Anotador externo |
| `sf` | Alero (Small Forward) | Versátil, media distancia |
| `pf` | Ala-pívot (Power Forward) | Juego interior |
| `c` | Pívot (Center) | Centro, cerca del aro |

**PlayerStatus:**
| Valor | Descripción |
|-------|-------------|
| `activo` | Jugador habilitado para jugar |
| `inactivo` | Jugador dado de baja (lógica) |
| `suspendido` | Jugador suspendido por sanción |
| `lesionado` | Jugador lesionado temporalmente |

**DominantHand:**
| Valor | Descripción |
|-------|-------------|
| `derecha` | Diestro |
| `izquierda` | Zurdo |
| `ambidiestro` | Ambidiestro |

**Reglas de negocio:**
- `JUG-001`: fullName (a través de Person) es obligatorio
- `JUG-002`: Un jugador pertenece a un solo equipo por temporada
- `JUG-004`: El número de camiseta debe ser único dentro del equipo
- `JUG-005`: La posición debe ser uno de los 5 valores FIBA

**Implementación:**
- `PlayerRepository` con `PlayerMemoryDataSource` + `PlayerRepositoryImpl`
- `PlayerListNotifier` (AsyncNotifier) con CRUD completo
- Baja lógica: `delete()` establece `status = PlayerStatus.inactivo`

## 5.6 Roster — ✅ Implementado (SB-014)

Plantilla de un equipo para una temporada específica. Resuelve la membresía temporal del `teamId` directo en Player.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `teamId` | String | ✅ | Equipo |
| `seasonId` | String | ✅ | Temporada |
| `players` | List<RosterMembership> | ✅ | Jugadores en la plantilla |

**Reglas:**
- No puede existir más de un Roster activo para el mismo equipo y temporada
- Un Roster cerrado o archivado no acepta modificaciones
- `teamId` en Player pasa a ser un vínculo directo de conveniencia; la fuente de verdad para pertenencia temporal es RosterMembership

**Fase:** Alpha

## 5.7 RosterMembership — ✅ Implementado (SB-014)

Pertenencia temporal de un jugador a un equipo durante una temporada.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `rosterId` | String | ✅ | Roster |
| `playerId` | String | ✅ | Jugador |
| `number` | int? | ❌ | Número de camiseta en esa temporada |
| `position` | PlayerPosition? | ❌ | Posición en esa temporada |
| `startDate` | DateTime | ✅ | Inicio de la pertenencia |
| `endDate` | DateTime? | ❌ | Fin (null = activo) |

**Reglas implementadas:**
- Un jugador no puede repetirse dentro del mismo Roster
- El dorsal es único dentro del Roster
- La fecha de baja no puede ser anterior a la fecha de alta
- La baja es lógica y conserva el historial
- Una temporada completada o archivada no acepta nuevas altas

**Fase:** Alpha

---

# 6. Entidades de Competición y Organización

## 6.1 Country — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | Código ISO 3166-1 alfa-2 (ej: "AR", "UY") |
| `name` | String | ✅ | Nombre completo (ej: "Argentina") |

**Fase:** Beta

## 6.2 Region — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `countryId` | String | ✅ | País |
| `name` | String | ✅ | Nombre (ej: "Patagonia", "Norte") |

**Fase:** Backlog

## 6.3 Province — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `countryId` | String | ✅ | País al que pertenece (FK → Country.id) |
| `regionId` | String? | ❌ | Región |
| `name` | String | ✅ | Nombre (ej: "Buenos Aires") |

**Fase:** Beta

## 6.4 Association — 📝 Pendiente

Agrupación intermedia entre clubes y federación (ej: "Asociación Marplatense de Básquet").

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `federationId` | String | ✅ | Federación |
| `name` | String | ✅ | Nombre |

**Fase:** Backlog

## 6.5 Federation — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | Nombre (ej: "CABB", "Febamba") |
| `countryId` | String | ✅ | País |
| `provinceId` | String? | ❌ | Provincia (si es provincial) |
| `type` | FederationType | ✅ | Nacional, Provincial, Regional |

**Fase:** Beta

## 6.6 Competition — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `federationId` | String | ✅ | Federación organizadora |
| `name` | String | ✅ | Nombre (ej: "Torneo de Primera División") |
| `type` | CompetitionType | ✅ | Liga, Copa, Liga+Playoffs, Hexagonal, Cuadrangular |
| `categories` | List<String> | ✅ | IDs de categorías participantes |

**Fase:** Alpha

## 6.7 Season — ✅ Implementado (SB-014)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | "2026", "2025-2026" |
| `startDate` | DateTime | ✅ | Inicio de la temporada |
| `endDate` | DateTime | ✅ | Fin de la temporada |
| `status` | SeasonStatus | ✅ | Planificada, En Curso, Finalizada, Cancelada |
| `competitionId` | String? | ❌ | Competencia (futura asociación; actualmente la temporada es autónoma) |

**Fase:** Alpha

**Reglas:**
- La fecha de fin no puede ser anterior a la fecha de inicio
- Una temporada finalizada o archivada no acepta modificaciones en sus planteles
- El nombre debe ser único dentro del contexto (club)

**Implementación:**
- `SeasonRepository` con `SeasonMemoryDataSource` + `SeasonRepositoryImpl`
- CRUD completo (crear, editar, eliminar con baja lógica)
- Mock: 2 temporadas activas asociadas a clubes

## 6.8 Match — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `localTeamId` | String | ✅ | Equipo local (FK → Team.id) |
| `visitorTeamId` | String | ✅ | Equipo visitante (FK → Team.id) |
| `competitionId` | String | ✅ | Competencia |
| `seasonId` | String | ✅ | Temporada |
| `date` | DateTime | ✅ | Fecha y hora del partido |
| `venueId` | String? | ❌ | Sede (FK → Venue.id) |
| `status` | MatchStatus | ✅ | Programado, En Vivo, Finalizado, Suspendido, Cancelado |
| `events` | List<GameEvent> | ❌ | Eventos del partido |
| `score` | MatchScore? | ❌ | Marcador final |

**Fase:** Alpha

## 6.9 GameEvent (antes MatchEvent) — 📝 Pendiente

Evento atómico dentro de un partido. Nombre canónico: GameEvent. MatchEvent es alias compatible.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido (FK → Match.id) |
| `type` | EventType | ✅ | point, foul, substitution, timeout, periodStart, periodEnd |
| `playerId` | String | ✅ | Jugador involucrado |
| `teamId` | String | ✅ | Equipo del jugador |
| `period` | int | ✅ | Número de período |
| `timestamp` | Duration | ✅ | Tiempo transcurrido del partido |
| `metadata` | Map? | ❌ | Datos adicionales (valor del punto, tipo de falta, etc.) |

**Fase:** Alpha

## 6.10 Convocation (antes CallUp) — ✅ Implementado (SB-017)

Convocatoria de jugadores para un partido. Nombre canónico: Convocation. CallUp es alias compatible.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido (FK → Match.id) |
| `teamId` | String | ✅ | Equipo convocante |
| `rosterId` | String | ✅ | Plantel fuente |
| `status` | ConvocationStatus | ✅ | draft, confirmed o locked |
| `players` | List<ConvocationPlayer> | ✅ | Snapshot de jugadores |
| `createdAt` / `updatedAt` | DateTime | ✅ | Auditoría |
| `confirmedAt` / `lockedAt` | DateTime? | ❌ | Auditoría de transiciones |

**Fase:** Alpha

## 6.11 ConvocationPlayer — ✅ Implementado (SB-017)

Snapshot operativo de una membresía incluida en una convocatoria.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `membershipId` | String | ✅ | Membresía fuente |
| `playerId` | String | ✅ | Jugador |
| `shirtNumber` | int? | ❌ | Dorsal capturado desde la membresía |
| `selected` | bool | ✅ | Inclusión operativa |
| `isCaptain` | bool | ✅ | Capitán único |

**Fase:** Alpha

## 6.12 GoodFaithList (Lista de Buena Fe) — 📝 Pendiente

Lista de jugadores habilitados presentada por el club antes de la temporada. Base para elegibilidad.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `teamId` | String | ✅ | Equipo |
| `seasonId` | String | ✅ | Temporada |
| `submissionDate` | DateTime | ✅ | Fecha de presentación |
| `members` | List<String> | ✅ | IDs de RosterMembership o Player incluidos |

**Fase:** Alpha

## 6.13 Ruleset — 📝 Pendiente

Conjunto de reglas configurables para una competencia. Separa la configuración (Ruleset) del documento normativo (Regulation).

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | Nombre (ej: "Reglas FIBA U21") |
| `competitionId` | String | ✅ | Competencia a la que aplica |
| `rules` | Map<String, dynamic> | ✅ | Reglas (tiempos, faltas, puntuación, etc.) |
| `validFrom` | DateTime | ✅ | Vigencia |

**Fase:** Beta

## 6.14 Regulation — 📝 Pendiente

Documento normativo (reglamento federativo). Se distingue de Ruleset en que Regulation es el marco legal y Ruleset la configuración técnica.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | Nombre del reglamento |
| `parentId` | String? | ❌ | Reglamento padre (jerarquía FIBA → Nacional → Provincial) |
| `issuedBy` | String | ✅ | Federación emisora |
| `validFrom` | DateTime | ✅ | Fecha de vigencia |

**Fase:** Beta

## 6.15 EligibilityRecord — 📝 Pendiente

Registro de elegibilidad de un jugador para una competencia/temporada específica.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `playerId` | String | ✅ | Jugador |
| `competitionId` | String | ✅ | Competencia |
| `seasonId` | String | ✅ | Temporada |
| `isEligible` | bool | ✅ | Elegible/no elegible |
| `verifiedBy` | String? | ❌ | Usuario que verificó |
| `verifiedAt` | DateTime? | ❌ | Fecha de verificación |

**Fase:** Beta

## 6.16 PlayerStatistic — 📝 Pendiente

Estadística de un jugador en un partido.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido |
| `playerId` | String | ✅ | Jugador |
| `points` | int | ✅ | Puntos anotados |
| `fouls` | int | ✅ | Faltas cometidas |
| `minutesPlayed` | Duration | ✅ | Minutos jugados |

**Fase:** Beta

## 6.17 TeamStatistic — 📝 Pendiente

Estadística de un equipo en un partido.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido |
| `teamId` | String | ✅ | Equipo |
| `totalPoints` | int | ✅ | Puntos totales |
| `fouls` | int | ✅ | Faltas de equipo |

**Fase:** Beta

---

# 7. Entidades de Infraestructura

## 7.1 Venue — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | Nombre (ej: "Estadio Obras Sanitarias") |
| `address` | String? | ❌ | Dirección |
| `city` | String? | ❌ | Ciudad |
| `capacity` | int? | ❌ | Capacidad de espectadores |
| `clubId` | String? | ❌ | Club propietario (opcional) |

**Fase:** Alpha

## 7.2 StaffMember (antes Coach) — 📝 Pendiente

Miembro del staff técnico de un equipo. Nombre canónico: StaffMember. Coach es alias para rol head coach.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `personId` | String | ✅ | Datos personales (FK → Person.id) |
| `teamId` | String | ✅ | Equipo (FK → Team.id) |
| `role` | StaffRole | ✅ | HeadCoach, Assistant, Trainer, Physio, TeamManager |

**Fase:** Alpha

## 7.3 Referee — 📝 Pendiente

Árbitro asignado a un partido o competencia.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `personId` | String | ✅ | Datos personales (FK → Person.id) |
| `federationId` | String | ✅ | Federación a la que pertenece |
| `licenseNumber` | String | ✅ | Número de licencia arbitral |

**Fase:** Alpha

## 7.4 TableOfficial (Planillero / Mesa de Control) — 📝 Pendiente

Oficial de mesa que registra eventos del partido.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `personId` | String | ✅ | Datos personales |
| `matchId` | String | ✅ | Partido asignado |
| `role` | String | ✅ | Planillero, Cronometrista, Anotador |

**Fase:** Alpha

## 7.5 SportsLicense — 📝 Pendiente

Licencia federativa de un jugador o staff. Entidad separada (antes era campo de Person).

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `personId` | String | ✅ | Titular |
| `federationId` | String | ✅ | Federación emisora |
| `licenseNumber` | String | ✅ | Número de licencia |
| `validFrom` | DateTime | ✅ | Inicio de vigencia |
| `validTo` | DateTime? | ❌ | Fin de vigencia |

**Fase:** Beta

## 7.6 StreamingSession — 📝 Pendiente

Sesión de streaming en vivo asociada a un partido.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido |
| `streamUrl` | String | ✅ | URL del stream (HLS/WebRTC) |
| `status` | StreamStatus | ✅ | Live, Ended, Error |
| `startedAt` | DateTime | ✅ | Inicio de la sesión |
| `endedAt` | DateTime? | ❌ | Fin de la sesión |

**Fase:** Beta

## 7.7 OverlayConfiguration — 📝 Pendiente

Configuración de overlay gráfico para streaming de un partido.

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido |
| `scoreVisible` | bool | ✅ | Mostrar marcador |
| `clockVisible` | bool | ✅ | Mostrar reloj |
| `sponsorLogoUrl` | String? | ❌ | Logo de sponsor en overlay |

**Fase:** Beta

---

# 8. Entidades Transversales

## 8.1 Notification — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `userId` | String | ✅ | Destinatario |
| `type` | NotificationType | ✅ | Convocatoria, Resultado, Sanción, Recordatorio |
| `title` | String | ✅ | Título de la notificación |
| `body` | String | ✅ | Cuerpo del mensaje |
| `data` | Map? | ❌ | Datos para deep link |
| `read` | bool | ✅ | Leída/no leída |
| `createdAt` | DateTime | ✅ | Fecha de envío |

## 8.2 Sanction — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `type` | SanctionType | ✅ | Suspensión, Multa, Pérdida de Puntos, Descenso, Inhabilitación |
| `targetType` | String | ✅ | player, coach, team, club |
| `targetId` | String | ✅ | ID del sancionado |
| `reason` | String | ✅ | Motivo de la sanción |
| `regulationArticle` | String | ✅ | Artículo del reglamento que la respalda |
| `startDate` | DateTime | ✅ | Inicio de la sanción |
| `endDate` | DateTime? | ❌ | Fin de la sanción (null = permanente) |
| `issuedBy` | String | ✅ | Usuario que emitió la sanción |

## 8.3 Lineup — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `matchId` | String | ✅ | Partido |
| `teamId` | String | ✅ | Equipo |
| `startingFive` | List<String> | ✅ | IDs de los 5 jugadores titulares |
| `substitutes` | List<String> | ❌ | IDs de jugadores suplentes |
| `captainId` | String | ✅ | ID del capitán del equipo |

## 8.4 Sponsor — 📝 Pendiente

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | String | ✅ | UUID |
| `name` | String | ✅ | Nombre del sponsor |
| `logoUrl` | String? | ❌ | Logo |
| `clubId` | String? | ❌ | Club asociado |
| `competitionId` | String? | ❌ | Competencia asociada |

**Fase:** Beta

---

# 9. Relaciones y Reglas de Integridad

## 9.1 Mapa de Relaciones

| Entidad A | Relación | Entidad B | Tipo | Implementada |
|-----------|----------|-----------|------|--------------|
| Club | 1:N | Category | Club tiene categorías | ✅ |
| Category | 1:N | Team | Categoría tiene equipos | ✅ |
| Team | 1:N | Player | Equipo tiene jugadores | ⚡ (con Person) |
| Player | 1:1 | Person | Composición | ✅ |
| Team | N:M | Match | Equipo participa en partidos | 📝 |
| Match | 1:N | GameEvent | Partido tiene eventos | 📝 |
| Player | 1:N | GameEvent | Jugador genera eventos | 📝 |
| Team | 1:N | Convocation | Equipo convoca jugadores | 📝 |
| Match | 1:N | Convocation | Partido tiene convocatorias | 📝 |
| Team | 1:N | StaffMember | Equipo tiene staff | 📝 |
| Team | 1:N | Roster | Equipo tiene plantilla por temporada | 📝 |
| Roster | 1:N | RosterMembership | Plantilla tiene miembros | 📝 |
| Team | 1:N | GoodFaithList | Lista de Buena Fe por temporada | 📝 |
| Country | 1:N | Province | País tiene provincias/estados | 📝 |
| Country | 1:N | Region | País tiene regiones | 📝 |
| Federation | 1:N | Association | Federación agrupa asociaciones | 📝 |
| Federation | 1:N | Competition | Federación organiza competencias | 📝 |
| Competition | 1:N | Season | Competencia tiene temporadas | 📝 |
| Competition | 1:N | Ruleset | Competencia tiene reglas configurables | 📝 |
| User | N:M | Organization | Usuario administra organizaciones | 📝 |
| User | M:N | Team | Usuario sigue equipos (fan) | 📝 |

## 9.2 Reglas de Integridad Referencial

| Relación | Tipo | Regla de borrado | Implementada |
|----------|------|------------------|--------------|
| Club → Category | 1:N | Restrict (no eliminar club con categorías activas) | ✅ |
| Category → Team | 1:N | Restrict (no eliminar categoría con equipos activos) | ✅ |
| Team → Player | 1:N | SetNull (jugadores quedan sin equipo al eliminar) | ⚡ |
| Player → Person | 1:1 | Cascade (eliminar Person al eliminar Player) | ✅ |
| Team → Match | N:M | Cascade | 📝 |
| Match → GameEvent | 1:N | Cascade | 📝 |
| Player → GameEvent | 1:N | Restrict | 📝 |
| Competition → Season | 1:N | Cascade | 📝 |
| Season → Match | 1:N | Cascade | 📝 |
| Competition → Ruleset | 1:N | Cascade | 📝 |
| Federation → Competition | 1:N | Restrict | 📝 |
| Roster → RosterMembership | 1:N | Cascade | 📝 |
| Team → GoodFaithList | 1:N | Cascade | 📝 |
| Convocation → ConvocationMember | 1:N | Cascade | 📝 |

---

# 10. Jerarquía de Navegación

La navegación de la aplicación refleja exactamente la jerarquía del dominio:

```
App Shell
│
├── /inicio
│
├── /clubes                               → ClubListNotifier
│   ├── /clubes/nuevo                     → ClubFormPage
│   └── /clubes/:id                       → ClubDetailPage
│       ├── /edit                         → ClubFormPage
│       ├── /categorias/nuevo             → CategoryFormPage
│       └── /categorias/:categoryId       → CategoryDetailPage
│           ├── /edit                     → CategoryFormPage
│           ├── /equipos/nuevo            → TeamFormPage
│           └── /equipos/:teamId          → TeamDetailPage
│               ├── /edit                 → TeamFormPage
│               └── /jugadores/:playerId  → PlayerDetailPage (nuevo en SB-005)
│
├── /equipos                              → TeamListNotifier (plano, cross-club)
│
├── /jugadores                            → PlayerListNotifier
│   ├── /nuevo                            → PlayerFormPage
│   ├── /:id                              → PlayerDetailPage
│   └── /:id/editar                       → PlayerFormPage
│
├── /partidos                             → MatchListNotifier (futuro)
│
├── /en-vivo                              → LiveMatchesProvider (futuro)
│
└── /perfil
```

**Nota:** El branch `/jugadores` está fuera del shell principal (es una ruta independiente), pero también se accede a jugadores desde el contexto de un equipo (`/clubes/:id/categorias/:categoryId/equipos/:teamId/jugadores/:playerId`).

---

# 11. Estados y Máquinas de Estado

## 11.1 Match Status

```
          ┌──────────────┐
          │  Programado   │
          └──────┬───────┘
                 │
          ┌──────▼───────┐
          │   En Vivo     │◄────┐
          └──────┬───────┘     │
                 │              │
          ┌──────▼───────┐     │
          │  Suspendido   │────┘
          └──────┬───────┘
                 │
          ┌──────▼───────┐
          │  Finalizado   │
          └──────┬───────┘
                 │
          ┌──────▼───────┐
          │  Cancelado    │
          └──────────────┘
```

## 11.2 ConvocationMember Status

```
Pendiente
    │
    ├── Confirmado ──┬── Presente
    │                 └── Ausente con aviso
    │
    ├── Rechazado (con motivo)
    │
    └── Sin respuesta ──┬── Presente
                        └── Ausente sin aviso (no show)
```

## 11.3 Player Status

```
Activo ←──┬── Inactivo (baja lógica)
           ├── Suspendido (sanción temporal)
           └── Lesionado (temporal)
```

## 11.4 Season Status

```
Planificada → En Curso → Finalizada
                              │
                         Cancelada
```

---

# 12. Arquitectura de Datos

## 12.1 Capas

```
┌──────────────────────────────────────────────┐
│                PRESENTATION                    │
│  Widgets, Pages, Providers (Riverpod)         │
├──────────────────────────────────────────────┤
│                  DOMAIN                        │
│  Entities, Repository interfaces, UseCases    │
│  (Dart puro, sin Flutter)                     │
├──────────────────────────────────────────────┤
│                   DATA                         │
│  Repository implementations, DataSources,     │
│  Models (DTOs), Mocks                         │
└──────────────────────────────────────────────┘
```

## 12.2 Patrón de Datos por Entidad

Cada entidad implementada sigue este patrón:

```
Entidad (domain/entities/entidad.dart)
   │
   ▼
EntidadRepository (domain/repositories/entidad_repository.dart)
   │
   ▼
EntidadRepositoryImpl (data/repositories/entidad_repository_impl.dart)
   │
   ├── EntidadMemoryDataSource (data/datasources/)
   ├── MockEntidads (data/mock/)
   ├── EntidadModel (data/models/) — DTO opcional
```

**Proveedor de lista base (AsyncNotifier):**
```
entidadRepositoryProvider (Provider<EntidadRepository>)
   │
   ▼
EntidadListNotifier (AsyncNotifier<List<Entidad>>)
   ├── build() → repo.getAll()
   ├── createEntidad(item) → repo.create() + invalidateSelf()
   ├── updateEntidad(item) → repo.update() + invalidateSelf()
   └── deleteEntidad(id) → repo.delete() + invalidateSelf()
   │
   ▼
entidadListProvider (AsyncNotifierProvider)
```

## 12.3 Estado Actual de Implementación

| Entidad | Domain | Data | Presentation | CRUD | Mock |
|---------|--------|------|-------------|------|------|
| Club | ✅ Domain | ✅ Data | ✅ Pages | ✅ | 5 clubs |
| Category | ✅ Domain | ✅ Data | ✅ Pages | ✅ | 7 categorías |
| Team | ✅ Domain | ✅ Data | ✅ Pages | ✅ | Por categoría |
| Person | ✅ Domain | ✅ Data | ❌ Pages directas | ✅ | 8 personas |
| Player | ✅ Domain | ✅ Data | ✅ Pages | ✅ | 8 jugadores |
| User | ⚡ Parcial | 📝 | ⚡ Login page | 📝 | 1 user mock |
| Auth | ⚡ Parcial | 📝 | ⚡ Login page | 📝 | Mock token |
| Match | 📝 | 📝 | 📝 | 📝 | 📝 |
| GameEvent | 📝 | 📝 | 📝 | 📝 | 📝 |
| Convocation | 📝 | 📝 | 📝 | 📝 | 📝 |
| ConvocationMember | 📝 | 📝 | 📝 | 📝 | 📝 |
| Roster | ✅ Domain | ✅ Data | ✅ Pages | ✅ | 5 planteles |
| RosterMembership | ✅ Domain | ✅ Data | ✅ Pages | ✅ | 9 membresías |
| GoodFaithList | 📝 | 📝 | 📝 | 📝 | 📝 |
| Lineup | 📝 | 📝 | 📝 | 📝 | 📝 |
| Competition | 📝 | 📝 | 📝 | 📝 | 📝 |
| Season | ✅ Domain | ✅ Data | ✅ Presentation | ✅ | 2 temporadas |
| Ruleset | 📝 | 📝 | 📝 | 📝 | 📝 |
| Federation | 📝 | 📝 | 📝 | 📝 | 📝 |
| Association | 📝 | 📝 | 📝 | 📝 | 📝 |
| Country | 📝 | 📝 | 📝 | 📝 | 📝 |
| Region | 📝 | 📝 | 📝 | 📝 | 📝 |
| Province | 📝 | 📝 | 📝 | 📝 | 📝 |
| Venue | 📝 | 📝 | 📝 | 📝 | 📝 |
| StaffMember | 📝 | 📝 | 📝 | 📝 | 📝 |
| Referee | 📝 | 📝 | 📝 | 📝 | 📝 |
| TableOfficial | 📝 | 📝 | 📝 | 📝 | 📝 |
| StreamingSession | 📝 | 📝 | 📝 | 📝 | 📝 |
| OverlayConfiguration | 📝 | 📝 | 📝 | 📝 | 📝 |
| SportsLicense | 📝 | 📝 | 📝 | 📝 | 📝 |
| Notification | 📝 | 📝 | 📝 | 📝 | 📝 |
| Sanction | 📝 | 📝 | 📝 | 📝 | 📝 |
| Sponsor | 📝 | 📝 | 📝 | 📝 | 📝 |
| AuditLog | 📝 | 📝 | 📝 | 📝 | 📝 |
| Permission | 📝 | 📝 | 📝 | 📝 | 📝 |
| PlayerStatistic | 📝 | 📝 | 📝 | 📝 | 📝 |
| TeamStatistic | 📝 | 📝 | 📝 | 📝 | 📝 |
| EligibilityRecord | 📝 | 📝 | 📝 | 📝 | 📝 |
| Regulation | 📝 | 📝 | 📝 | 📝 | 📝 |

---

# 13. Estrategia de Implementación

## 13.1 Orden de Implementación por Sprint

```
SB-001 (Foundation):        Estructura, dependencias, routing, l10n
SB-002 (Design System):     Tokens, componentes SB
SB-003 (Infrastructure):    Dio, providers, errores → Club (primer CRUD)
SB-004 (Configuration):    Flavors, entornos
SB-004.5 (Domain Refactor): Category como entidad, nueva jerarquía
SB-005 (Players CRUD):     Player form, detail, CRUD completo, Person
SB-014 (Seasons & Rosters): Season, Roster, RosterMembership, RosterRules domain service
SB-006 (App Shell):        Bottom navigation, 6 branches
SB-007 (Local DB):         Drift, SQLite, repositorios offline-first
SB-008 (Auth):             Login/logout, protección de rutas
SB-009 (Dashboard):        Pantalla de inicio personalizada
SB-010 (Clubs):            CRUD completo con búsqueda, logo upload
SB-011 (Teams):            CRUD completo con roster, estadísticas
SB-012 (Players):          Perfil completo, historial, estadísticas de carrera
SB-013 (Matches):          CRUD, calendario, planilla electrónica
SB-014 (Live Center):      Partidos en vivo, WebSocket
SB-015 (Streaming):        HLS, WebRTC, overlay de estadísticas
SB-016 (Competitions):     Competition, Season, Ruleset, Regulation
SB-017 (Convocations):     Convocation, ConvocationMember, GoodFaithList
SB-018 (Game Engine):      GameEvent, Lineup, PlayerStatistic, TeamStatistic
SB-019 (Federations):      Federation, Association, Country, Region, Province
SB-020 (Infrastructure):   Venue, Referee, TableOfficial
SB-021 (Streaming Ops):    StreamingSession, OverlayConfiguration
SB-022 (Cross-Cutting):    Notification, Sanction, Sponsor, Permission
SB-023 (Audit):            AuditLog, EligibilityRecord, SportsLicense
```

## 13.2 Principios de Implementación

1. **Domain first:** Siempre implementar la entidad y el repositorio abstracto antes que cualquier UI
2. **Mock primero:** Los datos mock permiten desarrollo sin backend
3. **AsyncNotifier:** Toda lista con CRUD usa AsyncNotifier con invalidateSelf()
4. **Una pantalla, un propósito:** Cada página resuelve exactamente una tarea
5. **Feature First:** El código se organiza por funcionalidad, no por tipo técnico
6. **Sin deuda consciente:** Las decisiones temporales se registran en DECISION_LOG.md y tienen plan de resolución

---

# 14. Glosario de Términos Técnicos

| Término | Definición |
|---------|------------|
| **Entity** | Objeto de negocio con identidad única (id). Inmutable. |
| **Repository** | Abstracción de acceso a datos. Define el contrato en Domain. |
| **DataSource** | Implementación concreta de almacenamiento (memoria, API, DB local). |
| **Provider** | Unidad reactiva de Riverpod que expone datos o repositorios. |
| **AsyncNotifier** | Provider tipo AsyncNotifier que maneja estados loading/error/data. |
| **Barrel File** | Archivo que reexporta múltiples módulos de un directorio. |
| **FK (Foreign Key)** | Referencia al ID de otra entidad para establecer relaciones. |
| **UUID** | Identificador único universal. Temporalmente usamos timestamp-based IDs. |
| **DTO (Data Transfer Object)** | Objeto para serialización/deserialización (JSON). |
| **UseCase** | Caso de uso: orquesta una operación de negocio (opcional, se usa cuando la lógica excede a un simple CRUD). |

---

# 15. Diagramas

## 15.1 Diagrama de Clases (Implementado)

```
┌─────────────┐         ┌────────────────┐
│    Club     │────────>│   Category     │
├─────────────┤ 1     N ├────────────────┤
│ - id: String│         │ - id: String   │
│ - name      │         │ - clubId: String│
│ - shortName │         │ - name: String  │
│ - city      │         │ - gender       │
│ - country   │         │ - ageMin/Max   │
│ - logoUrl   │         │ - displayOrder │
└─────────────┘         │ - isActive     │
                        └───────┬────────┘
                                │ 1:N
                        ┌───────▼────────┐
                        │     Team       │
                        ├────────────────┤
                        │ - id: String   │
                        │ - name: String │
                        │ - clubId       │
                        │ - categoryId   │
                        │ - shortName    │
                        │ - branch       │
                        │ - logoUrl      │
                        └───────┬────────┘
                                │ 1:N
                        ┌───────▼────────┐
                        │    Player      │
                        ├────────────────┤
                        │ - id: String   │
                        │ - teamId       │
                        │ - position     │
                        │ - number       │
                        │ - status       │
                        └───────┬────────┘
                                │ 1:1 (composición)
                        ┌───────▼────────┐
                        │    Person      │
                        ├────────────────┤
                        │ - id: String   │
                        │ - fullName     │
                        │ - birthDate    │
                        │ - height       │
                        │ - weight       │
                        │ - dominantHand │
                        │ - sportsLicense│
                        │ - medicalClear │
                        │ - email        │
                        │ - photoUrl     │
                        └────────────────┘
```

## 15.2 Diagrama de Flujo de Datos (Partido)

```
Pre-partido:
  Staff → Match → Convocation → Notificación → Jugadores confirman
  Coach → Lineup (5 titulares + suplentes)
  Árbitro → Verifica elegibilidad (LBF + edades)
  Planillero → Abre planilla → Match.status = En Vivo

Durante:
  Planillero → GameEvent (punto, falta, cambio, timeout)
  Sistema → Proyecta estado: marcador, faltas, período
  Streaming → Video + overlay de estadísticas

Post-partido:
  Planillero → Cierra planilla → Match.status = Finalizado
  Sistema → Calcula estadísticas finales
  Sistema → Actualiza historiales de jugadores
  Sistema → Actualiza tabla de posiciones
  Sistema → Notifica resultados a seguidores
```

---

*Este documento es un documento vivo. Se actualiza al final de cada sprint con nuevas entidades, relaciones y cambios en el modelo de dominio.*

*Stream Básquet — 2026*
# Extensión SB-018 — Mesa de Control

`Match 1 — 1 ControlTableSession`

La sesión contiene dos `ControlTableTeam`, cada uno derivado de una
`Convocation locked`, y una colección ordenada de `MatchEvent`. Los
`ControlTablePlayer` son snapshots de identidad visible, dorsal y capitán.
RosterMembership no se consulta después de crear la sesión. GameClock se
calcula mediante una fuente de tiempo inyectable. Una sesión `finished` no
admite mutaciones.
## Live Match Events (SB-019)

`LiveMatchFeed` agrega un `PublicMatchSnapshot` y una secuencia inmutable de
`PublicMatchEvent`. Cada evento conserva `sourceEventId` y `sourceSequence` del
`MatchEvent` autoritativo, además de una `publicSequence` compacta.

`PublicTeamState` contiene nombres, jugadores y dorsales copiados desde el
snapshot de Mesa de Control. No existe relación de lectura con roster vivo.
El modelo público no referencia controllers ni operaciones mutables.
# Remote Sync (SB-020)

`RemoteSyncSession` mantiene estado de conexión, secuencias y pendientes.
`SyncEnvelope` transporta un `PublicMatchEvent` o `PublicMatchSnapshot`
serializado con schema `v1`. `PendingSyncOperation` preserva reintentos en
outbox; `RemoteSyncCursor` registra la última secuencia aceptada y
`SyncConflict` describe divergencias sin modificar el feed local.

Remote Sync depende de `LiveMatchRepository`, no de `ControlTableSession`,
`Roster` ni `RosterMembership`.
# Extensión SB-023

`Organization` es la raíz del tenant. `OrganizationSettings` es única por organización y `OrganizationMembership` relaciona usuario, tenant y roles. Club, Category, Team, Person, Player, Season, Roster, RosterMembership, Match, Convocation, ControlTableSession y AuditEntry pertenecen explícitamente a una organización. Las relaciones institucionales deben compartir `organizationId`.
