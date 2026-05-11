# Flutter Folder Structure — Feature-First Clean Architecture

## Standard Structure

```
my_app/
├── lib/
│   ├── main.dart
│   ├── app/                            # App shell
│   │   ├── app.dart                    # MaterialApp/ProviderScope root
│   │   ├── router/
│   │   │   ├── app_router.dart         # GoRouter config
│   │   │   └── app_routes.dart         # Route constants
│   │   └── theme/
│   │       ├── app_theme.dart
│   │       ├── app_colors.dart
│   │       └── app_text_styles.dart
│   │
│   ├── core/                           # App-wide singletons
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
│   ├── shared/                         # Reusable across features
│   │   ├── widgets/
│   │   │   ├── app_button.dart
│   │   │   ├── app_text_field.dart
│   │   │   ├── error_widget.dart
│   │   │   └── loading_overlay.dart
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   └── locale_provider.dart
│   │   └── hooks/
│   │       ├── use_debounced.dart
│   │       └── use_async_action.dart
│   │
│   └── features/                       # Feature modules (isolated)
│       ├── auth/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   ├── auth_remote_datasource.dart
│       │   │   │   └── auth_local_datasource.dart
│       │   │   ├── models/
│       │   │   │   └── user_model.dart
│       │   │   └── repositories/
│       │   │       └── auth_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   └── user.dart
│       │   │   ├── repositories/
│       │   │   │   └── auth_repository.dart
│       │   │   └── usecases/           # Optional, for complex logic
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
│       │   └── [same structure as auth]
│       │
│       └── cart/
│           └── [same structure as auth]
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
└── .env                                # NOT committed — use --dart-define
```

## Feature Module Structure

Each feature follows Clean Architecture layers:

```
features/auth/
├── data/                               # External world
│   ├── datasources/                    # API calls, local storage
│   │   ├── auth_remote_datasource.dart
│   │   └── auth_local_datasource.dart
│   ├── models/                         # DTOs with fromJson/toJson
│   │   └── user_model.dart
│   └── repositories/                   # Interface implementations
│       └── auth_repository_impl.dart
│
├── domain/                             # Pure Dart, no dependencies
│   ├── entities/                       # Business objects
│   │   └── user.dart
│   ├── repositories/                   # Abstract interfaces
│   │   └── auth_repository.dart
│   └── usecases/                       # Optional, complex logic
│       └── login_usecase.dart
│
└── presentation/                       # UI layer
    ├── screens/                        # Full pages (routable)
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── widgets/                        # Feature-specific widgets
    │   └── login_form.dart
    ├── providers/                      # Riverpod notifiers
    │   └── auth_notifier.dart
    └── hooks/                          # Feature-specific hooks
        └── use_login_form.dart
```

## Folder Purposes

### `app/`
- MaterialApp configuration
- GoRouter setup
- Theme definitions
- **App shell — no business logic**

### `core/`
- Dependency injection (get_it)
- Error types (Failure, Exception)
- Network client (Dio, interceptors)
- Extensions, validators, constants
- **Imported by features as needed**

### `shared/`
- Reusable widgets (buttons, inputs, overlays)
- Global providers (auth state, locale)
- Shared hooks (debounce, async actions)
- **Cross-feature reusable code**

### `features/`
- Self-contained feature modules
- Each feature has data/domain/presentation layers
- **Isolated — minimal cross-feature dependencies**

## Naming Within Folders

| Folder | File Pattern | Class Pattern |
|--------|-------------|---------------|
| `screens/` | `login_screen.dart` | `LoginScreen` |
| `widgets/` | `product_card.dart` | `ProductCard` |
| `providers/` | `auth_notifier.dart` | `AuthNotifier` |
| `hooks/` | `use_login_form.dart` | `useLoginForm` (function) |
| `models/` | `user_model.dart` | `UserModel` |
| `entities/` | `user.dart` | `User` |
| `repositories/` | `auth_repository.dart` | `AuthRepository` (interface) |
| `datasources/` | `auth_remote_datasource.dart` | `AuthRemoteDatasource` |

## Dependency Rules (Uncle Bob)

```
Presentation → Domain ← Data
                ↑
          Repository (interface)
                ↑
       RepositoryImpl (implementation)
           ↓          ↓
    RemoteDatasource  LocalDatasource
```

- **Domain** does NOT know about Data or Presentation
- **Data** implements interfaces defined in Domain
- **Presentation** only talks to Domain (through providers/notifiers)
- Features should NOT import from other features directly

## main.dart

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const ProviderScope(child: App()));
}
```

## app.dart

```dart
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

## Route Organization

```dart
// app/router/app_router.dart
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/products',
          builder: (context, state) => const ProductListScreen(),
        ),
        GoRoute(
          path: '/products/:id',
          builder: (context, state) => ProductDetailScreen(
            id: state.pathParameters['id']!,
          ),
        ),
      ],
    ),
  ],
);
```

## Environment Variables

```dart
// NEVER hardcode keys/URLs
// Use --dart-define:
// flutter run --dart-define=API_BASE_URL=https://api.example.com

class AppConstants {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );
}

// For multiple environments:
// flutter run --dart-define-from-file=.env.development
```

## Best Practices

1. **Feature-first** — Keep data/domain/presentation together per feature
2. **Feature isolation** — Features should not import from other features
3. **Pure domain** — Domain layer has zero Flutter/framework imports
4. **Colocation** — Tests mirror the lib/ structure
5. **Flat when possible** — Don't nest more than 4 levels deep
6. **One widget per file** — Except private helper widgets
