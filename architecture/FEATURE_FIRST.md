# Feature First Architecture

## ¿Qué es Feature First?

Feature First es una estrategia de organización de código donde cada funcionalidad (feature) de la aplicación vive en su propio módulo autocontenido.

## Ventajas

- **Alta cohesión** — Todo lo relacionado con una feature está junto
- **Bajo acoplamiento** — Las features se comunican a través de interfaces
- **Escalabilidad** — Nuevas features se agregan sin modificar las existentes
- **Paralelismo** — Múltiples desarrolladores trabajan en features distintas sin conflictos
- **Legibilidad** — Es fácil encontrar el código de una funcionalidad específica

## Estructura de una Feature

```
features/authentication/
├── authentication.dart           # Barrel file
├── data/                         # Capa de datos
│   ├── datasources/
│   │   └── auth_remote_data_source.dart
│   ├── models/
│   │   └── auth_user_model.dart
│   └── repositories/
│       └── auth_repository_impl.dart
├── domain/                       # Capa de dominio
│   ├── entities/
│   │   ├── auth_user.dart
│   │   ├── user.dart
│   │   └── ...
│   ├── repositories/
│   │   └── auth_repository.dart
│   └── usecases/
│       ├── login_use_case.dart
│       └── logout_use_case.dart
└── presentation/                 # Capa de presentación
    └── pages/
        └── login_page.dart
```

## Capas

### Domain (capa más interna)

- Entidades de negocio
- Repositorios (contratos/abstractos)
- Casos de uso
- Sin dependencias externas (solo Dart puro)

### Data

- Implementaciones de repositorios
- Modelos (DTOs con fromJson/toJson)
- Data sources (API remota, base de datos local)
- Depende de: Domain

### Presentation

- Páginas (widgets)
- Widgets específicos de la feature
- Providers de Riverpod específicos
- Depende de: Domain

## Comunicación entre features

Las features NO deben importarse directamente entre sí. La comunicación ocurre a través de:

1. **Providers globales** en `core/providers/`
2. **Repositorios compartidos** en `core/`
3. **Eventos** (para comunicación desacoplada)

## Reglas

- Una feature nunca debe importar de otra feature
- El código compartido va en `core/` o `shared/`
- Cada feature tiene su propio barrel file
- Los providers específicos de una feature viven dentro de ella
