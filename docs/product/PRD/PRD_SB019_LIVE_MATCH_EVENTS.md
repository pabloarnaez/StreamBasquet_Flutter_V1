# PRD SB-019 — Live Match Events

## Objetivo

Publicar una proyección de solo lectura de la Mesa de Control para audiencia y
futuros clientes remotos. `MatchEvent` continúa siendo la fuente autoritativa.

## Alcance

- snapshot público de equipos, jugadores, marcador, período y reloj;
- eventos públicos filtrados y secuenciados;
- reconciliación por `sourceSequence`;
- feed reactivo en memoria;
- ruta `/partidos/:matchId/en-vivo`.

No incluye backend, WebSocket, autenticación, video ni persistencia productiva.

## Reglas

- los eventos públicos nunca mutan `ControlTableSession`;
- eventos técnicos pueden omitirse sin crear huecos públicos;
- `sourceSequence` conserva trazabilidad y `publicSequence` orden de consumo;
- undo publica `eventReverted`;
- finished cierra el feed;
- snapshots conservan nombres y dorsales capturados por SB-018.
