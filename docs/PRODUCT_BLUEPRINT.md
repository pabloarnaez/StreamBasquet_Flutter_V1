# Stream Básquet — Product Blueprint

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  
**Autores:** Product Team  

---

## Tabla de Contenidos

1. [Visión](#1-visión)
2. [Filosofía](#2-filosofía)
3. [Arquitectura Funcional](#3-arquitectura-funcional)
4. [Dominio](#4-dominio)
5. [Roadmap](#5-roadmap)
6. [Diferenciales](#6-diferenciales)

---

# 1. Visión

## 1.1 Qué es Stream Básquet

Stream Básquet es una plataforma integral de gestión deportiva diseñada exclusivamente para el ecosistema del baloncesto. No es una red social genérica ni un gestor de torneos horizontal. Es un sistema operativo para organizaciones de básquet que unifica en una sola aplicación:

- **Gestión administrativa** — Clubes, categorías, equipos, jugadores, cuerpos técnicos.
- **Gestión deportiva** — Convocatorias, planillas de partido, estadísticas en vivo.
- **Transmisión** — Streaming de partidos con estadísticas superpuestas en tiempo real.
- **Comunicación** — Notificaciones, calendarios, novedades de clubes y torneos.
- **Historial** — Estadísticas históricas de jugadores, equipos y torneos.

Stream Básquet opera en tres planos simultáneamente:

| Plano | Descripción | Usuario principal |
|-------|-------------|-------------------|
| **Gestión** | Herramientas para administrar la organización deportiva | Directivos, coaches, administrativos |
| **Competición** | Planillas, estadísticas, resultados en vivo | Árbitros, planilleros, coaches |
| **Audiencia** | Streaming, estadísticas, seguimiento de equipos | Fanáticos, familiares, scouts |

Esta triple naturaleza es lo que define cada decisión de producto: un feature debe servir al menos a uno de estos planos, y preferiblemente a dos o tres.

## 1.2 Qué problema resuelve

El baloncesto amateur y semiprofesional enfrenta una fragmentación tecnológica severa. Las organizaciones deportivas —clubes, asociaciones, ligas— utilizan herramientas genéricas que nunca fueron diseñadas para básquet:

1. **Planillas de papel o Excel** — Se pierden, se rompen, no se comparten en tiempo real.
2. **Streaming improvisado** — Transmisiones por redes sociales sin estadísticas ni contexto.
3. **Estadísticas dispersas** — Datos en hojas de cálculo, sin historial ni consistencia.
4. **Comunicación fragmentada** — WhatsApp para convocatorias, mail para informes, Instagram para resultados.
5. **Sin memoria institucional** — Cuando un jugador cambia de club o un coach se retira, los datos se pierden.

**El problema central:** No existe una plataforma única que entienda el ciclo de vida completo del básquet —desde la categoría formativa hasta la primera división, desde la convocatoria del lunes hasta el streaming del sábado, desde la estadística del último partido hasta la carrera completa del jugador.

Stream Básquet resuelve este problema ofreciendo:

- Una **fuente única de verdad** para cada entidad del ecosistema (club, categoría, equipo, jugador, partido).
- **Flujos de trabajo específicos** para cada rol (coach, planillero, árbitro, directivo, fanático).
- **Persistencia histórica** que construye automáticamente el historial de cada jugador y equipo.
- **Transmisión con contexto** donde el streaming de video y las estadísticas en vivo coexisten en la misma interfaz.

## 1.3 North Star

> **"Cada partido de básquet, desde la categoría más pequeña hasta la máxima competición, debería tener su estadística, su transmisión y su historia."**

La métrica North Star que guía cada decisión de producto es:

**Partidos completamente digitalizados por mes.**

Un partido completamente digitalizado significa:
- Tiene planilla electrónica cargada antes del inicio.
- Tiene estadísticas en vivo registradas evento por evento.
- Tiene transmisión disponible (incluso si es solo audio o gráfica).
- Tiene su resultado y datos persistentes accesibles después del partido.
- Los jugadores involucrados tienen sus estadísticas actualizadas automáticamente.

## 1.4 Objetivos

### Objetivos de Producto

| # | Objetivo | Métrica | Target (v1) |
|---|----------|---------|-------------|
| 1 | Digitalizar la gestión de clubes y equipos | Clubes activos en plataforma | 500 |
| 2 | Eliminar las planillas de papel | Partidos con planilla electrónica | 80% |
| 3 | Construir el historial estadístico más grande del básquet amateur | Jugadores con historial | 50,000 |
| 4 | Democratizar el streaming de partidos | Partidos transmitidos por mes | 1,000 |
| 5 | Unificar la comunicación de las organizaciones | Mensajes enviados desde plataforma | 100,000/mes |

### Objetivos de Negocio

| # | Objetivo | Estrategia |
|---|----------|------------|
| 1 | Generar ingresos recurrentes | Suscripción freemium para clubes, premium para scouts/fanáticos |
| 2 | Ser sostenible desde el año 2 | Tasa de retención de clubes > 70% |
| 3 | Construir data moat | Acumular el dataset más grande de estadísticas del básquet amateur de LATAM |
| 4 | Expandir a otros deportes (v3+) | Apalancar la arquitectura genérica de gestión deportiva |

### Objetivos Técnicos

| # | Objetivo | Criterio |
|---|----------|----------|
| 1 | Offline-first | 100% de funcionalidad sin conexión |
| 2 | Tiempo real | Latencia de estadísticas < 500ms |
| 3 | Streaming | Latencia < 5s en HLS, < 1s en WebRTC |
| 4 | Multiplataforma | Android, iOS, Web, Windows, macOS |
| 5 | Escalabilidad | Soportar 10,000 partidos simultáneos |

## 1.5 No Objetivos

Este documento y el producto que describe explícitamente **no** incluyen:

- **Red social general** — No competimos con Instagram, Twitter ni WhatsApp. La comunicación dentro de Stream Básquet es contextual a la organización deportiva.
- **E-commerce** — No vendemos indumentaria, tickets ni merchandise (aunque podríamos integrarnos).
- **Fitness / entrenamiento personal** — No somos una app de entrenamiento ni reemplazamos a entrenadores personales.
- **Apuestas deportivas** — No incorporamos ni integraremos mecanismos de apuestas.
- **Deportes múltiples en v1/v2** — El dominio está modelado para básquet. La expansión a otros deportes está contemplada para v3+.
- **Reemplazo de sistemas contables** — No gestionamos sueldos, facturación ni contabilidad de clubes.
- **RRHH ni reclutamiento** — No somos una plataforma de búsqueda laboral, aunque scouts pueden descubrir talento a través de estadísticas.

---

# 2. Filosofía

## 2.1 Principios del Producto

### P1. El partido es la unidad atómica

Cada funcionalidad, directa o indirectamente, sirve al partido de básquet. La planilla sirve al partido. La convocatoria sirve al partido. El streaming sirve al partido. Las estadísticas existen porque existen los partidos. Ningún feature debería existir sin una conexión clara con la experiencia del partido.

### P2. Los datos son propiedad de la organización

Los clubes y ligas son dueños de sus datos. Stream Básquets los custodia, los procesa y los presenta, pero la organización puede exportarlos en cualquier momento. No hay vendor lock-in. Los formatos de exportación serán estándar (CSV, JSON, PDF).

### P3. Offline primero, online siempre

El básquet se juega en canchas, no siempre con conectividad. La plataforma debe funcionar sin internet y sincronizar cuando la conexión regrese. Cada acción del usuario se persiste localmente antes de enviarse al servidor.

### P4. El rol define la interfaz

Un coach ve cosas distintas a un fanático. Un árbitro tiene permisos distintos a un directivo. La interfaz se adapta al rol, no al revés. Un usuario con múltiples roles (ej: coach de un equipo y fanático de otro) puede alternar entre vistas.

### P5. Mobile first, multi-platform always

El coach carga la planilla desde su teléfono. El fanático mira el streaming desde su televisor. El directivo revisa reportes desde su laptop. La experiencia se diseña primero para móvil y se expande a las demás plataformas sin perder calidad.

### P6. Consistencia sobre novedad

Preferimos una experiencia predecible y consistente a una innovadora pero confusa. Los patrones de interacción se repiten en toda la plataforma. Si un usuario aprende a crear un equipo, ya sabe cómo crear una categoría, una convocatoria o un torneo.

### P7. El historial es un activo

Cada partido jugado, cada estadística registrada, cada convocatoria enviada construye el historial del jugador y del equipo. Este historial tiene valor creciente: un jugador con 5 años de datos en la plataforma es más valioso que uno con 5 partidos. La persistencia de datos es un requisito no funcional de primer orden.

### P8. Menos es más en cada pantalla

Cada pantalla hace una cosa y la hace bien. Si una pantalla intenta hacer más de tres cosas, se divide. La complejidad se organiza en jerarquías, no se acumula en una sola vista.

## 2.2 Principios UX

### UX1. Progresión natural

El flujo del usuario sigue la progresión natural del básquet: Club → Categoría → Equipo → Jugador → Partido. La navegación refleja esta jerarquía. El usuario nunca se pierde porque la arquitectura de navegación es un mapa conceptual del deporte.

### UX2. Contexto persistente

Cuando un usuario navega al detalle de un jugador, debe saber en todo momento a qué equipo, categoría y club pertenece. El breadcrumb es obligatorio en todas las pantallas de detalle. El contexto no se pierde al navegar.

### UX3. Acción mínima para resultado máximo

Reducir la fricción en las acciones frecuentes. Crear una convocatoria no debería tomar más de 30 segundos. Registrar una planilla no más de 5 minutos. Cada clic innecesario es una fricción que se elimina.

### UX4. Feedback inmediato

Toda acción del usuario tiene feedback visual en menos de 100ms. Las operaciones asíncronas muestran estado (cargando, éxito, error). El usuario nunca se pregunta "¿pasó algo?".

### UX5. Error recovery

Los errores son oportunidades de aprendizaje. Un mensaje de error explica qué pasó, por qué pasó y qué hacer para solucionarlo. Nunca "Error 500" ni mensajes crípticos.

### UX6. Roles y permisos visibles

El usuario siempre sabe qué puede y qué no puede hacer. Las acciones no permitidas están visibles pero deshabilitadas (no ocultas), con un tooltip explicativo.

### UX7. Diseño para la cancha

El contraste, el tamaño de fuente y los targets táctiles están optimizados para uso en condiciones de cancha: luz solar directa, movimiento, distracciones. Los botones son grandes, los textos son legibles, los colores tienen contraste suficiente.

### UX8. Sin curva de aprendizaje para lo básico

Las operaciones fundamentales (ver partidos, consultar estadísticas, seguir un equipo) deben ser intuitivas para un usuario que nunca vio la app. La onboarding es contextual, no una pantalla que se saltea.

## 2.3 Principios Técnicos

### T1. Clean Architecture

Separación estricta en tres capas por feature:

| Capa | Responsabilidad | Dependencias |
|------|----------------|--------------|
| **Domain** | Entidades, repositorios abstractos, casos de uso | Dart puro (sin Flutter) |
| **Data** | Implementaciones, modelos, data sources | Domain + paquetes externos |
| **Presentation** | Widgets, providers, páginas | Domain + Flutter |

### T2. Feature First

El código se organiza por funcionalidad, no por tipo técnico. Cada feature contiene sus tres capas (domain, data, presentation) autocontenidas. Las features se comunican a través de providers globales en `core/` o mediante eventos.

### T3. Composición sobre herencia

Los widgets compartidos se componen, no se heredan. El Design System (tokens de color, tipografía, espaciado, radios, sombras) se aplica por composición, no por jerarquía de clases.

### T4. Estado reactivo

Riverpod 2.x gestiona todo el estado de la aplicación. Los providers son la única fuente de verdad. No hay estado duplicado entre providers y widgets. Los cambios fluyen unidireccionalmente: acción → provider → widget.

### T5. Offline-first con sincronización diferida

Los datos se escriben primero en almacenamiento local (Drift/SQLite). Una cola de sincronización envía los cambios al servidor cuando hay conectividad. Los conflictos se resuelven con last-write-wins.

### T6. Event-driven para tiempo real

Los partidos en vivo se modelan como secuencias de eventos inmutables. El estado del partido (marcador, período, estadísticas) es una proyección de la secuencia de eventos. Esto permite:
- Reproducción de partidos (replay de eventos).
- Trazabilidad completa (cada punto, falta, cambio queda registrado).
- Desacoplamiento entre captura y visualización.

### T7. Navegación declarativa

GoRouter gestiona toda la navegación con rutas declarativas. Las rutas reflejan la jerarquía del dominio. El shell principal usa `StatefulShellRoute.indexedStack` para preservar el estado de cada branch.

### T8. Testing por capas

Cada capa se testea de forma aislada:

| Capa | Tipo de test | Herramienta |
|------|-------------|-------------|
| Domain | Unit tests | flutter_test |
| Data | Unit tests con mocks | mocktail |
| Presentation | Widget tests | flutter_test |
| Integration | Integration tests | integration_test |

---

# 3. Arquitectura Funcional

## 3.1 Módulos

La plataforma se organiza en módulos funcionales. Cada módulo es una feature con sus propias capas de dominio, datos y presentación.

### Módulos Core (infraestructura)

| Módulo | Responsabilidad | Depende de |
|--------|----------------|------------|
| **Config** | Configuración multi-entorno (dev, stg, prod) | — |
| **Theme** | Design tokens (colores, tipografía, espaciado, radios, sombras) | — |
| **Network** | Cliente HTTP con interceptores (auth, error, logger, retry) | Config |
| **Router** | GoRouter con rutas declarativas y StatefulShellRoute | — |
| **Providers** | Providers globales (auth, theme, locale) | — |
| **Errors** | Jerarquía de excepciones de dominio | — |
| **L10n** | Localización (es, en, pt) | — |

### Módulos de Negocio

| Módulo | Estado actual | Prioridad |
|--------|--------------|-----------|
| **Authentication** | ✅ Implementado (login mock) | Core |
| **Splash** | ✅ Implementado | Core |
| **Clubs** | ✅ Implementado (CRUD + categorías + equipos) | Core |
| **Teams** | ✅ Implementado como submódulo de Clubs | Core |
| **Categories** | ✅ Implementado en SB-004.5 | Core |
| **Players** | ⚡ Parcial (solo lectura, sin CRUD) | Alta |
| **Matches** | 📝 Pendiente | Alta |
| **Live Center** | 📝 Pendiente | Alta |
| **Streaming** | 📝 Pendiente | Media |
| **Tournaments** | 📝 Pendiente | Media |
| **Profile** | 📝 Pendiente (página placeholder) | Media |
| **Settings** | 📝 Pendiente (página placeholder) | Baja |
| **Notifications** | 📝 Pendiente | Baja |

## 3.2 Organización

Cada módulo sigue esta estructura:

```
features/{feature}/
├── {feature}.dart                    # Barrel file
├── data/
│   ├── datasources/                  # Fuentes de datos (API, memoria, DB local)
│   ├── models/                       # DTOs con fromJson/toJson
│   ├── mock/                         # Datos mock para desarrollo
│   └── repositories/                 # Implementaciones de repositorios
├── domain/
│   ├── entities/                     # Entidades de dominio
│   ├── repositories/                 # Contratos abstractos
│   └── usecases/                     # Casos de uso (opcional)
└── presentation/
    ├── pages/                        # Pantallas
    ├── providers/                    # Riverpod providers específicos
    └── widgets/                      # Widgets específicos de la feature
```

Los módulos se comunican a través de:

1. **Providers globales** en `core/providers/` (auth, theme, locale).
2. **Repositorios compartidos** (en evaluación: podrían centralizarse en `core/`).
3. **Eventos** (para comunicación desacoplada entre features, futura implementación).

### Reglas de organización

- **Un feature nunca importa directamente de otro feature.** Si necesita datos de otro módulo, accede a través de un provider global o un repositorio compartido.
- **El código compartido entre features** va en `core/` o `shared/`.
- **Los widgets compartidos** (Design System) van en `shared/widgets/` con prefijo `SB`.
- **Cada archivo tiene una única responsabilidad.** Si una clase hace más de una cosa, se divide.

## 3.3 Competencias

Cada módulo de negocio tiene competencias definidas. Un módulo es dueño de sus datos y operaciones.

### Clubs

**Dueño de:** La entidad Club y su ciclo de vida completo.

| Competencia | Descripción |
|-------------|-------------|
| Crear club | Registro de un nuevo club con nombre, nombre corto, ciudad, país |
| Editar club | Modificación de datos del club |
| Eliminar club | Baja lógica o física del club |
| Ver detalle | Visualización de información del club + categorías asociadas |
| Listar clubs | Búsqueda y filtrado de clubs |
| Gestionar miembros | (Futuro) Asignación de usuarios con roles al club |

**No es responsable de:** Gestionar categorías (es responsabilidad del propio módulo Categories, pero Clubs es el contenedor), gestionar equipos, gestionar jugadores.

### Categorías

**Dueño de:** La entidad Category y su ciclo de vida completo.

| Competencia | Descripción |
|-------------|-------------|
| Crear categoría | Registro con nombre, género, rango etario, orden |
| Editar categoría | Modificación de datos |
| Eliminar categoría | Baja (con validación de equipos asociados) |
| Ver detalle | Visualización + equipos asociados |
| Listar por club | Categorías ordenadas por displayOrder |

**No es responsable de:** Gestionar equipos directamente (solo listarlos).

### Equipos

**Dueño de:** La entidad Team y su ciclo de vida completo.

| Competencia | Descripción |
|-------------|-------------|
| Crear equipo | Registro dentro de una categoría y club |
| Editar equipo | Modificación de datos |
| Eliminar equipo | Baja (con validación de jugadores asociados) |
| Ver detalle | Visualización + jugadores asociados |
| Listar por categoría | Equipos filtrados por categoría |
| Gestionar roster | (Futuro) Asignación de jugadores al equipo con números y posiciones |

**No es responsable de:** Gestionar jugadores, gestionar estadísticas.

### Jugadores

**Dueño de:** La entidad Player y su ciclo de vida completo.

| Competencia | Descripción |
|-------------|-------------|
| Crear jugador | Registro con datos personales, posición, número |
| Editar jugador | Modificación de datos |
| Eliminar jugador | Baja |
| Ver perfil | Datos personales + estadísticas de carrera + historial de equipos |
| Listar por equipo | Jugadores filtrados por equipo |
| Buscar jugadores | Búsqueda por nombre, equipo, posición |

**No es responsable de:** Gestionar estadísticas de partido (son competencia de Matches), gestionar convocatorias.

### Convocatorias

**Dueño de:** El proceso de convocatoria (call-up) para partidos y entrenamientos.

| Competencia | Descripción |
|-------------|-------------|
| Crear convocatoria | Seleccionar jugadores de un equipo para un evento |
| Enviar notificación | Notificar a jugadores seleccionados |
| Gestionar respuestas | Confirmar asistencias, registrar ausencias |
| Ver convocatoria | Lista de convocados con estados |
| Historial de convocatorias | Registro histórico de convocatorias por jugador |

**Estado:** 📝 Pendiente de implementación.

### Mesa (Planilla / Scorekeeping)

**Dueño de:** El registro electrónico de la planilla de partido y las estadísticas en vivo.

| Competencia | Descripción |
|-------------|-------------|
| Crear planilla | Selección de equipos, alineación inicial, cuerpo técnico |
| Registrar eventos | Puntos (1, 2, 3), faltas, cambios, tiempos muertos, períodos |
| Validar planilla | Reglas de negocio (máximo 5 faltas, cambios permitidos, etc.) |
| Cerrar planilla | Finalizar partido, calcular estadísticas finales |
| Ver planilla en vivo | Tablero con marcador, tiempo, estadísticas actualizadas |
| Exportar planilla | PDF, CSV, JSON |

**Estado:** 📝 Pendiente de implementación.

### Streaming

**Dueño de:** La transmisión de video en vivo de los partidos.

| Competencia | Descripción |
|-------------|-------------|
| Iniciar transmisión | Configurar stream desde un dispositivo |
| Ver transmisión | Reproductor con soporte HLS y WebRTC |
| Superposición de estadísticas | Estadísticas en vivo sobre el video |
| Multicalidad | Adaptive bitrate (auto, 720p, 1080p) |
| Grabación | Almacenamiento del stream para reproducción posterior |
| Picture-in-picture | Modo PIP en dispositivos móviles |

**Estado:** 📝 Pendiente de implementación.

### Administración

**Dueño de:** La configuración global de la plataforma, usuarios, roles y permisos.

| Competencia | Descripción |
|-------------|-------------|
| Gestionar usuarios | CRUD de usuarios de la plataforma |
| Gestionar roles | Asignación de roles (superAdmin, admin, coach, captain, player, scout, fan) |
| Gestionar permisos | Permisos granular por rol y por contexto (club/equipo) |
| Configuración global | Parámetros de la plataforma |
| Auditoría | Registro de acciones de usuarios |
| Reportes | Reportes administrativos (uso, adopción, etc.) |

**Estado:** 📝 Pendiente de implementación.

---

## 3.4 Matriz de Roles y Competencias

| Competencia | superAdmin | admin | coach | captain | player | scout | fan |
|-------------|:----------:|:-----:|:-----:|:-------:|:------:|:-----:|:---:|
| Gestionar clubs | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Gestionar categorías | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Gestionar equipos | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Gestionar jugadores | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Crear convocatorias | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Registrar planilla | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Ver estadísticas | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Ver streaming | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Ver perfil propio | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Ver perfiles ajenos | ✅ | ✅ | ✅ | ❌ | ❌ | ✅ | ❌ |
| Exportar datos | ✅ | ✅ | ✅ | ❌ | ❌ | ✅ | ❌ |
| Configuración global | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |

---

# 4. Dominio

## 4.1 Entidades

El dominio de Stream Básquet se modela en torno a la jerarquía natural del básquet organizado. Cada entidad es inmutable (usando `Equatable` para comparación por valor) y tiene una representación JSON para serialización.

### Club

```dart
class Club {
  final String id;          // UUID
  final String name;        // Nombre completo (ej: "Club Atlético Buenos Aires")
  final String? shortName;  // Nombre corto (ej: "CABA")
  final String? logoUrl;    // URL del logo
  final String? city;       // Ciudad sede
  final String? country;    // País
}
```

**Reglas de negocio:**
- El nombre es obligatorio (mínimo 2 caracteres).
- El nombre corto es opcional.
- Un club puede tener cero o más categorías.
- Un club puede tener cero o más equipos (a través de categorías).
- La eliminación de un club debe verificar que no tenga categorías activas.

### Category

```dart
class Category {
  final String id;           // UUID
  final String clubId;       // Club al que pertenece
  final String name;         // Nombre (ej: "Primera División", "Sub 21")
  final String? gender;      // Género (Masculino, Femenino, Mixto)
  final int? ageMin;         // Edad mínima (opcional)
  final int? ageMax;         // Edad máxima (opcional)
  final int? displayOrder;   // Orden de visualización
  final bool isActive;       // Activo/Inactivo
}
```

**Reglas de negocio:**
- El nombre es obligatorio.
- `clubId` es obligatorio.
- Si `ageMin` está definido, debe ser >= 0.
- Si `ageMax` está definido, debe ser > `ageMin`.
- Una categoría inactiva no se muestra en la UI por defecto.
- El orden de visualización se define por `displayOrder` ascendente.
- Un club puede tener múltiples categorías, pero no dos con el mismo nombre.
- Una categoría puede tener cero o más equipos.

### Team

```dart
class Team {
  final String id;           // UUID
  final String name;         // Nombre (ej: "SBC Primera")
  final String? clubId;      // Club al que pertenece
  final String? categoryId;  // Categoría a la que pertenece
  final String? logoUrl;     // URL del logo
  final String? shortName;   // Nombre corto (ej: "SBC 1ra")
  final String? branch;      // Rama (Masculino, Femenino, Mixto)
}
```

**Reglas de negocio:**
- El nombre es obligatorio.
- Un equipo pertenece a exactamente un club (a través de `clubId`).
- Un equipo pertenece a exactamente una categoría (a través de `categoryId`).
- Un equipo puede tener cero o más jugadores (en una temporada).
- Un equipo puede tener cero o más cuerpos técnicos (coach, asistente, etc.).
- La rama del equipo (branch) puede diferir del género de la categoría (ej: categoría mixta con equipo femenino).

### Player

```dart
class Player {
  final String id;           // UUID
  final String fullName;     // Nombre completo
  final String? teamId;      // Equipo actual
  final String? position;    // Posición (base, escolta, alero, ala-pivot, pivot)
  final int? number;         // Número de camiseta
  final double? height;      // Altura en cm
  final double? weight;      // Peso en kg
  final String? photoUrl;    // URL de foto
  final DateTime? birthDate; // Fecha de nacimiento
}
```

**Reglas de negocio:**
- `fullName` es obligatorio.
- Un jugador pertenece a un solo equipo por temporada.
- El número de camiseta debe ser único dentro del equipo.
- La posición debe ser uno de los valores definidos (base, escolta, alero, ala-pivot, pivot).

### Partido (diseño futuro)

```dart
class Match {
  final String id;
  final Team localTeam;
  final Team visitorTeam;
  final DateTime date;
  final String? venueId;
  final MatchStatus status;   // scheduled, live, finished, postponed, cancelled
  final MatchScore? score;
  final List<MatchEvent> events;
  final List<Lineup> lineups;
  final List<PlayerStatistic> statistics;
}
```

### Evento de Partido (diseño futuro)

```dart
class MatchEvent {
  final String id;
  final String matchId;
  final EventType type;       // point, foul, substitution, timeout, periodStart, periodEnd
  final String playerId;
  final String? teamId;
  final int period;
  final Duration timestamp;
  final Map<String, dynamic>? metadata;  // Ej: { "points": 3, "foulType": "personal" }
}
```

### Otras entidades (futuras)

| Entidad | Descripción | Prioridad |
|---------|-------------|-----------|
| Coach | Entrenador asociado a un equipo | Media |
| Referee | Árbitro de partido | Baja |
| Lineup | Alineación inicial y suplentes | Alta |
| Venue | Cancha o estadio | Media |
| Tournament | Torneo o liga | Alta |
| Season | Temporada dentro de un torneo | Alta |
| Competition | Competición (liga, copa, amistoso) | Alta |
| CallUp | Convocatoria a un partido o entrenamiento | Alta |
| Notification | Notificación push | Media |
| Subscription | Suscripción del usuario | Media |
| User | Usuario de la plataforma | Core |
| Role | Rol del usuario en un contexto | Core |

## 4.2 Relaciones

### Jerarquía principal

```
User (1) ──── hasRole ────> Role
  │
  ├── administers ────> (1) Club
  │                           │
  │                           ├── has ────> (N) Category
  │                           │               │
  │                           │               ├── has ────> (N) Team
  │                           │               │              │
  │                           │               │              ├── has ────> (N) Player
  │                           │               │              │              │
  │                           │               │              │              └── has ────> (N) PlayerStatistic
  │                           │               │              │
  │                           │               │              ├── has ────> (N) Coach
  │                           │               │              │
  │                           │               │              └── participatesIn ────> (N) Match
  │                           │               │                                       │
  │                           │               │                                       ├── has ────> (N) MatchEvent
  │                           │               │                                       │
  │                           │               │                                       └── has ────> (1) MatchScore
  │                           │               │
  │                           │               └── has ────> (N) CallUp
  │                           │
  │                           └── has ────> (N) Venue
  │
  ├── follows ────> (N) Club
  └── follows ────> (N) Team
```

### Reglas de integridad referencial

| Relación | Tipo | Regla de borrado |
|----------|------|------------------|
| Club → Category | 1:N | Restrict (no eliminar club con categorías activas) |
| Category → Team | 1:N | Restrict (no eliminar categoría con equipos activos) |
| Team → Player | 1:N | SetNull (los jugadores quedan sin equipo al eliminar el equipo) |
| Team → Match | N:M | Cascade (al eliminar equipo, los partidos asociados quedan inválidos) |
| Match → MatchEvent | 1:N | Cascade |
| Player → MatchEvent | 1:N | Restrict |

## 4.3 Diagramas

### Diagrama de Jerarquía de Navegación

```
App Shell (Bottom Navigation)
│
├── /inicio
│   └── Dashboard personalizado según rol
│
├── /clubes
│   ├── /clubes (lista)
│   ├── /clubes/nuevo
│   └── /clubes/:id
│       ├── /clubes/:id/edit
│       ├── /clubes/:id/categorias/nuevo
│       └── /clubes/:id/categorias/:categoryId
│           ├── /edit
│           ├── /equipos/nuevo
│           └── /equipos/:teamId
│               ├── /edit
│               └── /jugadores (futuro)
│                   └── /:playerId (futuro)
│
├── /equipos
│   └── Lista plana de equipos (cross-club)
│
├── /partidos
│   ├── Calendario
│   ├── /nuevo
│   └── /:id
│       ├── /planilla (mesa de control)
│       ├── /estadisticas
│       └── /en-vivo (streaming + estadísticas)
│
├── /en-vivo
│   └── Partidos en vivo actualmente
│
└── /perfil
    ├── Datos personales
    ├── Mis equipos
    ├── Mis estadísticas
    └── Configuración
```

### Diagrama de Flujo de Datos en un Partido

```
Pre-partido:
  Coach → Crea convocatoria → Notifica a jugadores
  Coach → Define alineación inicial
  Árbitro/Planillero → Abre planilla electrónica
  Streaming → Inicia transmisión (opcional)

Durante el partido:
  Planillero → Registra eventos (punto, falta, cambio, tiempo)
  Sistema → Actualiza marcador en tiempo real
  Sistema → Actualiza estadísticas individuales y de equipo
  Streaming → Transmite video con overlay de estadísticas
  Audiencia → Ve partido en vivo con estadísticas

Post-partido:
  Planillero → Cierra planilla
  Sistema → Calcula estadísticas finales
  Sistema → Actualiza historiales de jugadores
  Sistema → Actualiza tabla de posiciones (si aplica)
  Sistema → Distribuye resultados a seguidores
```

### Diagrama de Estados del Partido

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

---

# 5. Roadmap

## 5.1 Fase Alpha (SB-001 a SB-008) — Fundación

**Estado:** En progreso (SB-004.5 completado)

### Objetivo
Establecer la base técnica y los módulos fundamentales de gestión.

### Sprints

| Sprint | Nombre | Estado | Entregables |
|--------|--------|--------|-------------|
| SB-001 | Foundation | ✅ | Estructura del proyecto, dependencias, entry point, routing, localización |
| SB-002 | Design System | ✅ | Tokens de diseño (colores, tipografía, espaciado, radios, sombras, duraciones) |
| SB-003 | Infrastructure | ✅ | Dio client, interceptores, providers globales, manejo de errores |
| SB-004 | Configuration | ✅ | Config multi-entorno, flavors (dev, stg, prod) |
| SB-005 | Domain | ✅ | Entidades de dominio, repositorios abstractos, barrel files |
| SB-006 | App Shell | ✅ | StatefulShellRoute, bottom navigation, 6 branches |
| SB-007 | Local Database | 📝 Pendiente | Drift, esquema SQLite, repositorios offline-first |
| SB-008 | Auth | 📝 Pendiente | Login/logout, auth provider, protección de rutas |

### Criterios de salida de Alpha

- [x] `flutter analyze` pasa sin errores ni warnings nuevos.
- [x] La aplicación arranca en Android, iOS y Web.
- [x] La navegación con bottom navigation funciona en los 6 branches.
- [x] El tema claro/oscuro se aplica globalmente.
- [x] Los 3 idiomas (es, en, pt) cambian correctamente.
- [ ] La autenticación protege las rutas privadas.
- [ ] La base de datos local persiste datos entre sesiones.
- [ ] Los datos mock son reemplazables por datos reales sin cambiar la UI.

## 5.2 Fase Beta (SB-009 a SB-015) — Gestión Deportiva

**Estado:** No iniciada

### Objetivo
Implementar los módulos de gestión deportiva: jugadores, partidos, estadísticas, streaming.

### Sprints

| Sprint | Nombre | Estado | Entregables |
|--------|--------|--------|-------------|
| SB-009 | Dashboard | 📝 | Pantalla de inicio personalizada, próximos partidos, resumen de actividad |
| SB-010 | Clubs | 📝 | CRUD completo, búsqueda, logo upload, gestión de miembros |
| SB-011 | Teams | 📝 | CRUD completo, roster, estadísticas de equipo |
| SB-012 | Players | 📝 | CRUD completo, perfil, estadísticas de carrera, historial |
| SB-013 | Matches | 📝 | CRUD, calendario, planilla electrónica, estadísticas |
| SB-014 | Live Center | 📝 | Partidos en vivo, estadísticas en tiempo real, WebSocket |
| SB-015 | Streaming | 📝 | HLS player, WebRTC, overlay de estadísticas |

### Criterios de salida de Beta

- [ ] Un club real puede gestionar sus equipos y jugadores completamente en la plataforma.
- [ ] Un partido real puede tener su planilla electrónica cargada y estadísticas registradas.
- [ ] Un usuario puede ver estadísticas de un partido en vivo.
- [ ] La transmisión de video funciona con latencia aceptable.
- [ ] Los datos persisten y el historial de jugadores se construye correctamente.
- [ ] Al menos 10 clubes reales están usando la plataforma en beta cerrada.

## 5.3 Fase v1 (SB-016 a SB-024) — Lanzamiento

**Estado:** No iniciada

### Objetivo
Preparar la plataforma para lanzamiento público con los módulos de torneos, notificaciones y administración completos.

### Sprints esperados

| Sprint | Nombre | Entregables |
|--------|--------|-------------|
| SB-016 | Tournaments | CRUD de torneos, temporadas, fixtures, tabla de posiciones |
| SB-017 | Competition Engine | Sistema de puntuación, reglas por competición, desempates |
| SB-018 | Calendar | Calendario integrado con filtros, exportación iCal |
| SB-019 | Notifications | Notificaciones push, in-app, email; preferencias |
| SB-020 | Profile | Perfil de usuario, estadísticas personales, historial de equipos |
| SB-021 | Admin Panel | Gestión de usuarios, roles, permisos, auditoría |
| SB-022 | Reports | Reportes de clubes, jugadores, partidos; exportación PDF/CSV |
| SB-023 | Polish | Performance, accesibilidad, onboarding, empty states, errores |
| SB-024 | Release | App stores, marketing, documentación de usuario, soporte |

### Criterios de salida de v1

- [ ] La plataforma está publicada en Android, iOS y Web.
- [ ] 500 clubes activos usando la plataforma.
- [ ] 50,000 jugadores con historial estadístico.
- [ ] 1,000 partidos transmitidos por mes.
- [ ] Tasa de retención de clubes > 70%.
- [ ] Tiempo de actividad (uptime) > 99.5%.
- [ ] Satisfacción de usuario (NPS) > 40.

## 5.4 Fase v2 (SB-025 en adelante) — Crecimiento

**Estado:** No iniciada

### Objetivo
Escalar la plataforma con features avanzados, inteligencia de datos y expansión geográfica.

### Features planeados

| Feature | Descripción | Prioridad |
|---------|-------------|-----------|
| **Scouting avanzado** | Búsqueda de jugadores por filtros estadísticos, comparativas, rankings | Alta |
| **IA y predicciones** | Predicción de resultados, detección de talento temprano, análisis de rendimiento | Media |
| **Marketplace** | Espacio para que clubes publiquen necesidades (coaches, jugadores) | Baja |
| **Integración con wearables** | Importación de datos de dispositivos GPS, bandas de frecuencia cardíaca | Baja |
| **API pública** | API REST para que terceros consuman datos (con autorización) | Media |
| **White label** | Clubes y ligas pueden tener su propia marca dentro de la plataforma | Baja |
| **App para árbitros** | Flujo dedicado para árbitros: asignación, planilla, reporte de partido | Media |
| **Multi-sport** | Adaptación del dominio para otros deportes (fútbol, vóley, handball) | Baja |
| **Traducción a más idiomas** | Portugués, francés, italiano, alemán | Baja |

### Criterios de salida de v2

- [ ] 2,000 clubes activos.
- [ ] 200,000 jugadores con historial.
- [ ] Presencia en al menos 5 países.
- [ ] API pública con 100+ integraciones de terceros.
- [ ] Expansión a al menos 1 deporte adicional.

---

# 6. Diferenciales

## 6.1 Por qué Stream Básquet es distinto

### D1. Hecho por y para básquet

No somos una plataforma genérica de gestión deportiva adaptada al básquet. Cada feature, cada flujo, cada interacción está diseñada específicamente para el baloncesto. Entendemos que un partido tiene cuartos (no tiempos), que las faltas se acumulan, que hay bonus, que las posiciones son 5 (no 11). Este conocimiento de dominio se refleja en cada pantalla.

**Contraste con:** Aplicaciones de gestión deportiva genéricas que obligan al usuario a adaptar su deporte a la plataforma.

### D2. Streaming + estadísticas en una sola pantalla

Mientras que las plataformas de streaming muestran solo video y las plataformas de estadísticas muestran solo datos, Stream Básquet fusiona ambas experiencias. El espectador ve el partido en vivo con estadísticas superpuestas, sin cambiar de aplicación.

**Contraste con:** Twitch/YouTube (solo video sin estadísticas deportivas), plataformas de estadísticas (solo datos sin video).

### D3. Offline-first real

No es un "cache" ni un "modo offline limitado". Toda la funcionalidad de gestión (crear equipos, registrar jugadores, cargar planillas) funciona sin conexión. La sincronización ocurre en background cuando hay conectividad.

**Contraste con:** La mayoría de las apps deportivas requieren conexión permanente o tienen modo offline muy limitado.

### D4. Historial automático

Cada estadística registrada en cada partido alimenta automáticamente el historial del jugador. Un jugador que usa la plataforma desde categorías formativas hasta primera división tiene su trayectoria completa documentada sin esfuerzo adicional.

**Contraste con:** Planillas de papel o Excel donde los datos se pierden cuando el jugador cambia de club o categoría.

### D5. Jerarquía natural

La navegación refleja la organización real del básquet: Club → Categoría → Equipo → Jugador → Partido. Un usuario que entiende cómo se organiza un club entiende inmediatamente cómo navegar la aplicación.

**Contraste con:** Aplicaciones con menús genéricos (Configuración, Perfil, Notificaciones, etc.) donde la información deportiva está enterrada.

### D6. Rol-driven

Cada usuario ve la plataforma desde la perspectiva de su rol. Un coach ve herramientas de gestión; un fanático ve estadísticas y streaming; un directivo ve reportes y administración. La misma plataforma sirve a todos sin abrumar a ninguno.

**Contraste con:** Aplicaciones que muestran todas las funciones a todos los usuarios, generando ruido y confusión.

### D7. Event-sourcing para partidos

Los partidos se modelan como secuencias de eventos inmutables. Esto permite:
- Reproducir el partido completo desde el primer evento.
- Corregir errores retroactivamente sin perder trazabilidad.
- Calcular estadísticas en tiempo real.
- Sincronizar múltiples dispositivos (mesa de control, streaming, app del fanático).

**Contraste con:** Bases de datos tradicionales donde el estado del partido se sobreescribe y no hay trazabilidad.

### D8. Gratuito para lo esencial

La gestión de club, categorías, equipos y jugadores es gratuita. El streaming y las estadísticas avanzadas son premium. Esto permite que cualquier club, sin importar su presupuesto, pueda digitalizar su gestión.

**Contraste con:** Plataformas que cobran por funcionalidades básicas de gestión, excluyendo a clubes con recursos limitados.

### D9. Data moat

A medida que más clubes y jugadores usan la plataforma, el dataset de estadísticas crece. Este dataset tiene un valor inmenso: permite comparativas, detección de talento, análisis de tendencias y predicciones. Es un activo que se vuelve más valioso con el tiempo.

**Contraste con:** Plataformas donde los datos de cada organización están aislados y no hay valor de red.

### D10. Multiplataforma nativa

No es una web app empaquetada. Es Flutter nativo en Android, iOS, Web, Windows y macOS. Esto significa rendimiento nativo, acceso a APIs del dispositivo (cámara para streaming, sensor de luz para modo cancha, notificaciones push) y experiencia consistente en todas las plataformas.

**Contraste con:** Aplicaciones web responsivas que no tienen acceso a funcionalidades del dispositivo y tienen rendimiento inferior.

---

## 6.2 Matriz Competitiva

| Característica | Stream Básquet | Competidor A (gestión genérica) | Competidor B (streaming) | Competidor C (estadísticas) |
|----------------|:--------------:|:-------------------------------:|:------------------------:|:--------------------------:|
| Gestión de clubes | ✅ Nativo | ✅ Genérico | ❌ | ❌ |
| Categorías deportivas | ✅ Específico | ✅ Genérico | ❌ | ❌ |
| Equipos y roster | ✅ Específico | ✅ Genérico | ❌ | ❌ |
| Perfil de jugador | ✅ Con historial | ✅ Básico | ❌ | ✅ Sin historial |
| Planilla electrónica | ✅ Nativo | ❌ | ❌ | ✅ |
| Estadísticas en vivo | ✅ Event-sourcing | ❌ | ❌ | ✅ |
| Streaming | ✅ Nativo | ❌ | ✅ Solo video | ❌ |
| Streaming + Stats | ✅ Unificado | ❌ | ❌ | ❌ |
| Offline-first | ✅ Total | ❌ | ❌ | ❌ |
| Multiplataforma | ✅ Nativo (6) | ✅ Web | ✅ Web + Mobile | ✅ Web |
| Historial automático | ✅ | ❌ | ❌ | ❌ |
| Rol-driven | ✅ | ❌ | ❌ | ❌ |
| API pública (v2) | ✅ Planeado | ✅ | ❌ | ✅ |
| Gratuito (básico) | ✅ Sí | ❌ | ✅ Parcial | ❌ |

---

## 6.3 Posicionamiento

Stream Básquet se posiciona como:

> **El sistema operativo del básquet.**

No como una app más, sino como la plataforma donde ocurre toda la vida digital de una organización de básquet: desde la gestión diaria hasta la transmisión del partido del sábado, desde la estadística del último encuentro hasta el historial completo de cada jugador.

**Target primario:**
- Clubes de básquet amateur y semiprofesional de LATAM (Argentina, Uruguay, Chile, Paraguay, Perú, Colombia, México).
- Asociaciones y ligas regionales.
- Federaciones provinciales/estatales.

**Target secundario:**
- Scouting y reclutadores.
- Periodistas y medios especializados.
- Fanáticos que quieren seguimiento detallado de sus equipos.

**Target terciario (v2+):**
- Clubes profesionales.
- Ligas escolares y universitarias.
- Otros deportes de cancha (vóley, handball, futsal).

---

## Apéndice A: Glosario

| Término | Definición |
|---------|------------|
| Planilla | Documento oficial del partido que registra alineaciones, eventos y resultado |
| Mesa de control | Equipo de personas (o interfaz) que registra los eventos del partido en tiempo real |
| Convocatoria | Lista de jugadores citados para un partido o entrenamiento |
| Roster | Plantilla completa de jugadores de un equipo en una temporada |
| Alineación | Quinteto inicial de un partido |
| Bonus | Estado en el que un equipo está en penalización por faltas colectivas |
| Período | Cada una de las fracciones en que se divide un partido (cuarto en FIBA, período en NBA) |
| Evento | Acción atómica dentro de un partido (punto, falta, cambio, tiempo muerto) |
| Scouting | Observación y análisis de jugadores para evaluación de talento |
| Feature | Funcionalidad o módulo del producto |
| Sprint | Ciclo de desarrollo de 1-2 semanas con entregables definidos |
| MVP | Minimum Viable Product — versión mínima que entrega valor |
| North Star | Métrica principal que guía las decisiones de producto |

## Apéndice B: Principios de Diseño de Interacción

### Patrones de interacción

| Patrón | Uso | Ejemplo |
|--------|-----|---------|
| Lista → Detalle | Navegación de listado a detalle | Lista de clubes → Detalle del club |
| Formulario con confirmación | Creación/edición con botón Guardar | Crear equipo |
| Acción con confirmación | Eliminación con diálogo de confirmación | Eliminar categoría |
| Pull-to-refresh | Recarga de datos | Lista de partidos |
| Búsqueda incremental | Filtro en tiempo real | Búsqueda de clubes |
| Stepper | Flujo multi-paso | Creación de partido |
| Sheet contextual | Acciones secundarias | Opciones de un equipo |

### Micro-interacciones

| Interacción | Duración | Propósito |
|-------------|----------|-----------|
| Tap en card | 50ms scale 0.97 | Feedback táctil |
| Transición de página | 350ms slide | Continuidad visual |
| Confirmación de acción | 200ms check animation | Satisfacción |
| Error | Vibración + 200ms shake | Alerta no intrusiva |
| Loading en acción | Spinner de 20px | No bloquear la UI |

## Apéndice C: Métricas y KPIs

### KPIs de Producto

| KPI | Fórmula | Target v1 |
|-----|---------|-----------|
| Partidos digitalizados | Partidos con planilla electrónica / total partidos | 80% |
| Clubes activos semanales | Clubes con actividad en los últimos 7 días / total clubes | 60% |
| Jugadores con historial | Jugadores con >= 5 partidos registrados | 50,000 |
| Streaming completion rate | Transmisiones completadas / transmitidas iniciadas | 70% |
| Time-to-planilla | Tiempo desde que se abre la app hasta que se completa una planilla | < 5 min |

### KPIs de Negocio

| KPI | Fórmula | Target año 1 |
|-----|---------|--------------|
| MRR | Ingreso mensual recurrente | $5,000 USD |
| Clubes pagos | Clubes con suscripción premium | 100 |
| CAC | Costo de adquisición de club | $20 USD |
| LTV | Valor de vida del club | $200 USD |
| NPS | Net Promoter Score | > 40 |
| Churn mensual | Clubes que cancelan / total clubes pagos | < 5% |

### KPIs Técnicos

| KPI | Target |
|-----|--------|
| Tiempo de carga inicial | < 2s |
| Tiempo de sincronización offline | < 5s al reconectar |
| Latencia de eventos en vivo | < 500ms |
| Latencia de streaming HLS | < 5s |
| Latencia de streaming WebRTC | < 1s |
| Uptime | 99.5% |
| Cobertura de tests | > 70% |

---

*Este documento es un documento vivo. Se actualiza al final de cada sprint con lecciones aprendidas y ajustes en la visión. La última versión prevalece sobre las anteriores.*

*Stream Básquet — 2026*
