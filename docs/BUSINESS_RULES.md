# Stream Básquet — Business Rules

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  

---

## Tabla de Contenidos

1. [Introducción](#1-introducción)
2. [País](#2-país)
3. [Provincia / Estado](#3-provincia--estado)
4. [Federación](#4-federación)
5. [Competencia](#5-competencia)
6. [Temporada](#6-temporada)
7. [Club](#7-club)
8. [Categoría](#8-categoría)
9. [Equipo](#9-equipo)
10. [Jugador](#10-jugador)
11. [Convocatoria](#11-convocatoria)
12. [Partido](#12-partido)
13. [Mesa de Control](#13-mesa-de-control)
14. [Streaming](#14-streaming)
15. [Reglamentos](#15-reglamentos)
16. [Lista de Buena Fe](#16-lista-de-buena-fe)
17. [Firmas](#17-firmas)
18. [Elegibilidad](#18-elegibilidad)
19. [Sanciones](#19-sanciones)
20. [Reglas Transversales](#20-reglas-transversales)

---

# 1. Introducción

## 1.1 Propósito

Este documento define todas las reglas de negocio que gobiernan el dominio de Stream Básquet. Las reglas están organizadas por entidad y cubren tanto las reglas estándar del básquet (basadas en reglamento FIBA) como las reglas configurables que cada competencia puede personalizar.

## 1.2 Principios de las Reglas de Negocio

| Principio | Descripción |
|-----------|-------------|
| **Configurabilidad** | Toda regla que varía entre competencias debe ser configurable, no hardcodeada. |
| **Validación en dominio** | Las reglas de negocio se validan en la capa de dominio, no en la UI ni en la base de datos. |
| **Auditabilidad** | Toda violación de regla queda registrada (quién, cuándo, qué regla). |
| **Jerarquía** | Las reglas de una competencia heredan de las reglas de la federación, que heredan de las reglas FIBA. |
| **Excepción explícita** | Toda excepción a una regla debe ser aprobada y registrada explícitamente. |

## 1.3 Jerarquía de Reglamentos

```
FIBA (reglas base globales)
  └── Federación Nacional (ej: CABB en Argentina)
        └── Federación Provincial (ej: Febamba)
              └── Competencia (ej: Torneo de Primera)
                    └── Temporada (ej: 2026)
```

Cada nivel puede sobreescribir o refinar las reglas del nivel superior. Si una regla no está definida en un nivel, se usa la del nivel superior.

---

# 2. País

## 2.1 Definición

Un país es la unidad geopolítica máxima que agrupa federaciones, competencias y clubes.

## 2.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
 | PAIS-001 | Un país tiene un nombre único en el sistema. | Ej: "Argentina", "Uruguay" |
| PAIS-002 | Un país tiene un código ISO 3166-1 alfa-2. | Ej: "AR", "UY" |
| PAIS-003 | Un país puede tener cero o más federaciones nacionales. | |
| PAIS-004 | Un país tiene un reglamento base (FIBA + adaptaciones nacionales). | |
| PAIS-005 | Un país define las monedas y formatos de fecha/hora locales. | |

---

# 3. Provincia / Estado

## 3.1 Definición

Una provincia (o estado, departamento, región) es la división administrativa dentro de un país.

## 3.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| PROV-001 | Una provincia pertenece exactamente a un país. | |
| PROV-002 | Una provincia tiene un nombre único dentro de su país. | |
| PROV-003 | Una provincia puede tener cero o más federaciones provinciales. | |
| PROV-004 | Una provincia puede tener cero o más clubes directamente (si no hay federación intermedia). | |
| PROV-005 | Una provincia define las zonas o regiones dentro de su territorio para efectos de competencias. | |

---

# 4. Federación

## 4.1 Definición

Una federación es la entidad rectora del básquet en un ámbito geográfico (nacional, provincial, regional). Es responsable de organizar competencias, emitir reglamentos y gestionar afiliaciones.

## 4.2 Tipos de Federación

| Tipo | Ámbito | Ejemplo |
|------|--------|---------|
| Nacional | Todo un país | CABB (Argentina), FUBB (Uruguay) |
| Provincial | Una provincia | Febamba (Buenos Aires) |
| Regional | Una región dentro de una provincia | Asociación de Básquet del Oeste |

## 4.3 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| FED-001 | Una federación tiene un nombre único. | |
| FED-002 | Una federación pertenece a un país (y opcionalmente a una provincia). | |
| FED-003 | Una federación puede tener cero o más competencias. | |
| FED-004 | Una federación puede afiliar cero o más clubes. | |
| FED-005 | Una federación puede emitir su propio reglamento complementario al FIBA. | |
| FED-006 | Un club puede estar afiliado a una o más federaciones (ej: federación nacional + federación provincial). | |
| FED-007 | La afiliación de un club a una federación tiene una fecha de inicio y fin. | |
| FED-008 | Una federación puede suspender la afiliación de un club por incumplimiento. | |
| FED-009 | Las federaciones tienen períodos de pase (transfer windows) durante los cuales los jugadores pueden cambiar de club. | |

---

# 5. Competencia

## 5.1 Definición

Una competencia (torneo, liga, copa) es el marco organizativo donde se desarrollan los partidos. Las competencias son creadas y gestionadas por federaciones.

## 5.2 Tipos de Competencia

| Tipo | Descripción | Ejemplo |
|------|-------------|---------|
| Liga | Todos contra todos, ida y vuelta | Torneo de Primera División |
| Copa | Eliminación directa | Copa Argentina de Básquet |
| Liga + Playoffs | Temporada regular + playoffs | Liga Nacional |
| Hexagonal | Fase final con grupo reducido | Hexagonal Final |
| Cuadrangular | Torneo corto de 4 equipos | Cuadrangular de Verano |

## 5.3 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| COMP-001 | Una competencia pertenece exactamente a una federación. | |
| COMP-002 | Una competencia tiene un nombre único dentro de su federación. | |
| COMP-003 | Una competencia tiene un tipo (liga, copa, etc.). | |
| COMP-004 | Una competencia tiene un reglamento (propio o heredado de la federación). | |
| COMP-005 | Una competencia tiene una o más categorías participantes. | |
| COMP-006 | Una competencia tiene una o más temporadas. | |
| COMP-007 | Una competencia define el sistema de puntuación (ej: 2 pts victoria, 1 derrota, 0 walkover). | Configurable |
| COMP-008 | Una competencia define el criterio de desempate en la tabla de posiciones. | Ver criterios |
| COMP-009 | Una competencia define la cantidad mínima y máxima de equipos participantes. | |
| COMP-010 | Una competencia define el formato de la fase final (si aplica). | |
| COMP-011 | Una competencia puede tener restricciones de presupuesto (tope salarial). | Futuro |
| COMP-012 | Una competencia define las ventanas de pases (transfer windows). | |

### Criterios de Desempate (configurables)

| Prioridad | Criterio | Descripción |
|-----------|----------|-------------|
| 1 | Puntos | Mayor cantidad de puntos (2 victoria, 1 derrota) |
| 2 | Diferencia de goles | Diferencia entre puntos a favor y en contra |
| 3 | Enfrentamiento directo | Resultado entre los equipos empatados |
| 4 | Puntos a favor | Mayor cantidad de puntos anotados |
| 5 | Menos puntos en contra | Menor cantidad de puntos recibidos |
| 6 | Sorteo | Si persiste el empate |

---

# 6. Temporada

## 6.1 Definición

Una temporada es la edición específica de una competencia en un período de tiempo determinado.

## 6.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| TEMP-001 | Una temporada pertenece exactamente a una competencia. | |
| TEMP-002 | Una temporada tiene un nombre (ej: "2026", "2025-2026"). | |
| TEMP-003 | Una temporada tiene una fecha de inicio y una fecha de fin. | |
| TEMP-004 | Una temporada puede tener múltiples fases (regular, playoffs, descenso). | |
| TEMP-005 | Una temporada tiene un estado (planificada, en curso, finalizada, cancelada). | |
| TEMP-006 | Una temporada define la cantidad de equipos participantes. | |
| TEMP-007 | Una temporada puede tener ascensos y descensos (si aplica). | |
| TEMP-008 | Una temporada define la cantidad de partidos por equipo. | |
| TEMP-009 | Una temporada define el fixture (calendario de partidos). | |
| TEMP-010 | Los datos de una temporada finalizada son inmutables. | No se pueden modificar resultados. |

---

# 7. Club

## 7.1 Definición

Un club es la organización deportiva que posee categorías, equipos y jugadores.

## 7.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| CLUB-001 | Un club tiene un nombre único en el sistema. | |
| CLUB-002 | Un club tiene un nombre corto opcional (máximo 6 caracteres). | |
| CLUB-003 | Un club puede tener cero o más categorías. | |
| CLUB-004 | Un club puede tener cero o más equipos (a través de categorías). | |
| CLUB-005 | Un club tiene una ciudad y país de sede. | |
| CLUB-006 | Un club puede estar afiliado a una o más federaciones. | |
| CLUB-007 | Un club puede tener cero o más usuarios con roles administrativos. | |
| CLUB-008 | Un club puede tener cero o más cuerpos técnicos (coaches, asistentes). | |
| CLUB-009 | Un club no puede eliminarse si tiene categorías activas. | |
| CLUB-010 | Un club puede tener múltiples sedes o instalaciones (futuro: Venue). | |

---

# 8. Categoría

## 8.1 Definición

Una categoría es la clasificación deportiva dentro de un club que agrupa equipos según edad, género o nivel competitivo.

## 8.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| CAT-001 | Una categoría pertenece exactamente a un club. | |
| CAT-002 | El nombre de la categoría es obligatorio y debe ser único dentro del club. | |
| CAT-003 | Una categoría tiene un género opcional (Masculino, Femenino, Mixto). | |
| CAT-004 | Una categoría puede tener un rango etario mínimo y máximo. | |
| CAT-005 | Si `ageMin` está definido, debe ser >= 0. | |
| CAT-006 | Si `ageMax` está definido, debe ser > `ageMin`. | |
| CAT-007 | Una categoría tiene un orden de visualización (`displayOrder`). | |
| CAT-008 | Una categoría puede estar activa o inactiva. Las categorías inactivas no se muestran por defecto. | |
| CAT-009 | Una categoría puede tener cero o más equipos. | |
| CAT-010 | Una categoría no puede eliminarse si tiene equipos activos. | |
| CAT-011 | El rango etario de una categoría define la elegibilidad de los jugadores de sus equipos. | Ver Elegibilidad |
| CAT-012 | El género de una categoría restringe el género de los jugadores que pueden integrar sus equipos. | |

---

# 9. Equipo

## 9.1 Definición

Un equipo es la unidad deportiva que compite en una categoría específica dentro de un club. Un equipo tiene jugadores, cuerpo técnico y participa en partidos.

## 9.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| EQU-001 | El nombre del equipo es obligatorio. | |
| EQU-002 | Un equipo pertenece exactamente a una categoría (a través de `categoryId`). | |
| EQU-003 | Un equipo pertenece exactamente a un club (a través del club de su categoría). | |
| EQU-004 | Un equipo tiene una rama opcional (Masculino, Femenino, Mixto). | Puede diferir del género de la categoría. |
| EQU-005 | Un equipo puede tener cero o más jugadores. | |
| EQU-006 | Un equipo puede tener cero o más miembros del cuerpo técnico. | Coach, asistente, preparador físico. |
| EQU-007 | Un equipo puede participar en cero o más competencias. | |
| EQU-008 | Un equipo puede tener cero o más partidos (como local o visitante). | |
| EQU-009 | Un equipo no puede eliminarse si tiene jugadores activos. | |
| EQU-010 | El roster de un equipo tiene un mínimo y máximo de jugadores según el reglamento de la competencia. | Ver Lista de Buena Fe. |

---

# 10. Jugador

## 10.1 Definición

Un jugador es la persona física que practica el básquet dentro de la plataforma. Cada jugador tiene un perfil con datos personales, historial deportivo y estadísticas.

## 10.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| JUG-001 | El nombre completo del jugador es obligatorio. | |
| JUG-002 | Un jugador pertenece a un solo equipo por temporada. | No puede estar en dos equipos simultáneamente en la misma temporada. |
| JUG-003 | Un jugador puede cambiar de equipo entre temporadas (pase). | |
| JUG-004 | Un jugador puede tener un número de camiseta único dentro de su equipo. | |
| JUG-005 | La posición del jugador debe ser uno de los valores definidos: base, escolta, alero, ala-pivot, pivot. | |
| JUG-006 | La edad del jugador se calcula a partir de su fecha de nacimiento. | |
| JUG-007 | Un jugador debe cumplir con el rango etario de la categoría de su equipo para ser elegible. | Ver Elegibilidad |
| JUG-008 | Un jugador puede tener estadísticas históricas en múltiples equipos y temporadas. | |
| JUG-009 | Un jugador puede ser convocado a múltiples partidos dentro de una temporada. | |
| JUG-010 | Un jugador puede tener múltiples roles en la plataforma (jugador, coach, directivo). | |
| JUG-011 | Un jugador puede tener documentos asociados (DNI, pasaporte, ficha médica). | Futuro |
| JUG-012 | Un jugador menor de edad debe tener un tutor responsable registrado. | Futuro |

### Posiciones de Básquet (FIBA)

| Posición | Nombre en español | Descripción |
|----------|-------------------|-------------|
| PG | Base | Director de juego, maneja el balón |
| SG | Escolta | Anotador externo |
| SF | Alero | Versátil, anota desde media distancia |
| PF | Ala-pivot | Juego interior, rebotes |
| C | Pivot | Centro, juego cerca del aro |

---

# 11. Convocatoria

## 11.1 Definición

Una convocatoria (call-up) es el proceso mediante el cual el cuerpo técnico selecciona jugadores de un equipo para participar en un partido o entrenamiento específico.

## 11.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| CONV-001 | Una convocatoria pertenece a un equipo y a un evento (partido o entrenamiento). | |
| CONV-002 | Una convocatoria tiene una lista de jugadores convocados. | |
| CONV-003 | Cada jugador convocado tiene un estado: pendiente, confirmado, rechazado, ausente con aviso. | |
| CONV-004 | Una convocatoria tiene una fecha y hora límite para que los jugadores confirmen. | |
| CONV-005 | La cantidad de jugadores convocados debe estar dentro del mínimo y máximo definido por el reglamento. | |
| CONV-006 | Solo jugadores en la Lista de Buena Fe del equipo pueden ser convocados. | |
| CONV-007 | Un jugador no puede estar convocado a dos partidos que se superpongan en horario. | |
| CONV-008 | El coach puede modificar la convocatoria hasta N horas antes del partido (configurable). | |
| CONV-009 | Una vez iniciado el partido, la convocatoria queda inmovilizada. | |
| CONV-010 | El historial de convocatorias de un jugador es accesible (participación, ausencias, puntualidad). | |
| CONV-011 | Si un jugador confirma y luego no asiste sin aviso, queda registrado como "no show". | |
| CONV-012 | Múltiples "no show" pueden derivar en una sanción. | Ver Sanciones |

### Estados de Convocatoria

```
Pendiente (notificado, esperando respuesta)
    │
    ├── Confirmado (asistirá)
    │
    ├── Rechazado (no asistirá, con motivo)
    │
    └── Sin respuesta (no respondió antes del límite)
    
Durante el partido:
    ├── Presente (llegó al partido)
    ├── Ausente con aviso (avisó pero no asiste)
    └── Ausente sin aviso (no show)
```

---

# 12. Partido

## 12.1 Definición

Un partido de básquet es el evento central del sistema. Tiene dos equipos, un marcador, eventos y estadísticas.

## 12.2 Reglas Generales

| Código | Regla | Explicación |
|--------|-------|-------------|
| PART-001 | Un partido tiene exactamente dos equipos: local y visitante. | |
| PART-002 | Un partido pertenece a una competencia y temporada específicas. | |
| PART-003 | Un partido tiene una fecha, hora y sede (venue). | |
| PART-004 | Un partido tiene un estado (programado, en vivo, finalizado, suspendido, cancelado). | |
| PART-005 | Un partido no puede tener a los mismos equipos como local y visitante. | |
| PART-006 | Un partido no puede programarse si alguno de los equipos no tiene la cantidad mínima de jugadores en su Lista de Buena Fe. | |
| PART-007 | La duración de un partido se define por el reglamento de la competencia. | Configurable |
| PART-008 | Los eventos del partido son inmutables una vez registrados. | Solo se pueden agregar correcciones como nuevos eventos. |

## 12.3 Duración del Partido (Configurable)

| Reglamento | Períodos | Duración por período | Descansos |
|-----------|----------|---------------------|-----------|
| FIBA | 4 cuartos | 10 minutos | 2 min entre Q1-Q2 y Q3-Q4, 15 min medio tiempo |
| NBA | 4 cuartos | 12 minutos | 2 min entre Q1-Q2 y Q3-Q4, 15 min medio tiempo |
| NCAA | 2 tiempos | 20 minutos | 15 min medio tiempo |
| Secundario | 4 cuartos | 8 minutos | Configurable |
| Formativas | 4 cuartos | 6-8 minutos | Configurable |
| Personalizado | Configurable | Configurable | Configurable |

## 12.4 Estados del Partido

```
Programado
    │
    ├── En Vivo
    │       │
    │       ├── Finalizado
    │       │
    │       └── Suspendido ──> Programado (reanudación)
    │
    └── Cancelado
```

| Estado | Definición | Acciones permitidas |
|--------|-----------|-------------------|
| Programado | Partido creado, fecha y sede definidas | Editar, cancelar, iniciar |
| En Vivo | Partido en curso | Registrar eventos, suspender, finalizar |
| Finalizado | Partido completado | Solo lectura (inmutable) |
| Suspendido | Partido interrumpido temporalmente | Reanudar, cancelar definitivamente |
| Cancelado | Partido no se jugará | Solo lectura |

## 12.5 Reglas de Juego (FIBA)

| Código | Regla | Configurable |
|--------|-------|-------------|
| JUEGO-001 | Cada equipo tiene 5 jugadores en cancha. | No |
| JUEGO-002 | Cada equipo puede realizar hasta 5 cambios por partido (FIBA). | Sí |
| JUEGO-003 | Cada equipo tiene 2 tiempos muertos en el primer tiempo y 3 en el segundo tiempo (FIBA). | Sí |
| JUEGO-004 | Un jugador puede tener hasta 5 faltas personales antes de ser descalificado (FIBA). | Sí (NBA: 6) |
| JUEGO-005 | El equipo en bonus (4 faltas por cuarto) concede 2 tiros libres (FIBA). | Sí |
| JUEGO-006 | Tiempo de posesión: 24 segundos (FIBA). | Sí |
| JUEGO-007 | Tiempo para pasar medio campo: 8 segundos (FIBA). | Sí |
| JUEGO-008 | Tiempo para lanzar desde recepción: 24 segundos. | Sí |
| JUEGO-009 | Prórroga: 5 minutos (FIBA). | Sí |
| JUEGO-010 | El partido no puede terminar en empate (se juegan prórrogas hasta que haya un ganador). | Sí (algunas competencias aceptan empate) |

### Puntuación

| Evento | Puntos |
|--------|--------|
| Tiro libre | 1 punto |
| Tiro de campo (dentro del arco) | 2 puntos |
| Tiro de campo (fuera del arco) | 3 puntos |

## 12.6 Eventos del Partido

| Tipo de evento | Datos requeridos | Descripción |
|---------------|-----------------|-------------|
| `point` | jugador, valor (1, 2, 3) | Punto anotado |
| `foul` | jugador, tipo de falta | Falta cometida |
| `substitution` | jugador_sale, jugador_entra | Cambio de jugador |
| `timeout` | equipo | Tiempo muerto solicitado |
| `periodStart` | número de período | Inicio de cuarto/prórroga |
| `periodEnd` | número de período | Fin de cuarto/prórroga |
| `technicalFoul` | jugador o coach, motivo | Falta técnica |
| `unsportsmanlikeFoul` | jugador | Falta antideportiva |
| `disqualifyingFoul` | jugador | Falta descalificante |
| `injury` | jugador | Lesión (pausa el reloj) |
| `coachChange` | coach que entra/sale | Cambio de entrenador |

### Tipos de Falta

| Tipo | Descripción | Sanción |
|------|-------------|---------|
| Personal | Contacto ilegal entre jugadores | Tiros libres según bonus |
| Técnica | Conducta antideportiva (no contacto) | 1 tiro libre + posesión |
| Antideportiva | Contacto excesivo o innecesario | 2 tiros libres + posesión |
| Descalificante | Violencia, agresión | 2 tiros libres + posesión + expulsión |

---

# 13. Mesa de Control

## 13.1 Definición

La mesa de control (scorekeeping) es la interfaz y proceso mediante el cual se registran todos los eventos de un partido en tiempo real.

## 13.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| MESA-001 | La mesa de control debe tener al menos un operador autorizado. | |
| MESA-002 | El operador puede iniciar la planilla solo cuando ambos equipos han presentado su alineación. | |
| MESA-003 | La alineación inicial debe tener exactamente 5 jugadores por equipo. | |
| MESA-004 | La alineación inicial debe registrarse antes del inicio del partido. | |
| MESA-005 | Los cambios (sustituciones) pueden registrarse en cualquier momento del partido. | |
| MESA-006 | Un jugador que sale por cambio puede volver a entrar (excepto si fue descalificado). | |
| MESA-007 | Un jugador con 5 faltas (o el límite configurado) no puede seguir jugando. | |
| MESA-008 | Un jugador descalificado no puede volver a entrar y debe abandonar el banco. | |
| MESA-009 | El cronómetro del partido solo lo controla el operador de mesa. | |
| MESA-010 | El cronómetro de posesión (24 segundos) solo lo controla el operador de mesa. | |
| MESA-011 | Todos los eventos registrados tienen timestamp preciso. | |
| MESA-012 | Los eventos no pueden eliminarse una vez registrados (solo corregirse agregando un evento de corrección). | |
| MESA-013 | Al finalizar el partido, la planilla se cierra y queda inmutable. | |
| MESA-014 | La planilla cerrada puede ser firmada digitalmente por los capitanes y árbitros. | Ver Firmas |

## 13.3 Flujo de la Mesa de Control

```
Pre-partido:
1. Árbitro verifica planilla
2. Capitanes confirman alineación
3. Mesa confirma equipos completos
4. Se inicia el partido

Durante el partido:
5. Por cada evento → registrar en mesa
6. Mesa actualiza marcador, faltas, tiempo
7. Mesa controla cronómetros

Post-partido:
8. Árbitro confirma resultado final
9. Capitanes firman planilla
10. Mesa cierra planilla
11. Sistema calcula estadísticas finales
12. Planilla pasa a estado "finalizada" (inmutable)
```

---

# 14. Streaming

## 14.1 Definición

El streaming es la transmisión de video en vivo del partido, opcionalmente con superposición de estadísticas en tiempo real.

## 14.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| STREAM-001 | El streaming es un servicio complementario, no obligatorio para que un partido exista. | |
| STREAM-002 | Solo personal autorizado (club local, federación) puede iniciar una transmisión. | |
| STREAM-003 | La transmisión puede ser pública o privada (solo miembros del club). | |
| STREAM-004 | El streaming debe cumplir con las leyes de privacidad (consentimiento de menores, derecho de imagen). | |
| STREAM-005 | La latencia máxima aceptable es 5 segundos para HLS, 1 segundo para WebRTC. | |
| STREAM-006 | La calidad mínima aceptable es 720p. | |
| STREAM-007 | Las estadísticas superpuestas en el streaming se actualizan en tiempo real desde la mesa de control. | |
| STREAM-008 | La transmisión puede ser pausada durante tiempos muertos y descansos (opcional). | |
| STREAM-009 | La transmisión finaliza automáticamente al cerrar la planilla del partido. | |
| STREAM-010 | Los streams pueden almacenarse para reproducción posterior (VOD). | |

---

# 15. Reglamentos

## 15.1 Definición

Un reglamento es el conjunto de reglas que gobiernan una competencia. Los reglamentos son jerárquicos y configurables.

## 15.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| REGL-001 | Todo reglamento hereda del reglamento FIBA como base. | |
| REGL-002 | Un reglamento puede ser nacional, provincial o de competencia. | |
| REGL-003 | Un reglamento de nivel inferior puede sobreescribir reglas específicas del nivel superior. | |
| REGL-004 | Cada regla dentro de un reglamento tiene un código único. | |
| REGL-005 | Las reglas pueden ser de tipo: valor fijo, rango, booleano, selección. | |
| REGL-006 | Los cambios a un reglamento deben registrarse con fecha de vigencia. | |
| REGL-007 | Los partidos se rigen por el reglamento vigente en la fecha del partido. | |

## 15.3 Parámetros Configurables por Reglamento

| Parámetro | Tipo | Default (FIBA) | Descripción |
|-----------|------|----------------|-------------|
| `periods` | int | 4 | Cantidad de períodos |
| `periodDuration` | int (minutos) | 10 | Duración de cada período |
| `overtimeDuration` | int (minutos) | 5 | Duración de cada prórroga |
| `maxFoulsPerPlayer` | int | 5 | Máximo de faltas por jugador |
| `maxFoulsPerQuarter` | int | 4 | Faltas para bonus por cuarto |
| `timeoutsFirstHalf` | int | 2 | Tiempos muertos en primera mitad |
| `timeoutsSecondHalf` | int | 3 | Tiempos muertos en segunda mitad |
| `maxSubstitutions` | int | 5 | Cambios máximos por equipo |
| `shotClockSeconds` | int | 24 | Tiempo de posesión |
| `halfCourtSeconds` | int | 8 | Tiempo para pasar medio campo |
| `pointsWin` | int | 2 | Puntos por victoria |
| `pointsLoss` | int | 1 | Puntos por derrota |
| `pointsWalkover` | int | 0 | Puntos por walkover |
| `allowTies` | bool | false | Si se permite empate |
| `minPlayersRoster` | int | 8 | Mínimo de jugadores en lista |
| `maxPlayersRoster` | int | 12 | Máximo de jugadores en lista |
| `minPlayersGame` | int | 5 | Mínimo para iniciar partido |
| `overtimeLimit` | int | null | Límite de prórrogas (null = ilimitado) |

---

# 16. Lista de Buena Fe

## 16.1 Definición

La Lista de Buena Fe (LBF) es el registro oficial de jugadores habilitados para representar a un equipo en una competencia y temporada específicas.

## 16.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| LBF-001 | Todo jugador debe estar en la LBF de su equipo para poder ser convocado a un partido. | |
| LBF-002 | La LBF se presenta antes del inicio de cada temporada. | |
| LBF-003 | La LBF tiene una cantidad mínima y máxima de jugadores según el reglamento de la competencia. | |
| LBF-004 | Un jugador solo puede estar en la LBF de un equipo por competencia y temporada. | |
| LBF-005 | La LBF puede tener ventanas de modificación (altas y bajas) durante la temporada. | |
| LBF-006 | Las altas y bajas deben registrarse con fecha y aprobación de la federación. | |
| LBF-007 | Un jugador dado de baja no puede volver a ser incluido en la misma temporada (excepto excepciones reglamentarias). | |
| LBF-008 | La LBF incluye: nombre, documento, fecha de nacimiento, posición, número de camiseta. | |
| LBF-009 | La LBF puede incluir cuerpo técnico (coach, asistente, preparador físico). | |
| LBF-010 | La LBF firmada electrónicamente tiene validez oficial. | Ver Firmas |
| LBF-011 | Un jugador fuera de la LBF no puede jugar ni ser convocado. | |

---

# 17. Firmas

## 17.1 Definición

Las firmas electrónicas validan documentos oficiales dentro de la plataforma (planillas, listas de buena fe, convocatorias).

## 17.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| FIRMA-001 | Toda firma electrónica tiene validez legal dentro de la plataforma. | |
| FIRMA-002 | Las firmas se asocian a un usuario autenticado. | |
| FIRMA-003 | Una firma registra: usuario, fecha, hora, IP, documento firmado. | |
| FIRMA-004 | Los documentos que requieren firma obligatoria son: planilla de partido, lista de buena fe. | |
| FIRMA-005 | La planilla de partido debe ser firmada por: capitán del equipo local, capitán del equipo visitante, árbitro principal. | |
| FIRMA-006 | La lista de buena fe debe ser firmada por: coach del equipo, directivo del club. | |
| FIRMA-007 | Una vez firmado, el documento queda inmovilizado. | |
| FIRMA-008 | Una firma puede ser revocada solo dentro de las 24 horas siguientes y con justificación. | |
| FIRMA-009 | La revocación de firma queda registrada en el historial del documento. | |
| FIRMA-010 | Los documentos firmados son exportables a PDF con sello de firma digital. | |

---

# 18. Elegibilidad

## 18.1 Definición

La elegibilidad determina si un jugador puede participar en un partido según su edad, género, documentación y estado reglamentario.

## 18.2 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| ELEG-001 | Un jugador debe tener entre `ageMin` y `ageMax` de la categoría de su equipo para ser elegible. | |
| ELEG-002 | Si la categoría no tiene rango etario, no hay restricción de edad. | |
| ELEG-003 | Un jugador debe estar en la Lista de Buena Fe del equipo para ser elegible. | |
| ELEG-004 | Un jugador no debe tener sanciones activas que le impidan jugar. | |
| ELEG-005 | Un jugador debe tener la documentación requerida completa (según reglamento de la federación). | |
| ELEG-006 | Un jugador extranjero puede tener restricciones adicionales (cupo, habilitación). | Futuro |
| ELEG-007 | La elegibilidad se verifica automáticamente al momento de la convocatoria. | |
| ELEG-008 | Si un jugador no elegible juega un partido, el equipo puede perder los puntos por walkover. | |

---

# 19. Sanciones

## 19.1 Definición

Una sanción es una penalización aplicada a un jugador, coach, equipo o club por violación de las reglas de la competencia.

## 19.2 Tipos de Sanción

| Tipo | Afecta a | Ejemplo |
|------|----------|---------|
| Fechas de suspensión | Jugador, coach | 2 partidos sin jugar |
| Multa económica | Club, equipo | $500 por walkover |
| Pérdida de puntos | Equipo | -1 punto en tabla |
| Descenso | Equipo | Descenso a categoría inferior |
| Expulsión | Jugador | Resto de la temporada |
| Inhabilitación | Club | No participar en próxima temporada |

## 19.3 Reglas

| Código | Regla | Explicación |
|--------|-------|-------------|
| SANC-001 | Toda sanción debe estar respaldada por un artículo del reglamento. | |
| SANC-002 | Toda sanción tiene una fecha de inicio y fin (o es permanente). | |
| SANC-003 | Una sanción puede ser apelada dentro de un plazo definido. | |
| SANC-004 | Las sanciones se registran en el historial del sancionado. | |
| SANC-005 | Acumulación de faltas técnicas: cada 2 faltas técnicas = 1 partido de suspensión (configurable). | |
| SANC-006 | Un walkover (no presentarse a un partido) = pérdida del partido 20-0 + multa. | |
| SANC-007 | Un club con múltiples walkovers puede ser descalificado de la competencia. | |
| SANC-008 | Agresión física a un árbitro = suspensión mínima de 1 año. | |
| SANC-009 | Las sanciones deportivas se aplican en todas las competencias de la federación (efecto cruzado). | |
| SANC-010 | El sistema notifica automáticamente al sancionado y a su club. | |

---

# 20. Reglas Transversales

## 20.1 Reglas de Integridad Referencial

| Relación | Tipo | Regla de borrado |
|----------|------|------------------|
| País → Provincia | 1:N | Restrict |
| País → Federación Nacional | 1:N | Restrict |
| Provincia → Federación Provincial | 1:N | Restrict |
| Federación → Competencia | 1:N | Restrict |
| Competencia → Temporada | 1:N | Restrict |
| Club → Categoría | 1:N | Restrict (no eliminar club con categorías activas) |
| Categoría → Equipo | 1:N | Restrict (no eliminar categoría con equipos activos) |
| Equipo → Jugador | 1:N | SetNull (jugador queda sin equipo) |
| Equipo → Partido | N:M | Cascade |
| Partido → Evento | 1:N | Cascade |

## 20.2 Reglas de Auditoría

| Código | Regla |
|--------|-------|
| AUDIT-001 | Toda creación, modificación y eliminación de entidades queda registrada. |
| AUDIT-002 | El registro de auditoría incluye: usuario, fecha, hora, tipo de operación, entidad, ID, valores anteriores y nuevos. |
| AUDIT-003 | Los registros de auditoría son inmutables. |
| AUDIT-004 | Los registros de auditoría se conservan por el tiempo que exija la legislación local. |

## 20.3 Reglas de Seguridad

| Código | Regla |
|--------|-------|
| SEG-001 | Todo acceso a la plataforma requiere autenticación. |
| SEG-002 | Las acciones están controladas por roles y permisos. |
| SEG-003 | Un usuario solo puede modificar entidades sobre las que tiene permiso explícito. |
| SEG-004 | Los datos personales de jugadores menores de edad tienen restricciones de visualización. |
| SEG-005 | Las claves de API (para integraciones) son rotables y auditables. |

## 20.4 Reglas de Offline

| Código | Regla |
|--------|-------|
| OFF-001 | Las operaciones de creación y modificación pueden realizarse sin conexión. |
| OFF-002 | Las operaciones realizadas offline se ponen en cola y se sincronizan cuando hay conexión. |
| OFF-003 | La prioridad de sincronización es: eventos de partido en vivo > convocatorias > datos maestros. |
| OFF-004 | Los conflictos de sincronización se resuelven con last-write-wins. |
| OFF-005 | El usuario es notificado cuando hay conflictos no resueltos. |

---

*Este documento es un documento vivo. Las reglas se agregan y refinan a medida que se implementan nuevos módulos. Cada sprint puede agregar nuevas reglas o modificar las existentes.*

*Stream Básquet — 2026*
