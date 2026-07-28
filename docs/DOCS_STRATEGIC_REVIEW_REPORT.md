# Stream Básquet — Documentación: Revisión Estratégica

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Completado  

---

## Tabla de Contenidos

1. [Resumen Ejecutivo](#1-resumen-ejecutivo)
2. [Alcance de la Revisión](#2-alcance-de-la-revisión)
3. [Matriz de Consistencia](#3-matriz-de-consistencia)
4. [Hallazgos](#4-hallazgos)
5. [Inconsistencias Detectadas](#5-inconsistencias-detectadas)
6. [Gaps de Documentación](#6-gaps-de-documentación)
7. [Contradicciones](#7-contradicciones)
8. [Recomendaciones](#8-recomendaciones)
9. [Acciones Prioritarias](#9-acciones-prioritarias)
10. [Checklist de Salud Documental](#10-checklist-de-salud-documental)
11. [Resolución de Inconsistencias](#11-resolución-de-inconsistencias-sb-docs-002)

---

# 1. Resumen Ejecutivo

Se revisaron 11 documentos fundacionales del proyecto Stream Básquet para evaluar consistencia, completitud y alineación estratégica.

## Estado general

| Indicador | Estado |
|-----------|--------|
| Documentos revisados | 11 de 11 |
| Inconsistencias críticas | 2 |
| Inconsistencias medias | 3 |
| Inconsistencias leves | 3 |
| Gaps de documentación | 5 |
| Contradicciones directas | 2 |
| Recomendaciones generadas | 12 |
| Acciones urgentes | 3 |
| **Inconsistencias resueltas en SB-DOCS-002** | **9 de 10** |

## Veredicto

Los documentos están mayormente alineados entre sí. La visión, misión y filosofía son consistentes. En SB-DOCS-002 se resolvieron 9 de las 10 inconsistencias detectadas en los 3 documentos nuevos (DOMAIN_MODEL.md, VISION_2030.md, MVP_SUCCESS_CRITERIA.md). PRODUCT_BLUEPRINT.md sigue pendiente de actualización (no incluido en el alcance de SB-DOCS-002).

---

# 2. Alcance de la Revisión

## Documentos analizados

| # | Documento | Versión | Rol en el ecosistema | Estado |
|---|-----------|---------|----------------------|--------|
| 1 | WHY_STREAMBASQUET.md | 1.0 | Fundacional: por qué existe el producto | ✅ Vigente |
| 2 | PRODUCT_PHILOSOPHY.md | 1.0 | Fundacional: 10 reglas de producto | ✅ Vigente |
| 3 | PRODUCT_BLUEPRINT.md | 1.0 | Estratégico-táctico: qué construimos | ⚠️ Desactualizado |
| 4 | NORTH_STAR.md | 1.0 | Fundacional: MVP en 11 pasos | ✅ Vigente |
| 5 | ROADMAP.md | 1.0 | Táctico: cuándo construimos cada cosa | ✅ Vigente |
| 6 | BUSINESS_RULES.md | 1.0 | Regulatorio: reglas de negocio | ✅ Vigente |
| 7 | UX_BIBLE.md | 1.0 | Diseño: principios y patrones UX | ⚠️ Parcial |
| 8 | DECISION_LOG.md | 1.0 | Arquitectura: ADRs | ✅ Vigente |
| 9 | DOMAIN_MODEL.md | 1.0 (NUEVO) | Técnico: modelo de dominio completo | ✅ Vigente |
| 10 | VISION_2030.md | 1.0 (NUEVO) | Estratégico: visión a 5 años | ✅ Vigente |
| 11 | MVP_SUCCESS_CRITERIA.md | 1.0 (NUEVO) | Táctico: criterios de éxito del MVP | ✅ Vigente |

## Criterios de revisión

| Dimensión | Pregunta guía |
|-----------|--------------|
| **Consistencia** | ¿Los documentos dicen lo mismo sobre un mismo tema? |
| **Completitud** | ¿Cada documento cubre lo que promete cubrir? |
| **Actualización** | ¿El documento refleja el estado actual del proyecto? |
| **Trazabilidad** | ¿Las decisiones de producto se reflejan en los documentos técnicos? |
| **Alineación** | ¿Los documentos se refuerzan mutuamente o se contradicen? |

---

# 3. Matriz de Consistencia

```
                       ┌─────────────────────────────────────────────────────────────────────────────┐
                       │  WHY  │ PHIL  │ BLUE │ NORTH│ ROAD │ RULES│ UX   │ DEC  │ DOM  │ VIS  │ MVP  │
                       │  STBQ │ OSOPH │ PRINT│ STAR │ MAP  │ BIZ  │ BIBLE│ LOG  │ MODEL│ 2030 │ SUC  │
┌──────────────────────┼───────┼───────┼──────┼──────┼──────┼──────┼──────┼──────┼──────┼──────┼──────┤
│ WHY_STREAMBASQUET    │ █████ │   ✅  │   ✅ │   ✅ │   ✅ │  ✅  │  ✅  │  ✅  │  ✅  │  ✅  │  ✅  │
│ PRODUCT_PHILOSOPHY   │   ✅  │ █████ │   ✅ │   ✅ │   ✅ │  ⚠️  │  ✅  │  ✅  │  ⚠️  │  ✅  │  ✅  │
│ PRODUCT_BLUEPRINT    │   ✅  │   ✅  │ █████│   ⚠️ │   ⚠️ │  ⚠️  │  ⚠️  │  ⚠️  │  ⚠️  │  ✅  │  ⚠️  │
│ NORTH_STAR           │   ✅  │   ✅  │   ⚠️ │ █████│   ✅  │  ✅  │  ✅  │  ✅  │  ✅  │  ✅  │  ✅  │
│ ROADMAP              │   ✅  │   ✅  │   ⚠️ │   ✅ │ █████│  ✅  │  ✅  │  ✅  │  ✅  │  ⚠️  │  ✅  │
│ BUSINESS_RULES       │   ✅  │   ⚠️  │   ⚠️ │   ✅ │   ✅ │ █████│  ✅  │  ✅  │  ✅  │  ✅  │  ✅  │
│ UX_BIBLE             │   ✅  │   ✅  │   ⚠️ │   ✅ │   ✅ │  ✅  │ █████│  ✅  │  ✅  │  ✅  │  ⚠️  │
│ DECISION_LOG         │   ✅  │   ✅  │   ⚠️ │   ✅ │   ✅ │  ✅  │  ✅  │ █████│  ✅  │  ✅  │  ✅  │
│ DOMAIN_MODEL (NEW)   │   ✅  │   ⚠️  │   ⚠️ │   ✅ │   ✅ │  ✅  │  ✅  │  ✅  │ █████│  ✅  │  ✅  │
│ VISION_2030 (NEW)    │   ✅  │   ✅  │   ✅ │   ✅ │  ⚠️  │  ✅  │  ✅  │  ✅  │  ✅  │ █████│  ✅  │
│ MVP_SUCCESS (NEW)    │   ✅  │   ✅  │   ⚠️ │   ✅ │   ✅ │  ✅  │  ⚠️  │  ✅  │  ✅  │  ✅  │ █████│
└──────────────────────┴───────┴───────┴──────┴──────┴──────┴──────┴──────┴──────┴──────┴──────┴──────┘

✅ = Consistente   ⚠️ = Inconsistencia o gap   ❌ = Contradicción
```

---

# 4. Hallazgos

## 4.1 Fortalezas

| # | Fortaleza | Detalle |
|---|-----------|---------|
| F1 | Visión unificada | Los 11 documentos comparten la misma visión: digitalizar la gestión del básquet amateur. No hay discordancia en el "por qué" del producto. |
| F2 | Filosofía transversal | Las 10 reglas de PRODUCT_PHILOSOPHY.md se reflejan en UX_BIBLE.md (reglas de interacción), en BUSINESS_RULES.md (validaciones tempranas) y en el código (CRUD con baja lógica). |
| F3 | MVP claramente definido | NORTH_STAR.md + MVP_SUCCESS_CRITERIA.md (17 pasos post SB-DOCS-002) forman un marco completo y verificable. |
| F4 | Arquitectura bien documentada | DECISION_LOG.md + PRODUCT_BLUEPRINT.md (sección 3) + DOMAIN_MODEL.md cubren el qué, por qué y cómo de la arquitectura desde 3 ángulos complementarios. |
| F5 | Reglas de negocio exhaustivas | BUSINESS_RULES.md (716 líneas) cubre 20 áreas con reglas codificadas (CLUB-001, CAT-005, etc.) que DOMAIN_MODEL.md referencia correctamente. |
| F6 | Nuevos documentos completan el ecosistema | DOMAIN_MODEL.md, VISION_2030.md y MVP_SUCCESS_CRITERIA.md llenan 3 vacíos que existían antes de esta tanda. |

## 4.2 Debilidades

| # | Debilidad | Detalle |
|---|-----------|---------|
| D1 | PRODUCT_BLUEPRINT.md desactualizado | Refleja un Player plano (sin composición Person+Player) y una numeración de sprints que no coincide con la ejecución real (SB-005 como "Domain" vs "Players CRUD"). |
| D2 | 0% cobertura de tests | Todos los documentos mencionan testing como requisito, pero no hay un solo test implementado. Gap entre la documentación y la realidad. |
| D3 | UX_BIBLE.md no incluye rutas de jugadores | La sección 3 (Navegación) no refleja las rutas `/jugadores/nuevo`, `/jugadores/:id`, `/jugadores/:id/editar` agregadas en SB-005. |
| D4 | Person entity no está en GLOSSARY.md | El glosario tiene "Jugador" pero no "Persona" como entidad separada. |
| D5 | Auth sin implementar | Mencionado como requisito en casi todos los documentos, pero sigue siendo un login mock sin protección de rutas. |
| D6 | Sin plan de tests | ROADMAP.md targetea 60% cobertura en Alpha, pero no hay un documento que defina cómo, cuándo ni qué testear. |

---

# 5. Inconsistencias Detectadas

## 5.1 Críticas

### I-01: Modelo de Player (PRODUCT_BLUEPRINT.md §4.1 vs real)

| Aspecto | PRODUCT_BLUEPRINT.md | Real (SB-005) | Impacto |
|---------|---------------------|---------------|---------|
| Estructura | Player plano con `fullName`, `height`, `weight` directamente | Player compone Person (separación datos personales vs deportivos) | Alto: cualquiera que lea BLUEPRINT asumirá una API incorrecta |
| Campos | `fullName`, `teamId`, `position`, `number`, `height`, `weight`, `photoUrl`, `birthDate` | Person: `fullName`, `birthDate`, `height`, `weight`, `dominantHand`, `sportsLicense`, `medicalClearance`, `email`, `photoUrl`. Player: `teamId`, `position`, `number`, `status` | Alto: la estructura de datos cambió significativamente |
| Posición | `String?` | `PlayerPosition?` (enum tipado) | Medio: mejora, pero desactualiza el documento |
| Baja | No especificado | Lógica vía `PlayerStatus.inactivo` | Bajo: no contradictorio, solo no documentado |

### I-02: Sprint numbering (PRODUCT_BLUEPRINT.md §5.1 vs ROADMAP.md + real)

| Sprint | PRODUCT_BLUEPRINT.md | ROADMAP.md + real | Diferencia |
|--------|---------------------|-------------------|------------|
| SB-005 | "Domain" (entidades, repositorios) | "Players CRUD" (personas, planteles) | Sprint reutilizado con nombre distinto |
| SB-006 | "App Shell" | Completado como SB-005 original | Desorden en la numeración histórica |
| SB-004.5 | No existe | "Domain Refactor" (Category como entidad) | Sprint ad-hoc no contemplado |

**Causa raíz:** Cuando se decidió refactorizar el dominio (SB-004.5), se insertó entre SB-004 y SB-005, y SB-005 se reasignó a Players CRUD. PRODUCT_BLUEPRINT.md no se actualizó.

---

## 5.2 Medias

### I-03: Registro de decisión DL-005 (Match Event-Driven)

| Documento | Dice | Realidad |
|-----------|------|----------|
| DECISION_LOG.md DL-005 | Sprint: SB-005 (diseño) | SB-005 se usó para Players CRUD, no para Match events |

**Nota:** DL-005 dice "SB-005 (diseño)" como sprint de implementación, pero SB-005 se usó para Players CRUD. Esto es confuso aunque no bloqueante, porque DL-005 se refiere al diseño conceptual, no a la implementación.

### I-04: Métrica North Star (PRODUCT_BLUEPRINT.md vs NORTH_STAR.md)

| Documento | North Star |
|-----------|------------|
| PRODUCT_BLUEPRINT.md §1.3 | "Partidos completamente digitalizados por mes" |
| NORTH_STAR.md | "En menos de diez minutos un club debe poder [11 pasos]" |
| WHY_STREAMBASQUET.md | Similar a NORTH_STAR |

**Análisis:** Ambas métricas coexisten y no se contradicen. BLUEPRINT mide adopción (volumen de partidos), NORTH_STAR mide experiencia (tiempo para completar el flujo). Sin embargo, no están formalmente vinculadas en ningún documento. Recomendación: explicitar que la métrica North Star de experiencia (10 min) habilita la métrica de negocio (partidos digitalizados).

### I-05: EquiposPage standalone en UX_BIBLE.md

| Documento | Dice | Realidad |
|-----------|------|----------|
| UX_BIBLE.md §3.1 | Branch 3: "Equipos" con lista plana cross-club | Sigue existiendo pero está documentada como deuda técnica (DL-034) |
| PRODUCT_BLUEPRINT.md §3.2 | Equipos como submódulo de Clubs | UX_BIBLE la muestra como branch independiente |

UX_BIBLE.md no refleja que EquiposPage es deuda técnica ni que debería deprecarse.

---

## 5.3 Leves

### I-06: Textos en inglés en placeholders

| Documento | Dice | Realidad |
|-----------|------|----------|
| PRODUCT_PHILOSOPHY.md | Regla 1, 2, 4, 5 (español) | StreamingPage, SettingsPage tienen placeholders en inglés |

### I-07: PlayerStatus vs isActive

| Documento | Término |
|-----------|---------|
| DOMAIN_MODEL.md | `PlayerStatus` (activo/inactivo/suspendido/lesionado) |
| BUSINESS_RULES.md | No usa `PlayerStatus`, habla de "baja" genéricamente |
| PRODUCT_BLUEPRINT.md | No menciona status |

BUSINESS_RULES.md no se actualizó para reflejar el enum `PlayerStatus`.

### I-08: UX_BIBLE.md sin SBChip en el catálogo de componentes

DESIGN_SYSTEM.md incluye SBChip pero UX_BIBLE.md no lo menciona en su sección de componentes. Ambos deberían estar alineados.

---

# 6. Gaps de Documentación

## 6.1 Sin Documentar

| # | Gap | Afecta a | Prioridad |
|---|-----|----------|-----------|
| G-01 | **Estrategia de testing**: qué testear, cómo, cuándo, herramientas | Equipo de desarrollo | Alta |
| G-02 | **Plan de onboarding para nuevos desarrolladores**: cómo configurar entorno, estándares, flujo de trabajo | Equipo | Alta |
| G-03 | **Criterios de calidad**: definición de "done" para código, PRs, sprints | Equipo de desarrollo | Media |
| G-04 | **Plan de contingencia para SB-007 (Drift)**: arquitectura detallada de offline-first | Desarrolladores | Media |
| G-05 | **Guía de estilos para contribuciones**: cómo nombrar commits, PRs, branches | Equipo de desarrollo | Baja |

## 6.2 Parcialmente Documentado

| # | Gap | Estado actual | Acción requerida |
|---|-----|---------------|------------------|
| G-06 | **Player entity completa** | DOMAIN_MODEL.md tiene la entidad pero falta verificar contra código real | Verificar campos exactos de Person/Player |
| G-07 | **EquiposPage deprecation plan** | Mencionado en DL-034 pero sin plan concreto | Agregar deadline o sprint de resolución |
| G-08 | **Person entity en GLOSSARY.md** | GLOSSARY.md tiene "Jugador" pero no "Persona" | Agregar entrada |
| G-09 | **UX_BIBLE.md rutas de jugadores** | No incluye rutas SB-005 | Actualizar sección 3 |

---

# 7. Contradicciones

## 7.1 Contradicción Directa

### C-01: PRODUCT_BLUEPRINT.md §4.1 Player fields vs DOMAIN_MODEL.md §5.5 Player

| Campo | PRODUCT_BLUEPRINT.md | DOMAIN_MODEL.md | ¿Contradicción? |
|-------|---------------------|-----------------|-----------------|
| `fullName` | En Player directamente | En Person (Player.person.fullName) | ❌ Sí |
| `height` | En Player directamente | En Person (Player.person.height) | ❌ Sí |
| `weight` | En Player directamente | En Person (Player.person.weight) | ❌ Sí |
| `photoUrl` | En Player directamente | En Person (Player.person.photoUrl) | ❌ Sí |
| `birthDate` | En Player directamente | En Person (Player.person.birthDate) | ❌ Sí |
| `position` | `String?` | `PlayerPosition?` (enum) | ❌ Sí (tipo diferente) |

**Resolución:** PRODUCT_BLUEPRINT.md necesita actualizarse para reflejar la composición Person+Player y los enums tipados.

### C-02: PRODUCT_BLUEPRINT.md §5.1 sprint list vs actual execution

| Sprint | PRODUCT_BLUEPRINT.md contenido | Ejecución real |
|--------|------------------------------|----------------|
| SB-005 | Domain entities, repos, barrel files | Players CRUD con Person+Player |
| SB-006 | App Shell | Ya implementado antes |
| SB-004.5 | No existe | Domain Refactor (Category) |

**Resolución:** PRODUCT_BLUEPRINT.md debe revisar la tabla de sprints para reflejar la secuencia real.

---

# 8. Recomendaciones

## 8.1 Actualización de Documentos

| # | Documento | Acción | Prioridad | Sprint sugerido |
|---|-----------|--------|-----------|-----------------|
| R01 | PRODUCT_BLUEPRINT.md | Actualizar §4.1 (Player entity) para reflejar composición Person+Player y enums tipados | 🔴 Alta | Inmediato |
| R02 | PRODUCT_BLUEPRINT.md | Actualizar §5.1 (Roadmap en Blueprint) para reflejar sprints reales (SB-004.5, SB-005 Players CRUD) | 🔴 Alta | Inmediato |
| R03 | UX_BIBLE.md | Agregar rutas de jugadores en §3.1 (Navegación) | 🟡 Media | SB-006 |
| R04 | BUSINESS_RULES.md | Agregar reglas para `PlayerStatus`, `DominantHand`, composición Person+Player | 🟡 Media | SB-006 |
| R05 | GLOSSARY.md | Agregar entrada para "Persona" y "Composición (Person+Player)" | 🟢 Baja | SB-006 |
| R06 | PRODUCT_BLUEPRINT.md | Agregar nota sobre la métrica North Star dual (tiempo + volumen) y su relación | 🟢 Baja | SB-006 |

## 8.2 Acciones de Desarrollo

| # | Acción | Justificación | Prioridad | Sprint sugerido |
|---|--------|---------------|-----------|-----------------|
| R07 | Implementar tests unitarios para entidades de dominio | Gap documentado, target 60% en Alpha | 🔴 Alta | SB-007 |
| R08 | Crear documento "Estrategia de Testing" | Sin este documento no hay plan de calidad | 🟡 Media | SB-007 |
| R09 | Definir plan de deprecación de EquiposPage standalone | DL-034 sin resolución desde SB-004.5 | 🟡 Media | SB-008 |
| R10 | Renombrar Match entity para evitar colisión con dart:core | Problema conocido en CURRENT_PROJECT_STATE | 🟡 Media | SB-007 |
| R11 | Implementar Auth real | Dependencia de todos los sprinks posteriores | 🔴 Alta | SB-008 |
| R12 | Eliminar dependencias muertas (cupertino_icons, flutter_svg, etc.) | Limpieza técnica | 🟢 Baja | SB-007 |

## 8.3 Alineación Estratégica

| # | Recomendación | Documentos involucrados |
|---|---------------|------------------------|
| R13 | Formalizar la relación entre la métrica North Star de PRODUCT_BLUEPRINT.md (partidos/mes) y NORTH_STAR.md (10 minutos) como métrica de experiencia → métrica de negocio | BLUEPRINT + NORTH_STAR + VISION_2030 |
| R14 | Alinear las fases de VISION_2030.md con ROADMAP.md (H1=Alpha+Beta, H2=v1, H3=v2, H4=v3) | VISION_2030 + ROADMAP |
| R15 | Agregar en DECISION_LOG.md la decisión de composición Person+Player (no registrada actualmente) | DECISION_LOG |

---

# 9. Acciones Prioritarias

## Top 3 Urgentes

```
PRIORIDAD 1: ACTUALIZAR PRODUCT_BLUEPRINT.md
┌─────────────────────────────────────────────────────────────────────┐
│ ¿Qué?    Actualizar §4.1 Player entity y §5.1 tabla de sprints      │
│ ¿Por qué? Es el documento estratégico más referenciado y está       │
│           desactualizado post SB-004.5 y SB-005                     │
│ ¿Impacto? Cualquier nuevo miembro que lea BLUEPRINT obtendrá        │
│           información incorrecta sobre la estructura de datos       │
│ ¿Quién?   Product Team + Tech Lead                                  │
│ ¿Tiempo?  1-2 horas                                                 │
└─────────────────────────────────────────────────────────────────────┘

PRIORIDAD 2: IMPLEMENTAR TESTS DE DOMINIO
┌─────────────────────────────────────────────────────────────────────┐
│ ¿Qué?    Tests unitarios para entidades (Club, Category, Team,      │
│          Person, Player, PlayerPosition, etc.)                       │
│ ¿Por qué? 0% cobertura. Todos los documentos la exigen. Es el gap   │
│           más grande entre la documentación y la realidad.           │
│ ¿Impacto? Sin tests, cualquier refactor es riesgoso.                │
│ ¿Quién?   Developers                                                 │
│ ¿Tiempo?  1 sprint (paralelo con SB-007)                             │
└─────────────────────────────────────────────────────────────────────┘

PRIORIDAD 3: IMPLEMENTAR AUTH REAL
┌─────────────────────────────────────────────────────────────────────┐
│ ¿Qué?    Auth con login, logout, token persistente, guard de rutas  │
│ ¿Por qué? Bloquea todos los sprints de Beta. Sin auth no se puede   │
│           abrir la plataforma a clubes reales.                      │
│ ¿Impacto? Sin auth, el proyecto no puede salir de Alpha.            │
│ ¿Quién?   Developers                                                 │
│ ¿Tiempo?  2 sprints (SB-008)                                        │
└─────────────────────────────────────────────────────────────────────┘
```

---

# 10. Checklist de Salud Documental

## Cobertura

| Dimensión | Cubierto por | Evaluación |
|-----------|-------------|------------|
| **Visión/Misión** | WHY_STREAMBASQUET.md, PRODUCT_PHILOSOPHY.md | ✅ Sólido |
| **Estrategia** | VISION_2030.md, PRODUCT_BLUEPRINT.md | ✅ Sólido (con R01 pendiente) |
| **Roadmap** | ROADMAP.md | ✅ Sólido |
| **MVP** | NORTH_STAR.md, MVP_SUCCESS_CRITERIA.md | ✅ Sólido |
| **Arquitectura** | PRODUCT_BLUEPRINT.md §3, DECISION_LOG.md | ✅ Sólido |
| **Modelo de dominio** | DOMAIN_MODEL.md | ✅ Sólido (nuevo) |
| **Reglas de negocio** | BUSINESS_RULES.md | ✅ Sólido |
| **UX/Diseño** | UX_BIBLE.md, DESIGN_SYSTEM.md | ✅ Sólido (con R03 pendiente) |
| **Glosario** | GLOSSARY.md | ⚠️ Gap menor (R05) |
| **Testing** | ❌ No cubierto | Gap crítico (G-01, R07) |
| **Onboarding** | ❌ No cubierto | Gap medio (G-02) |
| **Calidad** | ❌ No cubierto | Gap medio (G-03) |

## Madurez del Ecosistema Documental

```
Fundacional (WHY, PHILOSOPHY, NORTH_STAR)     ████████████████████████████████  100%
Estratégico (VISION_2030, BLUEPRINT)          ██████████████████████████████░   93%  (falta R01)
Táctico (ROADMAP, MVP_SUCCESS)                ████████████████████████████████  100%  (17 pasos post SB-DOCS-002)
Técnico (DOMAIN_MODEL, DECISION_LOG)          ████████████████████████████████  100%
Regulatorio (BUSINESS_RULES)                  ████████████████████████████████  100%
Diseño (UX_BIBLE, DESIGN_SYSTEM)              ██████████████████████████████░   93%  (falta R03)
Referencia (GLOSSARY)                         █████████████████████████████░   88%  (falta R05)
Calidad (Testing, Onboarding)                 ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░   0%  (gaps G-01, G-02, G-03)

TOTAL                                          ████████████████████████████░   87%
```

---

# 11. Resolución de Inconsistencias (SB-DOCS-002)

El sprint SB-DOCS-002 corrigió 9 de las 10 inconsistencias y contradicciones detectadas en los 3 documentos alcanzados (DOMAIN_MODEL.md, VISION_2030.md, MVP_SUCCESS_CRITERIA.md).

## 11.1 DOMAIN_MODEL.md — Auditoría y Corrección

| Inconsistencia | Estado | Resolución |
|----------------|--------|------------|
| I-07: PlayerStatus sin documentar en reglas | ✅ Resuelto | Agregado `PlayerStatus` como enum con 4 estados (activo/inactivo/suspendido/lesionado) y reglas asociadas |
| Walking skeleton incompleto (solo 14 entidades vs ~39 conceptuales) | ✅ Resuelto | Agregadas 21 entidades faltantes: Region, Association, Ruleset, StaffMember, Roster, RosterMembership, SportsLicense, EligibilityRecord, Convocation (renombrado), ConvocationMember, GoodFaithList, GameEvent (renombrado), PlayerStatistic, TeamStatistic, TableOfficial, Referee, StreamingSession, OverlayConfiguration, Sponsor, Permission, AuditRecord |
| Distinción conceptual/implementado/Alpha/post ausente | ✅ Resuelto | Agregada sección 2.5 con tabla de 4 niveles |
| Roster/RosterMembership no resuelven membresía temporal | ✅ Resuelto | Agregadas entidades 5.6 y 5.7 con documentación de que son la fuente de verdad para pertenencia temporaria |
| MatchEvent/CallUp nombres no canónicos | ✅ Resuelto | Renombrados: MatchEvent → **GameEvent**, CallUp → **Convocation** (con alias compatibles) |
| Coach no cubre staff completo | ✅ Resuelto | Renombrado Coach → **StaffMember** con StaffRole extendido |

## 11.2 VISION_2030.md — Clasificación de Cifras

| Inconsistencia | Estado | Resolución |
|----------------|--------|------------|
| Cifras sin clasificar (estimadas/aspiracionales/target) | ✅ Resuelto | Agregada sección 11 con tabla de clasificación para todas las cifras del documento |
| Ninguna cifra tiene evidencia de respaldo | ✅ Resuelto | Agregada tabla de evidencia por cifra con fuente o razonamiento |

## 11.3 MVP_SUCCESS_CRITERIA.md — Walking Skeleton y Targets

| Inconsistencia | Estado | Resolución |
|----------------|--------|------------|
| Walking skeleton 11 pasos vs 17 detectados | ✅ Resuelto | Expandido a 17 pasos: agregados Auth (MVP-12), Roster (MVP-13), LBF (MVP-14), Competencia/Temporada (MVP-15), Árbitro/Mesa (MVP-16), Compartir (MVP-17) |
| Métricas mezcladas con requisitos sin targets | ✅ Resuelto | Agregada columna "Target" a todas las tablas de criterios con métrica concreta y verificable |
| Matriz de trazabilidad desactualizada | ✅ Resuelto | Actualizada con los 17 pasos y sus sprints de implementación |

## 11.4 Sprint Numbering — Tabla de Equivalencias

| Sprint | Original (ROADMAP.md v1) | Real / Corregido | Nota |
|--------|-------------------------|-------------------|------|
| SB-001 | Foundation | Foundation | Sin cambios |
| SB-002 | Design System | Design System | Sin cambios |
| SB-003 | Infrastructure | Infrastructure | Sin cambios |
| SB-004 | Configuration | Configuration | Sin cambios |
| SB-004.5 | *(no existía)* | Domain Refactor (Category) | Sprint insertado |
| SB-005 | Domain | Players CRUD (Person+Player) | Reasignado |
| SB-006 | App Shell | App Shell | Sin cambios |
| SB-007 | Local DB | Local DB | Sin cambios |
| SB-008 | Auth | Auth | Sin cambios |
| SB-009 | Dashboard | Dashboard | Sin cambios |
| SB-010 | Clubs | Clubs | Sin cambios |
| SB-011 | Teams | Teams | Sin cambios |
| SB-012 | Players | Players | Sin cambios |
| SB-013 | Matches | Matches | Sin cambios |
| SB-014 | Live Center | Temporadas y Planteles | Reasignado por decisión del PO; `specs/SB-014_LIVE_CENTER.md` queda histórico y requiere renumeración futura |
| SB-015 | Streaming | Streaming | Sin cambios |
| SB-016+ | — | Competitions, Convocations, etc. (ver DOMAIN_MODEL.md §13.1) | Nuevos sprints Alpha+ |

**Documentos con numeración corregida:** DOMAIN_MODEL.md §13.1, MVP_SUCCESS_CRITERIA.md §22 (Matriz de Trazabilidad).

**Trazabilidad SB-014 (2026-07-28):** el sprint fue autorizado inicialmente
como SB-006 y por eso conserva la rama
`feature/sb-006-seasons-rosters`. El identificador oficial entregable es
SB-014 — Temporadas y Planteles. `specs/SB-006_APP_SHELL.md` y
`specs/SB-014_LIVE_CENTER.md` no se renombran porque son documentos
históricos; la colisión restante de Live Center se registra para una futura
normalización documental.

## 11.5 Pendiente (fuera de alcance)

| Inconsistencia | Motivo |
|----------------|--------|
| I-01: PRODUCT_BLUEPRINT.md desactualizado | No incluido en SB-DOCS-002 (requiere sprint de documentación separado) |
| I-02: Sprint numbering histórico | Parcialmente corregido en DOMAIN_MODEL.md §13.1; PRODUCT_BLUEPRINT.md requiere actualización separada |
| I-03: DL-005 sprint vs real | Requiere actualización de DECISION_LOG.md (no incluido) |
| R01-R06: Recomendaciones sobre BLUEPRINT, UX_BIBLE, BUSINESS_RULES | Pendiente para sprint SB-DOCS-003 |

---

## Apéndice A: Resumen de Acciones

| ID | Acción | Prioridad | Esfuerzo | Documento |
|----|--------|-----------|----------|-----------|
| R01 | Actualizar Player entity en BLUEPRINT | 🔴 Alta | 30 min | PRODUCT_BLUEPRINT.md |
| R02 | Actualizar sprint list en BLUEPRINT | 🔴 Alta | 30 min | PRODUCT_BLUEPRINT.md |
| R03 | Agregar rutas de jugadores en UX_BIBLE | 🟡 Media | 15 min | UX_BIBLE.md |
| R04 | Agregar PlayerStatus rules en BUSINESS_RULES | 🟡 Media | 20 min | BUSINESS_RULES.md |
| R05 | Agregar "Persona" en GLOSSARY | 🟢 Baja | 5 min | GLOSSARY.md |
| R06 | Vincular métricas North Star en BLUEPRINT | 🟢 Baja | 15 min | PRODUCT_BLUEPRINT.md |
| R07 | Tests unitarios de dominio | 🔴 Alta | 1 sprint | Código |
| R08 | Documento "Estrategia de Testing" | 🟡 Media | 2-3 horas | Documento nuevo |
| R09 | Plan de deprecación EquiposPage | 🟡 Media | 30 min | DECISION_LOG.md |
| R10 | Renombrar Match entity | 🟡 Media | 30 min | Código |
| R11 | Auth real (login, guard, token) | 🔴 Alta | 2 sprints | Código |
| R12 | Eliminar dependencias muertas | 🟢 Baja | 15 min | pubspec.yaml |

---

*Este documento es un snapshot de la salud documental del proyecto al 2026-07-28. Se recomienda repetir esta revisión al final de cada fase (Alpha, Beta, v1).*

*Stream Básquet — 2026*
