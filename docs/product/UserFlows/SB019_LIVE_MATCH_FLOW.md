# SB-019 Live Match Flow

1. La Mesa de Control crea o actualiza su sesión.
2. El consumidor abre `/partidos/:matchId/en-vivo`.
3. El controller recupera la sesión en modo lectura.
4. El proyector reconstruye snapshot y eventos públicos de forma idempotente.
5. La pantalla muestra marcador y feed sin controles operativos.
6. Al reconectar, el cliente usa `lastSourceSequence` y `getEventsAfter`.
7. Un gap cambia a error de secuencia y requiere reconstrucción completa.
8. `matchFinished` deja el feed en estado finalizado y cerrado.
