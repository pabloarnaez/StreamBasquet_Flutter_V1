# SB-018 — Flujo de Mesa de Control

1. El operador abre el detalle del partido.
2. El sistema verifica convocatorias local y visitante.
3. Si ambas están locked, habilita Mesa de control.
4. La URL valida el partido y crea o recupera la sesión.
5. El operador inicia/pausa el reloj y registra acciones.
6. Las correcciones y acciones críticas solicitan confirmación.
7. Cada operación queda en el log.
8. Finalizar deja la sesión en solo lectura.

Si falta una convocatoria locked, la acción permanece deshabilitada y explica
qué equipo falta.
