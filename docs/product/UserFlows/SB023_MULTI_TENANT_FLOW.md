# SB-023 — Flujo multi-tenant

1. El usuario se autentica.
2. Se cargan sus membresías activas.
3. Sin organizaciones se muestra el estado vacío y la opción de crear.
4. Con una organización válida se activa automáticamente.
5. Con varias se conserva la lista accesible y se permite selección explícita.
6. Se cargan organización, membresía, roles y settings como una unidad.
7. Las rutas institucionales exigen contexto activo; archivado y denegado tienen destinos propios.
8. Un cambio de tenant reemplaza atómicamente el contexto y recalcula roles.
9. Logout limpia el contexto en memoria.

Nunca se reutiliza el tenant anterior si la selección solicitada no pertenece al usuario.
