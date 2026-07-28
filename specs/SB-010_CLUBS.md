# SB-010: Clubs

## Objetivo

Gestión de clubs: listado, creación, edición, y visualización de detalles.

## Estado

📝 **Pendiente de implementación**

## Rutas

| Ruta | Página |
|------|--------|
| `/clubes` | Listado de clubs |
| `/clubes/nuevo` | Crear club |
| `/clubes/:id` | Detalle del club |
| `/clubes/:id/editar` | Editar club |

## Componentes planeados

- **Listado** — Grid o lista con logo, nombre, ciudad
- **Búsqueda** — Filtro por nombre
- **Detalle** — Información del club, equipos asociados, miembros
- **Formulario** — Crear/editar con nombre, logo, descripción, ciudad
- **Miembros** — Lista de miembros con roles

## Entidad

Ver `Club` en SB-005.

## Criterios de aceptación

- [ ] CRUD completo de clubs
- [ ] Búsqueda y filtros
- [ ] Subida de logo
- [ ] Gestión de miembros
- [ ] Persistencia local + remota
