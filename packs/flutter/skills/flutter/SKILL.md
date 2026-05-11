---
name: flutter
description: >
  Complete Flutter & Dart development guide covering clean architecture, Riverpod 3.x,
  flutter_hooks, Freezed, naming conventions, error handling, repository pattern, and
  best practices. Use when working with any Flutter or Dart project.
---

# Flutter & Dart — Architecture Skill

Guía completa de arquitectura y buenas prácticas para proyectos Flutter/Dart de escala media-grande.
Orientada a Clean Architecture + Riverpod 3.x + flutter_hooks.

---

## Filosofía Central

- **Feature-first** sobre layer-first en proyectos grandes
- **Domain layer = pure Dart** (cero dependencias de Flutter)
- **Repositorios** son la fuente de verdad del estado de datos
- **Providers** son el puente entre datos y UI — no navegan, no muestran dialogs
- **Hooks** encapsulan lógica de ciclo de vida reutilizable en widgets
- Preferir `const` constructores, `final` fields, clases inmutables con `Freezed`

---

## Stack Base Recomendado

```yaml
dependencies:
  flutter_riverpod: ^3.3.0
  riverpod_annotation: ^4.0.2
  hooks_riverpod: ^3.3.0
  flutter_hooks: ^0.21.0
  freezed_annotation: ^2.4.0
  json_annotation: ^4.9.0
  go_router: ^14.0.0
  dio: ^5.7.0
  fpdart: ^1.1.0

dev_dependencies:
  riverpod_generator: ^4.0.3
  build_runner: ^2.4.0
  freezed: ^2.5.0
  json_serializable: ^6.8.0
  flutter_lints: ^5.0.0
  mocktail: ^1.0.0
```

---

## Estructura de Carpetas

Ver detalles completos en `references/folder-structure.md`.

```
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   └── theme/
├── core/
│   ├── di/             # get_it setup
│   ├── errors/         # Failures, exceptions base
│   ├── network/        # Dio client, interceptors
│   ├── utils/          # Extensions, helpers
│   └── constants/
├── shared/
│   ├── widgets/        # Widgets reutilizables
│   ├── providers/      # Providers compartidos (auth, theme)
│   └── hooks/          # Hooks compartidos
└── features/
    └── [feature_name]/
        ├── data/
        │   ├── datasources/    # Remote/Local
        │   ├── models/         # DTOs con fromJson/toJson
        │   └── repositories/   # Implementaciones
        ├── domain/
        │   ├── entities/       # Pure Dart
        │   ├── repositories/   # Interfaces/abstracts
        │   └── usecases/       # (opcional, para lógica compleja)
        └── presentation/
            ├── screens/
            ├── widgets/
            ├── providers/      # Riverpod providers/notifiers
            └── hooks/          # Custom hooks del feature
```

---

## Reglas Clave (Quick Reference)

### Dart/Flutter General
- `const` en todo widget que no dependa de estado dinámico
- Trailing commas siempre — mejoran diffs y auto-format
- `log()` de `dart:developer` en lugar de `print()`
- Líneas máximo 100 caracteres
- Nombres de archivos: `snake_case.dart`
- Clases: `PascalCase`, variables/funciones: `camelCase`
- Usar `sealed class` + `switch` exhaustivo para estados
- `Either<Failure, T>` (fpdart) o `Result<T>` sealed para error handling

### Widgets
- Preferir `ConsumerWidget` / `HookConsumerWidget` sobre `StatefulWidget`
- Extraer sub-widgets como clases privadas, NO como métodos `_buildX()`
- `errorBuilder` siempre en `Image.network`
- `ListView.builder` / `GridView.builder` para listas dinámicas
- Evitar lógica de negocio dentro de `build()`

### Providers (Riverpod)
- `ref.watch()` → dentro de `build()` para reactividad
- `ref.read()` → dentro de callbacks/handlers
- `ref.listen()` → para efectos secundarios (navegación, snackbars)
- NO navegar desde dentro de un provider/notifier
- NO mostrar dialogs desde providers
- `ref.select()` para minimizar rebuilds
- `autoDispose` por defecto en providers que no deben persistir globalmente

### Repositorios
- `abstract interface class` en domain layer
- Implementación en data layer
- `Either<Failure, T>` para error handling funcional
- Un repositorio por aggregate/entidad de dominio

---

## MCP Tools (Dart MCP Server)

Usar las herramientas del MCP `dart` para:
- `mcp__dart__analyze_files` → Análisis estático del proyecto
- `mcp__dart__dart_fix` → Auto-fix de issues de lint
- `mcp__dart__dart_format` → Formateo de código
- `mcp__dart__pub` → Gestión de dependencias
- `mcp__dart__pub_dev_search` → Buscar paquetes en pub.dev
- `mcp__dart__run_tests` → Correr tests
- `mcp__dart__launch_app` → Lanzar la app
- `mcp__dart__hot_reload` / `hot_restart` → Hot reload/restart
- `mcp__dart__get_widget_tree` → Inspeccionar widget tree
- `mcp__dart__get_runtime_errors` → Ver errores en runtime

---

## Referencias Detalladas

Para implementación detallada con ejemplos de código, leer:

- `references/riverpod.md` → Riverpod 3.x: notifiers, code gen, lifecycle, anti-patrones
- `references/repository-pattern.md` → Repository pattern, Either, datasources, DI
- `references/folder-structure.md` → Estructura de carpetas con ejemplos
- `references/hooks.md` → flutter_hooks: hooks built-in, custom hooks, reglas

---

## Code Generation

```bash
# Build once
dart run build_runner build --delete-conflicting-outputs

# Watch during development
dart run build_runner watch --delete-conflicting-outputs
```

Archivos generados (`.g.dart`, `.freezed.dart`) — decisión del equipo si commitear o no.

---

## Linting (analysis_options.yaml)

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  strong-mode:
    implicit-casts: false
    implicit-dynamic: false
  errors:
    missing_required_param: error
    missing_return: error
    dead_code: warning
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"

linter:
  rules:
    - always_use_package_imports
    - avoid_print
    - avoid_dynamic_calls
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_locals
    - require_trailing_commas
    - use_super_parameters
    - prefer_single_quotes
    - sort_pub_dependencies
    - unnecessary_this
    - cancel_subscriptions
    - close_sinks
```
