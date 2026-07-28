# SB-012: Players

## Objetivo

Gestión de perfiles de jugadores con estadísticas, historial, y datos personales.

## Estado

📝 **Pendiente de implementación**

## Rutas

| Ruta | Página |
|------|--------|
| `/jugadores` | Listado de jugadores |
| `/jugadores/nuevo` | Crear jugador |
| `/jugadores/:id` | Perfil del jugador |
| `/jugadores/:id/editar` | Editar jugador |

## Componentes planeados

- **Listado** — Jugadores con foto, nombre, equipo, posición
- **Búsqueda** — Por nombre, equipo, posición
- **Perfil** — Foto, datos personales, estadísticas de carrera, historial de equipos
- **Estadísticas** — Tabla con promedios por temporada
- **Gráficos** — Evolución de estadísticas (opcional)

## Datos del jugador

| Campo | Tipo |
|-------|------|
| Nombre | String |
| Apellido | String |
| Fecha de nacimiento | DateTime |
| Altura | double (cm) |
| Peso | double (kg) |
| Posición | Enum (base, escolta, alero, ala-pivot, pivot) |
| Número | int |
| Foto | String (URL) |
| Equipo actual | String (ID) |
| Estadísticas | List<PlayerStatistic> |

## Criterios de aceptación

- [ ] CRUD completo de jugadores
- [ ] Perfil con foto y datos personales
- [ ] Estadísticas de carrera
- [ ] Historial de equipos
- [ ] Búsqueda y filtros
