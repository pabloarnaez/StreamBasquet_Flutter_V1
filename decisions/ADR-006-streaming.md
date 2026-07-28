# ADR-006: Streaming Protocol

## Status

✅ **Accepted**

## Context

Necesitamos transmitir video en vivo de partidos de básquet a múltiples plataformas (Android, iOS, Web, Windows, macOS, Linux) con la menor latencia posible.

## Decision

Usar **HLS (HTTP Live Streaming)** como protocolo principal de streaming.

## Consequences

**Positive:**
- Soportado nativamente en iOS, Android (ExoPlayer) y Web (HLS.js)
- Adaptive bitrate (calidad ajustable según conexión)
- Bajo costo de CDN
- Madurez y amplia adopción

**Negative:**
- Latencia de 5-10 segundos (no apto para apuestas en tiempo real)
- No es bidireccional

## WebRTC para baja latencia

Para casos que requieran latencia <1s (entrenamientos, análisis táctico), se usará **WebRTC** como complemento.

## Alternatives considered

- **WebRTC** — Usado como complemento para baja latencia
- **RTMP** — Descartado por falta de soporte nativo en navegadores
- **DASH** — Descartado por menor soporte nativo en iOS
