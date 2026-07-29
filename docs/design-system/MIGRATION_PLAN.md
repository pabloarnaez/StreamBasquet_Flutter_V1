# Migration plan

La adopción es incremental para no detener el producto.

## Fase 1 — Compatibilidad

`AppTheme` delega en `SbTheme`, por lo que las pantallas existentes reciben los
nuevos temas sin cambiar su API. No se migran pantallas completas en DS-001.

## Fase 2 — Componentes transversales seguros

En cada sprint consumidor se puede reemplazar, con tests de paridad, un botón
compartido, un empty state, un badge o un diálogo simple. Priorizar duplicación
real y evitar adaptadores con lógica de negocio.

## Fase 3 — Deprecación

Cuando todos los consumidores de un widget legacy hayan migrado, marcarlo
deprecated durante al menos un ciclo y luego retirarlo en un sprint dedicado.

## Checklist por migración

- inventario de consumidores;
- equivalencia visual y funcional;
- light/dark y responsive;
- teclado y Semantics;
- tests verdes;
- rollback limitado al cambio del consumidor.

DS-001 no migra widgets existentes: evita modificar páginas completas y deja
una base estable para adopciones posteriores.
