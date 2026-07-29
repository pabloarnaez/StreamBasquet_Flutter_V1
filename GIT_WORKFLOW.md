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

## Protocolo obligatorio multiagente

Esta sección prevalece sobre reglas anteriores incompatibles de publicación.
El Product Owner autoriza commit y push al finalizar cada tarea validada.

### Punto canónico de integración

```text
Checkout: E:\StreamBasquet_Flutter_V1
Rama: develop/mvp-v0.2
Remoto: origin/develop/mvp-v0.2
```

El checkout canónico no se usa para implementar tareas paralelas. Se actualiza
después de cada tarea y debe quedar limpio, validado y publicado.

### Inicio obligatorio

```bash
git fetch --prune
git status
git branch --show-current
git log --oneline -5
git worktree list
```

Luego se debe consultar y actualizar
`docs/coordination/ACTIVE_TASKS.md`. No se comienza una tarea si otro agente
tiene propiedad activa sobre el mismo módulo o archivo y no existe un acuerdo.

### Quality gate previo al commit

```bash
dart format .
dart format --set-exit-if-changed .
flutter pub get
flutter analyze
flutter test --reporter expanded
git diff --check
git diff --name-only --diff-filter=U
git status
```

### Publicación e integración

1. Crear el commit final en la rama de tarea.
2. Publicar con `git push -u origin <rama>`.
3. Reservar estado `integrating` en el registro.
4. Verificar que `E:\StreamBasquet_Flutter_V1` esté limpio.
5. Actualizar `develop/mvp-v0.2` desde GitHub.
6. Integrar con `--ff-only` cuando sea lineal. Si dos ramas válidas divergen,
   realizar un merge explícito, preservando ambos alcances y documentando los
   conflictos.
7. Repetir el quality gate completo.
8. Publicar `develop/mvp-v0.2`.
9. Verificar el hash remoto.
10. Marcar la tarea `completed` y dejar el checkout canónico actualizado.

### Verificación final

```bash
git status
git log -1 --oneline
git branch -vv
git ls-remote --heads origin
```

### Reglas de seguridad

- Nunca modificar `main`.
- Nunca usar force-push.
- Nunca resetear o descartar cambios de otro agente.
- Nunca usar `git add -A` sin confirmar que todo el working tree pertenece a
  la tarea.
- Nunca afirmar que GitHub está actualizado sin comparar hashes.
- Si el checkout canónico está sucio, identificar al responsable en el registro
  y coordinar; no sobrescribir.
- Solo un agente puede integrar en `develop/mvp-v0.2` a la vez.
