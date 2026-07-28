# SB-007: Local Database

## Objetivo

Implementar una base de datos local que permita el funcionamiento offline y la sincronización con el servidor.

## Estado

📝 **Pendiente de implementación**

## Tecnología propuesta

**Drift** (anteriormente Moor) — ORM reactivo para Flutter con soporte para SQLite.

Alternativas consideradas: Hive, Isar, SQLite directo.

## Justificación

| Criterio | Drift | Hive | Isar |
|----------|-------|------|------|
| SQL relacional | ✅ | ❌ | ❌ |
| Tipado seguro | ✅ | ❌ | ✅ |
| Streams reactivos | ✅ | ✅ | ✅ |
| Migraciones | ✅ | ❌ | ✅ |
| Relaciones | ✅ | ❌ | ✅ |
| Madurez | Alta | Alta | Media |

## Esquema planeado

```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  avatar_url TEXT
);

CREATE TABLE clubs (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  logo_url TEXT,
  description TEXT
);

CREATE TABLE teams (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  club_id TEXT NOT NULL,
  logo_url TEXT,
  FOREIGN KEY (club_id) REFERENCES clubs(id)
);

CREATE TABLE players (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  team_id TEXT NOT NULL,
  position TEXT NOT NULL,
  number INTEGER,
  height REAL,
  weight REAL,
  photo_url TEXT,
  FOREIGN KEY (team_id) REFERENCES teams(id)
);

CREATE TABLE matches (
  id TEXT PRIMARY KEY,
  local_team_id TEXT NOT NULL,
  visitor_team_id TEXT NOT NULL,
  date TEXT NOT NULL,
  status TEXT NOT NULL,
  local_score INTEGER DEFAULT 0,
  visitor_score INTEGER DEFAULT 0,
  venue_id TEXT,
  FOREIGN KEY (local_team_id) REFERENCES teams(id),
  FOREIGN KEY (visitor_team_id) REFERENCES teams(id)
);
```

## Sincronización

- Estrategia: **Offline First** con sincronización diferida
- Los datos se escriben primero en local
- Un `SyncService` se encarga de enviar cambios al servidor
- Resolución de conflictos: last-write-wins con timestamp

## Criterios de aceptación

- [ ] La base de datos se crea correctamente en la primera ejecución
- [ ] Las consultas básicas funcionan offline
- [ ] Las migraciones de esquema son posibles
- [ ] La sincronización con el servidor funciona
- [ ] Los datos se persisten entre sesiones
