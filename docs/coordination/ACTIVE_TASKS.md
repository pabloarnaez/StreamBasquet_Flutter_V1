# Coordinación activa de agentes

Registro obligatorio antes y después de cada tarea.

## Reglas

1. Ejecutar `git fetch --prune` antes de consultarlo.
2. Agregar una fila antes de modificar código.
3. Declarar módulos propios y archivos compartidos de riesgo.
4. Una misma área no puede tener dos propietarios activos sin acuerdo.
5. La integración en `develop/mvp-v0.2` se realiza de a una.
6. Al cerrar, registrar commit, validación y estado.
7. Publicar este registro junto con `develop/mvp-v0.2`.

## Estados

- `reserved`: registrada, todavía sin cambios.
- `active`: implementación en curso.
- `validating`: quality gate en curso.
- `integrating`: integración exclusiva sobre el checkout canónico.
- `completed`: integrada, validada y publicada.
- `blocked`: requiere decisión o coordinación.

## Tareas

| Tarea | Responsable | Rama | Worktree | Base | Propiedad/alcance | Archivos de riesgo | Estado | Commit final | Validación |
|---|---|---|---|---|---|---|---|---|---|---|
| SB-018 Mesa de Control | Codex | `feature/sb-018-control-table` | `C:\Users\pablo\.codex\worktrees\26c2\StreamBasquet_Flutter_V1` | `cdb3aa3` | `lib/features/control_table/**`, tests y documentación SB-018 | `app_router.dart`, `match_detail_page.dart`, documentación maestra | completed | `ea49ae5` | 90/90; analyze 0 errores, 0 warnings |
| SB-019 Live Match Events | Codex (integration) | `feature/sb-019-live-match-events` | — | `ea49ae5` | `lib/features/live_match_events/**`, tests SB-019 | `app_router.dart`, `match_detail_page.dart`, documentación maestra | integrating | — | — |
| SB-020 Remote Sync | Codex (integration) | `feature/sb-020-remote-sync` | `C:\Users\pablo\.codex\worktrees\26c2\StreamBasquet_Flutter_V1` | SB-019 | `lib/features/remote_sync/**`, tests SB-020 | `app_router.dart`, `live_match_page.dart`, documentación maestra | integrating | — | — |

## Integración vigente

- Checkout: `E:\StreamBasquet_Flutter_V1`
- Rama: `develop/mvp-v0.2`
- Último sprint integrado antes de este protocolo: `ea49ae5`
- Integrador activo: opencode (SB-019 + SB-020)
- Fecha: 2026-07-30

## Plantilla

```text
| ID y nombre | agente | rama | ruta worktree | commit base | módulos/archivos propios | archivos compartidos | reserved | pendiente | pendiente |
```
