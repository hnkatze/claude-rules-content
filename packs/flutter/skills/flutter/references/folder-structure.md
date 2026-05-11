# Estructura de Carpetas — Feature-First Clean Architecture

## Árbol Completo

```
my_app/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                    # MaterialApp/ProviderScope root
│   │   ├── router/
│   │   │   ├── app_router.dart         # GoRouter config
│   │   │   └── app_routes.dart         # Route constants
│   │   └── theme/
│   │       ├── app_theme.dart
│   │       ├── app_colors.dart
│   │       └── app_text_styles.dart
│   │
│   ├── core/
│   │   ├── di/
│   │   │   └── injection.dart          # get_it setup
│   │   ├── errors/
│   │   │   ├── failures.dart           # Sealed class Failure
│   │   │   └── exceptions.dart         # ServerException, etc.
│   │   ├── network/
│   │   │   ├── dio_client.dart
│   │   │   ├── api_endpoints.dart
│   │   │   ├── auth_interceptor.dart
│   │   │   └── network_info.dart
│   │   ├── utils/
│   │   │   ├── extensions/
│   │   │   │   ├── string_extensions.dart
│   │   │   │   ├── context_extensions.dart
│   │   │   │   └── date_extensions.dart
│   │   │   └── validators.dart
│   │   └── constants/
│   │       └── app_constants.dart
│   │
│   ├── shared/
│   │   ├── widgets/
│   │   │   ├── app_button.dart
│   │   │   ├── app_text_field.dart
│   │   │   ├── error_widget.dart
│   │   │   └── loading_overlay.dart
│   │   ├── providers/
│   │   │   ├── auth_provider.dart       # Auth state global
│   │   │   └── locale_provider.dart
│   │   └── hooks/
│   │       ├── use_debounced.dart
│   │       └── use_async_action.dart
│   │
│   └── features/
│       ├── auth/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   ├── auth_remote_datasource.dart
│       │   │   │   └── auth_local_datasource.dart
│       │   │   ├── models/
│       │   │   │   ├── user_model.dart
│       │   │   │   └── user_model.freezed.dart
│       │   │   └── repositories/
│       │   │       └── auth_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   └── user.dart
│       │   │   ├── repositories/
│       │   │   │   └── auth_repository.dart    # interface
│       │   │   └── usecases/                   # opcional
│       │   │       └── login_usecase.dart
│       │   └── presentation/
│       │       ├── screens/
│       │       │   ├── login_screen.dart
│       │       │   └── register_screen.dart
│       │       ├── widgets/
│       │       │   ├── login_form.dart
│       │       │   └── social_login_buttons.dart
│       │       ├── providers/
│       │       │   ├── auth_notifier.dart
│       │       │   └── auth_repository_provider.dart
│       │       └── hooks/
│       │           └── use_login_form.dart
│       │
│       ├── products/
│       │   └── [misma estructura que auth]
│       │
│       └── cart/
│           └── [misma estructura que auth]
│
├── test/
│   ├── features/
│   │   └── products/
│   │       ├── data/
│   │       │   └── repositories/
│   │       │       └── product_repository_test.dart
│   │       ├── domain/
│   │       │   └── usecases/
│   │       └── presentation/
│   │           └── providers/
│   │               └── products_notifier_test.dart
│   └── helpers/
│       ├── test_helpers.dart
│       └── mocks.dart
│
├── integration_test/
│   └── app_test.dart
│
├── pubspec.yaml
├── analysis_options.yaml
└── .env                                # NO commitear — usar --dart-define
```

---

## Convenciones de Naming

| Tipo | Convención | Ejemplo |
|---|---|---|
| Archivos/carpetas | `snake_case` | `product_repository.dart` |
| Clases | `PascalCase` | `ProductRepository` |
| Variables/funciones | `camelCase` | `getProducts` |
| Constantes | `camelCase` o `SCREAMING_SNAKE` | `apiBaseUrl` / `API_BASE_URL` |
| Providers (codegen) | `camelCase + Provider` sufijo auto | `productRepositoryProvider` |
| Screens | `*Screen` | `ProductDetailScreen` |
| Widgets | descriptivo | `ProductCard`, `PriceTag` |
| Notifiers | `*Notifier` | `ProductsNotifier` |
| Repositories | `*Repository` (interface) | `ProductRepository` |
| Implementations | `*RepositoryImpl` | `ProductRepositoryImpl` |
| Datasources | `*RemoteDatasource`, `*LocalDatasource` | |
| Models | `*Model` | `ProductModel` |
| Entities | sin sufijo | `Product` |

---

## main.dart

```dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'app/app.dart';
import 'core/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
```

## app.dart

```dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'My App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
```

---

## Feature-First vs Layer-First

### Feature-First (recomendado para proyectos medianos/grandes)
```
features/
├── auth/         ← todo lo de auth junto
│   ├── data/
│   ├── domain/
│   └── presentation/
└── products/     ← todo lo de products junto
```
**Ventaja**: al trabajar en un feature, todo está en un lugar. Fácil de escalar y eliminar features.

### Layer-First (solo para proyectos muy pequeños)
```
data/
domain/
presentation/
```
**Problema**: cuando tocas `products`, tienes que saltar entre 3 carpetas raíz.

---

## Variables de Entorno

**Nunca** hardcodear keys/URLs. Usar `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

```dart
// core/constants/app_constants.dart
class AppConstants {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );
}
```

Para múltiples entornos, usar `--dart-define-from-file`:

```bash
flutter run --dart-define-from-file=.env.development
```
