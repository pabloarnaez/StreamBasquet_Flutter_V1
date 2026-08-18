# SB-024 — Flujo del Dashboard Institucional

## 1. Acceso al dashboard

```
Login → selección de organización activa → /dashboard → InstitutionalDashboardPage
```

- Sin organización activa → estado vacío "No hay una organización activa" con indicación de selección.
- Al seleccionar un tenant se resuelve el snapshot completo.

## 2. Carga del snapshot

1. `DashboardController.build()` lee `DashboardContext` (tenant, módulos, permisos, roles).
2. `DashboardRepositoryImpl` resuelve cada sección de forma aislada (errores parciales no bloquean).
3. `DashboardAggregationService` produce el snapshot: hoy, próximos, convocatorias, Mesa, sync, alertas, métricas, quick actions y actividad.
4. Estados de sección: idle → loading → ready / disabled / error (+ empty).

## 3. Cambio de tenant (A→B→A)

- Cambiar tenant invalida `dashboardControllerProvider` automáticamente.
- A→B→A: la resolución de A es descartada por Riverpod (nunca se publica stale).

## 4. Refresh / retry

- Pull-to-refresh o botón Reintentar → `refresh()` (previene doble refresh concurrente).
- Sección con error → `retrySection(section)` reconstruye el snapshot.

## 5. Navegación desde quick actions

- Cada `DashboardQuickAction` expone `route`; el tap navega con GoRouter.
- Solo se muestran acciones con permiso, módulo habilitado y rol autorizado.

## 6. Logout

- Sin tenant activo, el controlador devuelve un snapshot sin tenant y la UI muestra el estado vacío.
