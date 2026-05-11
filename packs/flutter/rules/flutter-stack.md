# Flutter Stack Overrides

Extiende `rules/flutter.md` (oficial del equipo Flutter) con elecciones **específicas del stack de este equipo**. Las oficiales son la baseline; este archivo solo agrega convicciones de stack.

## Stack obligatorio

- **State management**: Riverpod 3.x con code generation (`@riverpod`)
- **Hooks**: `flutter_hooks`
- **Errors**: `fpdart` con `Either<Failure, T>`
- **Models**: `freezed` + `sealed class`
- **Arquitectura**: Clean Architecture por feature (data/domain/presentation)

---

## Widget base class

```dart
// ✅ ConsumerWidget si solo necesitás Riverpod
class ProductList extends ConsumerWidget { }

// ✅ HookConsumerWidget si mezclás hooks + Riverpod
class LoginScreen extends HookConsumerWidget { }

// ❌ StatefulWidget NO se usa — hooks o providers cubren el caso
```

**Regla dura**: `StatefulWidget` solo se justifica si hay una razón específica documentada en el PR. Default = `ConsumerWidget` o `HookConsumerWidget`.

---

## Riverpod 3.x — codegen obligatorio

```dart
@riverpod
class Products extends _$Products {
  @override
  Future<List<Product>> build() async {
    final repo = ref.watch(productRepositoryProvider);
    return repo.getAll().then((r) => r.fold((f) => throw f, (v) => v));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }
}
```

### Lifecycle de `ref`

| Dónde | Usar | Por qué |
|-------|------|---------|
| `build()` | `ref.watch()` | Rebuild automático |
| Callbacks (onPressed, etc.) | `ref.read()` | Lectura puntual, sin subscribe |
| Side effects (snackbar, nav) | `ref.listen()` | Observa sin rebuild |
| Optimización rebuilds | `ref.select()` | Subscribe a un subset |

### Anti-patterns

- ❌ `ref.watch()` fuera de `build()`
- ❌ `ref.read()` dentro de `build()`
- ❌ Navegación desde Notifiers — emitir estado, listener decide
- ❌ Mostrar Dialogs/Snackbars desde Notifiers — idem
- ❌ Providers manuales (`StateNotifierProvider`, `Provider`) — usar `@riverpod` siempre

---

## flutter_hooks

```dart
class LoginScreen extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final isSubmitting = useState(false);
  }
}
```

### Reglas de hooks

- Custom hooks: prefijo `use` (`useDebouncedValue`, `useAsyncAction`)
- **NUNCA** dentro de `if`, `for`, `switch`, callbacks — siempre top-level del `build()`
- Solo en `HookWidget` / `HookConsumerWidget`
- `useEffect` con función de cleanup cuando hay subscriptions
- `useMemoized` para cómputos caros

---

## Repository pattern con fpdart

```dart
// Domain — interface
abstract interface class ProductRepository {
  Future<Either<Failure, List<Product>>> getAll();
  Future<Either<Failure, Product>> getById(String id);
}

// Data — implementation
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remoteDatasource);
  final ProductRemoteDatasource _remoteDatasource;

  @override
  Future<Either<Failure, List<Product>>> getAll() async {
    try {
      final models = await _remoteDatasource.getAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
```

### Reglas

- Repos **NUNCA** hacen `throw` — siempre retornan `Either<Failure, T>`
- Exceptions se capturan en la impl y se convierten en `Failure`
- Interfaces con `abstract interface class` (Dart 3+)

---

## Freezed + sealed Failures

```dart
// Entity
@freezed
sealed class User with _$User {
  const factory User({
    required String id,
    required String name,
    required String email,
  }) = _User;
}

// Failure unions
@freezed
sealed class Failure with _$Failure {
  const factory Failure.server(String message) = ServerFailure;
  const factory Failure.network() = NetworkFailure;
  const factory Failure.notFound() = NotFoundFailure;
}
```

Handling con switch exhaustivo:

```dart
return switch (failure) {
  ServerFailure(:final message) => Text(message),
  NetworkFailure() => const Text('No internet connection'),
  NotFoundFailure() => const Text('Item not found'),
};
```

---

## Template patterns en widgets

### AsyncValue.when

```dart
ref.watch(productsProvider).when(
  data: (products) => ProductList(products: products),
  loading: () => const CircularProgressIndicator(),
  error: (error, stack) => ErrorView(error: error),
);
```

### ref.listen para side effects

```dart
ref.listen(authProvider, (prev, next) {
  if (next is AsyncError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(next.error.toString())),
    );
  }
});
```

---

## Naming conventions del stack

| Kind | Suffix | Ejemplo |
|------|--------|---------|
| Screens | `*Screen` | `LoginScreen`, `ProductDetailScreen` |
| Notifiers | `*Notifier` | `ProductsNotifier`, `AuthNotifier` |
| Repository interface | `*Repository` | `ProductRepository` |
| Repository impl | `*RepositoryImpl` | `ProductRepositoryImpl` |
| Datasources | `*RemoteDatasource`, `*LocalDatasource` | `ProductRemoteDatasource` |
| Models (DTO) | `*Model` | `UserModel`, `ProductModel` |
| Entities (domain) | sin suffix | `User`, `Product` |
| Providers (codegen auto) | `*Provider` | `productRepositoryProvider` |

---

## Codegen workflow

```bash
# One-shot
dart run build_runner build --delete-conflicting-outputs

# Watch durante dev
dart run build_runner watch --delete-conflicting-outputs
```

Regla: al tocar algo con `@freezed` o `@riverpod`, correr build_runner antes de commit.

---

## Analysis options del stack

`analysis_options.yaml` mínimo:

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  strong-mode:
    implicit-casts: false
    implicit-dynamic: false
  errors:
    missing_required_param: error
    missing_return: error
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"

linter:
  rules:
    - always_use_package_imports
    - avoid_dynamic_calls
    - cancel_subscriptions
    - close_sinks
    - prefer_final_locals
    - require_trailing_commas
    - sort_pub_dependencies
    - use_if_null_to_convert_nulls_to_bools
```

> Regla custom respecto a la oficial: **trailing commas obligatorias** (`require_trailing_commas`). Facilita diffs y auto-format.

---

## Env vars

Usar `String.fromEnvironment` siempre, nunca hardcode:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com
# o
flutter run --dart-define-from-file=.env.development
```

```dart
class AppConstants {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );
}
```

---

## Relación con las reglas oficiales

Este archivo **no duplica** lo de `flutter.md`. Si hay conflicto entre ambos:

1. Sobre **stack** (Riverpod, hooks, fpdart, Freezed, codegen, naming) → manda este archivo
2. Sobre **buenas prácticas generales** (null safety, SOLID, testing, arquitectura) → manda `flutter.md` oficial
