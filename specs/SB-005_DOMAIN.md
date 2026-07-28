# SB-005: Domain

## Objetivo

Definir las entidades de dominio y la lógica de negocio central de la plataforma.

## Entidades

### Usuario (`lib/features/authentication/domain/entities/user.dart`)

```dart
class User {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
}
```

### Rol (`lib/features/authentication/domain/entities/role.dart`)

| Rol | Permisos |
|-----|----------|
| `superAdmin` | Acceso total |
| `admin` | Gestión de liga/torneo |
| `coach` | Gestión de equipo, alineaciones |
| `captain` | Estadísticas del equipo |
| `player` | Perfil propio, estadísticas |
| `scout` | Visualización de jugadores |
| `fan` | Visualización de partidos en vivo |

### Club (`lib/features/clubs/domain/entities/club.dart`)

```dart
class Club {
  final String id;
  final String name;
  final String? logoUrl;
  final String? description;
  final List<Team> teams;
  final List<User> members;
}
```

### Equipo (`lib/features/clubs/domain/entities/team.dart`)

```dart
class Team {
  final String id;
  final String name;
  final String? logoUrl;
  final String clubId;
  final List<Player> players;
  final User? coach;
}
```

### Partido (`lib/features/matches/domain/entities/match.dart`)

```dart
class Match {
  final String id;
  final Team localTeam;
  final Team visitorTeam;
  final DateTime date;
  final String? venueId;
  final MatchStatus status;
  final MatchScore? score;
  final List<MatchEvent> events;
  final List<Lineup> lineups;
  final List<PlayerStatistic> statistics;
}
```

### Evento de partido (`lib/features/matches/domain/entities/event.dart`)

| Tipo | Descripción |
|------|-------------|
| `point` | Punto anotado (1, 2, 3 puntos) |
| `foul` | Falta cometida |
| `substitution` | Cambio de jugador |
| `timeout` | Tiempo muerto |
| `periodStart` | Inicio de período |
| `periodEnd` | Fin de período |

### Estadística de jugador (`lib/features/matches/domain/entities/statistic.dart`)

```dart
class PlayerStatistic {
  final String playerId;
  final int points;
  final int assists;
  final int rebounds;
  final int steals;
  final int blocks;
  final int fouls;
  final int turnovers;
  final int minutesPlayed;
  final double fieldGoalPercentage;
  final double threePointPercentage;
  final double freeThrowPercentage;
}
```

### Otras entidades

- **Coach** — Entrenador asociado a un equipo
- **Referee** — Árbitro de partido
- **Lineup** — Alineación inicial y suplentes
- **Venue** — Cancha o estadio
- **Tournament** — Torneo o liga
- **Season** — Temporada dentro de un torneo
- **Competition** — Competición (liga, copa, amistoso)
- **Notification** — Notificación push
- **Subscription** — Suscripción del usuario

## Reglas de negocio

1. Un club puede tener múltiples equipos
2. Un jugador pertenece a un solo equipo por temporada
3. Un partido tiene dos equipos (local y visitante)
4. Los eventos de partido son inmutables una vez creados
5. Las estadísticas se calculan a partir de los eventos
6. Solo admin/coach puede modificar alineaciones
7. Los torneos tienen un sistema de puntos (2 por victoria, 1 por derrota)

## Criterios de aceptación

- [x] Entidades de dominio definidas
- [ ] Repositorios con métodos CRUD
- [ ] Casos de uso implementados para cada operación crítica
- [ ] Validaciones de negocio en las entidades
