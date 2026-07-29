# Components

## Acciones

- `SbPrimaryButton`: CTA principal, tamaños y estado loading.
- `SbSecondaryButton`: acción secundaria delineada.
- `SbTextButton`: acción de baja prominencia.
- `SbIconButton`: exige tooltip; admite etiqueta semántica.

Un callback `null` representa disabled. Loading bloquea la interacción.

## Contenido y formularios

- `SbCard`: contenido agrupado, opcionalmente interactivo.
- `SbStatusBadge`: tonos neutral, info, success, warning y error.
- `SbTextField`, `SbDropdownField`, `SbSearchField`: formularios con estados
  enabled, disabled y error provistos por Material.

## Feedback y decisiones

- `SbEmptyState`, `SbErrorState`, `SbLoadingIndicator`.
- `SbConfirmationDialog`: confirmación simple y variante destructiva.

## Filtros y layout

- `SbFilterBar`: composición responsive de controles de filtro.
- `SbSectionHeader`: título, subtítulo y acción opcional.
- `SbResponsiveContainer`: ancho máximo y padding por breakpoint.

Todos heredan tema y foco visible de Material 3. Las reglas de negocio, textos
de dominio y navegación pertenecen al consumidor.
