# INT-001 DS001 + SB017 Integration Report

## Resumen

DS-001 y SB-017 fueron auditados e integrados localmente, en ese orden, sobre
`develop/mvp-v0.2`. No se modificó `main` ni se realizó push.

## Commits

- Base previa: `5e61e47`.
- DS-001 final: `0fd542d`.
- Merge DS-001: `0d2cd49`.
- SB-017 original: `92a63c1`.
- SB-017 rebasado: `93ae7fd`.
- Merge SB-017: `f7c27c5`.
- Respaldos: `backup/pre-int-001` y
  `backup/sb-017-pre-ds-integration`.

## Integración y conflictos

DS-001 se integró primero. Git combinó automáticamente documentación, memoria
de proyecto y rutas, sin conflictos manuales. SB-017 se rebasó sobre la base
actualizada y se integró mediante merge `--no-ff`, también sin conflictos.

## Design System adoptado

Convocatorias utiliza botones, búsqueda, cards, badges, feedback,
confirmaciones y layout responsive de DS-001. El selector de jugadores, la
designación de capitán y el resumen operativo permanecen locales porque
expresan comportamiento específico del dominio.

## Creación de convocatoria

MatchDetail navega al listado. La acción Crear solicita al controller un draft
real y solo navega después de recibir su identificador. La URL no crea datos ni
utiliza IDs ficticios. Las reglas rechazan otra convocatoria para el mismo
partido y plantel.

La resolución final incorpora `createOrGetDraft`: reutiliza la convocatoria
existente para partido, equipo y plantel. El datasource aplica además la
unicidad de partido y plantel al escribir, evitando duplicados ante acciones
concurrentes. También se expone una consulta reactiva por partido y equipo.

## Dominio y readiness SB-018

`RosterMembership` sigue siendo la fuente de pertenencia, actividad y dorsal.
Las transiciones `draft → confirmed → locked` están centralizadas. SB-018 debe
aceptar exclusivamente snapshots `locked`, preservando roster, equipo,
jugadores, dorsales y capitán.

## Validación

- Formato: 208 archivos, sin cambios.
- Analyze: 0 errores, 0 warnings y 39 infos preexistentes.
- Tests: 61/61 aprobados.
- Web: plataforma no configurada en el proyecto.
- Android: no ejecutado; falta Android SDK y `ANDROID_HOME`.

## Deuda y riesgos

- Agregar pruebas integrales de navegación con GoRouter y Riverpod.
- Configurar builds web y Android reproducibles en CI.
- Mantener locales los widgets operativos específicos de Convocatorias.
- Evitar versionar artefactos dependientes de rutas dentro de `.dart_tool`.

## Resolución final de conflictos

No existían archivos Git sin fusionar ni procesos merge/rebase pendientes. La
resolución adicional se concentró en la brecha funcional detectada durante la
auditoría:

- datasource: escritura idempotente por partido y plantel;
- controller: `createOrGetDraft` y validación de temporada;
- providers: consulta por partido y equipo;
- presentación: navegación con el ID real devuelto;
- tests: reutilización del draft y persistencia de una sola convocatoria.

## Decisión

La integración de código y tests queda aprobada. SB-018 debe conservar un
contrato de solo lectura sobre convocatorias bloqueadas.
