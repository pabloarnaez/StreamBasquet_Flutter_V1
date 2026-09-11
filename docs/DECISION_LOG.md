# Stream Básquet — Decision Log

**Versión:** 1.0  
**Fecha:** 2026-07-28  

---

## Propósito

Este documento registra todas las decisiones importantes de arquitectura, producto y dominio tomadas durante el desarrollo de Stream Básquet. Cada entrada sigue el formato de Architecture Decision Record (ADR) simplificado.

---

## Formato

### 2026-08-05 â€” aislamiento multi-tenant deny-by-default

Se adopta tenant explÃ­cito en contratos y caches, sin fallback; mÃ³dulo habilitado y permiso efectivo se evalÃºan juntos. Memory usa snapshot/rollback y PostgreSQL usa transacciÃ³n, RLS y FKs compuestas. Audit es append-only para clientes. Se acepta temporalmente sÃ³lo la validaciÃ³n remota.

Cada decisión registra:

| Campo | Descripción |
|-------|-------------|
| **DL-NNN** | Identificador único |
| **Fecha** | Cuándo se tomó la decisión |
| **Contexto** | Situación que motivó la decisión |
| **Decisión** | Qué se decidió |
| **Consecuencias** | Impactos positivos y negativos |
| **Estado** | ✅ Aceptada, 🔄 En revisión, ❌ Rechazada |
| **Sprint** | Sprint en que se implementó |

---

## Decisiones de Arquitectura

### DL-001: Clean Architecture por Feature

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos una arquitectura escalable para un producto que crecerá durante años con múltiples módulos y equipos. |
| **Decisión** | Adoptar Clean Architecture con 3 capas por feature: Domain (Dart puro), Data (implementaciones), Presentation (Flutter + Riverpod). |
| **Consecuencias** | (+) Separación clara, testeabilidad, independencia del framework. (-) Mayor cantidad de archivos, curva de aprendizaje. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

### DL-002: Riverpod para Manejo de Estado

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos manejo de estado tipado, reactivo, testeable e independiente del widget tree. |
| **Decisión** | Usar Riverpod 2.x con flutter_riverpod. Providers tipados, auto-dispose, family. |
| **Consecuencias** | (+) Compile-time safety, testing con ProviderContainer, sin BuildContext. (-) Sintaxis verbosa en algunos casos. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

### DL-003: GoRouter para Navegación

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos navegación declarativa con rutas anidadas, protección por autenticación y deep linking. |
| **Decisión** | Usar GoRouter 16.x con StatefulShellRoute.indexedStack para mantener el estado de cada branch. |
| **Consecuencias** | (+) API declarativa, estado preservado, redirect para auth, deep linking nativo. (-) Dependencia externa. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

### DL-004: Material 3 con colorSchemeSeed

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos un sistema de diseño consistente, cross-platform, con tema claro/oscuro. |
| **Decisión** | Usar Material Design 3 con colorSchemeSeed: AppColors.primary para generar paletas armónicas automáticamente. |
| **Consecuencias** | (+) Consistencia visual, temas claro/oscuro automáticos, accesibilidad por defecto. (-) Personalización limitada vs diseño custom. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-002 |

---

### DL-005: Event-Driven para Partidos en Vivo

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Los partidos de básquet generan eventos en tiempo real. Necesitamos trazabilidad y capacidad de replay. |
| **Decisión** | Modelar partidos como secuencias de eventos inmutables (event sourcing). El estado del partido es una proyección de la secuencia de eventos. |
| **Consecuencias** | (+) Trazabilidad completa, replay de partidos, desacoplamiento, escalabilidad. (-) Mayor complejidad inicial. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-005 (diseño) |

---

### DL-006: HLS como Protocolo Principal de Streaming

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos transmitir video en vivo a múltiples plataformas (Android, iOS, Web, Windows, macOS). |
| **Decisión** | Usar HLS como protocolo principal (soportado nativamente en iOS, ExoPlayer, HLS.js en web). WebRTC como complemento para baja latencia (< 1s). |
| **Consecuencias** | (+) Adaptive bitrate, bajo costo de CDN, madurez. (-) Latencia de 5-10s. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-015 (futuro) |

---

### DL-007: Offline First con Sincronización Diferida

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Los partidos se juegan en canchas con conectividad limitada. Necesitamos funcionalidad completa sin conexión. |
| **Decisión** | Escribir datos primero en almacenamiento local (Drift/SQLite). Cola de sincronización envía cambios al servidor cuando hay conexión. |
| **Consecuencias** | (+) Funcionalidad completa offline, mejor UX, resiliencia. (-) Mayor complejidad, posibles conflictos. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-007 (futuro) |

---

### DL-008: Feature First como Estrategia de Organización

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos una organización que facilite encontrar código, escalar con múltiples features y permitir trabajo en paralelo. |
| **Decisión** | Organizar el código por funcionalidad (Feature First). Cada feature contiene sus capas domain, data, presentation. |
| **Consecuencias** | (+) Alta cohesión, bajo acoplamiento, escalabilidad, paralelismo. (-) Comunicación entre features requiere providers globales o eventos. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

## Decisiones de Dominio

### DL-009: Categoría como Entidad Propia entre Club y Equipo

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Originalmente Team tenía un campo `category` (String). Necesitamos una jerarquía formal Club → Categoría → Equipo con reglas de negocio (edad, género, orden). |
| **Decisión** | Crear `Category` como entidad independiente con `id`, `clubId`, `name`, `gender`, `ageMin`, `ageMax`, `displayOrder`, `isActive`. Team reemplaza `category` (String) por `categoryId` (FK a Category). |
| **Consecuencias** | (+) Jerarquía formal, reglas de elegibilidad por edad/género, orden configurable. (-) Migración de datos existentes (mock teams). |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-004.5 |

---

### DL-010: Convocatoria como Entidad Independiente

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | La convocatoria de jugadores para un partido tiene su propio ciclo de vida (creación, notificación, confirmación, registro de asistencia). No es simplemente una lista incrustada en el partido. |
| **Decisión** | Modelar `CallUp` como entidad independiente con estado por jugador (pendiente, confirmado, rechazado, ausente), fecha límite, y notificaciones. |
| **Consecuencias** | (+) Ciclo de vida completo, trazabilidad de asistencia, historial por jugador. (-) Una entidad adicional que gestionar. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-011: Reglamentos Configurables (No Hardcodeados)

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las reglas de juego varían entre FIBA, NBA, NCAA, competencias locales y formativas. Hardcodear reglas FIBA limitaría el producto. |
| **Decisión** | Modelar `Regulation` como entidad configurable por competencia. Cada regla (duración de partido, cantidad de faltas, etc.) es un parámetro. Por defecto se usan reglas FIBA. |
| **Consecuencias** | (+) Adaptable a cualquier competencia, expansión a otros países y reglamentos. (-) Complejidad de implementación, necesidad de UI de configuración. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-012: Partido Inmutable Post-Finalización

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Los resultados de partidos no deben modificarse después de finalizados para garantizar integridad de la competencia. |
| **Decisión** | Una vez que un partido pasa a estado "finalizado", todos sus datos son inmutables. Las correcciones solo se permiten como nuevos eventos de corrección (no edición directa). |
| **Consecuencias** | (+) Integridad de datos, auditabilidad, cumplimiento reglamentario. (-) No se puede corregir un error directamente (hay que agregar corrección). |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-013: Lista de Buena Fe como Requisito Previo a la Convocatoria

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Para garantizar que solo jugadores habilitados participen en partidos, debe existir un registro oficial de jugadores por equipo/temporada. |
| **Decisión** | La Lista de Buena Fe (LBF) es un requisito previo a cualquier convocatoria. Solo jugadores en la LBF pueden ser convocados a un partido. |
| **Consecuencias** | (+) Control de elegibilidad, cumplimiento reglamentario, claridad jurídica. (-) Proceso administrativo adicional al inicio de temporada. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-014: Firma Electrónica con Validez Legal

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las planillas de partido y listas de buena fe tienen valor oficial. Necesitan ser firmadas por los responsables. |
| **Decisión** | Implementar firma electrónica asociada a usuario autenticado con registro de fecha, hora e IP. Los documentos firmados son inmutables y exportables a PDF. |
| **Consecuencias** | (+) Validez legal, eliminación de papel, trazabilidad. (-) Requiere autenticación robusta, cumplimiento de leyes de firma digital. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-015: Rol Driven Interface (La UI se Adapta al Rol)

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | La plataforma sirve a múltiples tipos de usuarios (coach, jugador, fanático, directivo, árbitro) con necesidades muy diferentes. |
| **Decisión** | La interfaz se adapta según el rol del usuario. Un coach ve herramientas de gestión; un fanático ve estadísticas y streaming; un directivo ve reportes. |
| **Consecuencias** | (+) UX personalizada, reduce ruido visual, cada usuario ve lo que necesita. (-) Mayor complejidad de implementación, pruebas multidimensionales. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 (diseño) |

---

### DL-016: Mobile First como Prioridad de Desarrollo

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | La mayoría de los usuarios accederán desde dispositivos móviles, especialmente en contexto de cancha. |
| **Decisión** | Diseñar y desarrollar primero para móvil, luego expandir a tablet y desktop. El layout base es single-column. |
| **Consecuencias** | (+) Mejor UX en el contexto de uso primario, código base optimizado. (-) El diseño desktop requiere adaptación posterior. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

### DL-017: Repository Pattern para Abstracción de Datos

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos poder cambiar la fuente de datos (mock → API → DB local) sin afectar la capa de presentación. |
| **Decisión** | Usar Repository Pattern: cada entidad tiene un repositorio abstracto en Domain y una implementación concreta en Data. Los providers consumen repositorios, nunca data sources directamente. |
| **Consecuencias** | (+) Desacoplamiento total, facilidad de testing (mock repositories), cambio de data source sin afectar UI. (-) Mayor cantidad de archivos (interfaz + implementación). |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-003 |

---

### DL-018: AsyncNotifier para CRUD Operations

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Necesitamos un patrón consistente para operaciones CRUD que permita crear, actualizar, eliminar y auto-refrescar la lista. |
| **Decisión** | Usar `AsyncNotifier` en lugar de `FutureProvider` para listas con CRUD. Cada operación muta el data source e invalida el provider (`ref.invalidateSelf()`), lo que dispara una recarga automática. |
| **Consecuencias** | (+) Patrón consistente (Club, Team, Category usan el mismo patrón), auto-refresh, feedback de estados (loading/error/data). (-) Mayor boilerplate que FutureProvider simple. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-003 |

---

### DL-019: IDs Basados en Timestamp para Datos Mock

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Durante la fase de desarrollo con datos en memoria, necesitamos generar IDs únicos para nuevas entidades. |
| **Decisión** | Usar `DateTime.now().millisecondsSinceEpoch.toString()` como ID temporal para entidades creadas en memoria. |
| **Consecuencias** | (+) Simple, único en el contexto de una sesión, no requiere UUID generator. (-) No es un ID universalmente único, será reemplazado por UUID cuando se implemente persistencia real. |
| **Estado** | ✅ Aceptada (temporal) |
| **Sprint** | SB-003 |

---

### DL-020: Una Pantalla, un Propósito

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las pantallas de detalle tienden a acumular demasiada información, volviéndose difíciles de usar. |
| **Decisión** | Cada pantalla resuelve exactamente una tarea. Si una pantalla necesita hacer más de tres cosas, se divide en pantallas más pequeñas. El ClubDetailPage muestra info del club + categorías; CategoryDetailPage muestra info de categoría + equipos; TeamDetailPage muestra info de equipo + jugadores. |
| **Consecuencias** | (+) UX enfocada, navegación clara, código más mantenible. (-) Mayor cantidad de pantallas, más navegación entre pantallas. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-003 |

---

### DL-021: Navegación Refleja la Jerarquía del Dominio

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las rutas de navegación deben ser intuitivas y reflejar la organización real del básquet. |
| **Decisión** | Las rutas siguen la jerarquía: `/clubes/:id/categorias/:categoryId/equipos/:teamId`. No hay rutas planas que oculten la jerarquía. |
| **Consecuencias** | (+) Navegación intuitiva, breadcrumb automático, URL semántica. (-) Rutas más largas, parámetros anidados. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-004.5 |

---

### DL-022: Género y Rama como Campos Separados

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | La categoría tiene un género (Masculino, Femenino, Mixto) y el equipo tiene una rama (Masculino, Femenino, Mixto). Pueden diferir (ej: categoría mixta con equipo femenino). |
| **Decisión** | Mantener `gender` en Category y `branch` en Team como campos separados. `branch` en Team es opcional; si no se define, hereda de la categoría. |
| **Consecuencias** | (+) Flexibilidad para casos reales donde categoría y equipo tienen géneros diferentes. (-) DUDA: ¿el branch del equipo debería validarse contra el gender de la categoría? Se decide que no, por ahora. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-004.5 |

---

### DL-023: Error Humano en Planilla se Corrige con Evento, No con Edición

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Los operadores de mesa pueden registrar eventos incorrectos. La corrección directa rompe la trazabilidad. |
| **Decisión** | No permitir edición ni eliminación de eventos. Los errores se corrigen agregando un evento de tipo `correction` que referencia al evento original y especifica el valor corregido. El sistema calcula el estado final aplicando todas las correcciones. |
| **Consecuencias** | (+) Trazabilidad completa, auditoría, posibilidad de replay. (-) Mayor complejidad en el cálculo del estado actual. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-024: Temporadas con Fechas, No con Nombres Anuales

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las temporadas pueden tener formatos de nombre diferentes según el país (ej: "2026", "2025-2026", "2025/26"). |
| **Decisión** | Modelar temporada con `startDate` y `endDate`. El nombre es un campo de texto libre para mostrar. El sistema deriva la temporada activa comparando la fecha actual con las fechas de inicio y fin. |
| **Consecuencias** | (+) Flexible para cualquier formato de temporada, soporta hemisferio norte y sur. (-) Validación cruzada entre fechas. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-025: El Club es Dueño de sus Datos, No la Plataforma

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Los clubes deben poder exportar sus datos en cualquier momento sin depender de la plataforma. |
| **Decisión** | Todos los datos son exportables en formatos estándar (CSV, JSON, PDF). No hay vendor lock-in. Los clubes son dueños de sus datos, la plataforma los custodia. |
| **Consecuencias** | (+) Confianza del cliente, cumplimiento legal, libertad de migración. (-) Esfuerzo de desarrollo de exportación, posible menor retención. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-026: Código en Español (Navegación) e Inglés (Código)

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | El público objetivo es LATAM, pero el equipo de desarrollo puede ser internacional y las convenciones de Flutter/Dart son en inglés. |
| **Decisión** | Las rutas de navegación y la UI van en español (`/clubes`, `/partidos`, `/en-vivo`). El código (clases, variables, métodos) va en inglés siguiendo convenciones Dart. Los alias en inglés redirigen a rutas en español (`/dashboard` → `/inicio`). |
| **Consecuencias** | (+) Consistente con el mercado objetivo, código estándar internacional. (-) Duality de idiomas que requiere disciplina. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

### DL-027: Design Tokens como Clases Dart, No como Archivos de Configuración

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Necesitamos acceso a los tokens de diseño desde cualquier parte del código con type safety y autocompletado. |
| **Decisión** | Definir todos los design tokens como clases Dart con constantes estáticas (AppColors, AppTypography, AppSpacing, etc.). No usar archivos JSON, YAML ni XML. |
| **Consecuencias** | (+) Type safety, autocompletado en IDE, facilidad de refactor, sin dependencias externas de parsing. (-) Los cambios de diseño requieren recompilación. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-002 |

---

### DL-028: Múltiples Roles por Usuario

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Un usuario puede ser coach de un equipo y fanático de otro. No debe tener que crear dos cuentas. |
| **Decisión** | Un usuario puede tener múltiples roles, cada uno asociado a un contexto (club, equipo). La interfaz permite alternar entre roles. |
| **Consecuencias** | (+) Flexibilidad, una sola cuenta para todas las actividades. (-) Complejidad en la gestión de permisos y en la UI de selección de rol activo. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 (diseño) |

---

### DL-029: Barrel Files por Feature

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Las importaciones entre archivos del mismo módulo se vuelven complejas a medida que crece el número de archivos. |
| **Decisión** | Cada feature y cada capa dentro de una feature tiene un barrel file (`domain.dart`, `data.dart`, `{feature}.dart`) que exporta todas las entidades, repositorios y widgets públicos. |
| **Consecuencias** | (+) Importaciones más limpias, oculta la estructura interna. (-) Posibles circular dependencies si no se maneja con cuidado. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-001 |

---

### DL-030: Interceptors para Cross-Cutting Concerns en HTTP

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-01 |
| **Contexto** | Autenticación, logging, retry y manejo de errores son concerns transversales a todas las llamadas HTTP. |
| **Decisión** | Implementar 4 interceptors en Dio: AuthInterceptor (token), ErrorInterceptor (mapeo de errores), LoggerInterceptor (debug logging), RetryInterceptor (retry con backoff exponencial). |
| **Consecuencias** | (+) Separación de concerns, reutilización, facilidad de testing. (-) Complejidad de debugging si múltiples interceptors interactúan. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-003 |

---

### DL-031: Prioridad de Sincronización Offline

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Cuando un dispositivo recupera conectividad después de estar offline, pueden acumularse múltiples operaciones pendientes de sincronización. |
| **Decisión** | La prioridad de sincronización es: (1) eventos de partido en vivo (deben enviarse primero para mantener la integridad del marcador), (2) convocatorias y confirmaciones, (3) datos maestros (clubs, categorías, equipos, jugadores). |
| **Consecuencias** | (+) Los datos críticos (marcador) se sincronizan primero, la experiencia de partido en vivo no se pierde. (-) Los datos maestros pueden tener mayor latencia de sincronización. |
| **Estado** | ✅ Aceptada |
| **Sprint** | (futuro) |

---

### DL-032: Sin Dropdowns en SB-004.5 (Campos de Texto Libre)

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | El formulario de categoría necesita campos como género y rango etario. No existe aún un widget SBSelect ni un sistema de opciones configurables. |
| **Decisión** | Usar SBInput de texto libre para género, edad mínima, edad máxima y orden. Los dropdowns tipados se implementarán en un sprint futuro cuando se diseñe el componente SBSelect y se definan los catálogos de opciones. |
| **Consecuencias** | (-) Menos validación, riesgo de datos inconsistentes (ej: "Masculino" vs "MASCULINO" vs "MASC"). (+) Avance rápido sin esperar componentes. |
| **Estado** | ✅ Aceptada (temporal) |
| **Sprint** | SB-004.5 |

---

### DL-033: Navegación con context.go para Subrutas de Equipos

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las rutas de equipos están anidadas bajo categorías, que están bajo clubes. La navegación necesita respetar la jerarquía. |
| **Decisión** | Usar `context.push('/clubes/$clubId/categorias/$categoryId/equipos/${team.id}')` para navegar a detalle de equipo. No usar rutas planas. |
| **Consecuencias** | (+) Jerarquía respetada, breadcrumb automático, URL semántica. (-) Rutas más largas, más parámetros. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-004.5 |

---

### DL-034: EquiposPage Standalone Queda como Deuda Técnica

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Existe una página `/equipos` (EquiposPage) que lista todos los equipos de forma plana sin contexto de categoría. Al introducir la jerarquía Club → Categoría → Equipo, esta página pierde sentido. |
| **Decisión** | Mantener EquiposPage como lista plana temporal. No eliminarla ni modificarla en SB-004.5. Se unificará o deprecará en un sprint futuro cuando se implemente la navegación completa con filtros por club/categoría. |
| **Consecuencias** | (+) No retrasar SB-004.5 con cambios no críticos. (-) Deuda técnica: página que no refleja la jerarquía actual del dominio. |
| **Estado** | ✅ Aceptada (temporal) |
| **Sprint** | SB-004.5 |

---

### DL-035: AsyncNotifier con invalidateSelf en Lugar de StateNotifier con Mutación Directa

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Necesitamos un patrón consistente para CRUD que permita recargar la lista automáticamente después de crear, actualizar o eliminar. |
| **Decisión** | Usar `AsyncNotifier` con `ref.invalidateSelf()` después de cada operación. Esto descarta el estado cacheado y fuerza una recarga desde el data source. No mutar el estado directamente con `state = ...`. |
| **Consecuencias** | (+) Siempre datos frescos del data source, código simple y predecible. (-) Pérdida del estado actual durante la recarga (flash de loading si la operación es lenta). |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-003 |

---

### DL-036: RosterMembership como fuente de verdad de pertenencia

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | `Player.teamId` representa una pertenencia permanente y no permite conservar temporadas ni historial. |
| **Decisión** | Usar Roster → RosterMembership como fuente de verdad de la pertenencia actual e histórica. Mantener `Player.teamId` únicamente por compatibilidad transitoria, sin usarlo en las nuevas consultas de planteles. |
| **Consecuencias** | (+) Historial temporal y una única fuente de verdad. (-) El campo legado requiere una migración y eliminación futura coordinada. |
| **Estado** | ✅ Aceptada (transición) |
| **Sprint** | SB-014 |

---

### DL-038: RosterRules como Domain Service para Reglas de Plantel

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | Las reglas de integridad de un roster (jugador no duplicado, dorsal único, fechas coherentes, temporada cerrada inmutable) son lógica de negocio pura que no pertenece ni a la entidad ni al repositorio. |
| **Decisión** | Crear `RosterRules` como clase estática de dominio (domain service) con métodos `validate()` que retornan `List<String>` de errores. Es el primer domain service del proyecto. Las reglas se verifican en el provider antes de delegar al repositorio. |
| **Consecuencias** | (+) Lógica de negocio testeable de forma aislada (9 tests unitarios en rosters_rules_test.dart), validación centralizada. (-) Nuevo patrón en el proyecto que requiere consistencia futura. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-014 |

---

### DL-039: Temporada autónoma sin Competition (por ahora)

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | El modelo conceptual indica que Season pertenece a Competition. Sin embargo, Competition aún no está implementada y se necesita temporada para Roster. |
| **Decisión** | Season se implementa como entidad autónoma con `competitionId` opcional. No se bloquea el desarrollo de Roster esperando Competition. La asociación se reforzará cuando Competition se implemente en un sprint futuro. |
| **Consecuencias** | (+) SB-014 avanza sin bloqueo. (-) Deuda: algunas temporadas quedarán sin competencia asociada, requerirá migración futura. |
| **Estado** | ✅ Aceptada (temporal) |
| **Sprint** | SB-014 |

---

### DL-037: Trazabilidad de numeración de Temporadas y Planteles

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-28 |
| **Contexto** | El alcance fue autorizado inicialmente como SB-006, que ya identifica históricamente App Shell. El PO reasignó el entregable a SB-014. |
| **Decisión** | El identificador oficial del entregable es SB-014 — Temporadas y Planteles. La rama conserva `feature/sb-006-seasons-rosters`. No se renombran specs ni archivos históricos. |
| **Consecuencias** | (+) Trazabilidad de la autorización y de la rama. (-) `specs/SB-014_LIVE_CENTER.md` mantiene una colisión histórica que debe normalizarse en un sprint documental futuro. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-014 |

---

### DL-040: Corrección de deprecated withOpacity → withValues

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | Flutter 3.x deprecó `withOpacity` en favor de `withValues(alpha:)`. El código usaba `withOpacity` en season_list_page y season_detail_page. |
| **Decisión** | Reemplazar `withOpacity` por `withValues(alpha:)` en todos los archivos. No se introduce una función helper porque el cambio es directo y las ocurrencias son pocas. |
| **Consecuencias** | (+) Código compatible con Flutter 3.x sin deprecation warnings. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-015 |

---

### DL-041: AI Governance Pack como normativa obligatoria

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | El proyecto es asistido por agentes de IA. Sin reglas formales, cada agente opera con criterio propio, generando inconsistencias. |
| **Decisión** | Incorporar 12 archivos normativos en la raíz del proyecto (`AGENTS.md`, `AI_MEMORY.md`, `CONTEXT.md`, `SCOPE.md`, `RULES.md`, `SPRINT_TEMPLATE.md`, `SPRINT_AUDIT.md`, `DECISIONS_TEMPLATE.md`, `CHANGE_LOG.md`, `INCIDENT_LOG.md`, `QUALITY_GATE.md`, `RELEASE_CHECKLIST.md`). Todo agente debe leer `AGENTS.md` antes de modificar cualquier archivo. |
| **Consecuencias** | (+) Comportamiento predecible de agentes IA, calidad mínima garantizada, trazabilidad de decisiones. (-) 12 archivos nuevos que requieren mantenimiento. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-015 |

---

### DL-042: Eliminación de dead code (home_page.dart)

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | `home_page.dart` era una página no utilizada (sin imports activos desde ningún otro archivo). La página real de inicio es `inicio_page.dart`. |
| **Decisión** | Eliminar `home_page.dart` y su import en `app_router.dart`. No se requiere migración porque ningún flujo dependía de ella. |
| **Consecuencias** | (-) Código muerto eliminado. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-015 |

---

### DL-043: Competition y Tournament como entidades placeholder sin implementación

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | Las entidades `Competition` y `Tournament` existen en `domain/entities/` pero no tienen DataSources, repositorios, mocks, providers ni UI. Son código esqueleto sin funcionalidad. |
| **Decisión** | Mantener las entidades como placeholder para diseño futuro. Documentar explícitamente que son dead code hasta que se implemente Competition/Tournament CRUD. No eliminar porque el modelo conceptual las requiere. |
| **Consecuencias** | (+) Sirven como referencia del modelo deseado. (-) Peso muerto hasta su implementación. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-015 |

---

### DL-044: Match como entidad central con estado tipado y reglas centralizadas

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | La entidad Match legacy usaba `status` como String libre, sin `seasonId`, sin reglas de transición. No permitía validaciones de dominio. |
| **Decisión** | Reemplazar Match por entidad completa con `MatchStatus` enum (6 estados), `MatchRules` centralizado con 14 reglas, transiciones validadas y datasource en memoria. Mantener el nombre `Match` (colisión con `dart:core` es irrelevante porque el import local prevalece). |
| **Consecuencias** | (+) Reglas de negocio testeables (23 tests), estados sin strings mágicos, código preparado para convocatorias. (-) 5 nuevas infos de estilo. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-016 |

---

### DL-045: Reprogramación cambia Postponed → Scheduled automáticamente

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | Un partido pospuesto que se reprograma debe volver al estado "Programado" para poder iniciarse. La transición postponed → scheduled es válida en las reglas. |
| **Decisión** | `MatchRules.rescheduleMatch()` cambia automáticamente postponed → scheduled, evitando que el usuario tenga que hacer dos transiciones. |
| **Consecuencias** | (+) UX simplificada, flujo lógico. (-) Comportamiento implícito (documentado en regla). |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-016 |

---

### DL-046: Validación de temporada completada difiere a provider layer

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | `MatchRules` no tiene acceso a `Season` ni `SeasonRepository`. Validar que la temporada no esté completada/archivada requiere inyectar la temporada en cada regla. |
| **Decisión** | La validación se realiza en el provider (`MatchListNotifier`) antes de crear/editar. Se difiere a SB-017 la decisión de inyectar Season en MatchRules o mantener la validación en el provider. |
| **Consecuencias** | (-) Validación parcialmente distribuida. (-) Posible bypass si alguien usa el repository directamente sin provider. |
| **Estado** | ✅ Aceptada (temporal) |
| **Sprint** | SB-016 |

---

### DL-047: Design System semántico con adopción incremental

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | Los widgets compartidos y tokens legacy necesitaban una API coherente sin bloquear el desarrollo ni migrar pantallas completas. |
| **Decisión** | Crear `lib/core/design_system/` con tokens semánticos, temas Material 3, componentes base y catálogo interno. Mantener `AppTheme` como fachada compatible y migrar consumidores de forma incremental. |
| **Consecuencias** | (+) API tipada, light/dark, accesibilidad y adopción segura. (-) Convivencia temporal con `lib/core/theme` y `lib/shared/widgets`. |
| **Estado** | ✅ Aceptada |
| **Sprint** | DS-001 |

---

## Resumen de Decisiones

| DL | Título | Sprint | Estado |
|----|--------|--------|--------|
| 001 | Clean Architecture por Feature | SB-001 | ✅ |
| 002 | Riverpod para Manejo de Estado | SB-001 | ✅ |
| 003 | GoRouter para Navegación | SB-001 | ✅ |
| 004 | Material 3 con colorSchemeSeed | SB-002 | ✅ |
| 005 | Event-Driven para Partidos en Vivo | SB-005 | ✅ |
| 006 | HLS como Protocolo Principal de Streaming | SB-015 | ✅ |
| 007 | Offline First con Sincronización Diferida | SB-007 | ✅ |
| 008 | Feature First como Estrategia | SB-001 | ✅ |
| 009 | Categoría como Entidad Propia | SB-004.5 | ✅ |
| 010 | Convocatoria como Entidad Independiente | SB-017 | ✅ |
| 011 | Reglamentos Configurables | futuro | ✅ |
| 012 | Partido Inmutable Post-Finalización | SB-016 | ✅ |
| 013 | Lista de Buena Fe como Requisito Previo | futuro | ✅ |
| 014 | Firma Electrónica con Validez Legal | futuro | ✅ |
| 015 | Rol Driven Interface | SB-001 | ✅ |
| 016 | Mobile First como Prioridad | SB-001 | ✅ |
| 017 | Repository Pattern | SB-003 | ✅ |
| 018 | AsyncNotifier para CRUD | SB-003 | ✅ |
| 019 | IDs Basados en Timestamp (temporal) | SB-003 | ✅ |
| 020 | Una Pantalla, un Propósito | SB-003 | ✅ |
| 021 | Navegación Refleja Jerarquía del Dominio | SB-004.5 | ✅ |
| 022 | Género y Rama como Campos Separados | SB-004.5 | ✅ |
| 023 | Error Humano se Corrige con Evento | futuro | ✅ |
| 024 | Temporadas con Fechas | SB-014 | ✅ |
| 025 | Club es Dueño de sus Datos | futuro | ✅ |
| 026 | Código en Español e Inglés | SB-001 | ✅ |
| 027 | Design Tokens como Clases Dart | SB-002 | ✅ |
| 028 | Múltiples Roles por Usuario | SB-001 | ✅ |
| 029 | Barrel Files por Feature | SB-001 | ✅ |
| 030 | Interceptors para HTTP Cross-Cutting | SB-003 | ✅ |
| 031 | Prioridad de Sincronización Offline | futuro | ✅ |
| 032 | Sin Dropdowns en SB-004.5 (temporal) | SB-004.5 | ✅ |
| 033 | Navegación con push para Subrutas | SB-004.5 | ✅ |
| 034 | EquiposPage como Deuda Técnica | SB-004.5 | ✅ |
| 035 | AsyncNotifier con invalidateSelf | SB-003 | ✅ |
| 036 | RosterMembership como fuente de verdad | SB-014 | ✅ |
| 037 | Trazabilidad de numeración de Temporadas y Planteles | SB-014 | ✅ |
| 038 | RosterRules como Domain Service | SB-014 | ✅ |
| 039 | Temporada autónoma sin Competition | SB-014 | ✅ |
| 040 | Corrección withOpacity → withValues | SB-015 | ✅ |
| 041 | AI Governance Pack como normativa | SB-015 | ✅ |
| 042 | Eliminación de dead code (home_page) | SB-015 | ✅ |
| 043 | Competition/Tournament placeholder | SB-015 | ✅ |
| 044 | Match con estado tipado y reglas centralizadas | SB-016 | ✅ |
| 045 | Reprogramación postponed → scheduled | SB-016 | ✅ |
| 046 | Validación temporada completada en provider | SB-016 | ✅ |
| 047 | Design System semántico con adopción incremental | DS-001 | ✅ |
| 048 | Mesa de Control basada en snapshots y eventos | SB-018 | ✅ |
| 049 | Eventos públicos como proyección reconciliable | SB-019 | ✅ |
| 050 | Remote Sync como proyección idempotente con outbox | SB-020 | ✅ |
| 051 | Adopción de Master Plan MVP v1.0 | SB-020 | ✅ |
| 052 | Definición del alcance comercial MVP | SB-020 | ✅ |
| 053 | Separación entre MVP y post-MVP | SB-020 | ✅ |
| 054 | Estrategia multi-tenant con Supabase | SB-020 | ✅ |
| 055 | Priorización web-first para MVP | SB-020 | ✅ |
| 056 | Supabase como backend con RLS multi-tenant | SB-021 | ✅ |
| 057 | Auditoría centralizada como feature independiente | SB-021 | ✅ |
| 058 | SQL versionado como fuente de verdad del schema | SB-021 | ✅ |
| 059 | Exclusión de supabase_flutter como dependencia directa | SB-021 | ✅ |
| 060 | Auth como feature tipada sin SDK de Supabase | SB-022 | ✅ |
| 061 | Autorización deny-by-default con matriz roles → permisos | SB-022 | ✅ |
| 062 | Guard de rutas centralizado y testeable | SB-022 | ✅ |

---

*Este documento es un documento vivo. Nuevas decisiones se agregan a medida que surgen. Las decisiones pueden ser revisitadas y modificadas si el contexto cambia.*

*Stream Básquet — 2026*

### DL-047: Convocatoria referencia RosterMembership

| Campo | Valor |
|-------|-------|
| **Fecha** | 2026-07-29 |
| **Contexto** | La convocatoria necesita preservar pertenencia y dorsal de la temporada sin depender de Player.teamId. |
| **Decisión** | ConvocationPlayer referencia una RosterMembership activa y copia su dorsal. La convocatoria es única por partido y roster, con estados draft, confirmed y locked. |
| **Consecuencias** | (+) Fuente de verdad temporal consistente. (+) Snapshot listo para Mesa. (-) El cupo máximo sigue siendo configuración futura. |
| **Estado** | Aceptada |
| **Sprint** | SB-017 |

---

### DL-048: Mesa de Control basada en snapshots y eventos

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-29 |
| **Contexto** | La operación no puede cambiar si el plantel vivo se edita durante un partido. |
| **Decisión** | Crear una sesión única desde dos Convocation locked, preservar snapshots, usar reloj inyectable y registrar correcciones/undo como eventos. Finished es inmutable. |
| **Consecuencias** | (+) Operación reproducible y auditable. (-) Persistencia y sincronización quedan pendientes. |
| **Estado** | Aceptada |
| **Sprint** | SB-018 |

---

### DL-049: Eventos públicos como proyección reconciliable

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-29 |
| **Contexto** | Clientes públicos necesitan marcador y eventos sin acceder a mutaciones operativas. |
| **Decisión** | Proyectar MatchEvent a PublicMatchEvent, conservar sourceSequence, asignar publicSequence compacta y recuperar gaps mediante rebuild. Finished cierra el feed. |
| **Consecuencias** | (+) Separación y trazabilidad. (+) Adaptable a backend remoto. (-) El transporte y la persistencia siguen pendientes. |
| **Estado** | Aceptada |
| **Sprint** | SB-019 |

---

### DL-050: Remote Sync como proyección idempotente con outbox

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | El feed público debe tolerar desconexiones y acks inciertos sin duplicar eventos ni modificar Mesa de Control. |
| **Decisión** | Transportar únicamente la proyección de `LiveMatchRepository` mediante envelopes schema `v1`, identidad determinista, outbox, cursor y reconciliación. El remoto es derivado y reemplazable. |
| **Consecuencias** | (+) Recuperación offline e idempotencia testeable. (+) Backend futuro desacoplado. (-) Persistencia y transporte actuales son simulados. |
| **Estado** | Aceptada |
| **Sprint** | SB-020 |

---

### DL-051: Adopción de Master Plan MVP v1.0

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | El proyecto había completado 20 sprints sin un documento único que definiera la visión completa del producto, el alcance del MVP, la estrategia de comercialización y el roadmap hacia el piloto. |
| **Decisión** | Crear `docs/MASTER_PLAN_V1.md` como documento oficial de visión, alcance, arquitectura, modelo de datos, seguridad, offline, UX, métricas y roadmap. Todo sprint futuro debe referenciar este plan. |
| **Consecuencias** | (+) Visión unificada para todos los agentes. (+) Roadmap claro hasta el piloto. (-) Documentación adicional que debe mantenerse actualizada. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-020 |

---

### DL-052: Definición del alcance comercial MVP

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | No existía una definición clara de quiénes serían los primeros clientes, qué plan comercial ofrecer ni cuándo se consideraría el MVP terminado. |
| **Decisión** | Clientes iniciales: clubes, ligas pequeñas, torneos privados, colegios. Planes: piloto, club, liga. MVP terminado cuando una organización pueda completar el ciclo completo sin intervención técnica. |
| **Consecuencias** | (+) Criterio objetivo de finalización de MVP. (+) Enfoque comercial definido. (-) Requiere validación con clientes reales. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-020 |

---

### DL-053: Separación entre MVP y post-MVP

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | Funcionalidades como streaming de video, estadísticas avanzadas, IA, scouting y marketplace competían por prioridad con el core deportivo. |
| **Decisión** | Excluir del MVP: streaming de video, overlays avanzados, estadísticas individuales completas, quintetos, sustituciones, IA, scouting, marketplace, hardware, app nativa y pagos automáticos. Estas funcionalidades se documentan como post-MVP. |
| **Consecuencias** | (+) Enfoque en el core deportivo. (-) Expectativas diferidas para ciertos stakeholders. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-020 |

---

### DL-054: Estrategia multi-tenant con Supabase como backend recomendado

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | El MVP requiere aislamiento de datos por organización, autenticación y persistencia. No hay backend ni base de datos implementados actualmente. |
| **Decisión** | Adoptar arquitectura multi-tenant con `organization_id` en todas las tablas institucionales. Supabase (PostgreSQL, Auth, RLS, Realtime) es la alternativa recomendada para acelerar el MVP. NestJS + PostgreSQL + Docker queda como alternativa. |
| **Consecuencias** | (+) Acelera desarrollo de backend. (+) RLS nativo para tenant isolation. (-) Vendor lock-in parcial con Supabase. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-020 |

---

### DL-055: Priorización web-first para MVP

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | Históricamente el proyecto priorizó mobile-first. El MVP necesita llegar a oficiales de mesa, entrenadores y administrativos que usarán la plataforma desde navegador. |
| **Decisión** | El MVP prioriza web responsive como plataforma objetivo. Flutter web es el vehículo. La app nativa (iOS/Android nativo) queda post-MVP. |
| **Consecuencias** | (+) Mayor alcance en escritorio. (+) Menos fragmentación de plataforma. (-) Flutter web tiene limitaciones en scroll y renderizado comparado con nativo. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-020 |

---

### DL-056: Supabase como backend con RLS multi-tenant

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | El MVP requiere persistencia, autenticación y tenant isolation. La arquitectura actual usa datasources en memoria. |
| **Decisión** | Adoptar Supabase (PostgreSQL, Auth, RLS) como backend. Crear migraciones SQL versionadas, RLS por `organization_id`, y datasources Supabase intercambiables con Memory. |
| **Consecuencias** | (+) Schema versionado. (+) RLS nativo. (+) Datasources intercambiables según entorno. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-021 |

---

### DL-057: Auditoría centralizada como feature independiente

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | No existía registro centralizado de acciones administrativas. |
| **Decisión** | Crear feature `audit` con AuditEntry, repositorio abstracto, datasources Memory (dev) y Supabase (prod). |
| **Consecuencias** | (+) Trazabilidad completa. (-) Overhead en operaciones de alta frecuencia. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-021 |

---

### DL-058: SQL versionado como fuente de verdad del schema

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | Las entidades Dart definen el modelo sin una representación única de base de datos. |
| **Decisión** | Las migraciones SQL en `supabase/migrations/` son la fuente de verdad del schema. Versionadas por timestamp, idempotentes. |
| **Consecuencias** | (+) Schema portable y explícito. (+) Entidades Dart deben reflejar migraciones. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-021 |

---

### DL-060: Auth como feature tipada sin SDK de Supabase

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-31 |
| **Contexto** | El MVP requiere autenticación (login, logout, sesiones) pero se mantiene DL-059 (sin supabase_flutter). |
| **Decisión** | Crear la feature `authentication` con dominio tipado (AuthUser, AuthSession, UserProfile, AuthStatus, SessionStatus, AuthFailureType, AuthException), contrato AuthRepository, datasources Memory (por defecto) y Supabase (vía RemoteAuthClient abstraído, sin SDK), aplicación (AuthController, providers, auditoría de acceso) y presentación (login, forgot password, session expired). |
| **Consecuencias** | (+) Errores tipados para UI. (+) Tests sin SDK. (+) Swap a Supabase real sin cambiar dominio. (-) Integración productiva del SDK queda pendiente. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-022 |

---

### DL-061: Autorización deny-by-default con matriz roles → permisos

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-31 |
| **Contexto** | No existía modelo de roles ni permisos; la operación usaba datos legados de `Player.teamId`. |
| **Decisión** | Crear la feature `authorization`: catálogo central de permisos (~36), 8 roles de sistema, matriz explícita rol → permisos con política deny-by-default, AuthorizationService, repositorios de dominio y datasources Memory. `super_admin` se trata como bypass en los guards, no en la matriz. `OrganizationMembership` es la fuente de verdad de la relación usuario ↔ organización (RosterMembership sigue siendo fuente de verdad para pertenencia deportiva). |
| **Consecuencias** | (+) Permisos explícitos y testeables. (+) Guards sin lógica en widgets. (-) Datasources Memory requieren migración a Supabase en SB-023. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-022 |

---

### DL-062: Guard de rutas centralizado y testeable

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-31 |
| **Contexto** | El router no protegía rutas; la navegación dependía de cada página. |
| **Decisión** | Implementar `resolveAuthRedirect` como función pura en `auth_redirect.dart` (rutas públicas, estado de auth, organización activa y permisos por ruta), usar `routerRefresh` como `refreshListenable`, un `routerContainer` global (ProviderContainer) y `UncontrolledProviderScope` en `main.dart`. |
| **Consecuencias** | (+) Redirect testeable y sin estado. (+) UI se refresca al cambiar auth/organización. (-) Las páginas que abren con router en tests requieren el container global. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-022 |

| Campo | Valor |
|---|---|
| **Fecha** | 2026-07-30 |
| **Contexto** | SB-021 crea infraestructura preparada para Supabase pero el SDK real (supabase_flutter) no está en pubspec.yaml. La arquitectura debe decidir si agregarlo ahora o mantener abstracciones. |
| **Decisión** | **Opción A — sin dependencia**: la arquitectura compila sin supabase_flutter. Todos los contratos usan abstracciones propias (SupabaseClientProvider, SupabaseDatasourceHelper). El SDK se integrará en un sprint posterior cuando se requiera conexión productiva. Los datasources Memory son el backend por defecto en tests y desarrollo. |
| **Consecuencias** | (+) Menor acoplamiento. (+) Tests sin SDK nativo. (+) Flexibilidad para cambiar de backend. (-) Implementaciones Supabase reales no funcionales hasta agregar SDK. (-) Migración futura requiere validación de compatibilidad. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-021 |
# DL-056 — Aislamiento multi-tenant deny-by-default

Se adopta `OrganizationMembership` como autorización del tenant activo, `organizationId` explícito en recursos institucionales, validación central cross-tenant y RLS/FKs compuestas como barrera final. No existe fallback silencioso a otro tenant. La validación en Supabase remoto queda como gate operativo previo a producción.

---

### DL-063: Activación de la integración Supabase (SB-025.2A)

| Campo | Valor |
|---|---|
| **Fecha** | 2026-09-11 |
| **Contexto** | DL-059 (SB-021) excluyó `supabase_flutter` y anticipó un sprint posterior de integración cuando la conexión productiva lo exija. SB-025.2A es ese sprint: la app necesita auth y tenant context reales. |
| **Decisión** | Agregar `supabase_flutter ^2.17.2` confinando el SDK a `lib/core/supabase/**` y a los clientes remotos específicos. `SupabaseClientProvider.initialize()` (PKCE, idempotente, sin fallos en ausencia de config), `SupabaseRemoteStore` como implementación de `OrganizationRemoteGateway`/`MembershipRemoteGateway`, repos Supabase elegidos por providers cuando el cliente está disponible, y estado explícito `AppBackendStatus.error` en producción sin configuración (guard del router a `ConfigurationErrorPage`). Los datasources Memory siguen siendo el backend por defecto en desarrollo/tests (`degraded`). |
| **Consecuencias** | (+) Auth y tenant context reales sin romper la matriz de SB-021/023. (+) Preservación de la degradación controlada a memoria en dev/tests. (+) Mappers y error-mapper puros y testeables. (-) Escrituras de membresías quedan `UnsupportedError` hasta SB-025.2B. (-) Se suma la migración V7 del settings canónico. |
| **Estado** | ✅ Aceptada |
| **Sprint** | SB-025.2A |
