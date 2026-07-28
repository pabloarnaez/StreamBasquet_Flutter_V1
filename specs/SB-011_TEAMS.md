# SB-011: Teams

## Objetivo

Gestión de equipos dentro de clubs: listado, creación, edición, y asignación de jugadores.

## Estado

📝 **Pendiente de implementación**

## Rutas

| Ruta | Página |
|------|--------|
| `/equipos` | Listado de equipos |
| `/equipos/nuevo` | Crear equipo |
| `/equipos/:id` | Detalle del equipo |
| `/equipos/:id/editar` | Editar equipo |

## Componentes planeados

- **Listado** — Equipos filtrables por club
- **Detalle** — Jugadores del equipo, coach, estadísticas
- **Formulario** — Nombre, logo, club asociado, categoría
- **Roster** — Lista de jugadores con números y posiciones
- **Estadísticas del equipo** — Resumen de rendimiento

## Entidad

Ver `Team` en SB-005.

## Criterios de aceptación

- [ ] CRUD completo de equipos
- [ ] Asignación de jugadores al equipo
- [ ] Vista de roster con números y posiciones
- [ ] Estadísticas básicas del equipo
- [ ] Asociación correcta con club
