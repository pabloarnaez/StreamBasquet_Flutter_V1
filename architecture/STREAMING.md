# Streaming Architecture

## Estado

📝 **Pendiente de implementación**

## Visión general

Sistema de transmisión de video en vivo para partidos de básquet, con escalabilidad para soportar múltiples partidos simultáneos.

## Arquitectura

```
Fuente de video (cámara)
    ↓
Encoder (HLS / WebRTC)
    ↓
CDN (Cloudflare / AWS CloudFront)
    ↓
Cliente (Flutter Video Player)
    ↓
Overlay con estadísticas en tiempo real
```

## Protocolos

| Protocolo | Uso | Latencia |
|-----------|-----|----------|
| **HLS** | Transmisión principal | ~5-10 seg |
| **WebRTC** | Streaming en tiempo real | <1 seg |

## Reproductor

### Plataformas

| Plataforma | Player | Protocolo |
|-----------|--------|-----------|
| Android | ExoPlayer | HLS |
| iOS | AVPlayer | HLS |
| Web | HLS.js | HLS |
| Windows | libVLC | HLS |
| macOS | AVFoundation | HLS |
| Linux | libVLC | HLS |

### Paquete propuesto

`video_player` + `video_player_platform_interface` + `hls_package` (por determinar).

## Sincronización con estadísticas

El overlay de estadísticas se sincroniza mediante:

1. **WebSocket** — Eventos en tiempo real del partido
2. **Riverpod StreamProvider** — Escucha los eventos y actualiza la UI
3. **Temporizador compartido** — Reloj del partido sincronizado con el video

## Controles

- Play / Pause
- Volumen
- Pantalla completa
- Picture-in-picture (móvil)
- Calidad (auto, 720p, 1080p)
- Seek (solo en replay)

## CDN

Se recomienda Cloudflare Stream o AWS CloudFront para:

- Distribución global con baja latencia
- Transcodificación automática a múltiples calidades
- Soporte HLS nativo
- Protección contra hotlinking
- Análisis de audiencia
