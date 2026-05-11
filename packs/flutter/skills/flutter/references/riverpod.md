# Riverpod 3.x — Referencia Completa

## Tabla de Contenidos
1. [Tipos de Provider](#tipos-de-provider)
2. [Code Generation (recomendado)](#code-generation)
3. [AsyncNotifier](#asyncnotifier)
4. [ref: watch / read / listen / select](#ref)
5. [Lifecycle y autoDispose](#lifecycle)
6. [Family providers](#family)
7. [Overrides para testing](#testing)
8. [Anti-patrones](#anti-patrones)

---

## Tipos de Provider

| Provider | Usar cuando... |
|---|---|
| `@riverpod` function | Estado simple, derivado, sin mutación |
| `Notifier` | Estado sincrónico mutable con métodos |
| `AsyncNotifier` | Estado async (fetch + mutación) |
| `StreamNotifier` | Estado basado en Stream |

**Regla**: Con code generation, siempre preferir `AsyncNotifier` sobre `FutureProvider + StateNotifier` combinados.

---

## Code Generation

Forma recomendada desde Riverpod 2.x — reduce boilerplate y errores de tipado.

```dart
// features/products/presentation/providers/products_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

part 'products_provider.g.dart';

// Provider simple (solo lectura)
@riverpod
ProductRepository productRepository(Ref ref) {
  return ref.watch(productRepositoryProvider); // inyectado via get_it o override
}

// AsyncNotifier para fetch + mutación
@riverpod
class ProductsNotifier extends _$ProductsNotifier {
  @override
  Future<List<Product>> build() async {
    return _fetchProducts();
  }

  Future<List<Product>> _fetchProducts() {
    final repo = ref.read(productRepositoryProvider);
    return repo.getProducts().fold(
      (failure) => throw failure,
      (products) => products,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchProducts);
  }

  Future<void> deleteProduct(String id) async {
    final repo = ref.read(productRepositoryProvider);
    await repo.deleteProduct(id);
    ref.invalidateSelf(); // re-fetch
  }
}
```

---

## AsyncNotifier

Reemplaza el patrón `FutureProvider` + `StateNotifier`. Siempre preferirlo.

```dart
@riverpod
class OrderDetailNotifier extends _$OrderDetailNotifier {
  // build() es el "estado inicial" — se llama automáticamente
  @override
  Future<Order> build(String orderId) async {
    // ref.watch aquí crea dependencias reactivas
    final repo = ref.watch(orderRepositoryProvider);
    final result = await repo.getOrder(orderId);
    return result.fold(
      (failure) => throw AppException(failure.message),
      (order) => order,
    );
  }

  // Método para actualizar estado manualmente
  Future<void> cancelOrder() async {
    // Guardar estado anterior para rollback
    final previousState = state;
    state = const AsyncLoading();

    final repo = ref.read(orderRepositoryProvider);
    final result = await repo.cancelOrder(
      state.valueOrNull?.id ?? '',
    );

    result.fold(
      (failure) {
        state = AsyncError(failure, StackTrace.current);
        // O hacer rollback: state = previousState;
      },
      (updatedOrder) => state = AsyncData(updatedOrder),
    );
  }
}
```

Consumir en widget:

```dart
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({required this.orderId, super.key});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailNotifierProvider(orderId));

    return orderAsync.when(
      data: (order) => OrderDetailBody(order: order),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => ErrorWidget(error.toString()),
    );
  }
}
```

---

## ref

### ref.watch() — Solo en build()
```dart
// ✅ Correcto: dentro de build
@override
Widget build(BuildContext context, WidgetRef ref) {
  final products = ref.watch(productsNotifierProvider);
}

// ❌ Incorrecto: fuera de build
void onPressed() {
  ref.watch(productsNotifierProvider); // No hacer esto
}
```

### ref.read() — Dentro de callbacks
```dart
void onAddToCart(Product product) {
  ref.read(cartNotifierProvider.notifier).addItem(product);
}
```

### ref.listen() — Efectos secundarios en UI
```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  // Escuchar cambios y reaccionar SIN reconstruir widget
  ref.listen<AsyncValue<Order>>(
    orderDetailNotifierProvider(orderId),
    (previous, next) {
      next.whenOrNull(
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        },
      );
    },
  );
  // ...
}
```

### ref.select() — Minimizar rebuilds
```dart
// Solo reconstruye cuando cambia isLoading, no cuando cambian los datos
final isLoading = ref.watch(
  productsNotifierProvider.select((state) => state.isLoading),
);
```

---

## Lifecycle y autoDispose

```dart
// autoDispose: el provider se destruye cuando no tiene listeners
@riverpod  // equivale a autoDispose: true por defecto en 3.x con codegen
class SearchNotifier extends _$SearchNotifier {
  @override
  List<Result> build() => [];
}

// keepAlive: mantener vivo aunque no tenga listeners
@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() => const AuthState.unauthenticated();
}

// onDispose: limpiar recursos
@riverpod
Stream<List<Message>> chatMessages(Ref ref, String chatId) {
  final subscription = FirebaseFirestore.instance
      .collection('chats/$chatId/messages')
      .snapshots();

  ref.onDispose(() {
    // cleanup si fuera necesario
  });

  return subscription.map((snap) => snap.docs.map(Message.fromDoc).toList());
}
```

---

## Family

```dart
// Con code generation, los parámetros son argumentos de build()
@riverpod
class UserProfileNotifier extends _$UserProfileNotifier {
  @override
  Future<UserProfile> build(String userId) async {
    return ref.watch(userRepositoryProvider).getProfile(userId);
  }
}

// Consumir
ref.watch(userProfileNotifierProvider('user-123'));
```

Para familias complejas (múltiples params), usar `@freezed`:

```dart
@freezed
class ProductFilter with _$ProductFilter {
  const factory ProductFilter({
    required String categoryId,
    String? searchQuery,
    int page = 1,
  }) = _ProductFilter;
}

@riverpod
Future<List<Product>> filteredProducts(Ref ref, ProductFilter filter) {
  return ref.watch(productRepositoryProvider).getProducts(filter);
}
```

---

## Overrides para Testing

```dart
void main() {
  test('products loads correctly', () async {
    final mockRepo = MockProductRepository();
    when(() => mockRepo.getProducts()).thenAnswer(
      (_) async => Right([mockProduct]),
    );

    final container = ProviderContainer(
      overrides: [
        productRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(
      productsNotifierProvider.future,
    );
    expect(state, [mockProduct]);
  });
}
```

---

## Anti-patrones

### ❌ Navegar desde un Notifier
```dart
// MAL: el notifier no debe saber de navegación
class AuthNotifier extends _$AuthNotifier {
  Future<void> login(String email, String pass) async {
    await _repo.login(email, pass);
    GoRouter.of(context).go('/home'); // ❌ No acceso a context
  }
}

// BIEN: escuchar en UI con ref.listen
ref.listen(authNotifierProvider, (_, next) {
  if (next is AsyncData && next.value.isAuthenticated) {
    context.go('/home');
  }
});
```

### ❌ Usar ref.watch en callbacks
```dart
// MAL
ElevatedButton(
  onPressed: () {
    final cart = ref.watch(cartProvider); // ❌
    cart.addItem(product);
  },
)
// BIEN: ref.read en callbacks
ElevatedButton(
  onPressed: () => ref.read(cartProvider.notifier).addItem(product),
)
```

### ❌ Estado UI en providers globales
```dart
// MAL: estado efímero de un TextField en un provider global
@Riverpod(keepAlive: true)
class SearchQueryNotifier ... // ❌ debería ser local/autoDispose

// BIEN: autoDispose (default con codegen en Riverpod 3.x)
@riverpod
class SearchQueryNotifier ...
```

### ❌ Lógica de negocio en widgets
```dart
// MAL
Widget build(BuildContext context, WidgetRef ref) {
  final products = ref.watch(productsProvider).valueOrNull ?? [];
  final filtered = products.where((p) => p.price > 100).toList(); // ❌
  // ...
}

// BIEN: en el notifier o en un provider derivado
@riverpod
List<Product> expensiveProducts(Ref ref) {
  final products = ref.watch(productsNotifierProvider).valueOrNull ?? [];
  return products.where((p) => p.price > 100).toList();
}
```
