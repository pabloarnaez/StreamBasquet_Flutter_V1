# Accessibility

## Contrato base

- Controles con objetivo mínimo de 48 dp cuando corresponda.
- Botones de icono con tooltip obligatorio.
- `semanticLabel` para controles cuyo texto visible no describe la acción.
- Disabled y loading comunicados a Semantics y sin interacción.
- Foco visible y navegación por teclado provistos por controles Material.
- Movimiento reducido respetado mediante `SbMotion.effectiveDuration`.
- La información nunca depende únicamente del color.

## Verificación por consumidor

Probar teclado, lector de pantalla, escalado de texto al 200 %, contraste,
orientación, ambos temas y los cuatro breakpoints. El texto alternativo y el
orden de foco dependen del contexto de la feature y no pueden resolverse
globalmente.
