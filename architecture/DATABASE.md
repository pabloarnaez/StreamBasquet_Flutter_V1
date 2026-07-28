# Database Architecture

## Estado

📝 **Pendiente de implementación** — Esta documentación describe la arquitectura planeada.

## Tecnología propuesta

**Drift** (SQLite) por las siguientes razones:

1. **SQL relacional** — Los datos del básquet son inherentemente relacionales (clubs → equipos → jugadores → partidos → estadísticas)
2. **Tipado seguro** — Las tablas se definen en Dart y Drift genera código type-safe
3. **Streams reactivos** — Drift expone streams que se integran naturalmente con Riverpod
4. **Migraciones** — Soporte nativo para migraciones de esquema
5. **Madurez** — Proyecto estable con amplia comunidad

## Esquema relacional

```
users ──┬── user_roles
         │
clubs ──┬── teams ──┬── players
         │           │
         │           └── coaches
         │
         └── members

tournaments ──┬── seasons ──┬── competitions ──┬── matches ──┬── events
                     │                         │              │
                     │                         │              └── statistics
                     │                         │
                     │                         └── lineups
                     │
                     └── standings

notifications ── users_subscriptions
```

## Capa de datos

```
core/
└── database/                          # (pendiente)
    ├── database.dart                  # Instancia de AppDatabase
    ├── app_database.dart              # Definición de la base de datos (Drift)
    ├── tables/                        # Definiciones de tablas
    │   ├── users_table.dart
    │   ├── clubs_table.dart
    │   ├── teams_table.dart
    │   ├── players_table.dart
    │   ├── matches_table.dart
    │   └── ...
    ├── daos/                          # Data Access Objects
    │   ├── users_dao.dart
    │   ├── clubs_dao.dart
    │   ├── matches_dao.dart
    │   └── ...
    └── migrations/                    # Migraciones de esquema
        └── migration_1.dart
```

## Sincronización

### Estrategia

Offline First con sincronización diferida (offline-first with deferred sync):

1. **Escribir primero en local** — Todas las mutaciones se persisten en SQLite
2. **Cola de sincronización** — Las operaciones se encolan para enviar al servidor
3. **Sincronización en background** — Cuando hay conexión, se procesa la cola
4. **Resolución de conflictos** — Last-write-wins con timestamp del servidor

### Sync Service

```dart
class SyncService {
  Future<void> syncAll();     // Sincronizar todo
  Future<void> pushChanges(); // Enviar cambios locales
  Future<void> pullChanges(); // Traer cambios remotos
  Stream<SyncStatus> status;  // Estado de la sincronización
}
```

## Criterios de aceptación

- [ ] Las tablas se crean correctamente en la primera ejecución
- [ ] Las consultas básicas (CRUD) funcionan offline
- [ ] Las relaciones entre tablas se mantienen con claves foráneas
- [ ] Las migraciones de esquema no rompen datos existentes
- [ ] La sincronización con el servidor es transparente para el usuario
- [ ] Los datos se muestran desde la caché mientras se sincronizan
