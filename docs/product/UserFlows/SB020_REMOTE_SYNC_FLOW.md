# SB-020 — Flujo de sincronización remota

1. El usuario abre el partido en vivo; la UI consulta estado, sin iniciar sync.
2. Una acción explícita o recuperación de conectividad invoca `synchronize`.
3. El repositorio lee snapshot y eventos desde `LiveMatchRepository`.
4. Serializa envelopes `v1` deterministas y los agrega a outbox con deduplicación.
5. Conecta el datasource remoto simulado y reconcilia cursor e historial.
6. Si no hay conflicto, envía eventos por secuencia y luego el snapshot.
7. Cada ack actualiza outbox y cursor; una respuesta incierta se reintenta.
8. Offline retiene pendientes. Al volver online, un único worker retoma el envío.
9. Si el feed está finished, drena pendientes, publica final y cierra remoto.
10. Diagnóstico permite sincronizar, reintentar, reconectar o reconciliar, pero
    nunca editar marcador, reloj ni eventos deportivos.

