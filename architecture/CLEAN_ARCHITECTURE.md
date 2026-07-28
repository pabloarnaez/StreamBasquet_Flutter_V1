# Clean Architecture

## Principios

La aplicación sigue los principios de Clean Architecture de Robert C. Martin, adaptados para Flutter.

## Capas

```
┌─────────────────────────────────┐
│         Presentation            │  Widgets, Pages, Providers
│           (Flutter)             │
├─────────────────────────────────┤
│           Domain                │  Entidades, Casos de Uso, Repositorios
│          (Dart puro)            │      (abstractos)
├─────────────────────────────────┤
│            Data                 │  Implementaciones, Modelos, DataSources
│        (Flutter + Dio)          │
└─────────────────────────────────┘
```

### Domain (innermost layer)

**No tiene dependencias de Flutter ni de paquetes externos.**

Contiene:
- **Entities** — Objetos de negocio (User, Match, Team, etc.)
- **Repositories** — Contratos abstractos (interfaces)
- **Use Cases** — Operaciones de negocio orquestadas

### Data

**Depende de Domain.**

Contiene:
- **Models** — DTOs con serialización JSON
- **Repositories Impl** — Implementaciones concretas de los contratos
- **Data Sources** — Fuentes de datos (API remota, DB local)

### Presentation

**Depende de Domain.**

Contiene:
- **Pages** — Widgets de pantalla
- **Providers** — Riverpod providers específicos
- **Widgets** — Componentes de UI de la feature

## Flujo de datos

```
UI → Provider → UseCase → Repository (abstract)
                              ↓
                    RepositoryImpl
                    ↙           ↘
            RemoteDataSource  LocalDataSource
                    ↓               ↓
                 API Server      SQLite/Drift
```

## Beneficios

- **Testeabilidad** — Cada capa puede testearse de forma aislada
- **Independencia** — La UI puede cambiar sin afectar el negocio
- **Mantenibilidad** — Reglas claras sobre dónde va cada cosa
- **Escalabilidad** — Nuevas features siguen el mismo patrón

## Reglas

- Domain nunca importa Flutter, Dio, ni Drift
- Data solo importa Domain y paquetes externos
- Presentation solo importa Domain y Flutter
- Las dependencias apuntan hacia adentro
- Las interfaces (repositorios) se definen en Domain
- Las implementaciones concretas van en Data
