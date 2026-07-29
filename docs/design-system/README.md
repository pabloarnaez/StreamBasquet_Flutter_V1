# Stream Básquet Design System

DS-001 introduce la primera API visual compartida y funcional de Stream Básquet:
foundations semánticas, temas Material 3 claro/oscuro, componentes base y un
catálogo interno.

## Uso rápido

```dart
import 'package:stream_basquet/core/design_system/design_system.dart';

SbPrimaryButton(
  label: 'Guardar',
  onPressed: save,
)
```

El barrel público es `lib/core/design_system/design_system.dart`. La inspección
manual está disponible en `/internal/design-system`; la ruta no forma parte de
la navegación principal.

## Documentos

- `FOUNDATIONS.md`: tokens y reglas de composición.
- `COMPONENTS.md`: API y estados de los componentes.
- `USAGE_GUIDELINES.md`: criterios de adopción.
- `ACCESSIBILITY.md`: checklist de accesibilidad.
- `MIGRATION_PLAN.md`: adopción incremental.
- `CHANGELOG.md`: cambios del sistema.

El design system no contiene reglas de negocio. Un componente específico de una
feature permanece dentro de esa feature.
