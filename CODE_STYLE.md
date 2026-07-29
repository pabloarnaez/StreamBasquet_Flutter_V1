# CODE_STYLE.md

## Principios

- Código legible antes que código ingenioso.
- Nombres explícitos.
- Métodos pequeños y enfocados.
- Evitar duplicación real.
- No abstraer prematuramente.

## Dart y Flutter

- Usar null safety estricta.
- Preferir `final` cuando no haya mutación.
- Mantener constructores claros.
- Implementar `copyWith` cuando la entidad lo necesite.
- Mantener enums cerca del dominio al que pertenecen.
- Evitar `dynamic` salvo justificación.
- No silenciar lints sin motivo documentado.

## Widgets

- Extraer widgets cuando mejoren legibilidad o reutilización.
- No crear widgets diminutos sin valor.
- Mantener estados loading, error, empty y success.
- No ejecutar lógica de negocio dentro de `build`.

## Imports

- Seguir el estilo existente del repositorio.
- Eliminar imports no usados.
- Evitar dependencias circulares.
- Mantener barrel files coherentes.

## Comentarios

- Explicar decisiones, no describir código obvio.
- Marcar legacy solo cuando sea útil.
- Evitar TODOs sin contexto.
