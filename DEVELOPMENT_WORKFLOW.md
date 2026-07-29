# DEVELOPMENT_WORKFLOW.md

## Flujo de trabajo por sprint

### 1. Preparación

- Leer `AGENTS.md`.
- Leer alcance y criterios de aceptación.
- Verificar rama actual.
- Verificar cambios sin commit.
- Revisar documentación relevante.

### 2. Implementación

- Crear o modificar únicamente lo autorizado.
- Reutilizar arquitectura existente.
- Evitar refactors globales.
- Centralizar reglas de negocio fuera de widgets.
- Mantener compatibilidad cuando corresponda.

### 3. Validación

Ejecutar:

```bash
flutter pub get
dart format .
flutter analyze
flutter test --reporter expanded
```

Si falla algo:

1. identificar causa raíz;
2. corregir;
3. volver a ejecutar;
4. repetir hasta estabilizar.

### 4. Documentación

Actualizar cuando corresponda:

- `CURRENT_PROJECT_STATE.md`;
- `docs/ROADMAP.md`;
- `docs/DECISION_LOG.md`;
- `docs/DOMAIN_MODEL.md`;
- reporte del sprint;
- documentación específica de arquitectura o producto.

### 5. Cierre

El sprint debe terminar con:

- código implementado;
- análisis limpio;
- tests aprobados;
- documentación actualizada;
- reporte generado;
- deuda técnica identificada;
- próximo sprint recomendado.

## Regla de autonomía

No solicitar aprobación para cada archivo. Solo solicitar decisión cuando el problema sea de producto, datos, alcance o seguridad.
