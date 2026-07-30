# SB-019 Live Match UX Spec

## Mobile

Marcador, reloj y período aparecen primero; el feed continúa en una lista
vertical. La composición soporta 320 px sin controles operativos ni overflow.

## Desktop

El marcador ocupa el área principal y el feed queda visible en una columna
lateral. El badge comunica conexión, pausa, finalización o error.

## Estados

Se usan `SbLoadingIndicator`, `SbErrorState`, `SbEmptyState`, `SbCard`,
`SbStatusBadge`, `SbSectionHeader` y `SbResponsiveContainer`. La acción de
actualizar es segura y la vista completa es de solo lectura.
