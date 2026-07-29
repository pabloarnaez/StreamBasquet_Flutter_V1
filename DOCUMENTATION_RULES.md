# DOCUMENTATION_RULES.md

## Objetivo

La documentación debe reflejar el estado real del proyecto y permitir que otro desarrollador o agente continúe sin depender del historial de conversación.

## Archivos obligatorios

### CURRENT_PROJECT_STATE.md

Actualizar al final de cada sprint con:

- features completas;
- features parciales;
- tests;
- análisis;
- riesgos;
- deuda técnica;
- próximo sprint.

### DECISION_LOG.md

Registrar decisiones irreversibles o de alto impacto:

- dominio;
- arquitectura;
- persistencia;
- nomenclatura;
- compatibilidad;
- reglas de negocio.

### DOMAIN_MODEL.md

Actualizar cuando cambien entidades, relaciones, invariantes o bounded contexts.

### ROADMAP.md

Actualizar cuando cambie el orden oficial de sprints o el alcance del MVP.

### Reportes de sprint

Formato sugerido:

1. Resumen.
2. Objetivo.
3. Archivos creados.
4. Archivos modificados.
5. Modelo de dominio.
6. Navegación.
7. Providers.
8. Reglas.
9. Tests.
10. Analyze.
11. Riesgos.
12. Deuda.
13. Decisiones pendientes.
14. Próximo sprint.

## Regla de veracidad

No registrar como validado algo que no fue ejecutado. Diferenciar:

- implementado;
- revisado manualmente;
- pendiente de ejecución;
- verificado.
