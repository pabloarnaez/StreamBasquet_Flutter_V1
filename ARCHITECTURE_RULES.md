# ARCHITECTURE_RULES.md

## Stack

- Flutter
- Dart
- Riverpod
- GoRouter
- Material 3
- Clean Architecture
- Feature First
- Repository Pattern
- DataSource Pattern
- orientación offline-first

## Capas

Cada feature debe separar, cuando corresponda:

- `domain/`
- `data/`
- `presentation/`

## Reglas

- Presentation no accede directamente a DataSources.
- La UI no contiene reglas de negocio.
- Los repositories definen contratos en domain.
- Las implementaciones de repositories viven en data.
- Los providers orquestan estado, no reemplazan el dominio.
- Los servicios de dominio encapsulan reglas entre múltiples entidades.
- Los mocks deben mantener integridad referencial.

## Bounded Contexts conceptuales

### Organization
- Club
- Category
- Team

### People
- Person
- Player
- Coach

### Competition
- Season
- Competition
- Match
- Roster
- Convocation

### Game
- GameEvent
- Scoreboard
- Statistics

### Streaming
- Broadcast
- Overlay
- Production

### Administration
- User
- Role
- Permission

## Decisiones vigentes

- `Person` es la entidad base reutilizable.
- `Player` compone a `Person`.
- `RosterMembership` representa pertenencia temporal.
- `Player.teamId` es legacy.
- Las bajas relevantes deben ser lógicas.
- La persistencia definitiva se posterga hasta estabilizar dominio.
