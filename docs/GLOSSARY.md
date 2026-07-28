# Stream Básquet — Glossary

**Versión:** 1.0  
**Fecha:** 2026-07-28  

---

## Propósito

Este glosario define todos los términos utilizados en el dominio de Stream Básquet. Sirve como referencia única para desarrolladores, diseñadores, product managers y stakeholders. Los términos están organizados alfabéticamente por categoría.

---

## A

**Alero (SF — Small Forward)**
Posición de básquet. Jugador versátil, generalmente anota desde media distancia y juega en los extremos de la cancha. Es el tercera posición (Small Forward).

**Ala-pívot (PF — Power Forward)**
Posición de básquet. Jugador de juego interior, especialista en rebotes y anotación cerca del aro. Es la cuarta posición (Power Forward).

**Alineación (Lineup)**
Conjunto de 5 jugadores que inician un partido. También llamando "quinteto inicial".

**App Shell**
Estructura de navegación principal de la aplicación que incluye el bottom navigation (o NavigationRail en desktop) y mantiene el estado de cada branch.

**Arcón**
Término coloquial para el área restringida (pintura) debajo del aro.

**Árbitro (Referee)**
Oficial encargado de hacer cumplir las reglas durante el partido. En FIBA son 3 árbitros; en competencias menores pueden ser 2 o 1.

**Asistencia (Assist)**
Estadística: pase que directamente habilita a un compañero a anotar.

---

## B

**Backcourt**
Mitad de la cancha defendida por un equipo. También se refiere a los jugadores que juegan en el perímetro (base y escolta).

**Badge**
Indicador visual sobre un icono o elemento que comunica estado o cantidad (ej: badge "En Vivo" con punto verde pulsante).

**Barrel File**
Archivo Dart que reexporta múltiples módulos de un directorio para simplificar las importaciones. Ej: `domain.dart` exporta todas las entidades y repositorios del dominio.

**Base (PG — Point Guard)**
Posición de básquet. Director de juego, responsable de manejar el balón, organizar las jugadas y distribuir el juego. Es la primera posición (Point Guard).

**Bloqueo (Block)**
Estadística: acción defensiva donde un jugador desvía legalmente un tiro del oponente.

**Bonus**
Estado en el que un equipo acumuló suficientes faltas en un cuarto (4 en FIBA) para que el oponente reciba 2 tiros libres por cada falta defensiva adicional.

**Bottom Navigation**
Barra de navegación inferior con iconos y labels que permite cambiar entre las secciones principales de la aplicación.

**Bounce Pass**
Tipo de pase donde el balón rebota en el piso antes de llegar al receptor.

**Breadcrumb**
Ruta de navegación jerárquica que muestra la ubicación actual del usuario (ej: "Clubes > Stream Básquet > Primera División").

---

## C

**Cambio (Substitution)**
Acción de reemplazar un jugador en cancha por otro del banco.

**Cancha (Court)**
Superficie de juego donde se desarrolla el partido de básquet. Dimensiones FIBA: 28m x 15m.

**Categoría (Category)**
Clasificación deportiva dentro de un club que agrupa equipos según edad, género o nivel competitivo. Ej: "Primera División", "Sub 21", "U19".

**Chip**
Componente UI pequeño con forma de píldora que muestra un estado, etiqueta o categoría. Usa `AppRadius.full` y colores semánticos con opacidad 12%.

**Club**
Organización deportiva que posee categorías, equipos y jugadores. Es la entidad raíz de la jerarquía deportiva.

**Coach (Entrenador)**
Persona responsable de dirigir, entrenar y gestionar un equipo. Puede ser asistido por uno o más asistentes.

**Competencia (Competition)**
Marco organizativo donde se desarrollan los partidos. Puede ser una liga, copa, torneo, hexagonal, etc. Es creada y gestionada por una federación.

**Convocatoria (Call-up)**
Proceso mediante el cual el cuerpo técnico selecciona jugadores para un partido o entrenamiento específico. Tiene estados por jugador: pendiente, confirmado, rechazado, ausente.

**Cuarto (Quarter)**
Cada uno de los 4 períodos en que se divide un partido de básquet FIBA. Duración estándar: 10 minutos.

**Cuerpo Técnico (Staff)**
Conjunto de personas responsables del equipo: coach principal, asistentes, preparador físico, kinesiólogo, etc.

---

## D

**Dashboard**
Pantalla de inicio personalizada que muestra un resumen de la actividad del usuario según su rol.

**Data Source**
Capa de acceso a datos en la arquitectura Clean. Puede ser remota (API), local (SQLite/Drift) o en memoria (mock).

**Deep Link**
Enlace que navega directamente a una pantalla específica dentro de la aplicación.

**Design Token**
Valor atómico de diseño (color, tipografía, espaciado, radio, sombra, duración) definido como constante en el sistema de diseño.

**Descalificante (Disqualifying Foul)**
Falta grave que resulta en la expulsión inmediata del jugador por el resto del partido.

**Display Order**
Campo numérico que define el orden de visualización de categorías, equipos u otras entidades en listas y menús.

**Domain**
Capa más interna de Clean Architecture. Contiene entidades, repositorios abstractos y casos de uso. No tiene dependencias de Flutter ni paquetes externos.

**Drift**
ORM reactivo para Flutter con soporte para SQLite. Tecnología propuesta para la base de datos local offline-first.

---

## E

**Elegibilidad**
Condición que determina si un jugador puede participar en un partido según su edad, género, documentación y estado reglamentario.

**Empty State**
Estado de una pantalla cuando los datos se cargaron correctamente pero no hay elementos que mostrar. Incluye icono, mensaje y acción sugerida.

**Entidad (Entity)**
Objeto de negocio del dominio con identidad única. Las entidades son inmutables y se comparan por valor (Equatable).

**Equipo (Team)**
Unidad deportiva que compite en una categoría específica dentro de un club. Tiene jugadores, cuerpo técnico y participa en partidos.

**Error State**
Estado de una pantalla cuando falla la carga de datos. Incluye mensaje descriptivo y botón "Reintentar".

**Escolta (SG — Shooting Guard)**
Posición de básquet. Jugador especializado en anotación externa (tiros de 3 puntos y media distancia). Es la segunda posición (Shooting Guard).

**Evento (Match Event)**
Acción atómica dentro de un partido: punto, falta, cambio, tiempo muerto, inicio/fin de período, etc. Los eventos son inmutables y tienen timestamp.

**Event Sourcing**
Patrón arquitectónico donde el estado actual se deriva de una secuencia de eventos inmutables. Usado para modelar partidos en vivo.

---

## F

**Falta (Foul)**
Infracción a las reglas que involucra contacto ilegal o conducta antideportiva.

**Falta Antideportiva (Unsportsmanlike Foul)**
Falta por contacto excesivo o innecesario. Se sanciona con 2 tiros libres + posesión.

**Falta Técnica (Technical Foul)**
Falta por conducta antideportiva sin contacto (protestas, lenguaje inapropiado). Se sanciona con 1 tiro libre + posesión.

**Feature First**
Estrategia de organización de código donde el código se agrupa por funcionalidad, no por tipo técnico.

**Federación (Federation)**
Entidad rectora del básquet en un ámbito geográfico. Responsable de organizar competencias, emitir reglamentos y gestionar afiliaciones.

**FIBA**
Fédération Internationale de Basketball. Organismo rector internacional del básquet. Define las reglas base del deporte.

**Firma Electrónica**
Registro digital que valida un documento oficial (planilla, lista de buena fe). Asociada a un usuario autenticado con fecha, hora e IP.

**Frontcourt**
Mitad de la cancha ofensiva. También se refiere a los jugadores de la zona pintada (ala-pivot y pivot).

---

## G

**Género (Gender)**
Clasificación por género de una categoría: Masculino, Femenino o Mixto.

**GoRouter**
Paquete de navegación declarativa para Flutter. Usado como router principal de la aplicación con `StatefulShellRoute.indexedStack`.

---

## H

**Historial**
Registro acumulado de la actividad de un jugador, equipo o club a lo largo del tiempo. Incluye estadísticas, partidos, sanciones y convocatorias.

**HLS (HTTP Live Streaming)**
Protocolo de transmisión de video adaptativo desarrollado por Apple. Protocolo principal de streaming en Stream Básquet.

---

## I

**Inmutable**
Propiedad de los datos que no pueden modificarse una vez creados. Los eventos de partido y las planillas finalizadas son inmutables.

**Interceptor**
Componente de middleware en Dio que intercepta requests/respuestas HTTP para agregar funcionalidad transversal (auth, logging, retry, error handling).

---

## J

**Jugador (Player)**
Persona física que practica el básquet dentro de la plataforma. Tiene perfil con datos personales, historial deportivo y estadísticas.

---

## L

**Latencia**
Retardo entre la ocurrencia de un evento y su visualización en la interfaz. Objetivo: < 500ms para estadísticas, < 5s para streaming HLS.

**Lista de Buena Fe (LBF)**
Registro oficial de jugadores habilitados para representar a un equipo en una competencia y temporada específicas. Requisito previo a cualquier convocatoria.

**Loading State**
Estado de una pantalla mientras los datos se están cargando. Usa `SBLoading` (spinner) o skeleton screens.

**Local**
Equipo que juega en su sede o cancha propia. En la planilla, aparece en la columna izquierda.

---

## M

**Material 3**
Tercera versión de Material Design de Google. Sistema de diseño utilizado por Stream Básquet con `colorSchemeSeed` para generación de paletas.

**Mesa de Control (Scorekeeping)**
Interfaz y proceso mediante el cual se registran todos los eventos de un partido en tiempo real. Operada por el planillero/operador de mesa.

**Microinteracción**
Animación breve y funcional que responde a una acción del usuario (tap en card, check de guardado, badge pulsante).

**Mobile First**
Estrategia de diseño donde la experiencia se diseña primero para la pantalla más pequeña (teléfono) y luego se expande a tablet y desktop.

---

## N

**NavigationRail**
Componente de navegación lateral para tablet y desktop. Alternativa al bottom navigation en pantallas grandes.

**North Star**
Métrica principal que guía las decisiones de producto. En Stream Básquet: "Partidos completamente digitalizados por mes".

---

## O

**Offline First**
Estrategia donde la aplicación funciona sin conexión a internet. Los datos se escriben localmente y se sincronizan cuando hay conectividad.

**Offensive Rebound**
Rebote capturado por el equipo atacante después de un tiro fallado. Permite una nueva oportunidad de anotación.

---

## P

**País**
Unidad geopolítica máxima que agrupa federaciones, competencias y clubes. Identificado por código ISO 3166-1 alfa-2.

**Partido (Match)**
Evento central del sistema. Dos equipos compiten bajo reglas definidas con un marcador, eventos y estadísticas.

**Período**
Fracción de tiempo en que se divide un partido. En FIBA: 4 cuartos de 10 minutos. En NCAA: 2 tiempos de 20 minutos.

**Pérdida (Turnover)**
Estadística: acción por la cual el equipo atacante pierde la posesión del balón sin lanzar al aro.

**Persona**
Perfil ficticio que representa a un tipo de usuario de la plataforma. Utilizado en diseño UX para entender necesidades y comportamientos.

**Pícot (Pivot — C)**
Posición de básquet. Jugador más alto del equipo, juega cerca del aro, especialista en rebotes y tapones. Es la quinta posición (Center).

**Planilla (Score Sheet)**
Documento oficial del partido que registra alineaciones, eventos y resultado. Puede ser electrónica o en papel.

**Player Provider**
Riverpod provider que expone la lista de jugadores. Actualmente implementado como `FutureProvider`; será migrado a `AsyncNotifier` en SB-005.

**Posición (Position)**
Rol táctico de un jugador en la cancha. Las 5 posiciones FIBA: Base (PG), Escolta (SG), Alero (SF), Ala-pívot (PF), Pívot (C).

**Provider**
Unidad fundamental de Riverpod que expone un valor reactivo. Puede ser Provider, StateProvider, FutureProvider, StreamProvider, AsyncNotifierProvider, etc.

**Provincia**
División administrativa dentro de un país. Puede tener su propia federación provincial de básquet.

**Prórroga (Overtime)**
Período adicional de juego cuando el partido termina en empate. Duración FIBA: 5 minutos. Se repite hasta que haya un ganador.

**Puntos (Points)**
Unidad de anotación en básquet: 1 punto (tiro libre), 2 puntos (tiro de campo), 3 puntos (tiro externo).

---

## R

**Rama (Branch)**
Clasificación opcional de un equipo dentro de una categoría: Masculino, Femenino, Mixto. Puede diferir del género de la categoría.

**Rebote (Rebound)**
Estadística: recuperación del balón después de un tiro fallado. Puede ser ofensivo o defensivo.

**Reglamento (Regulation)**
Conjunto de reglas que gobiernan una competencia. Jerárquico: FIBA → Federación Nacional → Federación Provincial → Competencia → Temporada.

**Repository**
Patrón de diseño que abstrae el acceso a datos. Define un contrato (interfaz) en Domain y una implementación en Data.

**Responsive**
Capacidad de la interfaz para adaptarse a diferentes tamaños de pantalla (mobile, tablet, desktop).

**Riverpod**
Librería de manejo de estado para Flutter. Sucesor de Provider. Usado como sistema de estado principal.

**Roba (Steal)**
Estadística: acción defensiva donde un jugador toma posesión del balón del equipo atacante.

**Rol (Role)**
Conjunto de permisos que define qué acciones puede realizar un usuario en la plataforma. Roles: superAdmin, admin, coach, captain, player, scout, fan.

**Roster**
Plantilla completa de jugadores de un equipo en una temporada. Sinónimo de plantel.

---

## S

**Sanción (Sanction)**
Penalización aplicada a un jugador, coach, equipo o club por violación de reglas. Puede ser suspensión, multa, pérdida de puntos, descenso, expulsión o inhabilitación.

**SBScaffold**
Widget compartido del Design System que estructura una pantalla con AppBar + body. Es el scaffold base de todas las pantallas.

**Skeleton Screen**
Placeholder animado (shimmer) que muestra la estructura de una pantalla mientras los datos se cargan. Alternativa más moderna al spinner.

**Sprint**
Ciclo de desarrollo de 1-2 semanas con objetivos y entregables definidos. Los sprints se numeran como SB-NNN.

**StatefulShellRoute**
Ruta de GoRouter que mantiene el estado de cada branch de navegación usando `indexedStack`. Usado para el bottom navigation.

**Streaming**
Transmisión de video en vivo de un partido. Puede incluir superposición de estadísticas en tiempo real.

---

## T

**Tapa (Block)**
Estadística defensiva donde un jugador desvía legalmente un tiro del oponente.

**Temporada (Season)**
Edición específica de una competencia en un período de tiempo determinado. Tiene fecha de inicio, fin y estado.

**Tiempo Muerto (Timeout)**
Pausa solicitada por un equipo durante el partido para reorganizarse. Cantidad limitada por reglamento.

**Tiro Libre (Free Throw)**
Tiro otorgado como consecuencia de una falta. Vale 1 punto. Se ejecuta sin oposición desde la línea de tiros libres.

**Tiro de 3 Puntos (Three-Point Field Goal)**
Tiro ejecutado desde fuera del arco de 3 puntos. Vale 3 puntos.

**Tiro de Campo (Field Goal)**
Cualquier tiro que no sea tiro libre. Vale 2 o 3 puntos según la distancia.

**Torneo (Tournament)**
Tipo de competencia, generalmente con formato de eliminación directa.

**Transfer Window**
Período durante el cual los jugadores pueden cambiar legalmente de club. Definido por cada federación.

---

## U

**User Journey**
Secuencia de pasos que un usuario realiza para completar una tarea específica dentro de la aplicación.

---

## V

**Venue**
Instalación deportiva donde se juega un partido. Incluye datos de ubicación, capacidad y servicios.

**Visitante**
Equipo que juega fuera de su sede. En la planilla, aparece en la columna derecha.

---

## W

**Walkover**
Partido que no se juega porque uno de los equipos no se presenta. Resultado: 20-0 a favor del equipo presente. Puede incluir multa y pérdida de puntos.

**WCAG**
Web Content Accessibility Guidelines. Estándar de accesibilidad web. Stream Básquet cumple WCAG 2.1 nivel AA.

**WebRTC**
Protocolo de comunicación en tiempo real para streaming de baja latencia (< 1s). Usado como complemento a HLS.

**WebSocket**
Protocolo de comunicación bidireccional en tiempo real. Usado para sincronizar eventos de partido y notificaciones.

---

*Este glosario es un documento vivo. Nuevos términos se agregan a medida que el producto crece. Las definiciones existentes pueden refinarse sin cambiar su significado fundamental.*

*Stream Básquet — 2026*
