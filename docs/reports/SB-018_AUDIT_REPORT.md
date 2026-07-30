# SB-018 — Audit Report

## Alcance de la auditoría

Auditoría técnica realizada sobre `feature/sb-018-control-table`, commit
original `ea49ae5`, mediante inspección de dominio, infraestructura,
Riverpod, navegación, presentación y tests. Este reporte no toma
`SB-018_REPORT.md` como evidencia de aprobación.

## Evidencia por gate

| Gate | Resultado | Evidencia |
|---|---|---|
| Dos convocatorias locked | Aprobado | `ControlTableService.createSession` valida presencia, partido, equipo, estado y timestamps |
| Sin roster vivo | Aprobado | El módulo no importa RosterMembership ni providers de roster; copia ConvocationPlayer |
| Una sesión por partido | Aprobado | Datasource indexado por `matchId` |
| createOrGet idempotente | Aprobado | Reutiliza el valor almacenado y tiene regresión de duplicidad |
| Reloj determinista | Aprobado | `ClockSource` inyectable; tests usan fake clock sin esperas |
| Eventos | Aprobado | Secuencia incremental, período, reloj, timestamp y metadata |
| Undo | Corregido | Ahora solo revierte el último evento cuando ese evento es reversible |
| Finished | Corregido | Dominio protege también `tick`; datasource rechaza sobrescrituras |
| Sin aliasing | Corregido | Datasource realiza copias profundas al guardar, leer y emitir |
| Riverpod | Aprobado | Flag de operación y createOrGet idempotente; regresión concurrente |
| Ruta e ID inválido | Aprobado | Prueba real de GoRouter y ausencia de sesión para match inexistente |
| MatchDetail | Aprobado | Readiness explícito y navegación mínima |
| Responsive | Corregido | Posesión usa chips adaptativos en mobile; regresiones sin overflow |
| DS-001 | Aprobado | Componentes genéricos DS; widgets operativos permanecen locales |
| Tests sin skips | Aprobado | Búsqueda estática y suite completa |

## Hallazgos corregidos

### Importantes

1. El repository/datasource devolvía objetos que podían conservar alias de
   listas de jugadores, eventos y metadata. Se agregó copia defensiva profunda
   en todos los límites.
2. Undo buscaba el evento reversible más reciente aunque existiera una
   corrección posterior. Podía corromper el marcador corregido. Ahora solo
   permite revertir el último evento si es reversible.
3. `tick` no invocaba explícitamente la guarda de `finished`. Una sesión
   inconsistente con reloj running podía mutar. Se cerró la guarda.

### Menores

1. El selector segmentado de posesión podía exceder anchos móviles estrechos.
   Usa `ChoiceChip` con wrap por debajo de 480 px.
2. Faltaba una prueba real de resolución de ruta y URL con match inexistente.

## Tests de auditoría

- copia defensiva de jugadores, eventos y metadata;
- undo bloqueado después de una corrección;
- tick bloqueado sobre finished;
- posesión responsive a 320 px;
- ruta real e ID inexistente sin creación de sesión;
- controller con match inexistente sin persistencia.

## Validación final

- `flutter pub get`: aprobado, sin dependencias nuevas.
- `dart format .`: 224 archivos, sin cambios.
- `dart format --set-exit-if-changed .`: aprobado.
- `flutter analyze`: 0 errores, 0 warnings, 39 infos legacy.
- `flutter test --reporter expanded`: 96/96 aprobados.
- Tests anteriores: 61/61 conservados.
- Tests SB-018 previos a auditoría: 29/29.
- Tests nuevos de auditoría: 6/6.
- Skips: 0.
- Web: plataforma `web/` no configurada.
- APK: plataforma `android/` no configurada.

## Decisión

No quedan hallazgos bloqueantes ni importantes abiertos. Las correcciones
quedaron cubiertas por regresiones y la suite completa permanece estable.
SB-018 está técnicamente listo para iniciar SB-019.

## Deuda aceptada

- Persistencia definitiva y sincronización offline.
- Builds reproducibles cuando se agreguen plataformas Flutter.
- Publicación/consumo remoto de eventos en SB-019.

## Riesgos para SB-019

- Definir reconciliación de secuencias antes de sincronizar eventos.
- Mantener separados eventos operativos y eventos públicos.
- No permitir que persistencia futura reintroduzca aliasing o mutaciones
  posteriores a finished.
