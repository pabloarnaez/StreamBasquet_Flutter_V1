# SPRINT_TEMPLATE.md

## Sprint

**ID:** SB-XXX  
**Nombre:**  
**Estado:** Autorizado

## Objetivo

_Qué problema resuelve este sprint, en una o dos líneas._

## Contexto

_Antecedentes, link al reporte del sprint anterior, link a la decisión de producto o al ADR que autorizó el sprint._

## Alcance incluido

- _Feature 1_
- _Feature 2_
- _Refactor / documentación_

## Fuera de alcance

- _Feature 1_ (cuando estará)
- _Feature 2_ (por qué no entra)

## Reglas de negocio

- _Regla 1 — descripción breve_
- _Regla 2 — descripción breve_

## Arquitectura

### Capa Domain

- Entidades nuevas:
- Repositorios nuevos:
- Servicios de dominio nuevos:

### Capa Data

- DataSources nuevos:
- Implementaciones nuevas:
- Mocks nuevos:

### Capa Presentation

- Providers nuevos:
- Páginas nuevas:
- Widgets nuevos:

## UX

- Estados: loading, error, empty, success.
- Confirmación en acciones destructivas.
- Breadcrumb en profundidad >= 2.
- Navegación segura (context.mounted).

## Navegación

- _Ruta nueva 1_
- _Ruta nueva 2_

## Providers

- _Provider 1 — tipo (AsyncNotifier / FutureProvider / Provider)_
- _Provider 2 — tipo_

## Tests mínimos

- _Test 1 — qué regla verifica_
- _Test 2 — qué regla verifica_

## Documentación esperada

- `docs/SB-XXX_REPORT.md`
- Actualizar `CURRENT_PROJECT_STATE.md`
- Actualizar `docs/DOMAIN_MODEL.md` si cambian entidades
- Actualizar `docs/DECISION_LOG.md` si hay nuevas decisiones
- Actualizar `docs/MVP_SUCCESS_CRITERIA.md` si avanza el MVP
- Actualizar `AI_MEMORY.md` con nuevo estado

## Validación

```bash
flutter pub get
dart format .
flutter analyze
flutter test --reporter expanded
```

## Reporte

Al cerrar, generar `docs/SB-XXX_REPORT.md` con:

1. Resumen.
2. Archivos creados.
3. Archivos modificados.
4. Modelo de dominio.
5. Navegación.
6. Providers.
7. Reglas.
8. Tests.
9. Analyze.
10. Riesgos.
11. Deuda.
12. Decisiones pendientes.
13. Próximo sprint.

## Comandos Git

```bash
git checkout -b feature/sb-XXX-descripcion
git add -A
git commit -m "feat: complete SB-XXX description"
```

> No hacer push. No hacer merge.

## Criterios de aceptación

- `flutter analyze`: 0 errores y 0 warnings.
- `flutter test`: todos aprobados.
- Documentación actualizada.
- Sin dependencias nuevas salvo autorización explícita.
- Sin merge automático.
- Sin código muerto introducido.
- Sin reglas de negocio en widgets.
- Sin lógica en DataSources desde presentation.

## Entregables

- Código implementado.
- Tests pasando.
- Documentación actualizada.
- Reporte `docs/SB-XXX_REPORT.md`.
- `AI_MEMORY.md` actualizado.
