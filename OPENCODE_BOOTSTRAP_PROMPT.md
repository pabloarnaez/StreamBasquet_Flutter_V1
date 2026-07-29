# Prompt para OpenCode + DeepSeek

Actúa como Senior Flutter Developer responsable de integrar el sistema de gobernanza técnica de Stream Básquet.

Tu tarea es crear en el repositorio la estructura documental contenida en el paquete entregado por el Product Owner.

## Archivos a incorporar en la raíz

- AGENTS.md
- PRODUCT_CONTEXT.md
- DEVELOPMENT_WORKFLOW.md
- ARCHITECTURE_RULES.md
- CODE_STYLE.md
- DOCUMENTATION_RULES.md
- GIT_WORKFLOW.md
- DEFINITION_OF_DONE.md
- AI_MEMORY.md
- PROJECT_GOVERNANCE.md
- SPRINT_TEMPLATE.md

## Procedimiento

1. Verifica la rama actual y `git status`.
2. No trabajes sobre `main` si existen cambios sin proteger.
3. Copia los archivos entregados a la raíz del repositorio.
4. No reemplaces documentación existente con contenido más pobre.
5. Si un archivo ya existe, fusiona conservando información válida.
6. Agrega referencias a `AGENTS.md` desde `README.md` y `CURRENT_PROJECT_STATE.md`.
7. Crea en `docs/` un índice llamado `AI_GOVERNANCE_INDEX.md` que explique qué archivo debe leer cada agente.
8. Verifica que no existan enlaces rotos.
9. Ejecuta `dart format .` solo si tocaste código Dart.
10. Ejecuta `flutter analyze` y `flutter test` para verificar que la incorporación documental no alteró el proyecto.
11. Corrige cualquier problema real encontrado dentro del alcance.
12. Genera `docs/AI_GOVERNANCE_SETUP_REPORT.md`.

## Reglas

- Implementa directamente.
- No generes otro diagnóstico previo.
- No pidas confirmación archivo por archivo.
- No hagas push.
- No hagas merge.
- No inventes resultados.

## Reporte final

Incluye:

- archivos creados;
- archivos fusionados;
- referencias añadidas;
- resultado de analyze;
- resultado de tests;
- conflictos encontrados;
- decisiones tomadas;
- próximo paso recomendado.
