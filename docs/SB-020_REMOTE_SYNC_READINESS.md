# SB-020 Remote Sync Readiness

SB-019 deja un límite reemplazable mediante `LiveMatchRepository`: snapshot,
eventos posteriores, stream y rebuild. Para sincronización remota se requiere:

- contrato serializable y versionado de payloads;
- almacenamiento transaccional por `matchId` y `sourceSequence`;
- cursor remoto y protocolo de reconexión;
- backpressure y autorización de lectura;
- reloj de servidor y estrategia offline;
- pruebas de concurrencia, orden y recuperación ante gaps.

El datasource en memoria no es persistencia productiva. La Mesa de Control debe
seguir siendo la única escritora; un adaptador remoto solo publica proyecciones.
