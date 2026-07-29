# Stream Básquet — MVP Success Criteria

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  

---

> El MVP termina cuando un club puede completar los 17 pasos del walking skeleton en menos de 10 minutos desde cero.

---

## Tabla de Contenidos

1. [Propósito](#1-propósito)
2. [Definición de Éxito del MVP](#2-definición-de-éxito-del-mvp)
3. [Paso 1: Crear un Club](#3-paso-1-crear-un-club)
4. [Paso 2: Crear Categorías](#4-paso-2-crear-categorías)
5. [Paso 3: Crear Equipos](#5-paso-3-crear-equipos)
6. [Paso 4: Registrar Jugadores](#6-paso-4-registrar-jugadores)
7. [Paso 5: Crear un Partido](#7-paso-5-crear-un-partido)
8. [Paso 6: Generar la Convocatoria](#8-paso-6-generar-la-convocatoria)
9. [Paso 7: Validar el Reglamento](#9-paso-7-validar-el-reglamento)
10. [Paso 8: Iniciar la Mesa](#10-paso-8-iniciar-la-mesa)
11. [Paso 9: Transmitir el Partido](#11-paso-9-transmitir-el-partido)
12. [Paso 10: Cerrar el Partido](#12-paso-10-cerrar-el-partido)
13. [Paso 11: Consultar las Estadísticas](#13-paso-11-consultar-las-estadísticas)
14. [Paso 12: Autenticar Usuario](#14-paso-12-autenticar-usuario)
15. [Paso 13: Crear Plantilla (Roster)](#15-paso-13-crear-plantilla-roster)
16. [Paso 14: Configurar Lista de Buena Fe](#16-paso-14-configurar-lista-de-buena-fe)
17. [Paso 15: Configurar Competencia y Temporada](#17-paso-15-configurar-competencia-y-temporada)
18. [Paso 16: Asignar Árbitro y Mesa](#18-paso-16-asignar-árbitro-y-mesa)
19. [Paso 17: Compartir Resultados](#19-paso-17-compartir-resultados)
20. [Criterios de Tiempo](#20-criterios-de-tiempo)
21. [Criterios Transversales](#21-criterios-transversales)
22. [Matriz de Trazabilidad](#22-matriz-de-trazabilidad)
23. [Cómo Verificar el MVP](#23-cómo-verificar-el-mvp)
24. [Qué NO Está en el MVP](#24-qué-no-está-en-el-mvp)

---

# 1. Propósito

Este documento define los criterios de éxito para cada paso del MVP de Stream Básquet. Cada criterio es:

- **Específico** — describe exactamente qué debe funcionar
- **Medible** — se puede verificar con una acción concreta
- **Alcanzable** — está dentro del alcance del MVP
- **Relevante** — aporta valor al usuario final
- **Temporal** — puede verificarse en menos de 5 minutos

El MVP no es un producto terminado. Es la **versión mínima que demuestra que la tesis del producto funciona**: que un club puede gestionar completamente un partido de básquet en menos de 10 minutos.

---

# 2. Definición de Éxito del MVP

## 2.1 La Prueba Definitiva

> Un club real, nunca antes expuesto a Stream Básquet, puede:
> 1. Crear su club
> 2. Crear una categoría
> 3. Crear un equipo
> 4. Registrar 10+ jugadores
> 5. Autenticarse en el sistema
> 6. Crear una plantilla (roster) por temporada
> 7. Configurar la Lista de Buena Fe
> 8. Crear un partido
> 9. Configurar competencia y temporada
> 10. Convocar jugadores
> 11. Asignar árbitro y oficiales de mesa
> 12. Validar el reglamento
> 13. Iniciar la mesa de control
> 14. Transmitir el partido (opcional)
> 15. Cerrar el partido con eventos registrados
> 16. Consultar estadísticas del partido y de jugadores
> 17. Compartir resultados
>
> **Tiempo total:** menos de 10 minutos.

## 2.2 Criterios de Éxito Global

| # | Criterio | Métrica |
|---|----------|---------|
| G1 | Todos los pasos del MVP están implementados | 17/17 pasos |
| G2 | Un usuario nuevo completa el flujo completo en < 10 min | Tiempo medido |
| G3 | El usuario no necesita ayuda externa (manual, tutorial) | Tasa de finalización autónoma > 80% |
| G4 | Los datos persisten entre sesiones | Recarga de página mantiene datos |
| G5 | No hay errores bloqueantes en el flujo crítico | 0 errores en el happy path |
| G6 | La aplicación funciona en los 3 targets principales | Android, iOS, Web |
| G7 | flutter analyze pasa sin errores ni warnings nuevos | 0 errors, 0 warnings |

## 2.3 Lo Que NO Mide el MVP

El MVP no busca medir:
- Escalabilidad (soportar miles de usuarios simultáneos)
- Rendimiento en condiciones de red adversas
- Features avanzados (scouting, IA, marketplace)
- Cobertura de tests (aunque es deseable)
- Internacionalización completa (solo español en MVP)
- Accesibilidad WCAG completa (aunque se aplican principios básicos)

---

# 3. Paso 1: Crear un Club

**ID:** MVP-01  
**Sprint:** SB-003 ✅ Completado  
**Dependencias:** Ninguna  

## 3.1 Escenario

Un representante de club accede a la plataforma por primera vez y necesita registrar su organización.

## 3.2 Criterios de Éxito

| # | Criterio | Tipo | Estado |
|---|----------|------|--------|
| 01-01 | Existe un formulario para crear un club | Funcional | ✅ |
| 01-02 | El formulario solicita: nombre (obligatorio), nombre corto (opcional), ciudad (opcional), país (opcional) | UX | ✅ |
| 01-03 | El nombre del club debe tener al menos 2 caracteres | Validación | ✅ |
| 01-04 | Al guardar, el club aparece en la lista de clubes | Funcional | ✅ |
| 01-05 | El club creado tiene un ID único | Técnico | ✅ |
| 01-06 | Se puede ver el detalle del club con su información | Funcional | ✅ |
| 01-07 | Se puede editar el club | Funcional | ✅ |
| 01-08 | Se puede eliminar el club (solo si no tiene categorías activas) | Funcional | ✅ |
| 01-09 | El club se muestra en la lista con nombre y ciudad | UX | ✅ |
| 01-10 | La navegación desde la lista al detalle funciona con un tap | UX | ✅ |

## 3.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 01-E1 | Intentar crear club con nombre vacío | Error: "El nombre es obligatorio" |
| 01-E2 | Intentar crear club con nombre de 1 carácter | Error: "Mínimo 2 caracteres" |
| 01-E3 | Intentar eliminar club con categorías activas | Error: "No se puede eliminar un club con categorías activas" |
| 01-E4 | Crear club sin conexión (futuro) | Los datos se guardan localmente |

## 3.4 Verificación

```
1. Abrir la app
2. Ir a Clubes → botón "Agregar" (FAB)
3. Completar: "Club Atlético Buenos Aires", "CABA", "Buenos Aires", "Argentina"
4. Tap "Guardar"
5. Verificar que el club aparece en la lista
6. Tap en el club → ver detalle con nombre, ciudad, país
```

**Tiempo estimado:** 30 segundos

---

# 4. Paso 2: Crear Categorías

**ID:** MVP-02  
**Sprint:** SB-004.5 ✅ Completado  
**Dependencias:** MVP-01 (Club creado)  

## 4.1 Escenario

El club necesita organizar sus equipos por categorías (Primera División, Sub 21, U19, etc.).

## 4.2 Criterios de Éxito

| # | Criterio | Tipo | Estado |
|---|----------|------|--------|
| 02-01 | Existe un formulario para crear categoría dentro de un club | Funcional | ✅ |
| 02-02 | El formulario solicita: nombre (obligatorio), género (opcional), edad mín/máx (opcional), orden (opcional) | UX | ✅ |
| 02-03 | La categoría queda asociada al club automáticamente | Funcional | ✅ |
| 02-04 | Las categorías se muestran ordenadas por displayOrder | UX | ✅ |
| 02-05 | Se puede ver el detalle de la categoría con su información y equipos asociados | Funcional | ✅ |
| 02-06 | Se puede editar la categoría | Funcional | ✅ |
| 02-07 | Se puede eliminar la categoría (solo si no tiene equipos activos) | Funcional | ✅ |
| 02-08 | Las categorías inactivas no se muestran por defecto | UX | ✅ |
| 02-09 | El breadcrumb muestra Club > Categoría | UX | ✅ |

## 4.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 02-E1 | Crear categoría con nombre existente en el mismo club | Error: "Ya existe una categoría con ese nombre" |
| 02-E2 | Edad mín > edad máx | Error: "La edad máxima debe ser mayor a la edad mínima" |
| 02-E3 | Edad mín < 0 | Error: "La edad mínima debe ser 0 o mayor" |
| 02-E4 | Eliminar categoría con equipos activos | Error: "No se puede eliminar una categoría con equipos activos" |

## 4.4 Verificación

```
1. Desde el detalle del club, ir a sección "Categorías"
2. Tap "Agregar"
3. Completar: "Primera División", "Masculino", orden: 1
4. Tap "Guardar"
5. Verificar que la categoría aparece en el detalle del club
6. Tap en la categoría → ver detalle
```

**Tiempo estimado:** 30 segundos

---

# 5. Paso 3: Crear Equipos

**ID:** MVP-03  
**Sprint:** SB-003 (base) + SB-004.5 (refactor) ✅ Completado  
**Dependencias:** MVP-02 (Categoría creada)  

## 5.1 Escenario

Dentro de una categoría, el club necesita crear los equipos que competirán.

## 5.2 Criterios de Éxito

| # | Criterio | Tipo | Estado |
|---|----------|------|--------|
| 03-01 | Existe un formulario para crear equipo dentro de una categoría | Funcional | ✅ |
| 03-02 | El formulario solicita: nombre (obligatorio), nombre corto (opcional), rama (opcional) | UX | ✅ |
| 03-03 | El equipo queda asociado a la categoría y al club automáticamente | Funcional | ✅ |
| 03-04 | Se puede ver el detalle del equipo en contexto de su categoría | Funcional | ✅ |
| 03-05 | El breadcrumb muestra Club > Categoría > Equipo | UX | ✅ |
| 03-06 | La lista de equipos dentro de una categoría se actualiza al crear/eliminar | Funcional | ✅ |
| 03-07 | Se puede editar el equipo | Funcional | ✅ |
| 03-08 | Se puede eliminar el equipo | Funcional | ✅ |
| 03-09 | PlayersPage muestra los jugadores del equipo | Funcional | ✅ |

## 5.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 03-E1 | Crear equipo con nombre vacío | Error: "El nombre es obligatorio" |
| 03-E2 | La rama del equipo difiere del género de la categoría | Se permite (DL-022) |

## 5.4 Verificación

```
1. Desde el detalle de la categoría, tap "Agregar" (equipo)
2. Completar: "SBC Primera", "SBC 1ra"
3. Tap "Guardar"
4. Verificar que el equipo aparece en la categoría
5. Tap en el equipo → ver detalle con breadcrumb Club > Categoría > Equipo
```

**Tiempo estimado:** 30 segundos

---

# 6. Paso 4: Registrar Jugadores

**ID:** MVP-04  
**Sprint:** SB-005 ✅ Completado  
**Dependencias:** MVP-03 (Equipo creado)  

## 6.1 Escenario

El club necesita registrar los jugadores de su equipo con datos personales y deportivos.

## 6.2 Criterios de Éxito

| # | Criterio | Tipo | Estado |
|---|----------|------|--------|
| 04-01 | Existe un formulario para crear jugador con datos personales y deportivos | Funcional | ✅ |
| 04-02 | El formulario incluye: nombre completo (obligatorio), equipo, posición, número, altura, peso, mano dominante, fecha de nacimiento, email | UX | ✅ |
| 04-03 | Se puede seleccionar el equipo del jugador desde un dropdown | UX | ✅ |
| 04-04 | Se puede seleccionar la posición desde un dropdown (PG, SG, SF, PF, C) | UX | ✅ |
| 04-05 | Se puede seleccionar la mano dominante desde un dropdown | UX | ✅ |
| 04-06 | El jugador guardado aparece en la lista de jugadores del equipo | Funcional | ✅ |
| 04-07 | El detalle del jugador muestra: nombre, posición, número, altura, peso, mano, edad, equipo, licencia, apto médico | UX | ✅ |
| 04-08 | Se puede editar el jugador | Funcional | ✅ |
| 04-09 | Se puede eliminar el jugador (baja lógica, cambia a estado inactivo) | Funcional | ✅ |
| 04-10 | Existe una pantalla "Jugadores" global con búsqueda | UX | ✅ |
| 04-11 | El FAB "+" en PlayersPage navega a creación de jugador | UX | ✅ |

## 6.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 04-E1 | Crear jugador con nombre vacío | Error: "El nombre es obligatorio" |
| 04-E2 | Número de camiseta duplicado en el mismo equipo | Advertencia (regla JUG-004, implementación futura) |
| 04-E3 | Jugador sin equipo asignado | Se permite (teamId null) |
| 04-E4 | Eliminar jugador | Cambia a PlayerStatus.inactivo (baja lógica) |
| 04-E5 | Buscar jugador por nombre | Filtro en tiempo real en PlayersPage |

## 6.4 Verificación

```
1. Ir a Jugadores → tap FAB "+"
2. Completar nombre: "Juan Pérez", seleccionar equipo, posición "Base", número "7"
3. Opcional: altura 185, peso 80, mano derecha, fecha nacimiento
4. Tap "Guardar"
5. Verificar que el jugador aparece en la lista de jugadores
6. Tap en el jugador → ver detalle completo
7. Verificar que el jugador aparece en TeamDetailPage
```

**Tiempo estimado:** 45 segundos por jugador

---

# 7. Paso 5: Crear un Partido

**ID:** MVP-05  
**Sprint:** SB-013 (futuro)  
**Dependencias:** MVP-03 (Equipos creados), MVP-04 (Jugadores registrados)  
**Estado:** 📝 Pendiente  

## 7.1 Escenario

El club necesita programar un partido entre dos de sus equipos (o entre un equipo del club y uno visitante).

## 7.2 Criterios de Éxito

| # | Criterio | Tipo |
|---|----------|------|
| 05-01 | Existe un formulario para crear partido | Funcional |
| 05-02 | Se pueden seleccionar dos equipos: local y visitante | UX |
| 05-03 | Se puede seleccionar fecha, hora y sede del partido | UX |
| 05-04 | El partido se asocia a una competencia y temporada | Funcional |
| 05-05 | El partido creado aparece en el calendario de partidos | Funcional |
| 05-06 | El detalle del partido muestra: fecha, sede, equipos, estado (Programado) | UX |
| 05-07 | El partido puede editarse antes de comenzar | Funcional |
| 05-08 | El partido puede cancelarse antes de comenzar | Funcional |
| 05-09 | Se valida que los equipos tengan jugadores registrados | Validación |
| 05-10 | Los dos equipos no pueden ser el mismo | Validación (PART-005) |

## 7.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 05-E1 | Seleccionar mismo equipo como local y visitante | Error |
| 05-E2 | Crear partido con equipo sin jugadores | Advertencia |
| 05-E3 | Crear partido en fecha pasada | Permitido (para cargar resultados) |
| 05-E4 | Crear partido sin sede | Permitido (venueId opcional) |

## 7.4 Verificación

```
1. Ir a Partidos → tap "Agregar"
2. Seleccionar equipo local, equipo visitante
3. Seleccionar fecha, hora (opcional: sede)
4. Tap "Guardar"
5. Verificar que el partido aparece en el calendario
6. Tap en el partido → ver detalle
```

**Tiempo estimado:** 45 segundos

---

# 8. Paso 6: Generar la Convocatoria

**ID:** MVP-06  
**Sprint:** Futuro  
**Dependencias:** MVP-05 (Partido creado), MVP-04 (Jugadores registrados)  
**Estado:** 📝 Pendiente  

## 8.1 Escenario

El coach necesita convocar a los jugadores para el partido programado.

## 8.2 Criterios de Éxito

| # | Criterio | Tipo |
|---|----------|------|
| 06-01 | Existe una interfaz para crear convocatoria desde el partido | Funcional |
| 06-02 | Se muestra la lista de jugadores del equipo con sus datos | UX |
| 06-03 | El coach puede seleccionar/deseleccionar jugadores | UX |
| 06-04 | Se muestra la cantidad de jugadores convocados (mín/máx según reglamento) | Validación |
| 06-05 | La convocatoria tiene una fecha límite de confirmación | Funcional |
| 06-06 | Los jugadores convocados reciben notificación | Funcional |
| 06-07 | El coach puede ver el estado de cada convocado (pendiente, confirmado, rechazado) | UX |
| 06-08 | Solo jugadores en la Lista de Buena Fe pueden ser convocados | Validación (LBF-001) |
| 06-09 | La convocatoria puede modificarse hasta N horas antes del partido | Funcional |
| 06-10 | El historial de convocatorias del jugador es accesible | UX |

## 8.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 06-E1 | Convocar menos del mínimo requerido | Error: "Debe convocar al menos N jugadores" |
| 06-E2 | Convocar más del máximo permitido | Error: "Máximo N jugadores por equipo" |
| 06-E3 | Jugador ya convocado a otro partido en el mismo horario | Advertencia (CONV-007) |
| 06-E4 | Jugador no está en la LBF | Error: "El jugador no está en la Lista de Buena Fe" |

## 8.4 Verificación

```
1. Desde el detalle del partido, tap "Convocar"
2. Ver lista de jugadores del equipo local
3. Seleccionar 10 jugadores
4. Tap "Enviar convocatoria"
5. Verificar que los jugadores aparecen con estado "Pendiente"
```

**Tiempo estimado:** 45 segundos

---

# 9. Paso 7: Validar el Reglamento

**ID:** MVP-07  
**Sprint:** Futuro  
**Dependencias:** MVP-06 (Convocatoria generada)  
**Estado:** 📝 Pendiente  

## 9.1 Escenario

Antes del partido, el sistema valida automáticamente que se cumplan todas las reglas del reglamento aplicable.

## 9.2 Criterios de Éxito

| # | Criterio | Tipo |
|---|----------|------|
| 07-01 | El sistema valida que todos los jugadores convocados están en la LBF | Validación automática |
| 07-02 | El sistema valida la edad de cada jugador contra la categoría | Validación automática (ELEG-001) |
| 07-03 | El sistema valida que no hay sanciones activas que impidan jugar | Validación automática (ELEG-004) |
| 07-04 | Se valida la cantidad mínima de jugadores por equipo | Validación automática |
| 07-05 | Se valida la documentación requerida (apto médico, licencia) | Validación automática |
| 07-06 | Los errores de validación se muestran claramente | UX |
| 07-07 | El coach puede corregir los errores antes del partido | Funcional |
| 07-08 | La validación se puede ejecutar nuevamente después de corregir | Funcional |
| 07-09 | La validación exitosa genera un reporte visible | UX |
| 07-10 | No se puede iniciar la mesa si la validación falla | Control (MESA-001) |

## 9.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 07-E1 | Jugador con edad fuera del rango de la categoría | Error: "El jugador X no cumple con el rango etario" |
| 07-E2 | Jugador suspendido | Error: "El jugador X tiene una sanción activa" |
| 07-E3 | Jugador sin apto médico | Advertencia: "El jugador X no tiene apto médico registrado" |
| 07-E4 | Equipo con menos jugadores del mínimo | Error: "El equipo Y tiene N jugadores, mínimo requerido: M" |

## 9.4 Verificación

```
1. Desde el partido, tap "Validar reglamento"
2. El sistema ejecuta todas las validaciones automáticas
3. Si hay errores: se muestran con mensajes claros
4. Corregir errores → tap "Validar nuevamente"
5. Si todo OK: mensaje "Validación exitosa"
```

**Tiempo estimado:** 15 segundos (automático)

---

# 10. Paso 8: Iniciar la Mesa

**ID:** MVP-08  
**Sprint:** SB-013 / SB-014 (futuro)  
**Dependencias:** MVP-07 (Validación exitosa)  
**Estado:** 📝 Pendiente  

## 10.1 Escenario

El planillero/operador de mesa abre la planilla electrónica y prepara el partido para el registro de eventos en vivo.

## 10.2 Criterios de Éxito

| # | Criterio | Tipo |
|---|----------|------|
| 08-01 | Existe una interfaz "Mesa de Control" accesible desde el partido | Funcional |
| 08-02 | La mesa muestra: marcador, tiempo, período, faltas por equipo | UX |
| 08-03 | El operador puede registrar la alineación inicial (5 jugadores por equipo) | Funcional |
| 08-04 | Se puede iniciar el cronómetro del partido | Funcional |
| 08-05 | Se puede pausar/reanudar el cronómetro | Funcional |
| 08-06 | Se pueden registrar eventos: punto (1, 2, 3), falta, cambio, tiempo muerto | Funcional |
| 08-07 | Los eventos actualizan el marcador automáticamente | Funcional |
| 08-08 | Se muestra el conteo de faltas por jugador | UX |
| 08-09 | Se muestra el estado de bonus por equipo | UX |
| 08-10 | Los eventos no se pueden eliminar una vez registrados | Inmutabilidad (MESA-012) |

## 10.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 08-E1 | Intentar registrar más de 5 jugadores en cancha | Error |
| 08-E2 | Jugador con 5 faltas intenta seguir jugando | Error, debe ser sustituido (MESA-007) |
| 08-E3 | Registrar punto sin especificar valor | Error, debe ser 1, 2 o 3 |
| 08-E4 | Intentar registrar evento antes de iniciar el partido | Error |
| 08-E5 | Registrar cambio de un jugador descalificado | Error (no puede volver a entrar) |

## 10.4 Verificación

```
1. Desde el partido, tap "Mesa de Control"
2. Ver la interfaz de mesa: marcador 0-0, período 1, tiempo 10:00
3. Registrar alineación inicial (5 jugadores por equipo)
4. Tap "Iniciar partido"
5. Registrar: punto de 2 del jugador X → marcador 2-0
6. Registrar: falta del jugador Y → conteo de faltas actualizado
```

**Tiempo estimado:** 2 minutos

---

# 11. Paso 9: Transmitir el Partido

**ID:** MVP-09  
**Sprint:** SB-015 (futuro)  
**Dependencias:** MVP-08 (Mesa iniciada)  
**Estado:** 📝 Pendiente  

## 11.1 Escenario

El partido se transmite en vivo con estadísticas superpuestas.

## 11.2 Criterios de Éxito

| # | Criterio | Tipo |
|---|----------|------|
| 09-01 | Existe un botón "Iniciar transmisión" en la mesa de control | Funcional |
| 09-02 | La transmisión usa HLS como protocolo principal | Técnico (DL-006) |
| 09-03 | El reproductor de video se muestra en la pantalla de partido en vivo | UX |
| 09-04 | Las estadísticas en vivo se superponen al video | UX |
| 09-05 | La transmisión es accesible desde la sección "En Vivo" | Funcional |
| 09-06 | La latencia de transmisión es < 5s para HLS | Técnico (STREAM-005) |
| 09-07 | La calidad mínima es 720p | Técnico (STREAM-006) |
| 09-08 | La transmisión puede ser pública o privada | Funcional (STREAM-003) |
| 09-09 | La transmisión finaliza al cerrar la planilla | Automático (STREAM-009) |
| 09-10 | El stream se almacena para VOD | Funcional (STREAM-010) |

## 11.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 09-E1 | Iniciar transmisión sin cámara disponible | Error: "No se detectó cámara" |
| 09-E2 | Red móvil de baja calidad | Adaptación automática a menor bitrate |
| 09-E3 | El espectador no tiene conexión | Mensaje: "Sin conexión" |
| 09-E4 | Pérdida de conexión durante transmisión | Reintento automático |

## 11.4 Verificación

```
1. Desde la mesa de control, tap "Iniciar transmisión"
2. Verificar que el video comienza a transmitirse
3. Abrir la sección "En Vivo" desde otro dispositivo
4. Ver el partido en la lista de en vivo
5. Tap → ver video + estadísticas superpuestas
```

**Tiempo estimado:** 30 segundos

---

# 12. Paso 10: Cerrar el Partido

**ID:** MVP-10  
**Sprint:** SB-013 / SB-014 (futuro)  
**Dependencias:** MVP-08 (Mesa en curso)  
**Estado:** 📝 Pendiente  

## 12.1 Escenario

El partido termina. El operador cierra la planilla. Los datos quedan inmutables.

## 12.2 Criterios de Éxito

| # | Criterio | Tipo |
|---|----------|------|
| 10-01 | Existe un botón "Finalizar partido" en la mesa de control | Funcional |
| 10-02 | Al finalizar, se muestra un resumen del resultado final | UX |
| 10-03 | Se solicita confirmación antes de cerrar | UX (diálogo de confirmación) |
| 10-04 | Los capitanes y árbitro pueden firmar digitalmente | Funcional (FIRMA-005) |
| 10-05 | Una vez cerrada, la planilla es inmutable | Inmutabilidad (PART-008) |
| 10-06 | Las estadísticas finales se calculan automáticamente | Funcional |
| 10-07 | El partido cambia a estado "Finalizado" | Funcional |
| 10-08 | El marcador final es visible en el detalle del partido | UX |
| 10-09 | Los historiales de jugadores se actualizan | Funcional |
| 10-10 | La planilla cerrada es exportable a PDF | Funcional |

## 12.3 Casos Borde

| # | Caso | Comportamiento esperado |
|---|------|------------------------|
| 10-E1 | Intentar cerrar con período en curso | Error: "El partido no puede finalizar durante un período" |
| 10-E2 | Intentar cerrar con marcador empatado | Advertencia: "El partido está empatado. ¿Agregar prórroga?" |
| 10-E3 | Intentar modificar un evento después de cerrado | Error: "El partido ya está finalizado" |
| 10-E4 | Cierre sin firmas de capitanes | Se permite (configurable por reglamento) |

## 12.4 Verificación

```
1. En la mesa de control, tap "Finalizar partido"
2. Confirmar en el diálogo
3. Ver resumen del resultado
4. Verificar que el partido aparece como "Finalizado"
5. Verificar que las estadísticas de jugadores se actualizaron
```

**Tiempo estimado:** 30 segundos

---

# 13. Paso 11: Consultar las Estadísticas

**ID:** MVP-11  
**Sprint:** SB-005 (básico) + SB-013/SB-014 (completo)  
**Dependencias:** MVP-10 (Partido cerrado)  
**Estado:** ⚡ Parcial (estadísticas de jugador visibles en perfil)

## 13.1 Escenario

Después del partido, cualquier usuario puede consultar las estadísticas del partido y de los jugadores.

## 13.2 Criterios de Éxito

| # | Criterio | Tipo | Estado |
|---|----------|------|--------|
| 11-01 | El detalle del partido muestra el marcador final | UX | 📝 |
| 11-02 | El detalle del partido muestra estadísticas por jugador (puntos, faltas) | UX | 📝 |
| 11-03 | El detalle del jugador muestra sus estadísticas de carrera | UX | 📝 |
| 11-04 | Las estadísticas se actualizan automáticamente al cerrar el partido | Funcional | 📝 |
| 11-05 | Se pueden filtrar estadísticas por temporada | UX | 📝 |
| 11-06 | Se pueden filtrar estadísticas por competencia | UX | 📝 |
| 11-07 | Las estadísticas del equipo están disponibles | UX | 📝 |
| 11-08 | Los datos son exportables (CSV, JSON) | Funcional | 📝 |
| 11-09 | Las estadísticas de carrera del jugador son accesibles desde su perfil | UX | ✅ |
| 11-10 | El perfil del jugador muestra datos personales y posición | UX | ✅ |

## 13.3 Verificación

```
1. Ir al detalle del partido finalizado
2. Ver marcador, estadísticas por jugador
3. Ir al perfil de un jugador
4. Ver sus estadísticas de carrera
5. Exportar datos (opcional)
```

**Tiempo estimado:** 30 segundos

---

# 14. Paso 12: Autenticar Usuario

**ID:** MVP-12  
**Sprint:** SB-008 (futuro)  
**Dependencias:** MVP-04 (Jugadores registrados)  
**Estado:** 📝 Pendiente

## 14.1 Escenario

El usuario necesita iniciar sesión en el sistema para acceder a funcionalidades protegidas.

## 14.2 Criterios de Éxito

| # | Criterio | Tipo | Target |
|---|----------|------|--------|
| 12-01 | Existe una pantalla de login con email y contraseña | Funcional | Pantalla visible |
| 12-02 | El login valida credenciales contra el sistema | Funcional | Respuesta < 2s |
| 12-03 | Las rutas protegidas redirigen al login si no hay sesión | Seguridad | Redirección automática |
| 12-04 | El usuario puede cerrar sesión | Funcional | Botón visible en perfil |
| 12-05 | La sesión persiste entre reinicios de app | UX | Token válido > 24h |

## 14.3 Verificación

```
1. Abrir la app sin sesión → redirige a login
2. Ingresar credenciales válidas
3. Verificar acceso a rutas protegidas
4. Cerrar sesión → redirige a login
5. Reabrir app → sesión activa
```

**Tiempo estimado:** 20 segundos

---

# 15. Paso 13: Crear Plantilla (Roster)

**ID:** MVP-13  
**Sprint:** SB-014  
**Dependencias:** MVP-04 (Jugadores registrados)  
**Estado:** ✅ Completado

## 15.1 Escenario

El club asigna sus jugadores a una plantilla de temporada con número y posición específicos.

## 15.2 Criterios de Éxito

| # | Criterio | Tipo | Target |
|---|----------|------|--------|
| 13-01 | Existe interfaz para crear un roster (plantilla) | Funcional | Pantalla accesible desde equipo | ✅ |
| 13-02 | Se seleccionan jugadores del equipo | Funcional | Lista de jugadores disponibles | ✅ |
| 13-03 | Cada jugador en roster tiene número y posición | Funcional | Campos obligatorios | ✅ |
| 13-04 | El roster se asocia a una temporada | Funcional | Selector de temporada | ✅ |
| 13-05 | Un jugador no puede estar en dos roster simultáneos | Validación | Error si ya asignado | ✅ |
| 13-06 | El roster se puede modificar antes de la LBF | Funcional | Edición permitida | ✅ |

## 15.3 Verificación

```
1. Ir a Temporadas → crear/ver temporada activa
2. Ir a Equipos → seleccionar equipo → ver sección "Plantilla"
3. Tap "Crear Roster" o "Agregar jugador"
4. Seleccionar jugador, asignar número y posición
5. Guardar → verificar que el jugador aparece en la plantilla
6. Tap "Eliminar" → verificar baja lógica (confirmación + desaparición de lista)
```

**Tiempo estimado:** 1 minuto

**Tests:** 9 tests unitarios en `test/features/tournaments/domain/roster_rules_test.dart` verifican reglas de integridad (sin duplicados, dorsal único, fechas coherentes, temporada cerrada).

---

# 16. Paso 14: Configurar Lista de Buena Fe

**ID:** MVP-14  
**Sprint:** Futuro  
**Dependencias:** MVP-13 (Roster creado)  
**Estado:** 📝 Pendiente

## 16.1 Escenario

El club presenta la Lista de Buena Fe (LBF) ante la competencia, habilitando a los jugadores para ser convocados.

## 16.2 Criterios de Éxito

| # | Criterio | Tipo | Target |
|---|----------|------|--------|
| 14-01 | Existe interfaz para generar LBF desde el roster | Funcional | Botón "Generar LBF" |
| 14-02 | La LBF incluye todos los jugadores del roster | Funcional | Lista completa |
| 14-03 | La LBF tiene fecha de presentación | Funcional | Timestamp automático |
| 14-04 | Solo jugadores en LBF pueden ser convocados | Validación | Error si no está en LBF |
| 14-05 | La LBF se puede actualizar antes del cierre de inscripción | Funcional | Ventana de modificación |

## 16.3 Verificación

```
1. Desde el roster, tap "Generar LBF"
2. Verificar lista de jugadores incluidos
3. Confirmar presentación
4. Verificar estado: "LBF presentada"
```

**Tiempo estimado:** 15 segundos

---

# 17. Paso 15: Configurar Competencia y Temporada

**ID:** MVP-15  
**Sprint:** SB-014 (temporada) + Futuro (competencia)  
**Dependencias:** MVP-03 (Equipos creados)  
**Estado:** ⚡ Parcial (Season implementado, Competition pendiente)

## 17.1 Escenario

El club o federación crea la competencia y temporada que enmarca los partidos.

## 17.2 Criterios de Éxito

| # | Criterio | Tipo | Target |
|---|----------|------|--------|
| 15-01 | Existe interfaz para crear una competencia | Funcional | Formulario de competencia | 📝 |
| 15-02 | La competencia tiene nombre, tipo y federación | Funcional | Campos obligatorios | 📝 |
| 15-03 | Existe interfaz para crear una temporada | Funcional | Formulario independiente (sin competencia aún) | ✅ |
| 15-04 | La temporada tiene nombre, fechas de inicio y fin, y estado | Funcional | Campos obligatorios | ✅ |
| 15-05 | Los equipos participantes se asignan a la temporada | Funcional | Selector de equipos | ✅ |
| 15-06 | El partido se asocia a competencia y temporada automáticamente | Funcional | FK en creación de partido | 📝 |

## 17.3 Verificación

```
1. Ir a "Competencias" → "Nueva competencia"
2. Completar nombre, tipo (Liga)
3. Guardar → crear temporada "2026"
4. Asignar equipos participantes
5. Crear partido → verificar que hereda competencia/temporada
```

**Tiempo estimado:** 1 minuto

---

# 18. Paso 16: Asignar Árbitro y Mesa

**ID:** MVP-16  
**Sprint:** Futuro  
**Dependencias:** MVP-05 (Partido creado)  
**Estado:** 📝 Pendiente

## 18.1 Escenario

Antes del partido, se asignan el árbitro y los oficiales de mesa.

## 18.2 Criterios de Éxito

| # | Criterio | Tipo | Target |
|---|----------|------|--------|
| 16-01 | Existe interfaz para asignar árbitro al partido | Funcional | Selector de árbitro |
| 16-02 | Existe interfaz para asignar oficiales de mesa | Funcional | Planillero, cronometrista |
| 16-03 | Los oficiales quedan registrados en el acta del partido | Funcional | Datos visibles en detalle |
| 16-04 | Un mismo oficial no puede estar en dos partidos simultáneos | Validación | Conflicto horario |

## 18.3 Verificación

```
1. Desde el detalle del partido, tap "Asignar oficiales"
2. Seleccionar árbitro
3. Seleccionar planillero y cronometrista
4. Guardar → verificar asignación en acta
```

**Tiempo estimado:** 30 segundos

---

# 19. Paso 17: Compartir Resultados

**ID:** MVP-17  
**Sprint:** Futuro  
**Dependencias:** MVP-10 (Partido cerrado)  
**Estado:** 📝 Pendiente

## 19.1 Escenario

Después del partido, el club comparte el resultado con su comunidad.

## 19.2 Criterios de Éxito

| # | Criterio | Tipo | Target |
|---|----------|------|--------|
| 17-01 | Existe botón "Compartir resultado" en el partido finalizado | Funcional | Botón visible |
| 17-02 | Se genera una imagen del resultado para compartir | Funcional | Imagen generada en < 3s |
| 17-03 | El resultado se puede compartir por redes sociales | Funcional | Share sheet nativo |
| 17-04 | El resultado se puede exportar a PDF | Funcional | PDF generado en < 5s |
| 17-05 | El resultado compartido incluye: equipos, marcador, fecha | UX | Datos visibles en preview |

## 19.3 Verificación

```
1. Ir al detalle del partido finalizado
2. Tap "Compartir"
3. Ver preview de resultado
4. Seleccionar red social o exportar PDF
```

**Tiempo estimado:** 15 segundos

---

# 20. Criterios de Tiempo

## 14.1 Tiempo Máximo por Paso

| Paso | Tiempo máximo | Usuario |
|------|---------------|---------|
| Crear Club | 30s | Directivo |
| Crear Categorías | 30s | Directivo |
| Crear Equipos | 30s | Directivo |
| Registrar 5+ Jugadores | 3 min | Directivo/Coach |
| Autenticar Usuario | 20s | Coach |
| Crear Plantilla (Roster) | 1 min | Directivo/Coach |
| Configurar LBF | 15s | Directivo/Coach |
| Crear Partido | 45s | Coach |
| Configurar Competencia/Temporada | 1 min | Directivo |
| Generar Convocatoria | 45s | Coach |
| Asignar Árbitro y Mesa | 30s | Planillero |
| Validar Reglamento | 15s | Automático |
| Iniciar Mesa | 2 min | Planillero |
| Iniciar Transmisión | 30s | Planillero |
| Cerrar Partido | 30s | Planillero |
| Consultar Estadísticas | 30s | Cualquiera |
| Compartir Resultados | 15s | Cualquiera |
| **Total** | **~10.5 min** | |

## 14.2 Tiempos de Respuesta del Sistema

| Operación | Tiempo máximo |
|-----------|---------------|
| Carga de lista (clubs, equipos, jugadores) | < 500ms |
| Guardado de formulario | < 1s |
| Registro de evento en mesa | < 200ms |
| Actualización de marcador | < 100ms |
| Validación de reglamento | < 2s |
| Exportación de datos | < 3s |
| Inicio de transmisión | < 5s |
| Latencia de estadísticas en vivo | < 500ms |

---

# 21. Criterios Transversales

## 21.1 UX

| # | Criterio | Cómo se verifica | Target |
|---|----------|-----------------|--------|
| UX-01 | Todas las pantallas manejan loading, error, empty y data states | Inspección visual | 4 states visibles |
| UX-02 | Las acciones destructivas tienen confirmación | Tap "Eliminar" → diálogo | Diálogo visible |
| UX-03 | El breadcrumb está presente en pantallas con profundidad >= 2 | Inspección visual | Breadcrumb visible |
| UX-04 | El botón "Atrás" está presente en todas las subpantallas | Inspección visual | Botón visible |
| UX-05 | Los formularios tienen botón Guardar visible (no al final del scroll) | Inspección visual | Botón siempre visible |
| UX-06 | Los errores muestran mensajes claros, no códigos | Forzar error | Texto legible |
| UX-07 | Los campos obligatorios están marcados | Inspección visual | Asterisco o etiqueta |
| UX-08 | La navegación mantiene el estado al cambiar de branch | Probar flujo | Estado preservado |
| UX-09 | No hay texto placeholder ("lorem ipsum", "ejemplo") en producción | Inspección | 0 textos dummy |
| UX-10 | Toda la interfaz está en español (MVP) | Inspección | 100% español |

## 21.2 Técnicos

| # | Criterio | Cómo se verifica | Target |
|---|----------|-----------------|--------|
| T-01 | flutter analyze: 0 errores, 0 warnings | `flutter analyze` | 0 errors, 0 warnings |
| T-02 | La app compila en Android | `flutter build apk --debug` | Build exitoso |
| T-03 | La app compila en iOS | `flutter build ios --debug --no-codesign` | Build exitoso |
| T-04 | La app compila en Web | `flutter build web` | Build exitoso |
| T-05 | No hay dependencias con vulnerabilidades conocidas | `flutter pub outdated` | 0 vulnerabilidades |
| T-06 | Los datos mock son reemplazables por datos reales | Verificar capa de repositorio | Interfaz abstracta |
| T-07 | El tema claro/oscuro se aplica globalmente | Cambiar tema | Tema consistente |
| T-08 | Los providers no pierden estado al navegar | Probar navegación | Estado mantenido |

## 21.3 Calidad

| # | Criterio | Target |
|---|----------|--------|
| Q-01 | Cobertura de tests unitarios | > 60% |
| Q-02 | Cobertura de tests widget (pantallas críticas) | > 50% |
| Q-03 | Sin crashes en el flujo crítico del MVP | 0 crashes |
| Q-04 | Tiempo de carga inicial < 2s | Medición |
| Q-05 | Sin fugas de memoria en navegación | Profile |

---

# 22. Matriz de Trazabilidad

| Paso MVP | Sprint de implementación | Depende de | Estado |
|----------|-------------------------|------------|--------|
| MVP-01: Crear Club | SB-003 | — | ✅ |
| MVP-02: Crear Categorías | SB-004.5 | MVP-01 | ✅ |
| MVP-03: Crear Equipos | SB-003 / SB-004.5 | MVP-02 | ✅ |
| MVP-04: Registrar Jugadores | SB-005 | MVP-03 | ✅ |
| MVP-05: Autenticar Usuario | SB-008 | MVP-04 | 📝 |
| MVP-06: Crear Plantilla (Roster) | SB-014 | MVP-04 | ✅ |
| MVP-07: Configurar LBF | Futuro | MVP-06 | 📝 |
| MVP-08: Crear Partido | SB-013 | MVP-03, MVP-04 | 📝 |
| MVP-09: Configurar Competencia/Temporada | SB-014 (temp.) + Futuro (comp.) | MVP-03 | ⚡ |
| MVP-10: Generar Convocatoria | Futuro | MVP-08, MVP-07 | 📝 |
| MVP-11: Asignar Árbitro y Mesa | Futuro | MVP-08 | 📝 |
| MVP-12: Validar Reglamento | Futuro | MVP-10 | 📝 |
| MVP-13: Iniciar Mesa | SB-013 / SB-014 | MVP-12 | 📝 |
| MVP-14: Transmitir Partido | SB-015 | MVP-13 | 📝 |
| MVP-15: Cerrar Partido | SB-013 / SB-014 | MVP-13 | 📝 |
| MVP-16: Consultar Estadísticas | SB-005 (parcial) / SB-013-014 | MVP-15 | ⚡ |
| MVP-17: Compartir Resultados | Futuro | MVP-15 | 📝 |

---

# 23. Cómo Verificar el MVP

## 23.1 Verificación Manual (Requerida)

Al final de cada sprint que avanza el MVP, un miembro del equipo debe ejecutar la prueba completa:

```
 1. Resetear datos mock a estado inicial
 2. Iniciar cronómetro
 3. Crear club → "Club Test"
 4. Crear categoría → "Primera División" (Masculino)
 5. Crear equipo → "Equipo Test" (en la categoría)
 6. Registrar 5+ jugadores en el equipo
 7. Autenticarse en el sistema
 8. Crear plantilla (roster) con jugadores
 9. Configurar Lista de Buena Fe
10. Crear partido (local = Equipo Test, visitante = Equipo Test 2)
11. Configurar competencia y temporada
12. Generar convocatoria
13. Asignar árbitro y oficiales de mesa
14. Validar reglamento
15. Iniciar mesa de control
16. (Opcional) Iniciar transmisión
17. Cerrar partido
18. Consultar estadísticas
19. Compartir resultado
20. Detener cronómetro
```

**Resultado esperado:** Tiempo total < 10 minutos. Sin errores bloqueantes.

## 23.2 Verificación Automática (Deseable)

Para cada paso del MVP, debe existir al menos un test que verifique el criterio de éxito principal:

```dart
// Ejemplo:
test('MVP-01: crear club exitosamente', () async {
  await clubNotifier.createClub(Club(
    id: 'test',
    name: 'Club Test',
  ));
  final clubs = await clubNotifier.build();
  expect(clubs, contains(predicate((c) => c.name == 'Club Test')));
});
```

## 23.3 Checklist de Liberación del MVP

Antes de declarar el MVP como completo, verificar:

- [ ] Todos los pasos MVP-01 a MVP-17 están implementados
- [ ] La prueba de 10 minutos se completa exitosamente
- [ ] flutter analyze: 0 errors, 0 warnings
- [ ] La app compila en Android, iOS y Web
- [ ] No hay bugs críticos conocidos en el flujo principal
- [ ] Los datos persisten entre sesiones (con Drift)
- [ ] El flujo fue probado por al menos una persona externa al equipo de desarrollo
- [ ] Este documento está actualizado con el estado real de cada paso

---

# 24. Qué NO Está en el MVP

## 24.1 Excluido del Alcance

| Feature | Motivo | Sprint estimado |
|---------|--------|-----------------|
| Autenticación con roles y permisos | No necesario para flujo básico | SB-008 |
| Offline-first completo | Complejidad alta, no bloqueante | SB-007 |
| Streaming con WebRTC | HLS es suficiente para MVP | SB-015 (mejora) |
| Torneos y fixtures | Alcance limitado a partido individual | SB-016 |
| Notificaciones push | No crítico para la demostración | SB-019 |
| Múltiples idiomas | Solo español en MVP | Futuro |
| Exportación de datos | Post-MVP | SB-022 |
| Panel de administración | Post-MVP | SB-021 |
| Diseño responsive avanzado | Mobile-first es suficiente | SB-023 |
| Tests de integración | Los tests unitarios y widget son prioridad | Continuo |

## 24.2 Lo Que se Simplifica en el MVP

| Feature | Versión MVP | Versión completa |
|---------|-------------|-----------------|
| Mesa de control | Eventos básicos (puntos, faltas, cambios) | Todos los tipos de eventos, correcciones |
| Streaming | HLS sin overlay | HLS + WebRTC + overlay de estadísticas |
| Convocatoria | Manual desde la UI | Automática con notificaciones push |
| Validación | Reglas básicas (edad, LBF) | Reglas completas configurables |
| Estadísticas | Básicas del partido | Avanzadas, comparativas, históricas |
| Base de datos | En memoria (mock) | Drift offline-first + API remota |

---

## Apéndice A: Resumen de Estado del MVP

| Paso | Estado | Sprint | Verificado |
|------|--------|--------|------------|
| MVP-01: Crear Club | ✅ | SB-003 | ✅ |
| MVP-02: Crear Categorías | ✅ | SB-004.5 | ✅ |
| MVP-03: Crear Equipos | ✅ | SB-003 / SB-004.5 | ✅ |
| MVP-04: Registrar Jugadores | ✅ | SB-005 | ✅ |
| MVP-05: Autenticar Usuario | 📝 | SB-008 | ❌ |
| MVP-06: Crear Plantilla (Roster) | ✅ | SB-014 | ❌ |
| MVP-07: Configurar LBF | 📝 | Futuro | ❌ |
| MVP-08: Crear Partido | 📝 | SB-013 | ❌ |
| MVP-09: Configurar Competencia/Temporada | ⚡ | SB-014 (temp.) + Futuro (comp.) | ❌ |
| MVP-10: Generar Convocatoria | 📝 | Futuro | ❌ |
| MVP-11: Asignar Árbitro y Mesa | 📝 | Futuro | ❌ |
| MVP-12: Validar Reglamento | 📝 | Futuro | ❌ |
| MVP-13: Iniciar Mesa | 📝 | SB-013 / SB-014 | ❌ |
| MVP-14: Transmitir Partido | 📝 | SB-015 | ❌ |
| MVP-15: Cerrar Partido | 📝 | SB-013 / SB-014 | ❌ |
| MVP-16: Consultar Estadísticas | ⚡ Parcial | SB-005 + SB-013 | ❌ |
| MVP-17: Compartir Resultados | 📝 | Futuro | ❌ |

**Progreso general:** 5/17 pasos completados + 1 parcial (29% + 6% parcial)

---

*Este documento es un documento vivo. Se actualiza al final de cada sprint con el estado real de cada paso del MVP. Los criterios pueden refinarse sin cambiar el objetivo fundamental: 17 pasos en menos de 10 minutos.*

*Stream Básquet — 2026*
