# Stream Básquet — Roadmap

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  

---

## Tabla de Contenidos

1. [Visión General del Roadmap](#1-visión-general-del-roadmap)
2. [Fase Alpha: Fundación](#2-fase-alpha-fundación)
3. [Fase Beta: Gestión Deportiva](#3-fase-beta-gestión-deportiva)
4. [Fase v1: Lanzamiento](#4-fase-v1-lanzamiento)
5. [Fase v2: Crecimiento](#5-fase-v2-crecimiento)
6. [Fase v3: Expansión](#6-fase-v3-expansión)
7. [Dependencias entre Fases](#7-dependencias-entre-fases)
8. [Hitos Clave](#8-hitos-clave)
9. [Riesgos y Mitigaciones](#9-riesgos-y-mitigaciones)

---

# 1. Visión General del Roadmap

## 1.1 Línea de Tiempo Estimada

| Fase | Período | Estado | Sprints |
|------|---------|--------|---------|
| **Alpha** | Q3 2026 | En curso | SB-001 a SB-008 |
| **Beta** | Q4 2026 — Q1 2027 | Planificada | SB-009 a SB-015 |
| **v1** | Q2 2027 — Q3 2027 | Diseño | SB-016 a SB-024 |
| **v2** | Q4 2027 — Q2 2028 | Futuro | SB-025+ |
| **v3** | 2029+ | Futuro | Por definir |

## 1.2 Filosofía del Roadmap

| Principio | Descripción |
|-----------|-------------|
| Value-first | Primero construimos lo que genera más valor para el usuario. |
| Dependencies-aware | No comenzamos un módulo hasta que sus dependencias están listas. |
| Iterativo | Cada sprint produce software funcionando. No hay fases largas sin entregables. |
| Flexible | El roadmap se revisa y ajusta al final de cada fase. |
| Data-informed | Las decisiones sobre la fase siguiente se toman con datos de la fase actual. |

## 1.3 Dependencias Globales

Alpha debe completarse antes de que Beta pueda comenzar, porque Beta depende de la infraestructura, el sistema de diseño y los módulos core construidos en Alpha. Similarmente, v1 requiere los módulos de gestión deportiva de Beta para poder ofrecer una experiencia completa. Cada fase es requisito de la siguiente.

---

# 2. Fase Alpha: Fundación

**Período:** Q3 2026  
**Estado:** En curso (9 sprints completados, 2 pendientes)  
**Objetivo:** Establecer la base técnica y los módulos fundamentales de gestión.

## 2.1 Objetivos

| # | Objetivo | Criterio de éxito |
|---|----------|-------------------|
| 1 | Estructura del proyecto | Feature First, Clean Architecture, barrel files |
| 2 | Design System | Todos los tokens definidos en clases Dart |
| 3 | Infraestructura de red | Dio con interceptores auth, error, logger, retry |
| 4 | Config multi-entorno | Flavors dev/stg/prod con URLs diferenciadas |
| 5 | Dominio base | Entidades Club, Category, Team, Player + repositorios |
| 6 | App Shell | Bottom navigation con 6 branches y estado preservado |
| 7 | Base de datos local | Drift configurado con esquema inicial |
| 8 | Autenticación | Login/logout con protección de rutas |

## 2.2 Sprints

| Sprint | Nombre | Estado | Depende de | Entregables clave |
|--------|--------|--------|------------|-------------------|
| SB-001 | Foundation | Completado | — | Estructura, dependencias, entry point, routing, l10n |
| SB-002 | Design System | Completado | SB-001 | AppColors, AppTypography, AppSpacing, AppRadius, componentes |
| SB-003 | Infrastructure | Completado | SB-001 | Dio client, interceptors, providers globales, errores |
| SB-004 | Configuration | Completado | SB-001, SB-003 | AppConfig, flavors, environments |
| SB-005 | Domain | Completado | SB-001 | Entidades, repositorios abstractos, barrel files |
| SB-006 | App Shell | Completado | SB-001, SB-002 | StatefulShellRoute, bottom navigation, 6 branches |
| SB-004.5 | Domain Refactor | Completado | SB-005 | Category entity, new hierarchy Club→Category→Team |
| SB-014 | Seasons & Rosters | Completado | SB-005, SB-004.5, SB-006 | Season/Temporada, Roster/Plantilla, RosterMembership |
| SB-015 | Documentación y Correcciones | Completado | SB-014 | Hardening: deprecated APIs, dead code, doc governance |
| SB-016 | Partidos y Programación | Completado | SB-014, SB-015 | Match CRUD, estados, reglas, filtros, programación |
| SB-007 | Local Database | Pendiente | SB-005 | Drift, SQLite schema, offline repositories |
| SB-008 | Auth | Pendiente | SB-003, SB-006 | Login/logout, auth provider, route guards |

## 2.3 Dependencias Internas

`
SB-001 (Foundation)
├── SB-002 (Design System)
├── SB-003 (Infrastructure)
│   └── SB-004 (Configuration)
├── SB-005 (Domain)
│   └── SB-004.5 (Domain Refactor)
│       └── SB-014 (Seasons & Rosters) ──── depende de SB-005 + SB-004.5 + SB-006
└── SB-006 (App Shell)
    └── SB-008 (Auth) ──── depende de SB-003 (para network) y SB-006 (para redirect)

SB-007 (Local Database) ──── depende de SB-005 (entities)
`

## 2.4 Criterios de Salida

- [ ] flutter analyze pasa sin errores ni warnings nuevos
- [ ] La aplicación arranca en Android, iOS y Web
- [ ] La navegación con bottom navigation funciona en los 6 branches
- [ ] El tema claro/oscuro se aplica globalmente
- [ ] Los 3 idiomas (es, en, pt) cambian correctamente
- [ ] La autenticación protege las rutas privadas
- [ ] La base de datos local persiste datos entre sesiones
- [ ] Los datos mock son reemplazables por datos reales sin cambiar la UI
- [ ] Cobertura de tests > 60%

---

# 3. Fase Beta: Gestión Deportiva

**Período:** Q4 2026 — Q1 2027  
**Estado:** Planificada  
**Depende de:** Alpha completada  
**Objetivo:** Implementar los módulos de gestión deportiva: jugadores, partidos, estadísticas, streaming.

> **⚠ Nota sobre numeración:** El SB-014 real (Seasons & Rosters) se completó durante Alpha por la cercanía con las entidades de dominio. El SB-015 se ejecutó como sprint de hardening (Documentación y Correcciones). Esto desplazó la numeración de Beta: el roadmap original SB-015 (Live Center) pasó a ser SB-016, y SB-016 (Streaming) pasó a ser SB-017. Los sprints v1 se desplazaron igualmente (SB-017→SB-018, etc.). En el Apéndice A figuran ambas numeraciones.

## 3.1 Objetivos

| # | Objetivo | Criterio de éxito |
|---|----------|-------------------|
| 1 | Dashboard personalizado | Cada rol ve su dashboard adaptado |
| 2 | CRUD completo de clubs | Clubs con búsqueda, logo, miembros |
| 3 | CRUD completo de equipos | Equipos con roster, estadísticas de equipo |
| 4 | CRUD completo de jugadores | Perfil, estadísticas de carrera, historial |
| 5 | Gestión de partidos | CRUD, calendario, planilla electrónica |
| 6 | Estadísticas en vivo | Eventos en tiempo real, cálculo automático |
| 7 | Streaming de video | HLS player con overlay de estadísticas |

## 3.2 Sprints

| Sprint | Nombre | Depende de | Entregables clave |
|--------|--------|------------|-------------------|
| SB-009 | Dashboard | SB-006, SB-008 | Pantalla de inicio personalizada, próximos partidos |
| SB-010 | Clubs | SB-005, SB-008 | CRUD completo, búsqueda, logo upload, miembros |
| SB-011 | Teams | SB-005, SB-008 | CRUD completo, roster (futuro), estadísticas |
| SB-012 | Players | SB-005, SB-008 | CRUD completo, perfil, historial, estadísticas de carrera |
| SB-013 | Matches | SB-011, SB-012 | CRUD, calendario, planilla electrónica, eventos |
| SB-016 | Live Center | SB-013 | Partidos en vivo, WebSocket, estadísticas en tiempo real |
| SB-017 | Streaming | SB-016 | HLS player, WebRTC, overlay de estadísticas |

## 3.3 Dependencias Internas

`
SB-009 (Dashboard) ──── SB-006 + SB-008
SB-010 (Clubs) ──────── SB-005 + SB-008
SB-011 (Teams) ──────── SB-005 + SB-008
SB-012 (Players) ────── SB-005 + SB-008
SB-013 (Matches) ────── SB-011 + SB-012
SB-015 (Live Center) ─── SB-013
SB-016 (Streaming) ───── SB-015
`

## 3.4 Criterios de Salida

- [ ] Un club real puede gestionar sus equipos y jugadores completamente en la plataforma
- [ ] Un partido real puede tener su planilla electrónica cargada y estadísticas registradas
- [ ] Un usuario puede ver estadísticas de un partido en vivo
- [ ] La transmisión de video funciona con latencia aceptable (< 5s HLS, < 1s WebRTC)
- [ ] Los datos persisten y el historial de jugadores se construye correctamente
- [ ] Al menos 10 clubes reales están usando la plataforma en beta cerrada
- [ ] Cobertura de tests > 70%

---

# 4. Fase v1: Lanzamiento

**Período:** Q2 2027 — Q3 2027  
**Estado:** Diseño  
**Depende de:** Beta completada  
**Objetivo:** Preparar la plataforma para lanzamiento público con módulos de torneos, administración y polish.

## 4.1 Objetivos

| # | Objetivo | Criterio de éxito |
|---|----------|-------------------|
| 1 | Gestión de torneos | Creación, fixtures, tabla de posiciones |
| 2 | Calendario integrado | Vista mensual/semanal, filtros, exportación |
| 3 | Notificaciones push | Partidos, convocatorias, resultados |
| 4 | Perfil de usuario completo | Estadísticas personales, historial |
| 5 | Panel de administración | Usuarios, roles, permisos, auditoría |
| 6 | Reportes exportables | PDF, CSV, JSON |
| 7 | Publicación en stores | Android, iOS, Web |

## 4.2 Sprints Planeados

| Sprint | Nombre | Depende de | Entregables clave |
|--------|--------|------------|-------------------|
| SB-017 | Tournaments | SB-013 | CRUD de torneos, temporadas, fixtures |
| SB-018 | Competition Engine | SB-017 | Sistema de puntuación, desempates, reglas |
| SB-019 | Calendar | SB-013 | Calendario integrado, exportación iCal |
| SB-020 | Notifications | SB-008, SB-013 | Push, in-app, email |
| SB-021 | Profile | SB-008, SB-012 | Perfil, estadísticas personales |
| SB-022 | Admin Panel | SB-008 | Usuarios, roles, permisos, auditoría |
| SB-023 | Reports | SB-013, SB-017 | Exportación PDF/CSV, reportes |
| SB-024 | Polish | Todos anteriores | Performance, accesibilidad, onboarding |
| SB-025 | Release | SB-024 | App stores, marketing, documentación |

## 4.3 Dependencias Internas

`
SB-017 (Tournaments) ───── SB-013
SB-018 (Competition Engine) ─ SB-017
SB-019 (Calendar) ────────── SB-013
SB-020 (Notifications) ───── SB-008 + SB-013
SB-021 (Profile) ─────────── SB-008 + SB-012
SB-022 (Admin Panel) ─────── SB-008
SB-023 (Reports) ─────────── SB-013 + SB-017
SB-024 (Polish) ──────────── Todos
SB-025 (Release) ─────────── SB-024
`

## 4.4 Criterios de Salida

- [ ] La plataforma está publicada en Google Play, App Store y Web
- [ ] 500 clubes activos usando la plataforma
- [ ] 50,000 jugadores con historial estadístico
- [ ] 1,000 partidos transmitidos por mes
- [ ] Tasa de retención de clubes > 70%
- [ ] Tiempo de actividad (uptime) > 99.5%
- [ ] Satisfacción de usuario (NPS) > 40
- [ ] Ingreso mensual recurrente (MRR) > ,000 USD

---

# 5. Fase v2: Crecimiento

**Período:** Q4 2027 — Q2 2028  
**Estado:** Futuro  
**Depende de:** v1 completada  
**Objetivo:** Escalar con features avanzados, inteligencia de datos y expansión geográfica.

## 5.1 Objetivos

| # | Objetivo | Criterio de éxito |
|---|----------|-------------------|
| 1 | Scouting avanzado | Búsqueda por filtros estadísticos, comparativas |
| 2 | API pública | REST API para integraciones de terceros |
| 3 | Marketplace de talento | Clubes publican necesidades, jugadores se postulan |
| 4 | White label | Clubes y ligas con su propia marca |
| 5 | App para árbitros | Flujo dedicado: asignación, planilla, reporte |
| 6 | Presencia en 5+ países | Argentina, Uruguay, Chile, Paraguay, Colombia |

## 5.2 Features Planeados

| Feature | Prioridad | Complejidad | Dependencias |
|---------|-----------|-------------|--------------|
| Scouting avanzado | Alta | Alta | SB-012, SB-013 |
| API pública | Alta | Alta | SB-021 |
| IA y predicciones | Media | Muy alta | SB-013, SB-017 |
| Marketplace | Media | Alta | SB-012, SB-021 |
| Integración wearables | Baja | Alta | SB-013 |
| White label | Media | Alta | SB-021 |
| App para árbitros | Alta | Media | SB-013 |
| Multi-sport | Baja | Muy alta | Dominio completo |
| Traducción PT/FR/IT | Baja | Baja | SB-001 |

## 5.3 Criterios de Salida

- [ ] 2,000 clubes activos
- [ ] 200,000 jugadores con historial
- [ ] Presencia en al menos 5 países
- [ ] API pública con 100+ integraciones de terceros
- [ ] Ingreso mensual recurrente (MRR) > ,000 USD
- [ ] Tasa de retención anual > 80%

---

# 6. Fase v3: Expansión

**Período:** 2029+  
**Estado:** Visión  
**Depende de:** v2 completada  
**Objetivo:** Expandir la plataforma a nuevos horizontes.

## 6.1 Objetivos Estratégicos

| # | Objetivo | Descripción |
|---|----------|-------------|
| 1 | Expansión multi-deporte | Adaptar el dominio para fútbol, vóley, handball, hockey |
| 2 | Expansión global | Presencia en Europa y Asia |
| 3 | Inteligencia deportiva | Modelos predictivos, detección de talento con ML |
| 4 | Realidad aumentada | Overlays AR en streaming, visualizaciones 3D |
| 5 | Ecosistema de apps | SDK para que terceros construyan sobre la plataforma |

## 6.2 Features Visionarios

| Feature | Horizonte | Descripción |
|---------|-----------|-------------|
| Multi-deporte | 2029 | Modelo de datos genérico para cualquier deporte de equipo |
| Reconocimiento de jugadores | 2029+ | Identificación automática de jugadores en video usando IA |
| Estadísticas automáticas | 2029+ | Generación de estadísticas a partir de video (computer vision) |
| Gemelo digital del club | 2030+ | Modelo completo del club en el mundo digital |
| Mercado global de talento | 2030+ | Scouts de todo el mundo descubriendo talento en la plataforma |

## 6.3 Criterios de Salida

- [ ] 10,000+ organizaciones activas
- [ ] 1,000,000+ jugadores con historial
- [ ] Presencia en 20+ países
- [ ] Al menos 3 deportes adicionales soportados
- [ ] Ingreso mensual recurrente (MRR) > ,000 USD

---

# 7. Dependencias entre Fases

## 7.1 Mapa de Dependencias

`
Alpha ─────────────────────────────────────────────────────┐
  │                                                         │
  ├── SB-001 Foundation ──────────────────────────────────┐ │
  ├── SB-002 Design System ──────────────────────────────┐ │ │
  ├── SB-003 Infrastructure ───────────────────────────┐ │ │ │
  ├── SB-004 Configuration ──────────────────────────┐ │ │ │ │
  ├── SB-005 Domain ──────────────────────────────┐   │ │ │ │ │
  ├── SB-004.5 Domain Refactor ──────────────┐    │   │   │ │ │ │
  │   └── SB-014 Seasons & Rosters ───────┐   │   │   │ │ │ │
  ├── SB-006 App Shell ──────────────┐        │    │   │ │ │ │ │
  ├── SB-007 Local Database ──────┐  │        │    │   │ │ │ │ │
  └── SB-008 Auth ────────────┐   │  │        │    │   │ │ │ │ │
                               │   │  │        │    │   │ │ │ │ │
Beta ──────────────────────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-009 Dashboard ────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-010 Clubs ────────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-011 Teams ────────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-012 Players ──────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-013 Matches ──────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-015 Live Center ──────┤   │  │        │    │   │ │ │ │ │
  └── SB-016 Streaming ────────┤   │  │        │    │   │ │ │ │ │
                                │   │  │        │    │   │ │ │ │ │
v1 ─────────────────────────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-017 Tournaments ──────┤   │  │        │    │   │ │ │ │ │
  ├── SB-018 Comp. Engine ─────┤   │  │        │    │   │ │ │ │ │
  ├── SB-019 Calendar ─────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-020 Notifications ────┤   │  │        │    │   │ │ │ │ │
  ├── SB-021 Profile ──────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-022 Admin Panel ──────┤   │  │        │    │   │ │ │ │ │
  ├── SB-023 Reports ──────────┤   │  │        │    │   │ │ │ │ │
  ├── SB-024 Polish ───────────┤   │  │        │    │   │ │ │ │ │
  └── SB-025 Release ──────────┤   │  │        │    │   │ │ │ │ │
                                │   │  │        │    │   │ │ │ │ │
v2 ─────────────────────────────┘   │  │        │    │   │ │ │ │ │
v3 ─────────────────────────────────┘  │        │    │   │ │ │ │ │
                                        └────────┘    └──┴─┴─┴─┘
`

## 7.2 Tabla de Dependencias

| Fase | Depende de | Habilitada por |
|------|-----------|----------------|
| Alpha | — | — |
| Beta | Alpha completa | SB-005, SB-006, SB-008 |
| v1 | Beta completa | SB-013, SB-012, SB-008 |
| v2 | v1 completa | SB-012, SB-013, SB-021 |
| v3 | v2 completa | Dominio completo, SB-021 |

---

# 8. Hitos Clave

## 8.1 Hitos de Producto

| Hito | Fecha estimada | Descripción | Fase |
|------|---------------|-------------|------|
| M1: Fundación técnica lista | 2026-08 | Estructura, diseño, infraestructura, dominio | Alpha |
| M2: App navegable | 2026-09 | App Shell con 6 branches funcionando | Alpha |
| M3: Gestión de clubes completa | 2026-10 | CRUD clubs, categorías, equipos jugadores | Alpha/Beta |
| M4: Beta cerrada | 2027-01 | 10 clubes reales usando la plataforma | Beta |
| M5: Planilla electrónica funcional | 2027-02 | Primer partido con estadísticas en vivo | Beta |
| M6: Streaming funcional | 2027-03 | Primer partido transmitido con overlay | Beta |
| M7: Torneos operativos | 2027-05 | Liga completa gestionada en plataforma | v1 |
| M8: Lanzamiento público | 2027-08 | App en stores, marketing | v1 |
| M9: 500 clubes | 2027-12 | Primer objetivo de adopción | v1/v2 |
| M10: Expansión regional | 2028-06 | Presencia en 5+ países | v2 |

## 8.2 Hitos Técnicos

| Hito | Fecha estimada | Descripción | Fase |
|------|---------------|-------------|------|
| T1: flutter analyze 0 errors | 2026-07 | Alcanzado y mantenido | Alpha |
| T2: Modo offline funcional | 2026-09 | Drift operativo, sincronización básica | Alpha |
| T3: Auth completo | 2026-09 | Login/logout, protección de rutas, refresh token | Alpha |
| T4: Tests > 60% | 2026-11 | Cobertura mínima alcanzada | Alpha/Beta |
| T5: Performance baseline | 2026-12 | Tiempo de carga < 2s en dispositivo gama media | Beta |
| T6: WebSocket operativo | 2027-02 | Eventos en tiempo real con latencia < 500ms | Beta |
| T7: Streaming operativo | 2027-03 | HLS + WebRTC funcionando en 3 plataformas | Beta |
| T8: API pública v1 | 2027-10 | Primeros endpoints públicos documentados | v1 |
| T9: CI/CD completo | 2027-06 | Deploys automáticos a dev/stg/prod | v1 |
| T10: 99.5% uptime | 2027-08 | SLA alcanzado desde el lanzamiento | v1 |

---

# 9. Riesgos y Mitigaciones

## 9.1 Riesgos Técnicos

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|--------|-------------|---------|-----------|
| R1 | Drift offline-first más complejo de lo estimado | Media | Alto | Prototipo temprano en SB-007, simplificar si es necesario |
| R2 | Streaming con baja latencia en redes móviles | Alta | Alto | Implementar HLS primero (5s), WebRTC como mejora (1s) |
| R3 | Sincronización offline conflictiva | Media | Alto | Estrategia last-write-wins, UI de resolución de conflictos |
| R4 | Rendimiento en dispositivos de gama baja | Media | Medio | Testing en dispositivo real desde Beta, lazy loading |
| R5 | WebSocket reconexión inestable | Baja | Medio | Heartbeat, backoff exponencial, cola de eventos locales |

## 9.2 Riesgos de Producto

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|--------|-------------|---------|-----------|
| R6 | Baja adopción de clubes | Media | Muy alto | Beta cerrada con clubes reales, feedback loop rápido |
| R7 | Resistencia al cambio (planilla papel → digital) | Alta | Alto | Onboarding presencial, periodo de solapamiento papel/digital |
| R8 | Competidores con más recursos | Baja | Alto | Diferenciación por nicho (solo básquet, streaming+stats integrado) |
| R9 | Costos de streaming altos | Media | Medio | Compresión adaptativa, CDN eficiente, planes freemium |
| R10 | Fragmentación de reglamentos por país | Alta | Medio | Sistema de reglamentos configurables desde el diseño |

## 9.3 Riesgos de Negocio

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|--------|-------------|---------|-----------|
| R11 | Monetización insuficiente | Media | Muy alto | Modelo freemium validado con clubes en Beta |
| R12 | Dependencia de un mercado (Argentina) | Alta | Alto | Expansión planificada a otros países desde v2 |
| R13 | Costos de infraestructura no proyectados | Media | Medio | Monitoreo continuo, auto-scaling, optimización |
| R14 | Rotación de equipo de desarrollo | Media | Medio | Documentación exhaustiva, ADRs, pair programming |
| R15 | Cambios regulatorios (protección de datos) | Media | Medio | Arquitectura preparada para GDPR/LGPD compliance |

---

## Apéndice A: Resumen de Sprints

| Sprint | Nombre | Fase | Estado | Sprints requeridos |
|--------|--------|------|--------|-------------------|
| SB-001 | Foundation | Alpha | Completado | 1 |
| SB-002 | Design System | Alpha | Completado | 1 |
| SB-003 | Infrastructure | Alpha | Completado | 1 |
| SB-004 | Configuration | Alpha | Completado | 1 |
| SB-005 | Domain | Alpha | Completado | 1 |
| SB-006 | App Shell | Alpha | Completado | 1 |
| SB-004.5 | Domain Refactor | Alpha | Completado | 1 |
| SB-014 | Seasons & Rosters | Alpha | Completado | 1 |
| SB-007 | Local Database | Alpha | Pendiente | 2 |
| SB-008 | Auth | Alpha | Pendiente | 2 |
| SB-009 | Dashboard | Beta | Pendiente | 2 |
| SB-010 | Clubs | Beta | Pendiente | 2 |
| SB-011 | Teams | Beta | Pendiente | 1 |
| SB-012 | Players | Beta | Pendiente | 2 |
| SB-013 | Matches | Beta | Pendiente | 3 |
| SB-015 | Live Center | Beta | Pendiente | 2 |
| SB-016 | Streaming | Beta | Pendiente | 2 |
| SB-017 | Tournaments | v1 | Pendiente | 2 |
| SB-018 | Competition Engine | v1 | Pendiente | 2 |
| SB-019 | Calendar | v1 | Pendiente | 1 |
| SB-020 | Notifications | v1 | Pendiente | 1 |
| SB-021 | Profile | v1 | Pendiente | 1 |
| SB-022 | Admin Panel | v1 | Pendiente | 2 |
| SB-023 | Reports | v1 | Pendiente | 1 |
| SB-024 | Polish | v1 | Pendiente | 2 |
| SB-025 | Release | v1 | Pendiente | 1 |
| SB-026+ | v2/v3 | v2/v3 | Pendiente | 20+ |

## Apéndice B: Recursos Estimados

| Fase | Sprints | Duración estimada | Desarrolladores | Diseñadores |
|------|---------|-------------------|-----------------|-------------|
| Alpha | 9 | 3 meses | 2 | 1 |
| Beta | 7 | 4 meses | 3 | 1 |
| v1 | 9 | 6 meses | 4 | 2 |
| v2 | 8+ | 9 meses | 5+ | 2+ |
| v3 | 20+ | 12+ meses | 8+ | 3+ |

---

*Este documento es un documento vivo. Se actualiza al final de cada fase con lecciones aprendidas y ajustes en las estimaciones. Las fechas son estimadas y pueden variar según la disponibilidad de recursos y la complejidad encontrada.*

*Stream Básquet — 2026*
# Numeración MVP vigente

SB-017 Convocatorias, SB-018 Mesa de Control, SB-019 Live Match Events,
SB-020 Remote Sync y SB-021 Persistence/Backend. Las tablas históricas de este
documento se conservan sin renombrar sus entradas.

## Estado SB-024

SB-024 Dashboard Institucional **completado e integrado** en develop/mvp-v0.2 (merge 6279c72, auditado GO; base ea102f0 post SB-023). Ver docs/reports/SB-024_INTEGRATION_REPORT.md y docs/architecture/SB024_DASHBOARD_ARCHITECTURE.md.

## Estado SB-025.1

SB-025.1 Web Foundation **completado e integrado** en develop/mvp-v0.2 (merge `61fecff`, auditado GO; base `f111152` post SB-024). Ver docs/reports/SB-025_1_INTEGRATION_REPORT.md, docs/architecture/SB025_WEB_ARCHITECTURE.md y docs/reports/SB-025_1_WEB_AUDIT_REPORT.md.

## Estado SB-025.2A

SB-025.2A Supabase + Auth + Tenant Context **finalizado en rama** `feature/sb-025-2a-supabase-auth` (base `b561941`, post SB-025.1). Activa `supabase_flutter ^2.17.2` (DL-059) con el SDK confinado, auth real, `SupabaseRemoteStore` para organizaciones/settings/membresías, bootstrap con `AppBackendStatus` (`healthy`/`degraded`/`error` → `ConfigurationErrorPage`), logout que limpia el tenant y migración incremental V7 del settings canónico. **412 tests, analyze 0 errores/0 warnings, build web --release OK.** En auditoría; siguiente sprint: SB-025.2B (persistencia funcional de negocio). Ver docs/reports/SB-025_2A_SUPABASE_AUTH_REPORT.md y docs/architecture/SB025_SUPABASE_AUTH_ARCHITECTURE.md.
