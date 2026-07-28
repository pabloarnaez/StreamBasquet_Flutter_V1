# Stream Básquet — Visión 2030

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Visión  

---

> "En 2030, cualquier persona en cualquier parte del mundo podrá abrir Stream Básquet y descubrir, seguir y conectarse con la comunidad de básquet más grande de LATAM."

---

## Tabla de Contenidos

1. [Introducción](#1-introducción)
2. [Los 4 Horizontes](#2-los-4-horizontes)
3. [Hito 2026 — Fundación](#3-hito-2026--fundación)
4. [Hito 2027 — Lanzamiento](#4-hito-2027--lanzamiento)
5. [Hito 2028 — Crecimiento](#5-hito-2028--crecimiento)
6. [Hito 2029 — Expansión](#6-hito-2029--expansión)
7. [Hito 2030 — Consolidación](#7-hito-2030--consolidación)
8. [Métricas Clave por Hito](#8-métricas-clave-por-hito)
9. [Escenarios y Riesgos](#9-escenarios-y-riesgos)
10. [Preguntas Estratégicas](#10-preguntas-estratégicas)
11. [Clasificación de Cifras y Evidencia](#11-clasificación-de-cifras-y-evidencia)

---

# 1. Introducción

## 1.1 ¿Por qué una visión a 2030?

El básquet no cambia rápido. Las organizaciones deportivas operan en ciclos anuales (temporadas). Los clubes tienen décadas de historia. Una plataforma que aspire a ser relevante para este ecosistema debe pensar en años, no en trimestres.

Stream Básquet no es una startup que busca un exit en 3 años. Es un producto que quiere construir infraestructura deportiva para las próximas décadas.

## 1.2 Nuestra tesis

**Si resolvemos bien los problemas del básquet amateur en LATAM, tendremos la plataforma deportiva más valiosa de la región.**

LATAM tiene:
- ~50 millones de personas que juegan o siguen básquet
- ~200,000 clubes y asociaciones
- ~5 millones de partidos por año
- Cero plataformas dominantes de gestión deportiva

## 1.3 Principios de la Visión 2030

| Principio | Implicancia |
|-----------|-------------|
| **LATAM first** | El producto nace para LATAM y se expande globalmente desde ahí |
| **Básquet first** | Somo expertos en básquet antes que en tecnología |
| **Data moat** | Cada partido jugado en la plataforma hace al producto más valioso |
| **Ecosistema abierto** | API pública, white label, integraciones |
| **Sostenibilidad** | El producto debe generar ingresos que financien su crecimiento |
| **Multi-deporte (largo plazo)** | La arquitectura permite expandirse a otros deportes de cancha |

---

# 2. Los 4 Horizontes

```
                   2026             2027             2028             2029             2030
                    │               │               │               │               │
H1: Fundación      ████████████████
H2: Crecimiento                     ████████████████
H3: Expansión                                        ████████████████
H4: Consolidación                                                      ████████████████
```

## 2.1 H1 — Fundación (2026)

**Lema:** "Construir lo que prometemos"

**Objetivo:** Tener una plataforma funcional que un club real pueda usar para gestionar su actividad.

**Qué logramos:**
- MVP completo: Club → Categorías → Equipos → Jugadores → Partidos → Estadísticas
- Streaming funcional (HLS + overlay básico)
- Beta cerrada con 10 clubes reales
- Arquitectura preparada para escala

## 2.2 H2 — Crecimiento (2027-2028)

**Lema:** "Que nos encuentren"

**Objetivo:** Lograr tracción en Argentina y expandirse a países vecinos.

**Qué logramos:**
- Lanzamiento público en stores
- 500 clubes activos
- 50,000 jugadores con historial
- Presencia en Argentina, Uruguay, Chile
- API pública v1
- Primeros ingresos recurrentes (MRR > $5,000 USD)

## 2.3 H3 — Expansión (2028-2029)

**Lema:** "Ser la plataforma de referencia regional"

**Objetivo:** Consolidar el liderazgo en LATAM y expandir el modelo de negocio.

**Qué logramos:**
- 2,000 clubes activos
- 200,000 jugadores con historial
- Presencia en 5+ países
- Scouting avanzado con filtros estadísticos
- White label para ligas y federaciones
- Expansión a 1 deporte adicional (vóley o handball)
- MRR > $25,000 USD

## 2.4 H4 — Consolidación (2029-2030)

**Lema:** "El sistema operativo del básquet latinoamericano"

**Objetivo:** Ser la infraestructura invisible pero indispensable del básquet en LATAM.

**Qué logramos:**
- 10,000+ organizaciones activas
- 1,000,000+ jugadores con historial
- Presencia en 10+ países
- IA para detección de talento
- Estadísticas automáticas desde video (computer vision)
- Mercado de talento global
- Multi-deporte (3+ deportes)
- MRR > $100,000 USD

---

# 3. Hito 2026 — Fundación

## 3.1 ¿Cómo se ve el éxito?

```
Un club puede:
✔ Registrar su estructura (club → categorías → equipos)
✔ Registrar sus jugadores con datos personales y deportivos
✔ Crear un partido con fecha, sede y equipos
✔ Convocar jugadores al partido
✔ Iniciar la mesa de control y registrar eventos
✔ Transmitir el partido en vivo (streaming)
✔ Cerrar el partido con estadísticas finales
✔ Consultar estadísticas del partido y de jugadores

Todo en menos de 10 minutos desde cero.
```

## 3.2 Métricas del Hito

| Métrica | Target | Cómo se mide |
|---------|--------|--------------|
| Time-to-partido (club nuevo) | < 10 min | Desde registro hasta primer partido creado |
| Time-to-planilla | < 5 min | Desde que se abre la app hasta planilla completa |
| Clubes en beta | 10 | Clubes reales usando la plataforma |
| Partidos digitalizados | 50 | Partidos con planilla electrónica en beta |
| flutter analyze | 0 errors | Mantenido desde SB-001 |
| Tests coverage | > 60% | Cobertura de tests unitarios + widget |

## 3.3 Entregables Clave

| Q | Sprint | Entregable |
|---|--------|------------|
| Q3 | SB-001 a SB-006 | Fundación técnica, design system, app shell, dominio |
| Q3 | SB-004.5 | Refactor dominio: jerarquía Club → Category → Team |
| Q3 | SB-005 (Players CRUD) | Gestión completa de jugadores con Person |
| Q4 | SB-007 | Base de datos local (Drift) + offline-first |
| Q4 | SB-008 | Autenticación + protección de rutas |
| Q4 | SB-009 | Dashboard personalizado |
| Q4 | SB-010 a SB-012 | CRUD completes de clubs, equipos, jugadores |
| Q1 2027 | SB-013 | Partidos + planilla electrónica |
| Q1 2027 | SB-014 | Live Center + estadísticas en tiempo real |
| Q1 2027 | SB-015 | Streaming (HLS + WebRTC) |

---

# 4. Hito 2027 — Lanzamiento

## 4.1 ¿Cómo se ve el éxito?

```
La plataforma está disponible públicamente.
Cualquier club de Argentina puede registrarse, 
crear su estructura y empezar a gestionar partidos.

Los torneos pueden operar completamente en la plataforma:
fixture, tabla de posiciones, resultados.
```

## 4.2 Métricas del Hito

| Métrica | Target |
|---------|--------|
| Clubes activos | 500 |
| Jugadores con historial | 50,000 |
| Partidos transmitidos por mes | 1,000 |
| MRR | $5,000 USD |
| Clubes pagos | 100 |
| CAC | $20 USD |
| LTV | $200 USD |
| NPS | > 40 |
| Churn mensual | < 5% |
| Uptime | 99.5% |
| Países | 3 (AR, UY, CL) |

## 4.3 Entregables Clave

| Q | Sprint | Entregable |
|---|--------|------------|
| Q2 | SB-016 | Torneos: creación, fixture, fases |
| Q2 | SB-017 | Competition Engine: puntuación, desempates |
| Q2 | SB-018 | Calendario integrado con filtros |
| Q2 | SB-019 | Notificaciones push e in-app |
| Q3 | SB-020 | Perfil de usuario completo |
| Q3 | SB-021 | Panel de administración |
| Q3 | SB-022 | Reportes exportables (PDF, CSV) |
| Q3 | SB-023 | Polish: performance, accesibilidad, onboarding |
| Q3 | SB-024 | Release: stores, marketing, docs |

---

# 5. Hito 2028 — Crecimiento

## 5.1 ¿Cómo se ve el éxito?

```
Stream Básquet es conocido en el ambiente del básquet argentino.
Los clubes recomiendan la plataforma a otros clubes.
Las ligas regionales empiezan a exigir el uso de la plataforma.

Scouts y reclutadores usan la plataforma para descubrir talento.
La API pública permite integraciones con terceros.
```

## 5.2 Métricas del Hito

| Métrica | Target |
|---------|--------|
| Clubes activos | 2,000 |
| Jugadores con historial | 200,000 |
| Países | 5+ (AR, UY, CL, PY, PE) |
| Integraciones API | 100+ |
| MRR | $25,000 USD |
| Clubes pagos | 500 |
| Equipo | 5+ desarrolladores, 2+ diseñadores |

## 5.3 Entregables Clave

| Feature | Descripción | Prioridad |
|---------|-------------|-----------|
| Scouting avanzado | Búsqueda por filtros estadísticos, comparativas, rankings | Alta |
| API pública v1 | REST API con auth, rate limiting, docs | Alta |
| App para árbitros | Flujo dedicado: asignación, planilla, reporte | Alta |
| White label | Clubes y ligas con su propia marca | Media |
| Marketplace de talento | Clubes publican necesidades, jugadores se postulan | Media |
| Traducción PT | Portugués brasileño | Media |
| IA: predicciones | Predicción de resultados, detección temprana | Baja |

---

# 6. Hito 2029 — Expansión

## 6.1 ¿Cómo se ve el éxito?

```
Stream Básquet es la plataforma dominante en LATAM.
Federaciones nacionales usan la plataforma para gestionar 
sus competencias. Los datos históricos empiezan a tener 
valor real: 200,000+ jugadores con 3+ años de estadísticas.

El primer deporte adicional está soportado.
```

## 6.2 Métricas del Hito

| Métrica | Target |
|---------|--------|
| Organizaciones activas | 5,000 |
| Jugadores con historial | 500,000 |
| Países | 7+ (incluyendo Brasil y Colombia) |
| Deportes | 2 (básquet + 1 adicional) |
| MRR | $50,000 USD |
| Equipo | 10+ desarrolladores, 3+ diseñadores, 2+ product |
| Data acumulada | 1M+ partidos digitalizados |

## 6.3 Entregables Clave

| Feature | Descripción |
|---------|-------------|
| Multi-deporte | Adaptación del dominio para vóley o handball |
| Computer vision | Generación automática de estadísticas desde video |
| Inteligencia deportiva | Modelos ML para detección de talento |
| SDK de integración | SDK para que terceros construyan sobre la plataforma |
| Presencia Brasil | Portugués, adaptación a reglamentos CBB |
| App Android TV / tvOS | Streaming en televisores |

---

# 7. Hito 2030 — Consolidación

## 7.1 ¿Cómo se ve el éxito?

```
Stream Básquet es el sistema operativo del básquet latinoamericano.

Cuando alguien piensa en organizar un torneo de básquet,
piensa en Stream Básquet. Cuando un scout quiere encontrar
talento, abre Stream Básquet. Cuando una federación quiere
digitalizar su competencia, usa Stream Básquet.

La plataforma es autosostenible, con márgenes saludables
y una comunidad activa de usuarios y contribuidores.
```

## 7.2 Métricas del Hito

| Métrica | Target |
|---------|--------|
| Organizaciones activas | 10,000+ |
| Jugadores con historial | 1,000,000+ |
| Países | 10+ (LATAM + España) |
| Deportes | 3+ |
| MRR | $100,000+ USD |
| ARR | $1.2M+ USD |
| Equipo | 20+ personas |
| Uptime | 99.9% |
| NPS | > 60 |

## 7.3 El Legacy

En 2030, Stream Básquet habrá:

1. **Digitalizado +1 millón de partidos** que de otra forma se habrían perdido en planillas de papel
2. **Construido el historial estadístico más grande del básquet amateur de LATAM**, con valor histórico, deportivo y cultural
3. **Creado un mercado de talento** donde jugadores de cualquier origen pueden ser descubiertos
4. **Demostrado que el software bien diseñado puede modernizar el deporte amateur** sin perder su esencia
5. **Generado un dataset** que permitirá investigaciones sobre desarrollo deportivo, detección de talento y evolución del juego

---

# 8. Métricas Clave por Hito

| Métrica | 2026 | 2027 | 2028 | 2029 | 2030 |
|---------|:----:|:----:|:----:|:----:|:----:|
| Organizaciones activas | 10 | 500 | 2,000 | 5,000 | 10,000 |
| Jugadores con historial | 500 | 50,000 | 200,000 | 500,000 | 1,000,000 |
| Partidos/mes digitalizados | 50 | 1,000 | 5,000 | 20,000 | 50,000 |
| Países | 1 | 3 | 5 | 7 | 10 |
| Deportes | 1 | 1 | 1 | 2 | 3+ |
| MRR (USD) | $0 | $5,000 | $25,000 | $50,000 | $100,000 |
| Equipo | 2-3 | 4-6 | 7-10 | 13-15 | 20+ |
| Clubes pagos | 0 | 100 | 500 | 1,500 | 3,000 |
| NPS | — | 40 | 50 | 55 | 60 |
| Uptime | 99% | 99.5% | 99.5% | 99.9% | 99.9% |
| Tests coverage | 60% | 70% | 75% | 80% | 85% |

---

# 9. Escenarios y Riesgos

## 9.1 Escenario Optimista

**Qué pasa si todo sale bien:**
- Adopción viral entre clubes (word of mouth)
- Federaciones adoptan la plataforma como herramienta oficial
- Expansión a Brasil acelera el crecimiento 3x
- Llegamos a 10,000 clubes en 2029

**Indicadores tempranos (2027):**
- Beta cerrada → abierta con > 80% retención
- Clubes invitan a otros clubes sin intervención del equipo
- Más de 100 partidos/mes digitalizados en beta

## 9.2 Escenario Realista

**Qué probablemente pase:**
- Adopción gradual, 50-100 clubes nuevos por mes post-lanzamiento
- Algunas federaciones adoptan, otras requieren negociación prolongada
- Brasil requiere adaptación significativa (reglamentos, idioma, costos)
- Llegamos a 5,000 clubes en 2030

**Indicadores tempranos (2027):**
- Crecimiento constante mes a mes
- Churn < 10% en clubes pagos
- NPS entre 30-40

## 9.3 Escenario Pesimista

**Qué pasa si enfrentamos problemas:**
- Baja adopción: clubes prefieren seguir usando Excel/WhatsApp
- Competidores (genéricos o específicos) ganan tracción primero
- Dificultades técnicas con streaming o sincronización offline
- Problemas de monetización: clubes no quieren pagar

**Indicadores tempranos (2027):**
- Menos de 100 clubes activos después de 6 meses de lanzamiento
- Churn > 20% mensual
- NPS < 20
- Beta cerrada no logra 10 clubes activos

**Plan de contingencia:**
- Revisar modelo de precios (más gratuito, menos premium)
- Focus en feature más valorado por clubes (planilla electrónica)
- Partnership con federaciones para adopción forzada
- Pivot a herramienta gratuita con monetización por streaming

## 9.4 Riesgos Clave

| Riesgo | Probabilidad | Impacto | Mitigación |
|--------|-------------|---------|------------|
| Baja adopción de clubes | Media | Muy alto | Beta cerrada con feedback loop, partnerships |
| Resistencia al cambio papel→digital | Alta | Alto | Onboarding presencial, período de solapamiento |
| Costos de streaming altos | Media | Medio | Compresión adaptativa, planes freemium |
| Dependencia de Argentina | Alta | Alto | Expansión planificada a otros países desde v2 |
| Competidores con más recursos | Baja | Alto | Nicho (solo básquet, streaming+stats) |
| Rotación de equipo | Media | Medio | Documentación, ADRs, pair programming |
| Costos de infraestructura | Media | Medio | Monitoreo continuo, auto-scaling |

---

# 10. Preguntas Estratégicas

Estas preguntas deben responderse en cada hito para validar (o corregir) la dirección:

## 10.1 Para 2027 (post-lanzamiento)

| Pregunta | Por qué es importante |
|----------|----------------------|
| ¿Los clubes realmente usan la plataforma o solo se registran? | Valida product-market fit |
| ¿Qué feature genera más retención? | Guía el roadmap post-v1 |
| ¿Los clubes están dispuestos a pagar? | Valida el modelo de negocio |
| ¿Qué país debería ser el próximo? | Guía la expansión geográfica |
| ¿El streaming es un feature core o complementario? | Define inversión en infraestructura de video |
| ¿Qué rol (coach, directivo, fanático) tiene más engagement? | Guía la priorización de UX |

## 10.2 Para 2028 (crecimiento)

| Pregunta | Por qué es importante |
|----------|----------------------|
| ¿Debemos expandirnos a otro deporte ya o esperar? | Define estrategia de crecimiento |
| ¿La API pública está generando ecosistema? | Mide el éxito de la plataforma como infraestructura |
| ¿El white label es rentable? | Valida el modelo B2B para ligas/federaciones |
| ¿Qué país tiene mejor tracción? | Guía dónde enfocar recursos de expansión |
| ¿Los scouts están usando la plataforma? | Valida el feature de scouting |

## 10.3 Para 2029 (expansión)

| Pregunta | Por qué es importante |
|----------|----------------------|
| ¿El multi-deporte canibaliza o fortalece? | Define si expandirse o profundizar en básquet |
| ¿La IA predictiva genera valor real? | Valida inversión en ML |
| ¿Brasil justifica la inversión? | Define la estrategia LATAM |
| ¿Debemos buscar financiamiento externo? | Define la estructura de capital |

## 10.4 Para 2030 (consolidación)

| Pregunta | Por qué es importante |
|----------|----------------------|
| ¿Stream Básquet es el líder indiscutido? | Mide el cumplimiento de la visión |
| ¿El data moat es defendible? | Valida la ventaja competitiva |
| ¿Debemos expandirnos a Europa o USA? | Define el próximo horizonte |
| ¿El producto es auto-sostenible? | Valida la independencia financiera |

---

# 11. Clasificación de Cifras y Evidencia

Todas las cifras numéricas de este documento se clasifican en tres categorías:

| Tipo | Etiqueta | Significado |
|------|----------|-------------|
| **Target** | ✅ | Derivada de plan concreto o milestone interno verificable |
| **Estimación** | 📊 | Basada en investigación de mercado o proyección razonable |
| **Aspiracional** | 🚀 | Meta stretch sin evidencia concreta; guía dirección más que compromiso |

## 11.1 Tabla de Evidencia

| Sección | Cifra | Tipo | Evidencia / Respaldo |
|---------|-------|------|----------------------|
| 1.2 | ~50M personas juegan/siguen básquet | 📊 Estimación | FIBA Americas surveys, datos Mercado Libre LATAM población |
| 1.2 | ~200,000 clubes y asociaciones | 📊 Estimación | Extrapolación de clubes registrados en CABB, Febamba y federaciones provinciales |
| 1.2 | ~5M partidos/año | 📊 Estimación | (clubes × partidos promedio por temporada) sin fuente directa |
| 2.1 | 10 clubes beta cerrada | ✅ Target | Capacidad del equipo para onboarding manual en Q4 2026 |
| 2.2 | 500 clubes activos (2027) | 🚀 Aspiracional | Sin precedente de crecimiento en gestión deportiva LATAM |
| 2.2 | 50,000 jugadores con historial | 🚀 Aspiracional | Derivado de 500 clubes × 100 jugadores promedio, sin validación |
| 2.2 | MRR > $5,000 USD (2027) | 🚀 Aspiracional | Modelo pricing tentativo: 100 clubes pagos × $50/mes |
| 2.3 | 2,000 clubes activos (2028) | 🚀 Aspiracional | Escalado 4× vs 2027 sin precedente en el mercado |
| 2.3 | 200,000 jugadores (2028) | 🚀 Aspiracional | Derivado de 2,000 clubes × 100 jugadores |
| 2.3 | MRR > $25,000 (2028) | 🚀 Aspiracional | 500 clubes pagos × $50/mes |
| 2.4 | 10,000+ orgs (2030) | 🚀 Aspiracional | Meta de largo plazo, dependiente de tracción LATAM + Brasil |
| 2.4 | 1,000,000+ jugadores (2030) | 🚀 Aspiracional | Derivado de proyección de organizaciones |
| 2.4 | MRR > $100,000 (2030) | 🚀 Aspiracional | 3,000 clubes pagos × $33/mes mix |
| 3.2 | Time-to-partido < 10 min | ✅ Target | Medible con prototipo actual; depende de SB-013 |
| 3.2 | Time-to-planilla < 5 min | ✅ Target | Derivado de UX target para mesa de control |
| 3.2 | 50 partidos digitalizados | ✅ Target | 10 clubes × 5 partidos en beta cerrada |
| 3.2 | 0 errors flutter analyze | ✅ Target | Mantenido desde SB-001, política del proyecto |
| 3.2 | Tests coverage > 60% | ✅ Target | Meta interna del equipo, verificable en CI |
| 4.2 | 1,000 partidos/mes (2027) | 🚀 Aspiracional | 500 clubes × ~2 partidos/mes, sin validación de frecuencia real |
| 4.2 | CAC $20 USD | 📊 Estimación | Benchmark de SaaS deportivo en LATAM (sin dato primario) |
| 4.2 | LTV $200 USD | 📊 Estimación | CAC × 10 asumiendo 10 meses de retención promedio |
| 4.2 | NPS > 40 | ✅ Target | Benchmark estándar SaaS; medible con encuestas |
| 4.2 | Churn < 5% mensual | 📊 Estimación | Benchmark de clubes SaaS LATAM |
| 4.2 | Uptime 99.5% | ✅ Target | SLA estándar para beta; escalable con infraestructura cloud |
| 5.2 | 100+ integraciones API | 🚀 Aspiracional | Sin developer community existente |
| 5.2 | Equipo 5+ devs, 2+ designers | 🚀 Aspiracional | Depende de financiamiento/ingresos 2027-2028 |
| 6.2 | 1M+ partidos digitalizados | 🚀 Aspiracional | 5,000 orgs × 200 partidos/año |
| 7.2 | ARR $1.2M+ USD (2030) | 🚀 Aspiracional | MRR $100K × 12, sin validación de retención anual |
| 7.2 | Uptime 99.9% (2030) | 🚀 Aspiracional | Requiere infraestructura multi-región y equipo de SRE |
| 7.2 | NPS > 60 | 🚀 Aspiracional | Benchmarks de SaaS consumo, no de gestión deportiva B2B |
| 9 | > 80% retención beta | ✅ Target | Basado en diseño de beta cerrada con acompañamiento directo |
| 9 | 50-100 clubes nuevos/mes | 📊 Estimación | Capacidad de crecimiento orgánico sin equipo de sales dedicado |
| 9 | 5,000 clubes (realista 2030) | 📊 Estimación | Escenario moderado: 30% del target aspiracional |
| 9 | 10,000 clubes (optimista 2029) | 🚀 Aspiracional | Escenario viral sin precedente en el mercado |
| Ap.B | $180K costo 2026 | 📊 Estimación | 2-3 devs full-time + PM, salarios mercado LATAM |
| Ap.B | Break-even 2030 | 🚀 Aspiracional | Depende de ingresos alcanzando MRR $100K + control de costos |

---

## Apéndice A: Hoja de Ruta Visual

```
2026                     2027                     2028                     2029                     2030
│                        │                        │                        │                        │
┌────────────────────────┐  ┌────────────────────┐  ┌────────────────────┐  ┌────────────────────┐  ┌────────────────────┐
│   FUNDACIÓN            │  │   LANZAMIENTO       │  │   CRECIMIENTO       │  │   EXPANSIÓN         │  │   CONSOLIDACIÓN     │
│                        │  │                     │  │                     │  │                     │  │                     │
│ ▸ MVP completo         │  │ ▸ 500 clubes        │  │ ▸ 2,000 clubes      │  │ ▸ 5,000 orgs        │  │ ▸ 10,000+ orgs      │
│ ▸ 10 clubs beta        │  │ ▸ 50K jugadores     │  │ ▸ 200K jugadores    │  │ ▸ 500K jugadores    │  │ ▸ 1M+ jugadores     │
│ ▸ Planilla electrónica │  │ ▸ 3 países          │  │ ▸ 5+ países         │  │ ▸ 7+ países         │  │ ▸ 10+ países        │
│ ▸ Streaming básico     │  │ ▸ Torneos           │  │ ▸ Scouting avanzado │  │ ▸ Multi-deporte     │  │ ▸ Mercado talento   │
│ ▸ Architecture lista   │  │ ▸ API pública       │  │ ▸ White label       │  │ ▸ Computer vision   │  │ ▸ IA + predicciones │
│                        │  │ ▸ MRR > $5K         │  │ ▸ MRR > $25K        │  │ ▸ MRR > $50K        │  │ ▸ MRR > $100K       │
└────────────────────────┘  └────────────────────┘  └────────────────────┘  └────────────────────┘  └────────────────────┘
```

---

## Apéndice B: Inversión Estimada Acumulada

| Año | Equipo | Costo estimado (USD) | Ingreso estimado (USD) | Resultado |
|-----|--------|---------------------|----------------------|-----------|
| 2026 | 2-3 devs + 1 PM | $180,000 | $0 | -$180,000 |
| 2027 | 4-6 personas | $360,000 | $60,000 | -$300,000 |
| 2028 | 7-10 personas | $600,000 | $300,000 | -$300,000 |
| 2029 | 13-15 personas | $900,000 | $600,000 | -$300,000 |
| 2030 | 20+ personas | $1,200,000 | $1,200,000 | $0 (break-even) |

**Total inversión acumulada al break-even:** ~$1,080,000 USD

---

*Este documento es una visión, no un plan fijo. Se revisa anualmente y se ajusta según los datos reales de adopción, ingresos y feedback de usuarios.*

*Stream Básquet — 2026*
