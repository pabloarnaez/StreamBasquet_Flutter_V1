# SB-020 — User Stories

- Como operador, quiero que los cambios pendientes sobrevivan a una caída de
  conectividad para no perder la transmisión.
- Como sistema, quiero reintentar con la misma identidad para no duplicar
  eventos cuando un ack se pierde.
- Como soporte, quiero comparar cursor local y remoto para diagnosticar gaps o
  conflictos sin alterar datos deportivos.
- Como consumidor público, quiero recibir eventos en secuencia estable.
- Como responsable de producto, quiero que un feed finalizado quede cerrado
  después de publicar todos sus datos.
