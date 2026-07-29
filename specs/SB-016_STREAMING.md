# SB-016: Streaming

> **Nota de re-numeración:** Originalmente SB-015, renombrado a SB-016 tras la incorporación de SB-014 (Seasons & Rosters) en Alpha. Ver `docs/ROADMAP.md`.

## Objetivo

Transmisión de video en vivo de partidos con soporte para múltiples plataformas.

## Estado

📝 **Pendiente de implementación**

## Rutas

| Ruta | Página |
|------|--------|
| `/streaming` | Lista de transmisiones disponibles |
| `/streaming/:id` | Transmisión en vivo |

## Componentes planeados

### Lista de transmisiones

- Partidos con transmisión activa
- Programación de próximas transmisiones
- Indicador de calidad (HD, 4K)

### Reproductor de video

- Player de video con controles estándar
- Soporte para HLS y WebRTC
- Calidad ajustable (auto, 720p, 1080p, 4K)
- Pantalla completa
- Picture-in-picture (móvil)
- Baja latencia

### Tecnología

| Plataforma | Tecnología |
|-----------|-----------|
| Android | ExoPlayer + HLS |
| iOS | AVPlayer + HLS |
| Web | HLS.js / Shaka Player |
| Windows | libVLC |
| macOS | AVFoundation |
| Linux | libVLC |

### Arquitectura

```
CDN (HLS segments)
  → Flutter Video Player
    → Controles personalizados
      → Overlay con estadísticas en vivo
```

## Criterios de aceptación

- [ ] El reproductor carga streams HLS correctamente
- [ ] Los controles de reproducción funcionan (play, pause, volumen)
- [ ] La calidad de video se puede ajustar
- [ ] Pantalla completa funciona en todas las plataformas
- [ ] Picture-in-picture en móvil
- [ ] Sincronización con estadísticas en vivo
- [ ] Latencia menor a 5 segundos
