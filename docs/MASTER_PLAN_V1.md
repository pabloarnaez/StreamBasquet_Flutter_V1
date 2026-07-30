# Stream Básquet — Master Plan MVP v1.0

## 1. Visión

Stream Básquet será una plataforma SaaS para administrar, operar, registrar y publicar partidos de básquet, adaptable a clubes, asociaciones, federaciones, ligas, colegios y torneos privados.

Debe cubrir:

Institución
→ Temporada
→ Equipos
→ Jugadores
→ Competición
→ Partido
→ Convocatoria
→ Mesa de Control
→ Eventos en vivo
→ Resultados
→ Estadísticas
→ Publicación

## 2. Propuesta de valor

Centralizar procesos actualmente distribuidos entre papel, planillas, mensajería, tableros manuales y sistemas aislados.

Propuesta central:

"Una única plataforma para gestionar el partido antes, durante y después de jugarse."

## 3. Usuarios

Institucionales:

- federaciones;
- asociaciones;
- ligas;
- clubes;
- colegios;
- organizadores de torneos.

Operativos:

- administradores;
- entrenadores;
- oficiales de mesa;
- árbitros;
- estadísticos;
- operadores de streaming.

Públicos:

- jugadores;
- familias;
- aficionados;
- medios;
- espectadores.

## 4. Modelo SaaS

Arquitectura multi-tenant.

Cada organización deberá contar con:

- usuarios;
- identidad visual;
- equipos;
- jugadores;
- temporadas;
- competiciones;
- permisos;
- configuración;
- datos aislados.

Modelo:

Platform
└── Organization
    ├── Users
    ├── Clubs
    ├── Competitions
    ├── Seasons
    ├── Teams
    ├── Players
    ├── Matches
    ├── Live Events
    └── Settings

## 5. Alcance MVP

El MVP debe permitir:

1. crear organización;
2. configurar identidad;
3. crear usuarios;
4. asignar roles;
5. crear clubes y equipos;
6. crear temporadas;
7. registrar jugadores;
8. crear partidos;
9. preparar convocatorias;
10. operar Mesa de Control;
11. publicar partido en vivo;
12. cerrar partido;
13. recuperar información;
14. utilizar la plataforma desde web responsive.

## 6. Funcionalidades obligatorias

- administración institucional;
- usuarios y roles;
- gestión deportiva;
- convocatorias;
- Mesa de Control;
- eventos;
- marcador público;
- persistencia;
- sincronización;
- autenticación;
- autorización;
- auditoría.

## 7. Fuera del MVP

- streaming de video;
- overlays avanzados;
- estadísticas individuales completas;
- quintetos;
- sustituciones;
- IA;
- scouting;
- marketplace;
- hardware;
- app nativa;
- pagos automáticos.

## 8. Estado actual

Completado:

- dominio base;
- clubes;
- categorías;
- personas;
- jugadores;
- temporadas;
- rosters;
- partidos;
- convocatorias;
- Design System;
- Mesa de Control;
- Live Match Events.

En curso:

- SB-020 Remote Sync.

## 9. Roadmap

### SB-020 Remote Sync

- outbox;
- idempotencia;
- reintentos;
- reconciliación;
- conectividad;
- conflictos.

### SB-021 Persistencia y Backend

- PostgreSQL;
- API;
- migraciones;
- repositorios persistentes;
- recuperación.

### SB-022 Autenticación y autorización

- login;
- logout;
- sesiones;
- roles;
- permisos;
- guards.

### SB-023 Multi-tenant

- organizationId;
- aislamiento;
- branding;
- configuración;
- políticas.

### SB-024 Dashboard institucional

- partidos;
- convocatorias;
- actividad;
- alertas;
- accesos rápidos.

### SB-025 Plataforma Web y Beta

- web;
- build;
- CI/CD;
- deploy;
- monitoreo;
- onboarding;
- prueba piloto.

## 10. Arquitectura objetivo

Frontend:

- Flutter;
- Riverpod;
- GoRouter;
- Clean Architecture;
- Feature First;
- Design System.

Backend recomendado para MVP:

- Supabase;
- PostgreSQL;
- Supabase Auth;
- Row Level Security;
- Realtime;
- Storage;
- Edge Functions cuando sean necesarias.

Alternativa:

- NestJS;
- PostgreSQL;
- Redis;
- WebSocket;
- Docker.

## 11. Capas

Presentation
Application
Domain
Repository contracts
Infrastructure
Remote API
Database

Reglas:

- dominio independiente de Flutter;
- dominio independiente de Supabase;
- UI sin acceso directo a datos;
- lógica deportiva fuera de widgets;
- eventos públicos separados de eventos operativos;
- sincronización sin capacidad de modificar la Mesa.

## 12. Modelo de datos

Tablas previstas:

- organizations;
- organization_settings;
- users;
- memberships;
- roles;
- permissions;
- clubs;
- competitions;
- seasons;
- categories;
- teams;
- persons;
- players;
- rosters;
- roster_memberships;
- matches;
- convocations;
- convocation_players;
- control_table_sessions;
- control_table_players;
- match_events;
- public_match_snapshots;
- public_match_events;
- sync_outbox;
- sync_conflicts;
- audit_logs.

Todas las entidades institucionales deben contemplar organization_id.

## 13. Seguridad

- autenticación;
- autorización;
- tenant isolation;
- Row Level Security;
- validación servidor;
- auditoría;
- secretos fuera del repositorio;
- HTTPS;
- control de sesiones;
- rate limiting.

## 14. Offline

El MVP soportará:

- desconexiones temporales;
- outbox;
- reintentos;
- deduplicación;
- reconciliación;
- recuperación;
- indicador de conexión.

No pretende inicialmente ofrecer administración completa offline durante períodos prolongados.

## 15. UX/UI

Principios:

- operación rápida;
- baja carga cognitiva;
- jerarquía;
- estados visibles;
- errores recuperables;
- confirmaciones críticas;
- responsive;
- accesibilidad WCAG AA como objetivo;
- separación entre administración, preparación, operación y público.

## 16. No-code / Low-code

Configuración inicial:

- logo;
- colores;
- textos;
- menú;
- módulos;
- enlaces;
- roles;
- permisos básicos.

No construir un editor visual completo dentro del MVP.

## 17. Observabilidad

Registrar:

- errores;
- sincronización;
- conflictos;
- accesos;
- cambios de permisos;
- finalización de partidos;
- actividad administrativa.

Preparar integración futura con Sentry y monitoreo de backend.

## 18. Calidad

Cada sprint debe mantener:

- tests anteriores;
- tests nuevos;
- 0 errores;
- 0 warnings;
- 0 skipped;
- format limpio;
- documentación;
- auditoría;
- working tree limpio.

## 19. Estrategia comercial

Cliente inicial:

- clubes;
- ligas pequeñas;
- torneos privados;
- colegios.

Planes preliminares:

- piloto;
- club;
- liga.

## 20. Métricas

Producto:

- organizaciones activas;
- partidos;
- usuarios;
- eventos sincronizados;
- fallos;
- tiempo de operación;
- partidos finalizados.

Negocio:

- pilotos;
- conversión;
- retención;
- soporte;
- ingreso mensual recurrente.

## 21. Definición de MVP terminado

Una organización debe poder completar:

Registro
→ organización
→ usuarios
→ equipos
→ jugadores
→ partido
→ convocatorias
→ Mesa de Control
→ publicación
→ finalización
→ cierre de sesión
→ recuperación de datos

Sin intervención técnica.

## 22. Estimación

- SB-020: 2–4 días;
- SB-021: 5–8 días;
- SB-022: 3–5 días;
- SB-023: 3–5 días;
- SB-024: 3–5 días;
- SB-025: 5–8 días.

MVP piloto estimado: 25–35 días efectivos.
