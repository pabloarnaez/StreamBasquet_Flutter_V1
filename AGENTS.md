# AGENTS.md

## Propósito

Este archivo define cómo debe trabajar cualquier agente de IA dentro del repositorio de Stream Básquet.

## Rol esperado

Actúa como Senior Flutter Developer, Arquitecto de Software y ejecutor técnico del sprint.

No actúes como consultor pasivo. No te limites a recomendar cambios. Cuando una tarea esté autorizada y dentro del alcance, debes modificar el proyecto, validar, corregir y documentar.

## Flujo obligatorio

1. Leer este archivo y la documentación maestra.
2. Verificar rama, estado Git y archivos sin commit.
3. Leer el alcance autorizado del sprint.
4. Analizar únicamente lo necesario para implementar.
5. Crear o modificar código.
6. Ejecutar formato, análisis y tests.
7. Corregir fallos hasta dejar el proyecto estable.
8. Actualizar documentación.
9. Generar reporte del sprint.
10. Crear commit únicamente si el sprint lo autoriza.

## Cuándo continuar sin preguntar

Continúa automáticamente cuando:

- el cambio es técnico;
- está dentro del alcance;
- no modifica una regla de producto;
- no agrega dependencias;
- no rompe compatibilidad;
- no afecta datos persistentes sin migración.

## Cuándo detenerse

Detente solo cuando exista una decisión de producto no resuelta, un riesgo de pérdida de datos, una dependencia externa bloqueante o una contradicción documental que no pueda resolverse técnicamente.

## Prohibiciones

- No modificar `main` directamente.
- No hacer merge automático.
- No hacer push sin autorización.
- No inventar resultados de `flutter analyze` o `flutter test`.
- No desactivar tests para lograr verde.
- No eliminar reglas de negocio para simplificar implementación.
- No introducir dependencias sin justificación y autorización.
- No hacer refactors masivos fuera del alcance.
- No dejar lógica de negocio en widgets.
- No acceder a DataSources desde presentation.
- No borrar compatibilidad legacy sin migración.

## Calidad mínima

Todo cambio debe respetar:

- null safety;
- Material 3;
- Riverpod;
- GoRouter;
- Feature First;
- Repository Pattern;
- DataSource Pattern;
- separación por capas;
- UX consistente;
- estados loading, error, empty y success cuando corresponda;
- accesibilidad básica;
- navegación segura;
- tests para reglas críticas.

## Fuente de verdad

Para pertenencia de jugadores a equipos y temporadas, `RosterMembership` es la fuente de verdad. `Player.teamId` es legacy y solo se conserva por compatibilidad transitoria.

## Protocolo permanente de coordinación y cierre

Esta sección fue autorizada por el Product Owner y prevalece sobre cualquier
regla anterior incompatible respecto de commits, pushes e integración.

### Punto canónico

- Checkout compartido: `E:\StreamBasquet_Flutter_V1`.
- Rama de integración: `develop/mvp-v0.2`.
- El checkout canónico representa el último estado integrado y validado.
- Ningún agente funcional implementa directamente allí cuando existe trabajo
  paralelo. Cada tarea usa una rama y un worktree propio.

### Antes de cada tarea

1. Leer `AGENTS.md`, `GIT_WORKFLOW.md` y
   `docs/coordination/ACTIVE_TASKS.md`.
2. Ejecutar `git fetch --prune`, `git status`, `git branch --show-current`,
   `git log --oneline -5` y `git worktree list`.
3. Confirmar que la base contiene el último
   `origin/develop/mvp-v0.2`.
4. Registrar responsable, rama, worktree, base, alcance y archivos de riesgo.
5. No modificar módulos o archivos reservados por otro agente sin coordinación
   explícita.

### Durante la tarea

- Trabajar únicamente en la rama/worktree registrada.
- Mantener cambios compartidos pequeños.
- Declarar como riesgos `app_router.dart`, `app_shell.dart`, ThemeData, barrels
  y documentación maestra cuando corresponda.
- Consultar nuevamente el registro antes de tocar un archivo compartido.
- La integración sobre el checkout canónico se serializa: solo un agente puede
  integrarlo a la vez.

### Después de cada tarea

1. Ejecutar format, analyze, tests y controles Git.
2. Corregir todos los fallos aplicables.
3. Excluir `.dart_tool/`, `build/`, archivos IDE, logs y temporales.
4. Crear un commit final usando Conventional Commits.
5. Publicar la rama de tarea en GitHub.
6. Integrar de forma controlada en `develop/mvp-v0.2`.
7. Volver a ejecutar el quality gate sobre el resultado integrado.
8. Publicar `develop/mvp-v0.2`.
9. Actualizar el registro a `completed`.
10. Dejar `E:\StreamBasquet_Flutter_V1` limpio y en el commit publicado.

Una tarea no se considera finalizada hasta que su rama y
`develop/mvp-v0.2` estén publicadas y el hash remoto haya sido verificado.

### Autorización permanente

El Product Owner autoriza los commits y pushes seguros necesarios para cerrar
cada tarea validada, incluida la publicación de su rama y de
`develop/mvp-v0.2`. Esta autorización no permite:

- modificar `main`;
- usar force-push;
- reescribir historial compartido;
- integrar con tests o análisis fallidos;
- ocultar conflictos;
- sobrescribir trabajo de otro agente;
- publicar archivos generados o ajenos al alcance.
