# Stream Básquet — UX Bible

**Versión:** 1.0  
**Fecha:** 2026-07-28  
**Estado:** ✅ Vigente  
**Autores:** UX Team  

---

## Tabla de Contenidos

1. [Principios UX](#1-principios-ux)
2. [Jerarquía Visual](#2-jerarquía-visual)
3. [Navegación](#3-navegación)
4. [Patrones de Interacción](#4-patrones-de-interacción)
5. [Estados de Pantalla](#5-estados-de-pantalla)
6. [Responsive Design](#6-responsive-design)
7. [Accesibilidad](#7-accesibilidad)
8. [Animaciones y Microinteracciones](#8-animaciones-y-microinteracciones)
9. [Componentes](#9-componentes)
10. [Formularios](#10-formularios)
11. [User Journeys](#11-user-journeys)
12. [Buenas y Malas Prácticas](#12-buenas-y-malas-prácticas)
13. [Checklist de Diseño](#13-checklist-de-diseño)

---

# 1. Principios UX

## 1.1 Principios Rectores

### UX1. La cancha es el contexto

Cada pantalla debe diseñarse considerando las condiciones reales de uso: luz solar directa, movimiento, distracciones, manos ocupadas, ruido ambiental. Un entrenador no tiene tiempo para leer textos pequeños ni para buscar botones ocultos mientras dirige un partido.

**Cómo se aplica:**
- Targets táctiles mínimos de 48x48dp (recomendado 56x56dp para acciones frecuentes).
- Contraste de color mínimo 4.5:1 para textos, 3:1 para elementos no textuales.
- Sin gestos complejos (swipe, long-press, multi-touch) para acciones primarias.
- Fuente mínima de 14sp para contenido, 16sp para inputs.
- Botones con labels descriptivos (no solo iconos).

### UX2. Una pantalla, un propósito

Cada pantalla resuelve exactamente una tarea del usuario. Si una pantalla intenta hacer más de tres cosas, se divide en dos o más pantallas.

**Cómo se aplica:**
- La pantalla de detalle de equipo muestra información del equipo y lista de jugadores. No muestra estadísticas globales, no muestra partidos del club, no muestra configuración.
- La pantalla de crear partido es un flujo paso a paso (stepper), no un formulario interminable.
- El dashboard personalizado muestra cards con información concisa; cada card lleva a su detalle.

### UX3. Progresión natural

La navegación sigue la jerarquía natural del básquet: Club → Categoría → Equipo → Jugador → Partido. El usuario nunca debería preguntarse "¿dónde estoy?" o "¿cómo llegué aquí?".

**Cómo se aplica:**
- Breadcrumb visible en todas las pantallas de detalle (excepto la home de cada branch).
- Títulos de pantalla que reflejan la ubicación actual (ej: "Club Stream Básquet > Primera División > SBC Primera").
- Botón "Atrás" siempre presente y predecible.
- Transiciones de página que refuerzan la jerarquía (slide de derecha para profundizar, slide de izquierda para retroceder).

### UX4. Acción mínima, impacto máximo

Reducir la fricción en cada interacción. Si una acción se puede hacer en 2 clics, no debería requerir 5. Cada paso innecesario es una razón para abandonar la tarea.

**Cómo se aplica:**
- Valores por defecto inteligentes (ej: al crear un equipo, sugerir la categoría actual).
- Autocompletado y sugerencias en búsquedas.
- Persistencia de última selección (ej: recordar el último club visitado).
- Acciones frecuentes accesibles desde la pantalla de lista (ej: editar y eliminar desde la card, no solo desde el detalle).
- Shortcuts contextuales (ej: botón "Agregar jugador" visible en la lista de jugadores, no solo en el detalle del equipo).

### UX5. Feedback inmediato y visible

Toda acción del usuario tiene una respuesta visual en menos de 100ms. Las operaciones asíncronas comunican su estado: iniciando, en progreso, completado, fallido.

**Cómo se aplica:**
- Tap en botón: feedback visual inmediato (elevation change, color change, scale).
- Operaciones de guardado: indicador de progreso (spinner pequeño en el botón).
- Operaciones exitosas: SnackBar breve de confirmación o transición directa.
- Operaciones fallidas: SnackBar con mensaje claro, no código de error.
- Pull-to-refresh con indicador nativo.
- Skeleton screens para carga inicial de contenido.

### UX6. Consistencia sobre novedad

Un usuario que aprende a usar una pantalla puede usar todas las pantallas. Los patrones se repiten: lista → detalle, formulario → confirmación, búsqueda → selección.

**Cómo se aplica:**
- Misma estructura de AppBar en todas las pantallas (título, leading, actions).
- Mismo patrón de cards en listas de clubs, categorías, equipos, jugadores.
- Mismo layout de formularios (SBFormSection, SBInput, botón Guardar abajo).
- Misma posición de acciones (editar en AppBar, eliminar al final del scroll).
- Mismos colores semánticos (rojo = eliminar/danger, verde = éxito/activo, naranja = warning).

### UX7. Diseño para el error

Los errores son inevitables. El diseño debe prevenirlos cuando sea posible, y manejarlos gracefulmente cuando ocurran.

**Cómo se aplica:**
- Validación en tiempo real (no esperar al submit).
- Mensajes de error específicos y accionables ("El nombre debe tener al menos 2 caracteres", no "Error de validación").
- Confirmación antes de acciones destructivas (SBConfirmDialog).
- Deshacer cuando sea posible (SnackBar con acción "Deshacer").
- Autoguardado en formularios largos (prevenir pérdida de datos).

### UX8. Mobile first, multi-always

La experiencia se diseña primero para la pantalla más pequeña y restrictiva (teléfono). Luego se expande a tablet y desktop sin perder calidad ni introducir comportamientos inconsistentes.

**Cómo se aplica:**
- El layout base es single-column.
- En tablet/desktop se usan layout de dos paneles (lista + detalle) cuando aporta valor.
- Los componentes son responsive por defecto: se adaptan al ancho disponible.
- No hay funcionalidad que solo exista en desktop.
- Los gesture handling considera input táctil y mouse.

---

# 2. Jerarquía Visual

## 2.1 Principios de Jerarquía

La jerarquía visual en Stream Básquet sigue tres principios:

1. **Tamaño → importancia:** Los elementos más importantes son visualmente más grandes.
2. **Color → significado:** El color comunica el tipo de información o acción.
3. **Espacio → relación:** Los elementos relacionados están más cerca entre sí que de elementos no relacionados.

## 2.2 Escala Tipográfica

| Nivel | Style Token | Tamaño | Weight | Uso |
|-------|-------------|--------|--------|-----|
| Display | `headlineLarge` | 32sp | Bold (W700) | Título de página (nombre de club, equipo) |
| Page Title | `headlineMedium` | 24sp | W600 | Título de página secundario |
| Section Title | `titleMedium` | 18sp | W600 | Títulos de sección dentro de una página |
| Card Title | `titleMedium` | 16sp | W500 | Nombre en cards de listas |
| Body | `bodyMedium` | 15sp | Normal | Texto corriente, descripciones |
| Body Small | `bodySmall` | 13sp | Normal | Metadatos, fechas, secundario |
| Caption | `bodySmall` | 12sp | Normal | Labels, timestamps, ayudas |
| Button | `labelLarge` | 14sp | W500 | Labels de botones |
| Input | `bodyMedium` | 16sp | Normal | Texto dentro de campos |

### Reglas de jerarquía

- **Una página, un headlineLarge.** Si hay más de uno, competirán por atención.
- **Los section titles tienen 16px de padding inferior** para separarlos del contenido.
- **El spacing entre secciones es 24px (AppSpacing.lg).**
- **Los metadatos (fechas, IDs, conteos) siempre en bodySmall y con color secondary/disabled.**

## 2.3 Paleta Semántica

| Color | Token | Uso primario | Uso secundario |
|-------|-------|-------------|----------------|
| Azul | `primary` (#0066FF) | Acciones principales, enlaces, elementos activos | Background de contenedores seleccionados |
| Naranja | `secondary` (#FF7A00) | Acentos, badges, alertas informativas | Iconos destacados |
| Verde | `success` (#2ECC71) | Estados positivos, activo, completado | Badge de "En Vivo" |
| Amarillo | `warning` (#F39C12) | Advertencias, pendiente, por confirmar | Badge de "Pendiente" |
| Rojo | `error` (#E74C3C) | Errores, eliminación, peligro | Badge de "Cancelado", "Suspendido" |

### Reglas de color

- **No usar color como único diferenciador.** Acompañar siempre con texto o icono.
- **El rojo solo para acciones destructivas o errores.** No usar para decoración.
- **El verde para estado "activo", "en vivo" o "completado".** No para navegación.
- **El color primario para enlaces y botones principales.** Un solo llamado a la acción por pantalla.

## 2.4 Espaciado

| Token | Valor | Uso |
|-------|-------|-----|
| `xxs` | 4px | Entre icono y texto en un botón |
| `xs` | 8px | Entre elementos relacionados en una card |
| `sm` | 12px | Entre label e input; entre título de sección y primer elemento |
| `md` | 16px | Padding interno de cards; entre secciones relacionadas |
| `lg` | 24px | Entre secciones no relacionadas |
| `xl` | 32px | Padding de pantalla (lados); entre secciones mayores |
| `xxl` | 48px | Separación de agrupaciones grandes |
| `xxxl` | 64px | Separación de bloques principales |

### Reglas de espaciado

- **Padding horizontal de pantalla:** siempre `AppSpacing.md` (16px), incluso en tablet/desktop.
- **Padding vertical entre secciones:** mínimo `AppSpacing.lg` (24px).
- **Dentro de una card:** padding `AppSpacing.md` (16px).
- **Entre cards en una lista:** `AppSpacing.sm` (12px).
- **Entre elementos de un formulario:** `AppSpacing.md` (16px).

---

# 3. Navegación

## 3.1 Arquitectura de Navegación

```
App Shell (StatefulShellRoute.indexedStack)
│
├── Branch 1: Inicio
│   └── /inicio (dashboard personalizado)
│
├── Branch 2: Clubes
│   ├── /clubes (lista de clubes)
│   ├── /clubes/nuevo (crear club)
│   └── /clubes/:id (detalle del club)
│       ├── /edit (editar club)
│       ├── /categorias/nuevo (crear categoría)
│       └── /categorias/:categoryId (detalle categoría)
│           ├── /edit (editar categoría)
│           ├── /equipos/nuevo (crear equipo)
│           └── /equipos/:teamId (detalle equipo)
│               ├── /edit (editar equipo)
│               └── (futuro: /jugadores/:playerId)
│
├── Branch 3: Equipos
│   └── /equipos (lista plana cross-club)
│
├── Branch 4: Partidos
│   ├── /partidos (calendario)
│   ├── /partidos/nuevo (crear partido)
│   └── /partidos/:id (detalle partido)
│       ├── /planilla (mesa de control)
│       ├── /estadisticas
│       └── /en-vivo (streaming + estadísticas)
│
├── Branch 5: En Vivo
│   └── /en-vivo (partidos transmitiéndose ahora)
│
└── Branch 6: Perfil
    └── /perfil
        ├── datos personales
        ├── mis equipos
        ├── mis estadísticas
        └── configuración

Rutas fuera del shell:
├── / (splash)
├── /login
├── /jugadores (independiente)
├── /streaming/:id (full screen)
└── /configuracion
```

## 3.2 Bottom Navigation

### Especificación

| Elemento | Especificación |
|----------|---------------|
| Altura | 80dp (incluyendo safe area) |
| Background | `surface` con elevación 3 |
| Destinos | 6 (máximo recomendado) |
| Label behavior | `alwaysShow` |
| Indicador | Opacidad 12% del color primario |
| Transición | Instántanea (sin animación entre branches) |
| Estado | `StatefulShellRoute.indexedStack` preserva estado |

### Destinos

| Índice | Label | Icon | Badge |
|--------|-------|------|-------|
| 0 | Inicio | `home` | — |
| 1 | Clubes | `groups` | — |
| 2 | Equipos | `people_alt` | — |
| 3 | Partidos | `event` | Conteo de partidos hoy (opcional) |
| 4 | En Vivo | `live_tv` | Conteo de partidos en vivo |
| 5 | Perfil | `person` | — |

### Reglas de Bottom Navigation

- **Mantener el estado de cada branch.** Si el usuario está en el detalle de un club y cambia a Equipos, al volver a Clubes debe estar en el mismo detalle.
- **Al tocar un destino ya activo:** si el usuario está en una subruta, navegar a la ruta raíz del branch (ej: de detalle de club a lista de clubes).
- **Al tocar un destino diferente:** navegar a la ruta raíz del nuevo branch.
- **Badge en En Vivo:** mostrar cantidad de partidos transmitiéndose ahora. Ocultar si es cero.

## 3.3 Navegación Interna (dentro de una página)

### Breadcrumb

```
Club Stream Básquet > Primera División > SBC Primera
```

- Visible en todas las pantallas de detalle con profundidad >= 2.
- Usar texto con color `primary` y `bodySmall`.
- Separador `>` con color `disabled`.
- Cada nivel es tappable y navega a ese nivel.
- En mobile, el breadcrumb puede truncarse con ellipsis al inicio si es muy largo: `... > Primera División > SBC Primera`.

### Botón "Atrás"

- Presente en todas las pantallas excepto la raíz de cada branch.
- Posición: leading del AppBar.
- Icono: `arrow_back` (Icons.arrow_back).
- Comportamiento: `context.pop()`.

### Transiciones

| Transición | Origen | Destino | Duración |
|-----------|--------|---------|----------|
| Slide derecha | Lista | Detalle | 350ms |
| Slide izquierda | Detalle | Lista | 350ms |
| Fade | Cualquiera | Modal | 200ms |
| Scale up | Cualquiera | Diálogo | 200ms |
| Instantánea | Bottom tab | Bottom tab | 0ms |

---

# 4. Patrones de Interacción

## 4.1 Catálogo de Patrones

### P1. Lista → Detalle

El patrón más común. Una lista de items (clubs, categorías, equipos, jugadores) lleva al detalle de cada item.

```
[Lista de clubs] → tap → [Detalle del club]
```

**Implementación:**
- La lista usa `SBCard` con `InkWell` para el tap.
- El detalle tiene un `leading` con botón "Atrás".
- La transición es slide horizontal.

### P2. Formulario con Confirmación

Creación o edición de una entidad. Formulario con botón "Guardar" al final.

```
[Formulario] → tap "Guardar" → validación → [Feedback] → pop
```

**Implementación:**
- Botón "Guardar" siempre visible (fijo en la parte inferior, no al final del scroll).
- Botón "Cancelar" junto a "Guardar".
- Al guardar, el botón muestra un spinner.
- Si éxito, `context.pop()`.
- Si error, SnackBar con mensaje.

### P3. Acción Destructiva con Confirmación

Eliminación de una entidad. Siempre con diálogo de confirmación.

```
[tap "Eliminar"] → [Diálogo de confirmación] → tap "Confirmar" → [Acción] → [Feedback]
```

**Implementación:**
- Usar `SBConfirmDialog`.
- Título: "Eliminar {entidad}".
- Mensaje: "¿Estás seguro de eliminar '{nombre}'? Esta acción no se puede deshacer."
- Botón de confirmación: color rojo, label "Eliminar".
- Botón de cancelación: "Cancelar".
- Después de eliminar, `context.pop()` si estamos en el detalle.

### P4. Búsqueda en Lista

Filtrado en tiempo real de una lista.

```
[Lista] → escribir en campo de búsqueda → [Lista filtrada]
```

**Implementación:**
- Campo de búsqueda al inicio de la lista, antes del `ListView`.
- Placeholder: "Buscar {entidad}..." (ej: "Buscar club...").
- Icono de búsqueda como prefix.
- Filtrado case-insensitive.
- Si no hay resultados, mostrar `SBEmptyState` con icono `search_off`.

### P5. Pull-to-Refresh

Recarga manual de datos.

```
[Lista] → pull down → [indicador de carga] → [lista actualizada]
```

**Implementación:**
- Usar `RefreshIndicator` de Material.
- Acción: ref.invalidate del provider correspondiente.
- Feedback: spinner nativo de Material.

### P6. Stepper (futuro)

Flujo multi-paso para creación de partidos, torneos, etc.

```
[Paso 1: Seleccionar equipos] → [Paso 2: Configurar partido] → [Paso 3: Revisar]
```

**Implementación:**
- Usar `Stepper` de Material con `type: StepperType.horizontal`.
- Paso actual resaltado.
- Pasos completados con check verde.
- Botón "Siguiente" y "Anterior".

### P7. Sheet Contextual (futuro)

Acciones secundarias sobre un item sin navegar a otra pantalla.

```
[tap "..." en card] → [Bottom sheet con opciones]
```

**Implementación:**
- Usar `showModalBottomSheet`.
- Opciones: editar, eliminar, compartir, etc.
- Altura dinámica según opciones.
- No usar para acciones primarias (esas van directamente en la card).

## 4.2 Cuándo Usar Cada Patrón

| Contexto | Patrón | Ejemplo |
|----------|--------|---------|
| Ver todos los items | Lista → Detalle | Lista de clubes |
| Crear/editar entidad | Formulario con Confirmación | Crear equipo |
| Eliminar entidad | Acción Destructiva con Confirmación | Eliminar categoría |
| Encontrar item específico | Búsqueda en Lista | Buscar club |
| Actualizar datos | Pull-to-Refresh | Recargar partidos |
| Proceso multi-paso | Stepper | Crear partido |
| Acciones secundarias | Sheet Contextual | Opciones de jugador |

---

# 5. Estados de Pantalla

## 5.1 Estados Definidos

Toda pantalla que carga datos asíncronos debe manejar 5 estados:

| Estado | Cuándo ocurre | Componente |
|--------|---------------|------------|
| **Loading** | Datos aún no disponibles | `SBLoading` o Skeleton Screen |
| **Error** | Fallo en la carga de datos | `SBEmptyState` con icono de error + mensaje |
| **Empty** | Datos cargados pero vacíos | `SBEmptyState` con mensaje contextual + acción |
| **Data** | Datos disponibles y válidos | Contenido normal |
| **Offline** | Sin conexión (y datos no cacheados) | `SBEmptyState` con mensaje offline |

## 5.2 Loading

### Loading Inicial (primera carga)

```
┌─────────────────────────────┐
│  AppBar (título)           │
├─────────────────────────────┤
│                             │
│  ┌───────┐                 │
│  │       │  ████████████   │
│  │  ███  │  ████████████   │
│  │       │  ████████████   │
│  └───────┘                 │
│   ███████████████████████  │
│   ███████████████████████  │
│   ███████████████████████  │
│   ███████████████████████  │
│                             │
└─────────────────────────────┘
```

**Especificación:**
- Usar `SBLoading` (CircularProgressIndicator centrado) para cargas de página completa.
- La AppBar debe mostrarse inmediatamente (no esperar a que carguen los datos).
- El loading aparece en el body, no reemplaza toda la pantalla.
- Tiempo mínimo de loading: 300ms (para evitar flicker en cargas rápidas).

### Loading en Acción (operaciones)

```
┌─────────────────────────┐
│  [🔵 Guardar    ] ← spinner en botón (20x20px)
└─────────────────────────┘
```

**Especificación:**
- Spinner pequeño (20x20px) dentro del botón.
- Botón deshabilitado mientras carga.
- No bloquear toda la pantalla para operaciones de guardado.

### Skeleton Screens

Para listas y cards, preferir skeleton screens sobre spinners:

```
┌─────────────────────────┐
│  ████████████████████   │  ← shimmer animation
│  ██████   ████████████  │
├─────────────────────────┤
│  ████████████████████   │
│  ██████   ████████████  │
├─────────────────────────┤
│  ████████████████████   │
│  ██████   ████████████  │
└─────────────────────────┘
```

**Especificación:**
- Usar `shimmer` package o CustomPainter.
- Altura de cada skeleton card: similar a la card real.
- Animación: shimmer diagonal de 1.5s de duración.
- Mostrar skeleton de 3-4 items para dar sensación de contenido.

## 5.3 Error

### Error de Carga

```
┌─────────────────────────────┐
│  AppBar (título)           │
├─────────────────────────────┤
│                             │
│        ❌ (64px)            │
│                             │
│   Error al cargar {datos}   │
│                             │
│   {mensaje descriptivo}     │
│                             │
│   [Reintentar]              │
│                             │
└─────────────────────────────┘
```

**Especificación:**
- Icono: `Icons.error_outline` (tamaño 64px).
- Mensaje: "Error al cargar {entidad}" (ej: "Error al cargar clubes").
- Subtítulo: mensaje técnico amigable (ej: "Verifica tu conexión e intenta de nuevo").
- Botón: "Reintentar" que recarga los datos (`ref.invalidate`).
- No mostrar stack traces ni códigos de error HTTP.

### Error en Operación

```
┌─────────────────────────────┐
│  SnackBar:                  │
│  Error al guardar: {motivo} │
│                             │
└─────────────────────────────┘
```

**Especificación:**
- SnackBar con duración de 4 segundos.
- Mensaje claro y accionable.
- No desaparecer automáticamente si el error requiere acción del usuario.

## 5.4 Empty State

### Lista Vacía (sin items)

```
┌─────────────────────────────┐
│  AppBar (título) + [＋]    │
├─────────────────────────────┤
│                             │
│     🏀 (80px)               │
│                             │
│   No hay {entidad}           │
│                             │
│   {mensaje contextual}      │
│                             │
│   [Crear {entidad}]         │
│                             │
└─────────────────────────────┘
```

**Especificación:**
- Icono contextual (ej: `Icons.groups_outlined` para clubes, `Icons.people_alt_outlined` para equipos).
- Mensaje: "No hay {entidad} registrados" (ej: "No hay clubes registrados").
- Subtítulo contextual (ej: "Agregá un club para comenzar").
- Botón de acción primaria: "Crear {entidad}" o "Agregar {entidad}".
- Si la lista tiene filtro de búsqueda, el empty state es diferente:
  - Icono: `Icons.search_off`.
  - Mensaje: "Ningún {entidad} coincide con la búsqueda".
  - Sin botón de acción.

## 5.5 Offline State

```
┌─────────────────────────────┐
│  AppBar (título)           │
├─────────────────────────────┤
│  ⚠️ Sin conexión           │  ← Banner persistente
│  Los datos pueden no estar  │
│  actualizados               │
├─────────────────────────────┤
│                             │
│         📡 (64px)           │
│                             │
│   Sin conexión a internet    │
│                             │
│   {mensaje contextual}       │
│                             │
│   [Reintentar]              │
│                             │
└─────────────────────────────┘
```

**Especificación:**
- Banner superior (debajo de AppBar): fondo amarillo claro, texto "Sin conexión", icono `wifi_off`.
- El banner es persistente mientras dure la desconexión.
- El body muestra datos cacheados si existen, o empty state offline si no hay caché.
- Botón "Reintentar" en el empty state.
- Cuando se recupera la conexión, el banner desaparece con animación y los datos se sincronizan automáticamente.

## 5.6 Success State

### Éxito en Operación

```
┌─────────────────────────────┐
│  SnackBar:                  │
│  ✓ {Entidad} guardado       │
│                             │
└─────────────────────────────┘
```

**Especificación:**
- SnackBar con icono check verde.
- Duración: 2 segundos.
- Para operaciones que navegan: mostrar SnackBar antes de `context.pop()`.
- Para operaciones destructivas: incluir botón "Deshacer" si es posible.

---

# 6. Responsive Design

## 6.1 Breakpoints

| Categoría | Ancho | Target |
|-----------|-------|--------|
| Mobile | < 600px | Teléfonos |
| Tablet | 600px - 1024px | Tablets, phablets |
| Desktop | > 1024px | Laptops, monitores |

## 6.2 Mobile (< 600px)

### Layout
- Single-column layout.
- Padding lateral: 16px (AppSpacing.md).
- Bottom navigation siempre visible.
- AppBar con título y acciones máximas (leading + 2 actions).

### Adaptaciones
- Tablas → se convierten en cards verticales.
- Formularios multi-columna → se apilan verticalmente.
- Búsqueda → campo de texto de ancho completo.
- Diálogos → bottom sheets (preferido) o diálogos centrados.

## 6.3 Tablet (600px - 1024px)

### Layout
- Single-column o two-column dependiendo del contenido.
- Padding lateral: 24px (AppSpacing.lg) o 32px (AppSpacing.xl).
- Bottom navigation puede mantenerse o migrar a NavigationRail (futuro).

### Adaptaciones
- Lista + detalle en dos paneles cuando es relevante (ej: clubes: lista a la izquierda, detalle a la derecha).
- Cards en grid de 2 columnas.
- Tablas pueden mostrar más columnas.
- Formularios pueden usar 2 columnas para campos relacionados (ej: edad mín/máx).

### NavigationRail (tablet+)

```
┌──────┬──────────────────────┐
│ Rail │ Content              │
│      │                      │
│ 🏠   │                      │
│ 👥   │                      │
│ ⚽   │                      │
│ 📅   │                      │
│ 📺   │                      │
│ 👤   │                      │
│      │                      │
└──────┴──────────────────────┘
```

**Especificación (futuro):**
- Ancho: 72dp colapsado, 200dp expandido.
- Iconos + labels en versión expandida.
- Tooltips en versión colapsada.
- Misma funcionalidad que bottom navigation.

## 6.4 Desktop (> 1024px)

### Layout
- Two-column o multi-column.
- Padding lateral: 32px (AppSpacing.xl) a 64px (AppSpacing.xxxl) según ancho.
- Sin bottom navigation (reemplazado por NavigationRail o sidebar).
- Máximo ancho de contenido: 1200px (centrado).

### Adaptaciones
- Lista + detalle en dos paneles como layout predeterminado.
- Cards en grid de 3-4 columnas.
- Tablas con todas las columnas visibles.
- Formularios en 2-3 columnas.
- Diálogos centrados con máximo 600px de ancho.

## 6.5 Reglas Generales de Adaptación

| Componente | Mobile | Tablet | Desktop |
|-----------|--------|--------|---------|
| Bottom Nav | ✅ Visible | ✅ Visible o Rail | ❌ → NavigationRail |
| Lista | Full width | 50-60% width | 30-40% width (panel izquierdo) |
| Detalle | Full width | 40-50% width | 60-70% width (panel derecho) |
| Cards en grid | 1 columna | 2 columnas | 3-4 columnas |
| Formularios | 1 columna | 1-2 columnas | 2-3 columnas |
| Diálogos | 90% width | 70% width | 50% width (max 600px) |
| Tablas | Cards | Tabla resumida | Tabla completa |
| Padding | 16px | 24-32px | 32-64px |

### Implementación

Usar `LayoutBuilder` o `MediaQuery` para detectar el ancho disponible y aplicar el layout correspondiente. No usar plataforma (Android/iOS) como proxy del tamaño de pantalla.

```dart
// Patrón recomendado
Widget build(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width < 600) return _MobileLayout();
  if (width < 1024) return _TabletLayout();
  return _DesktopLayout();
}
```

---

# 7. Accesibilidad

## 7.1 Principios

Stream Básquet sigue las WCAG 2.1 nivel AA como estándar mínimo.

## 7.2 Contraste

| Elemento | Relación de contraste mínima | Excepción |
|----------|-----------------------------|-----------|
| Texto normal (< 18sp) | 4.5:1 | Logos, texto decorativo |
| Texto grande (>= 18sp bold o >= 24sp) | 3:1 | — |
| Componentes UI (iconos, bordes) | 3:1 | Estados disabled |
| Estados hover/focus | 3:1 contra fondo | — |

### Colores que cumplen

| Combinación | Ratio | Uso |
|------------|-------|-----|
| `primary` (#0066FF) sobre `white` (#FFFFFF) | 4.6:1 | Botones primarios |
| `black` (#121212) sobre `white` (#FFFFFF) | 15.3:1 | Texto principal |
| `white` (#FFFFFF) sobre `primary` (#0066FF) | 4.6:1 | Texto en botones |
| `grey700` (#616161) sobre `white` (#FFFFFF) | 4.8:1 | Texto secundario |
| `error` (#E74C3C) sobre `white` (#FFFFFF) | 4.0:1 | Texto de error |
| `primary` (#0066FF) sobre `grey100` (#F5F5F5) | 4.2:1 | Links sobre fondos claros |

### Colores que NO cumplen y cómo evitarlos

| Combinación | Ratio | Alternativa |
|------------|-------|-------------|
| `grey400` (#BDBDBD) sobre `white` | 2.1:1 | Usar `grey600` (#757575) |
| `secondary` (#FF7A00) sobre `white` | 2.8:1 | Usar como fondo, no como texto |
| `warning` (#F39C12) sobre `white` | 2.3:1 | Usar como badge de fondo |

## 7.3 Target Size

| Elemento | Tamaño mínimo | Tamaño recomendado |
|----------|---------------|-------------------|
| Botones | 44x44dp | 48x48dp |
| Iconos tappables | 44x44dp (hit area) | 48x48dp |
| Links en texto | 44x44dp (hit area) | — |
| Inputs | 44dp altura | 48dp altura |
| Items de lista | 44dp altura | 56dp altura |
| Bottom nav items | 44x44dp | 48x48dp |

## 7.4 Semantic Labels

| Elemento | Semántica |
|----------|-----------|
| Botón "Guardar" | `Semantics(label: 'Guardar {entidad}')` |
| Botón "Eliminar" | `Semantics(label: 'Eliminar {entidad}')` |
| Icono editar | `Semantics(label: 'Editar {entidad}')` |
| Card | `Semantics(label: '{nombre de entidad}', button: true)` |
| Imagen | `Semantics(label: '{descripción de la imagen}')` |
| Badge "En Vivo" | `Semantics(label: 'Transmitiendo en vivo')` |
| Loading | `Semantics(label: 'Cargando...', liveRegion: true)` |
| Error | `Semantics(label: 'Error: {mensaje}', liveRegion: true)` |

### Reglas Semánticas

- **Todo elemento interactivo debe tener label semántico.**
- **Imágenes decorativas:** `Semantics(excludeSemantics: true)`.
- **Grupos de elementos relacionados:** usar `Semantics` con `container: true`.
- **Actualizaciones dinámicas:** usar `liveRegion: 'polite'` para cambios no críticos, `liveRegion: 'assertive'` para errores.

## 7.5 Focus Order

- El orden de navegación por teclado (Tab) debe seguir el orden visual: izquierda a derecha, arriba a abajo.
- En formularios, el foco debe moverse naturalmente de campo a campo.
- En listas, el foco debe moverse item por item.
- Diálogos: atrapar el foco dentro del diálogo mientras esté abierto.
- No usar `tabIndex` para alterar el orden natural a menos que sea estrictamente necesario.

## 7.6 Reduced Motion

```dart
final reduceMotion = MediaQuery.of(context).disableAnimations;
```

- Si `disableAnimations` es true:
  - Deshabilitar todas las animaciones decorativas.
  - Mantener animaciones funcionales mínimas (transiciones de página reducidas a 100ms).
  - Reemplazar shimmer skeletons por spinners estáticos.
  - Sin parallax, sin scroll animations, sin lottie.

## 7.7 Font Scaling

- Todos los textos deben usar `TextStyle` con unidades `sp` (scale-independent pixels).
- Probar en todos los niveles de font scaling del sistema (100% a 200%).
- Los layout deben ser flexibles para acomodar texto escalado.
- No usar `FittedBox` para forzar texto en un espacio fijo (rompe la escalabilidad).
- En inputs y botones, permitir texto escalado sin truncar.

---

# 8. Animaciones y Microinteracciones

## 8.1 Filosofía de Animación

Las animaciones en Stream Básquet son funcionales, no decorativas. Cada animación tiene un propósito:

| Propósito | Ejemplo | Duración |
|-----------|---------|----------|
| Comunicar jerarquía | Transición de lista a detalle (slide) | 350ms |
| Confirmar acción | Check de guardado exitoso | 200ms |
| Llamar atención | Badge "En Vivo" pulsante | 1s ciclo |
| Reducir percepción de espera | Skeleton shimmer | 1.5s ciclo |
| Feedback táctil | Scale en tap de card | 50ms |

## 8.2 Timing

| Token | Duración | Uso |
|-------|----------|-----|
| `fastest` | 100ms | Micro-interacciones, hover, focus |
| `fast` | 200ms | Feedback de acciones, checkmarks |
| `medium` | 350ms | Transiciones estándar, expansión de cards |
| `slow` | 500ms | Transiciones de página, modales |
| `slower` | 700ms | Splash, loadings iniciales |
| `splash` | 2000ms | Duración de splash screen |

### Curvas de Easing

| Curva | Uso |
|-------|-----|
| `fastOutSlowIn` | Transiciones de página, movimiento de elementos |
| `linear` | Opacity, color changes |
| `bounce` (sutil, 10% overshoot) | Feedback de acciones completadas |
| `emphasizedDecelerate` | Entrada de elementos (cards, modales) |
| `emphasizedAccelerate` | Salida de elementos |

## 8.3 Microinteracciones

### Tap en Card

```
Before tap:          After tap (50ms):
┌─────────────────┐  ┌─────────────────┐
│                 │  │                 │
│   Card content  │  │   Card content  │
│                 │  │                 │
└─────────────────┘  └─────────────────┘
  elevation: 1         elevation: 3
  scale: 1.0           scale: 0.97
```

**Implementación:**
- Usar `InkWell` con `borderRadius` para la onda expansiva.
- Scale de 0.97 en 50ms (fastest).
- Elevación aumenta de 1 a 3.
- Restaurar en 100ms.

### Botón Primario

```
Default:             Hover/Focus:         Pressed:             Disabled:
┌──────────┐        ┌──────────┐        ┌──────────┐        ┌──────────┐
│ Guardar  │        │ Guardar  │        │ Guardar  │        │ Guardar  │
└──────────┘        └──────────┘        └──────────┘        └──────────┘
  bg: primary         bg: primary         bg: primary         bg: disabled
  elevation: 0        elevation: 2        elevation: 0        elevation: 0
                      tint: 8% white      scale: 0.98
```

### Check de Guardado Exitoso

```
Form → tap "Guardar" → Botón cambia a spinner (200ms)
                      → Operación completa
                      → Spinner cambia a checkmark (200ms, verde)
                      → 500ms delay
                      → context.pop()
```

**Implementación:**
- El botón muestra un `CircularProgressIndicator` de 20px durante la operación.
- Al completar, el indicador se reemplaza por un icono check (`Icons.check`).
- El check se muestra 500ms antes de navegar.

### Badge "En Vivo"

```
─── Pulsa ───
┌──────┐
│ EN   │    ← Color verde (#2ECC71)
│ VIVO │    ← Opacidad: 1.0 → 0.6 → 1.0 (cada 1s)
└──────┘
```

**Implementación:**
- Animación de opacidad pulsante: 1.0 → 0.6 → 1.0 en 1s.
- Usar `AnimationController` con `repeat(reverse: true)`.
- No animar si `disableAnimations` es true.

### Pull-to-Refresh

```
Scroll up → indicador de carga nativo de Material
           → datos actualizados
           → indicador desaparece
```

**Implementación:**
- Usar `RefreshIndicator` de Material.
- No personalizar el indicador (consistencia con el sistema).

## 8.4 Transiciones de Página

| Transición | Implementación | Duración |
|-----------|----------------|----------|
| Push (lista → detalle) | Slide derecho → izquierdo | 350ms |
| Pop (detalle → lista) | Slide izquierdo → derecho | 350ms |
| Modal | Fade in + scale up (0.95 → 1.0) | 200ms |
| Bottom sheet | Slide up | 300ms |
| Dialog | Fade in + scale up | 200ms |

### Implementación en GoRouter

```dart
GoRoute(
  path: ':id',
  pageBuilder: (context, state) => CustomTransitionPage(
    key: state.pageKey,
    child: ClubDetailPage(clubId: state.pathParameters['id']!),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.fastOutSlowIn,
        )),
        child: child,
      );
    },
  ),
)
```

---

# 9. Componentes

## 9.1 SBAppBar

```
┌──────────────────────────────────┐
│  ←        Título           ⚙️ 🐾 │
└──────────────────────────────────┘
   leading      title        actions
```

**Especificación:**
- Altura: 64dp (56dp + 8dp padding top en móvil sin notch).
- Background: `surface` (tema claro) o `surfaceVariant` (tema oscuro).
- Título: `headlineMedium` (24sp, W600).
- Leading: botón "Atrás" (icono `arrow_back`) en subpáginas. Opcional en raíz.
- Actions: máximo 2 íconos. Si hay más, usar overflow menu.
- Elevación: 0 (plana) en iOS, 2 (sutil) en Android.
- Sin divider inferior.

**Variantes:**
- **Con tabs:** AppBar + `TabBar` debajo.
- **Con búsqueda:** AppBar se transforma en SearchBar al tap en icono de búsqueda.

## 9.2 SBButton

```
┌──────────────────┐  ┌──────────┐  ┌──────────┐
│  ➕ Agregar        │  │  ✏️     │  │  Cancelar│
└──────────────────┘  └──────────┘  └──────────┘
   FilledButton        IconButton     OutlinedButton
```

### Variantes

| Variante | Clase | Uso |
|----------|-------|-----|
| Primary | `FilledButton` | Acción principal de la pantalla |
| Secondary | `FilledButton.tonal` | Acción secundaria importante |
| Outline | `OutlinedButton` | Acción alternativa, cancelar |
| Text | `TextButton` | Acción menos importante, links |
| Icon | `IconButton` | Acción sin label visible (editar, eliminar) |
| Icon text | `FilledButton.icon` | Acciones con icono + label (Agregar, Guardar) |

**Especificación:**
- Altura: 48dp (recomendado), mínimo 44dp.
- Border radius: 12dp (AppRadius.sm) para filled, 8dp para outlined.
- Padding: horizontal 24dp, vertical 12dp (icon text: 16dp left + 8dp gap).
- Font: `labelLarge` (14sp, W500).
- Con icono: `FilledButton.icon` o `OutlinedButton.icon`.
- Loading: spinner de 20x20px reemplaza al icono o texto.

### Estados

| Estado | Primary | Outline | Text | Icon |
|--------|---------|---------|------|------|
| Default | bg primary, text white | border primary, text primary | text primary | icon primary |
| Hover | tint 8% white | tint 8% primary | tint 8% primary | tint 8% primary |
| Pressed | scale 0.98 | scale 0.98 | scale 0.98 | scale 0.95 |
| Disabled | bg disabled, text disabled | border disabled, text disabled | text disabled | icon disabled |
| Loading | spinner white | spinner primary | spinner primary | spinner |

## 9.3 SBCard

```
┌──────────────────────────────────┐
│                                  │
│   Nombre del equipo          ✏️ 🗑️│
│   Primera · Masculino           │
│   15 jugadores                  │
│                                  │
└──────────────────────────────────┘
```

**Especificación:**
- Padding: 16px (AppSpacing.md).
- Border radius: 12dp (AppRadius.sm).
- Elevación: 1 (default), 3 (hover), 3 (pressed).
- Background: `surface`.
- Sin borde (border: none).
- Color de fondo: `surface` (tema claro), `surfaceVariant` (tema oscuro).

### Variantes

| Variante | Uso | Características |
|----------|-----|-----------------|
| List card | Items en listas | Tappable, con iconos de acción |
| Detail card | Información en detalle | No tappable, contenido extenso |
| Stat card | Estadísticas | Fondo de color semántico, números grandes |
| Empty card | Placeholder en grid | Borde dashed, icono grande |

### Reglas de Card

- **Siempre con `InkWell` o `GestureDetector` para feedback táctil.**
- **Máximo 3 líneas de texto en list cards.**
- **Acciones en el extremo derecho (icon buttons).**
- **Padding consistente de 16px.**

## 9.4 SBInput

```
┌──────────────────────────────────┐
│  Nombre del equipo               │  ← label
│                                  │
│  ┌────────────────────────────┐  │
│  │ Primera División           │  │  ← input field
│  └────────────────────────────┘  │
│                                  │
│  El nombre es obligatorio        │  ← error text (rojo)
└──────────────────────────────────┘
```

**Especificación:**
- Altura del field: 48dp.
- Border radius: 12dp (AppRadius.sm).
- Border: 1.5px, `outline` color cuando está desenfocado, `primary` cuando enfocado.
- Label: encima del input (no floating), `bodySmall`, color `disabled`.
- Texto: `bodyMedium` (16sp).
- Padding interno: 16dp horizontal, 14dp vertical.
- Error: texto debajo del input en color `error`, tamaño `bodySmall`.
- Hint: dentro del input, color `disabled`, estilo `bodyMedium`.

### Estados

| Estado | Borde | Label | Texto |
|--------|-------|-------|-------|
| Default | `outline` | `disabled` | `onSurface` |
| Focused | `primary` (2px) | `primary` | `onSurface` |
| Filled | `outline` | `disabled` | `onSurface` |
| Error | `error` (2px) | `error` | `onSurface` |
| Disabled | `disabled` | `disabled` | `disabled` |
| Success | `success` (2px) | `success` | `onSurface` |

### Reglas de Input

- **Label siempre visible** (no floating label).
- **Mensaje de error debajo del input**, no reemplazando al label.
- **Validación en tiempo real** (onChanged), no solo al submit.
- **Input tipo number** usar `TextInputType.number` con filtro de caracteres.
- **Placeholder** (hintText) para ejemplos. Siempre en formato "Ej: {ejemplo}".

## 9.5 SBConfirmDialog

```
┌──────────────────────────────────┐
│                                  │
│        ⚠️ (48px)                  │
│                                  │
│   Eliminar Equipo                │  ← title
│                                  │
│   ¿Estás seguro de eliminar      │
│   "SBC Primera"? Esta acción     │  ← content
│   no se puede deshacer.          │
│                                  │
│       [Cancelar]  [Eliminar]     │
│                                  │
└──────────────────────────────────┘
```

**Especificación:**
- Ancho: 90% en mobile (max 400dp), 50% en desktop (max 500dp).
- Border radius: 16dp (AppRadius.md).
- Icon: contextual (warning para destructivo, info para informativo).
- Title: `headlineMedium`.
- Content: `bodyMedium`.
- Botones: Outlined (Cancelar) + Filled (Confirmar, color contextual).
- Botón confirmar: color rojo para destructivo, primary para informativo.

### Variantes

| Tipo | Icono | Color botón confirmar | Uso |
|------|-------|----------------------|-----|
| Destructivo | `Icons.warning_amber_rounded` | `error` (rojo) | Eliminar entidad |
| Informativo | `Icons.info_outline` | `primary` (azul) | Confirmar acción no destructiva |
| Salir sin guardar | `Icons.exit_to_app` | `warning` (naranja) | Abandonar formulario |

## 9.6 SBLoading

```
┌──────────────────────────────────┐
│                                  │
│                                  │
│            🔄 (48px)             │  ← CircularProgressIndicator
│                                  │
│       Cargando {entidad}...      │  ← bodyMedium (opcional)
│                                  │
│                                  │
└──────────────────────────────────┘
```

**Especificación:**
- Tamaño del indicador: 48px.
- Color: `primary`.
- Texto opcional: "Cargando {entidad}..." centrado debajo del indicador.
- Usar `SBLoading` para cargas de página completa.
- Usar spinner inline (20px) para operaciones en botones.

## 9.7 SBEmptyState

```
┌──────────────────────────────────┐
│                                  │
│                                  │
│        🏀 (80px)                  │  ← icono contextual
│                                  │
│    No hay clubes registrados     │  ← title (headlineMedium)
│                                  │
│    Agregá un club para           │
│    comenzar                      │  ← subtitle (bodyMedium)
│                                  │
│       [Crear Club]               │  ← botón de acción
│                                  │
│                                  │
└──────────────────────────────────┘
```

**Especificación:**
- Icono: 80px, color `disabled`.
- Title: `headlineMedium`, centrado.
- Subtitle: `bodyMedium`, color `disabled`, centrado.
- Botón: opcional, primary, label contextual.

## 9.8 SBChip

```
┌──────────────┐  ┌──────────┐  ┌──────────┐
│  En Vivo 🟢  │  │ Activo   │  │ U21      │
└──────────────┘  └──────────┘  └──────────┘
```

**Especificación:**
- Altura: 32dp.
- Padding: horizontal 12dp.
- Border radius: 16dp (AppRadius.full).
- Background: con color semántico, opacidad 12%.
- Text: `labelSmall` (12sp), color semántico completo.
- Icono opcional: 16px.

### Colores por estado

| Estado | Background | Text |
|--------|-----------|------|
| En Vivo | success 12% | success |
| Programado | primary 12% | primary |
| Finalizado | disabled 12% | disabled |
| Suspendido | warning 12% | warning |
| Cancelado | error 12% | error |

## 9.9 SBDivider

```
────────────────────────────────────
```

**Especificación:**
- Altura: 1px.
- Color: `outlineVariant`.
- Margin: vertical 8dp (AppSpacing.xs).
- No usar en cards (usar spacing en su lugar).

## 9.10 SBFormSection

```
────────────────────────────────────
Título de Sección
Descripción de la sección
────────────────────────────────────

[Contenido del formulario]

────────────────────────────────────
```

**Especificación:**
- Title: `titleMedium` (18sp, W600).
- Description: `bodySmall` (13sp), color `disabled`.
- Separación inferior: 12dp (AppSpacing.sm) entre título y contenido.
- Separación superior: 24dp (AppSpacing.lg) entre secciones.

---

# 10. Formularios

## 10.1 Estructura General

Todo formulario en Stream Básquet sigue esta estructura:

```
┌──────────────────────────────────┐
│  AppBar (title + back)          │
├──────────────────────────────────┤
│                                  │
│  [SBFormSection 1]               │
│  ┌────────────────────────────┐  │
│  │ SBInput                   │  │
│  │ SBInput                   │  │
│  └────────────────────────────┘  │
│                                  │
│  [SBFormSection 2]               │
│  ┌────────────────────────────┐  │
│  │ SBInput   SBInput          │  │  ← side by side
│  └────────────────────────────┘  │
│                                  │
├──────────────────────────────────┤
│  [Cancelar]    [Guardar]         │  ← fixed bottom bar
└──────────────────────────────────┘
```

**Reglas:**
- **Botón Guardar siempre visible** (fijo en la parte inferior, no al final del scroll).
- **Botón Cancelar** junto a Guardar.
- **Formulario scrolleable** (SingleChildScrollView).
- **Secciones con SBFormSection** para agrupar campos relacionados.
- **Validación en tiempo real**, no solo al submit.

## 10.2 Validación

### Reglas Generales

| Campo | Validación | Mensaje de error |
|-------|-----------|------------------|
| Nombre | Requerido, mínimo 2 caracteres | "El nombre es obligatorio" / "Mínimo 2 caracteres" |
| Email | Requerido, formato email | "El email es obligatorio" / "Email inválido" |
| Número | Opcional, debe ser numérico | "Debe ser un número válido" |
| Fecha | Opcional, formato fecha | "Fecha inválida" |
| Selector | Opcional | — |

### Timing de Validación

| Evento | Acción |
|--------|--------|
| On change (onChanged) | Validar solo si el campo ya fue tocado (touched) |
| On blur (onFocusLost) | Validar siempre |
| On submit (botón Guardar) | Validar todos los campos, marcar como touched |

### Estilo de Validación

- **Campo válido:** borde `outline` normal.
- **Campo inválido:** borde `error` (rojo) + texto de error debajo.
- **Campo validando:** borde primary con opacidad 50%.
- **Campo con sugerencia:** borde primary con opacidad 30%.

## 10.3 Tipos de Campos

### SBInput (texto)

- Para: nombre, descripción, ciudad, país, género, rama.
- Label fijo arriba.
- Hint dentro del campo.

### SBInput (number)

- Para: edad, peso, altura, número de camiseta, orden.
- Teclado numérico.
- Filtrar caracteres no numéricos.

### Selector (futuro - dropdown)

- Para: género, posición, club, categoría, equipo, rol.
- Implementación: BottomSheet con lista seleccionable en mobile, dropdown en desktop.
- Valor seleccionado visible con chip o texto.

### Switch (futuro)

- Para: booleans (activo/inactivo, visible/oculto).
- Label a la izquierda, switch a la derecha.

## 10.4 Formularios Específicos

### Formulario de Club

```
SBFormSection "Información General"
├── SBInput: Nombre del club * (requerido)
└── SBInput: Nombre corto (opcional)

SBFormSection "Ubicación"
├── SBInput: Ciudad (opcional)
└── SBInput: País (opcional)
```

Llamado a la acción: "Guardar Club" | Cancelar

### Formulario de Categoría

```
SBFormSection "Información General"
├── SBInput: Nombre de la categoría * (requerido)
└── SBInput: Género (opcional)

SBFormSection "Rango Etario"
├── SBInput: Edad mínima (numérico, opcional)
└── SBInput: Edad máxima (numérico, opcional)

SBFormSection "Orden"
└── SBInput: Orden de visualización (numérico, opcional)
```

Llamado a la acción: "Guardar Categoría" | Cancelar

### Formulario de Equipo

```
Categoría: Primera División   ← indicator (read only, from context)

SBFormSection "Información General"
├── SBInput: Nombre del equipo * (requerido)
└── SBInput: Nombre corto (opcional)

SBFormSection "Clasificación"
└── SBInput: Rama (opcional)
```

Llamado a la acción: "Guardar Equipo" | Cancelar

### Formulario de Jugador (futuro)

```
SBFormSection "Datos Personales"
├── SBInput: Nombre completo * (requerido)
├── SBInput: Fecha de nacimiento (fecha, opcional)
├── SBInput: Altura (numérico, cm, opcional)
└── SBInput: Peso (numérico, kg, opcional)

SBFormSection "Información Deportiva"
├── Selector: Posición (opcional)
├── SBInput: Número de camiseta (numérico, opcional)
├── Selector: Equipo * (requerido)
└── Selector: Categoría (opcional, filtra equipos disponibles)
```

Llamado a la acción: "Guardar Jugador" | Cancelar

---

# 11. User Journeys

## 11.1 Journey 1: Antes del Partido

### Actor: Coach / Directivo Técnico

### Escenario: Preparar un partido del fin de semana

### Pasos:

```
Paso 1: Verificar el plantel
─────────────────────────────
Pantalla: Detalle del Equipo
Acción: Revisar la lista de jugadores disponibles
  ├── ¿Faltan jugadores? → Agregar nuevo jugador (formulario)
  ├── ¿Jugador lesionado? → Editar estado del jugador (futuro)
  └── ¿Todo ok? → Continuar

Paso 2: Convocar jugadores
─────────────────────────────
Pantalla: Convocatoria (futuro)
Acción: Seleccionar jugadores para el partido
  ├── Sistema notifica a jugadores seleccionados
  └── Jugadores confirman asistencia

Paso 3: Configurar la planilla
─────────────────────────────
Pantalla: Nuevo Partido (futuro)
Acción: Seleccionar equipo local, visitante, fecha, hora, cancha
  ├── Confirmar alineación inicial
  └── Guardar planilla

Paso 4: Verificar transmisión
─────────────────────────────
Pantalla: Configuración de Streaming (futuro)
Acción: Verificar que la cámara y el micrófono funcionan
  └── Iniciar transmisión al comenzar el partido
```

### Touchpoints con la app:
| Touchpoint | Frecuencia | Duración | Dispositivo |
|-----------|-----------|----------|-------------|
| Ver plantel | Diario | 2 min | Móvil |
| Convocar | Pre-partido | 5 min | Móvil |
| Configurar planilla | Pre-partido | 10 min | Tablet |
| Verificar streaming | Pre-partido | 3 min | Tablet |

### Frustraciones potenciales:
- No saber qué jugadores están disponibles sin llamar uno por uno.
- Perder tiempo configurando la planilla desde cero cada vez.
- Problemas de conectividad en la cancha.

### Oportunidades de diseño:
- Convocatoria con un tap (seleccionar equipo completo y ajustar).
- Planilla con valores por defecto del último partido.
- Modo offline que permite cargar la planilla sin conexión.

## 11.2 Journey 2: Durante el Partido

### Actor: Planillero / Mesa de Control

### Escenario: Registrar el partido en vivo

### Pasos:

```
Paso 1: Abrir la planilla del partido
─────────────────────────────
Pantalla: Detalle del Partido > Planilla (futuro)
Acción: Verificar que los equipos y la alineación son correctos
  └── Confirmar inicio del partido

Paso 2: Registrar eventos
─────────────────────────────
Pantalla: Mesa de Control (futuro)
Acción: Por cada evento del partido, registrarlo:
  ├── Punto (1, 2, 3) → seleccionar jugador + valor
  ├── Falta → seleccionar jugador + tipo de falta
  ├── Cambio → seleccionar jugador sale + jugador entra
  ├── Tiempo muerto → seleccionar equipo
  └── Fin de período → automático o manual

Paso 3: Monitorear estadísticas
─────────────────────────────
Pantalla: Mesa de Control (panel de estadísticas)
Acción: Visualizar estadísticas en tiempo real
  ├── Marcador
  ├── Faltas por jugador
  ├── Puntos por jugador
  └── Período actual y tiempo restante

Paso 4: Cerrar el partido
─────────────────────────────
Pantalla: Mesa de Control > Confirmar Cierre
Acción: Verificar que todos los eventos están registrados
  ├── Confirmar resultado final
  └── Sistema calcula estadísticas finales automáticamente
```

### Touchpoints con la app:
| Touchpoint | Frecuencia | Duración | Dispositivo |
|-----------|-----------|----------|-------------|
| Abrir planilla | 1 vez | 1 min | Tablet |
| Registrar evento | Cada 30s | 3s | Tablet |
| Monitorear stats | Continuo | — | Tablet |
| Cerrar partido | 1 vez | 2 min | Tablet |

### Frustraciones potenciales:
- Perder el ritmo del partido por interfaces lentas o complejas.
- Registrar eventos con muchos taps (interrumpe la fluidez).
- No poder corregir eventos registrados por error.

### Oportunidades de diseño:
- Botones grandes para acciones frecuentes (punto de 2, punto de 3, falta).
- Atajos por gestos (swipe para cambio rápido, tap prolongado para punto de 3).
- Historial de eventos editable (corrección con trazabilidad).
- Modo compacto que muestra solo lo esencial durante el juego.

## 11.3 Journey 3: Después del Partido

### Actor: Fanático / Seguidor

### Escenario: Consultar resultados y estadísticas del partido del sábado

### Pasos:

```
Paso 1: Enterarse del resultado
─────────────────────────────
Trigger: Notificación push "Final: SBC 78 - 65 CABA"
Pantalla: Inicio (Dashboard)
Acción: Ver resumen del partido en la tarjeta de resultados recientes
  └── Tap en la tarjeta para ver detalle

Paso 2: Ver estadísticas del partido
─────────────────────────────
Pantalla: Detalle del Partido > Estadísticas (futuro)
Acción: Consultar estadísticas del partido
  ├── Marcador final
  ├── Estadísticas por equipo (%, rebotes, asistencias, etc.)
  └── Mejor jugador del partido (MVP)

Paso 3: Consultar estadísticas de un jugador
─────────────────────────────
Pantalla: Detalle del Partido → Tap en jugador
Acción: Ver estadísticas individuales del jugador en ese partido
  └── Tap en "Ver historial" para ver estadísticas de carrera

Paso 4: Compartir
─────────────────────────────
Pantalla: Detalle del Partido
Acción: Compartir resultado en redes sociales
  ├── Tarjeta con marcador y estadísticas básicas
  └── Link al detalle del partido en la app
```

### Touchpoints con la app:
| Touchpoint | Frecuencia | Duración | Dispositivo |
|-----------|-----------|----------|-------------|
| Notificación | Instante | 5s | Móvil |
| Ver resultado | 1 vez | 30s | Móvil |
| Ver estadísticas | 1-3 veces | 2 min | Móvil |
| Consultar jugador | 1 vez | 1 min | Móvil |
| Compartir | 1 vez | 30s | Móvil |

### Frustraciones potenciales:
- No encontrar el partido en la app.
- Estadísticas incompletas o incorrectas.
- No poder compartir fácilmente.

### Oportunidades de diseño:
- Dashboard con resultados recientes visibles sin navegación.
- Cards de resumen de partido compartibles.
- Deep linking a partidos específicos.
- Historial de enfrentamientos entre dos equipos.

---

# 12. Buenas y Malas Prácticas

## 12.1 Buenas Prácticas

### BP1. Feedback en cada acción

| ✅ Bueno | ❌ Malo |
|----------|---------|
| Botón cambia a spinner al guardar | Botón no responde, usuario tapa repetidamente |
| SnackBar "Equipo guardado" después de crear | Pantalla cambia sin confirmación |
| Diálogo de confirmación antes de eliminar | Eliminación sin pregunta, irreversible |

### BP2. Mensajes de error claros

| ✅ Bueno | ❌ Malo |
|----------|---------|
| "El nombre debe tener al menos 2 caracteres" | "Error de validación" |
| "No se pudo conectar con el servidor. Verificá tu conexión." | "Error 500: Internal Server Error" |
| "El email ingresado ya está registrado" | "Error: duplicate key value violates unique constraint" |

### BP3. Consistencia visual

| ✅ Bueno | ❌ Malo |
|----------|---------|
| Todos los formularios tienen la misma estructura | Cada formulario tiene layout diferente |
| Todos los botones de eliminar son rojos | Botón eliminar a veces rojo, a veces gris |
| Todas las listas usan SBCard | Algunas listas usan cards, otras ListTile, otras custom |

### BP4. Progresión natural

| ✅ Bueno | ❌ Malo |
|----------|---------|
| Navegación: Club → Categorías → Equipos | Menú plano con todas las opciones mezcladas |
| Breadcrumb en todas las pantallas de detalle | Usuario perdido sin saber dónde está |
| Botón "Atrás" siempre presente y predecible | Botón "Atrás" inconsistente o ausente |

### BP5. Acción mínima

| ✅ Bueno | ❌ Malo |
|----------|---------|
| Editar y eliminar desde la card de lista | Solo se puede editar desde el detalle |
| Valores por defecto inteligentes | Todos los campos vacíos siempre |
| Búsqueda en tiempo real | Botón "Buscar" separado que recarga la página |

### BP6. Offline consciente

| ✅ Bueno | ❌ Malo |
|----------|---------|
| Banner "Sin conexión" visible cuando offline | Pantalla en blanco sin explicación |
| Datos cacheados visibles sin conexión | "No se pudo cargar" cuando hay datos locales |
| Operaciones en cola que sincronizan después | Operaciones que fallan silenciosamente |

## 12.2 Malas Prácticas

### MP1. Sobrecarga de información

| ❌ Malo | Problema |
|---------|----------|
| Una pantalla muestra toda la info del club, categorías, equipos, jugadores y partidos | El usuario no sabe qué mirar primero |
| Dashboard con 20 cards diferentes | Ruido visual, información importante diluida |
| Tabla con 15 columnas en móvil | Imposible de leer, scroll horizontal infinito |

### MP2. Modo offline ignorado

| ❌ Malo | Problema |
|---------|----------|
| Pantalla en blanco cuando no hay conexión | Usuario no puede hacer nada |
| "Error de red" sin datos cacheados | Datos locales existen pero no se muestran |
| Operaciones que fallan sin cola de reintentos | Datos perdidos al desconectarse |

### MP3. Animaciones obstructivas

| ❌ Malo | Problema |
|---------|----------|
| Animación de 2 segundos para abrir una pantalla | Usuario espera innecesariamente |
| Partículas y confetti al guardar un formulario | Distrae, no aporta valor funcional |
| Transiciones lentas ( > 500ms ) | Sensación de lentitud, impaciencia |

### MP4. Sin consideración de contexto de uso

| ❌ Malo | Problema |
|---------|----------|
| Botones de 32px de altura | Imposible de tocar en movimiento |
| Texto gris claro sobre fondo blanco | Ilegible en luz solar directa |
| Gestos complejos (swipe, long-press) | Descubribilidad baja, usuarios no saben que existen |

### MP5. Falta de confirmación en acciones destructivas

| ❌ Malo | Problema |
|---------|----------|
| Tap en icono de basura → eliminación inmediata | Eliminación accidental sin recuperación |
| Tap en "Salir" en formulario → pérdida de datos | Horas de trabajo perdidas |

### MP6. Validación solo al submit

| ❌ Malo | Problema |
|---------|----------|
| Formulario permite submit con campos inválidos | Usuario llena todo para descubrir un error al final |
| Mensaje de error en todos los campos simultáneamente | Abrumador, no sabe por dónde empezar |

## 12.3 Ejemplos

### Ejemplo 1: Pantalla de Detalle de Club (Correcta)

```
┌──────────────────────────────────┐
│ ← Clubes    Stream Básquet  ✏️  │  ← AppBar con back + edit
├──────────────────────────────────┤
│                                  │
│  ┌────────────────────────────┐  │
│  │        🏀 (72px)           │  │  ← Logo del club
│  │   Stream Básquet Club      │  │  ← Nombre (headlineMedium)
│  │   SBC                      │  │  ← Short name (bodyLarge, disabled)
│  └────────────────────────────┘  │
│                                  │
│  ┌────────────────────────────┐  │
│  │ Información                │  │  ← Section title
│  │                            │  │
│  │ ID        12345            │  │  ← Info rows
│  │ Ciudad    Buenos Aires     │  │
│  │ País      Argentina        │  │
│  └────────────────────────────┘  │
│                                  │
│  Categorías (3)        [＋]      │  ← Section title + add button
│                                  │
│  ┌────────────────────────────┐  │
│  │ Primera División      ✏️ 🗑️│  │  ← Category card
│  │ Masc · 18+ · 1 equipo     │  │
│  └────────────────────────────┘  │
│                                  │
│  ┌────────────────────────────┐  │
│  │ Sub 21                 ✏️ 🗑️│  │
│  │ Masc · 16-21 · 1 equipo   │  │
│  └────────────────────────────┘  │
│                                  │
│  ┌────────────────────────────┐  │
│  │ Sub 19                 ✏️ 🗑️│  │
│  │ Masc · 16-19 · 0 equipos  │  │
│  └────────────────────────────┘  │
│                                  │
│  [🗑️ Eliminar Club]             │  ← Destructive action
│                                  │
└──────────────────────────────────┘
```

**Por qué es correcto:**
- Una sección, una cosa (club info, categorías, acciones).
- Cards con información suficiente sin ser abrumadora.
- Acciones disponibles desde la lista (editar, eliminar).
- Jerarquía clara: Club > Categorías.
- Acción destructiva al final, con confirmación.

### Ejemplo 2: Formulario de Categoría (Correcto)

```
┌──────────────────────────────────┐
│ ← Atrás    Nueva Categoría      │
├──────────────────────────────────┤
│                                  │
│ Información General              │
│ ───────────────────────────────  │
│                                  │
│ Nombre de la categoría           │
│ ┌────────────────────────────┐  │
│ │ Primera División           │  │
│ └────────────────────────────┘  │
│                                  │
│ Género                           │
│ ┌────────────────────────────┐  │
│ │ Masculino                  │  │
│ └────────────────────────────┘  │
│                                  │
│ Rango Etario                     │
│ ───────────────────────────────  │
│                                  │
│ Edad mínima    Edad máxima       │
│ ┌──────────┐  ┌──────────┐     │
│ │ 18       │  │ 35       │     │
│ └──────────┘  └──────────┘     │
│                                  │
│ Orden                             │
│ ───────────────────────────────  │
│                                  │
│ Orden de visualización           │
│ ┌────────────────────────────┐  │
│ │ 1                          │  │
│ └────────────────────────────┘  │
│                                  │
├──────────────────────────────────┤
│  [Cancelar]    [Guardar]         │
└──────────────────────────────────┘
```

**Por qué es correcto:**
- Secciones claras con título y descripción.
- Campos agrupados lógicamente.
- Edad mín/máx en paralelo (ahorra espacio vertical).
- Botones fijos en la parte inferior.
- Validación en tiempo real en cada campo.

### Ejemplo 3: Empty State de Equipos (Correcto)

```
┌──────────────────────────────────┐
│ ← Clubes    Sub 21          ✏️  │
├──────────────────────────────────┤
│                                  │
│  ┌────────────────────────────┐  │
│  │ Información                │  │
│  │ Género    Masculino        │  │
│  │ Edad      16-21 años       │  │
│  └────────────────────────────┘  │
│                                  │
│  Equipos (0)          [＋]       │
│                                  │
│         ⚽ (80px)                 │
│                                  │
│   No hay equipos registrados     │
│                                  │
│   Agregá un equipo a esta        │
│   categoría para comenzar        │
│                                  │
│       [Agregar Equipo]           │
│                                  │
│  [🗑️ Eliminar Categoría]         │
└──────────────────────────────────┘
```

**Por qué es correcto:**
- Muestra la información de la categoría aunque no tenga equipos (el usuario ve que existe).
- Empty state específico para la sección de equipos (no para toda la pantalla).
- Botón de acción para resolver el empty state.
- Mensaje claro y contextual.

### Ejemplo 4: Error de Carga (Correcto)

```
┌──────────────────────────────────┐
│ ← Atrás    Clubes               │
├──────────────────────────────────┤
│                                  │
│         ❌ (64px)                 │
│                                  │
│   Error al cargar clubes         │
│                                  │
│   No pudimos cargar la lista     │
│   de clubes. Verificá tu         │
│   conexión e intentá de nuevo.   │
│                                  │
│       [Reintentar]               │
│                                  │
└──────────────────────────────────┘
```

**Por qué es correcto:**
- Icono claro de error.
- Mensaje descriptivo sin jerga técnica.
- Acción clara para resolver (Reintentar).
- No muestra stack trace ni error code.

---

# 13. Checklist de Diseño

Usar este checklist antes de considerar una pantalla como "completa":

## 13.1 Checklist General

### Contenido
- [ ] La pantalla tiene un título claro en la AppBar.
- [ ] Todos los textos están en español (o el locale activo).
- [ ] No hay texto placeholder o "Lorem ipsum".
- [ ] Los mensajes de error son claros y accionables.
- [ ] Los empty states tienen mensaje contextual y acción.

### Navegación
- [ ] Hay un botón "Atrás" en subpáginas.
- [ ] El breadcrumb (si aplica) está presente y es correcto.
- [ ] La navegación sigue la jerarquía natural (Club → Categoría → Equipo).
- [ ] Las transiciones son consistentes (slide para push/pop).

### Interacción
- [ ] Toda acción tiene feedback visual en < 100ms.
- [ ] Las operaciones asíncronas muestran estado (loading, success, error).
- [ ] Las acciones destructivas tienen confirmación.
- [ ] Los botones tienen estado disabled mientras se procesa una acción.
- [ ] Los formularios validan en tiempo real.

### Responsive
- [ ] La pantalla se ve correctamente en mobile (360px width).
- [ ] La pantalla se ve correctamente en tablet (768px width).
- [ ] La pantalla se ve correctamente en desktop (1200px width).
- [ ] No hay scroll horizontal no deseado.

### Accesibilidad
- [ ] Todos los elementos interactivos tienen label semántico.
- [ ] El contraste de color cumple WCAG AA.
- [ ] Los targets táctiles miden al menos 44x44dp.
- [ ] La pantalla funciona sin color (prueba en escala de grises).
- [ ] La pantalla funciona con font scaling al 200%.

### Animaciones
- [ ] Las animaciones tienen propósito funcional (no son decorativas).
- [ ] Las duraciones están dentro de los tokens definidos.
- [ ] La pantalla funciona correctamente con `disableAnimations: true`.

### Estados
- [ ] La pantalla tiene estado Loading.
- [ ] La pantalla tiene estado Error (con Reintentar).
- [ ] La pantalla tiene estado Empty (cuando aplica).
- [ ] La pantalla tiene estado Data (contenido normal).
- [ ] La pantalla tiene estado Offline (cuando aplica).

## 13.2 Checklist de Formularios

- [ ] Todos los campos requeridos tienen indicación (asterisco * o label "requerido").
- [ ] Los campos opcionales están claramente identificados.
- [ ] La validación ocurre en tiempo real (onChanged + onFocusLost).
- [ ] Los mensajes de error están debajo del campo correspondiente.
- [ ] El botón "Guardar" está siempre visible (no requiere scroll).
- [ ] El botón "Cancelar" está junto a "Guardar".
- [ ] El botón "Guardar" tiene estado de carga (spinner).
- [ ] El formulario preserva el estado si el usuario navega atrás y vuelve.
- [ ] Los campos numéricos tienen teclado numérico.

## 13.3 Checklist de Listas

- [ ] La lista tiene búsqueda (si la cantidad de items lo justifica).
- [ ] Cada item es tappable y navega al detalle.
- [ ] Las acciones (editar, eliminar) están disponibles desde la lista.
- [ ] El empty state es contextual y tiene acción.
- [ ] La lista tiene pull-to-refresh.
- [ ] Los items tienen suficiente información sin ser abrumadores (máximo 3 líneas).
- [ ] Los items están ordenados de forma lógica (por defecto: alfabético o por displayOrder).

## 13.4 Checklist de Detalle

- [ ] La pantalla tiene breadcrumb o indicación de ubicación.
- [ ] La información está organizada en secciones con títulos.
- [ ] La acción de editar está disponible en la AppBar.
- [ ] La acción de eliminar está al final del scroll (con confirmación).
- [ ] Las entidades relacionadas están listadas (ej: equipos dentro de categoría).
- [ ] El detalle carga su propia data (no depende del listado previo).

---

## Apéndice A: Referencia Rápida de Tokens

### Color

| Token | Value | Uso |
|-------|-------|-----|
| `primary` | `#0066FF` | Acciones, enlaces |
| `secondary` | `#FF7A00` | Acentos, badges |
| `success` | `#2ECC71` | Positivo, activo, en vivo |
| `warning` | `#F39C12` | Advertencias, pendiente |
| `error` | `#E74C3C` | Errores, destructivo |
| `surface` | `#FFFFFF` / `#1E1E1E` | Fondo de cards |
| `disabled` | `#9E9E9E` | Texto/elementos deshabilitados |
| `outline` | `#E0E0E0` | Bordes de inputs |

### Typography

| Style | Size | Weight | Uso |
|-------|------|--------|-----|
| `headlineLarge` | 32sp | Bold | Título de página |
| `headlineMedium` | 24sp | W600 | Título secundario |
| `titleMedium` | 18sp | W600 | Título de sección |
| `bodyMedium` | 15sp | Normal | Texto general |
| `bodySmall` | 13sp | Normal | Metadatos |
| `labelLarge` | 14sp | W500 | Botones |
| `labelSmall` | 12sp | Normal | Chips, badges |

### Spacing

| Token | Value | Uso |
|-------|-------|-----|
| `xxs` | 4px | Entre icono y texto |
| `xs` | 8px | Entre elementos relacionados |
| `sm` | 12px | Entre label e input |
| `md` | 16px | Padding de cards |
| `lg` | 24px | Entre secciones |
| `xl` | 32px | Padding de pantalla |
| `xxl` | 48px | Bloques mayores |
| `xxxl` | 64px | Bloques principales |

### Radius

| Token | Value | Uso |
|-------|-------|-----|
| `xxs` | 4px | — |
| `xs` | 8px | Botones outline |
| `sm` | 12px | Cards, inputs, botones filled |
| `md` | 16px | Diálogos, modales |
| `lg` | 24px | — |
| `full` | 999px | Chips, avatares |

### Duration

| Token | Value | Uso |
|-------|-------|-----|
| `fastest` | 100ms | Micro-interacciones |
| `fast` | 200ms | Feedback de acciones |
| `medium` | 350ms | Transiciones |
| `slow` | 500ms | Transiciones de página |
| `slower` | 700ms | Loadings |
| `splash` | 2000ms | Splash screen |

---

*Este documento es un documento vivo. Se actualiza a medida que se incorporan nuevos patrones y lecciones aprendidas. Cada sprint puede agregar nuevos patrones o refinar los existentes.*

*Stream Básquet — 2026*
