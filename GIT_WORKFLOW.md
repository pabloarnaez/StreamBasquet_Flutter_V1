# GIT_WORKFLOW.md

## Rama principal

`main` debe permanecer estable.

## Ramas

Usar:

```text
feature/sb-XXX-descripcion
fix/sb-XXX-descripcion
chore/sb-XXX-descripcion
```

## Commits

Usar Conventional Commits:

- `feat:`
- `fix:`
- `refactor:`
- `test:`
- `docs:`
- `chore:`

Ejemplo:

```text
feat: complete SB-014 seasons and rosters
```

## Reglas

- No hacer commit directo en `main`.
- No hacer push sin autorización.
- No hacer merge automático.
- No reescribir historial compartido.
- No incluir archivos generados innecesarios.
- Verificar `git status` antes y después.

## Cierre de sprint

Antes del commit:

```bash
git status
flutter analyze
flutter test
```
