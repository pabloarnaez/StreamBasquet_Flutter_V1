# SB-017 — UX Spec

## Composición

- Encabezado con partido, equipo, roster y estado textual.
- Búsqueda y acciones “Seleccionar todos” y “Limpiar”.
- Lista con nombre, dorsal, selección y acción de capitán.
- Resumen con contador, convocados/no convocados y capitán.
- Acciones de guardar, confirmar y bloquear según estado.

## Responsive

- Mobile: lista de selección y acciones inferiores persistentes.
- Tablet: listado y resumen adaptativos.
- Desktop: jugadores a la izquierda y resumen lateral.

## Estados y accesibilidad

Se muestran loading, error, roster vacío, sin elegibles, partido inválido,
roster inexistente, draft, confirmed y locked. Los controles tienen labels
semánticos, foco visible, soporte de teclado y targets táctiles Material. El
estado nunca se comunica sólo mediante color.

## Candidato local

El resumen operativo de convocatoria podría migrar al Design System después de
validar su reutilización; durante SB-017 permanece en
`lib/features/convocations`.
