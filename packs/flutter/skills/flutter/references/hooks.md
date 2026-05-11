# Flutter Hooks — Referencia Completa

## Tabla de Contenidos
1. [Reglas de los Hooks](#reglas)
2. [Hooks Built-in más usados](#built-in)
3. [HookConsumerWidget (Riverpod + Hooks)](#hookconsumer)
4. [Custom Hooks](#custom-hooks)
5. [Hooks comunes del proyecto](#hooks-proyecto)
6. [Anti-patrones](#anti-patrones)

---

## Reglas

1. **Prefijo `use`** — todos los hooks empiezan con `use`
2. **No condicionales** — nunca llamar hooks dentro de `if`, `for`, o funciones
3. **Solo en HookWidget / HookConsumerWidget** — no en StatelessWidget o callbacks
4. **Un hook = una responsabilidad** — no combinar lógica no relacionada
5. **Extraer a función** cuando la lógica sea reutilizable en más de 1 widget

```dart
// ✅ Correcto
Widget build(BuildContext context) {
  final count = useState(0);
  final controller = useAnimationController(duration: Durations.long1);
  // ...
}

// ❌ Incorrecto — hook condicional
Widget build(BuildContext context) {
  if (condition) {
    final count = useState(0); // ERROR: no llamar hooks condicionalmente
  }
}
```

---

## Hooks Built-in Más Usados

### useState — Estado local simple

```dart
class PasswordField extends HookWidget {
  const PasswordField({super.key});

  @override
  Widget build(BuildContext context) {
    final isVisible = useState(false);

    return TextField(
      obscureText: !isVisible.value,
      decoration: InputDecoration(
        suffixIcon: IconButton(
          icon: Icon(
            isVisible.value ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () => isVisible.value = !isVisible.value,
        ),
      ),
    );
  }
}
```

### useTextEditingController

```dart
Widget build(BuildContext context) {
  final emailController = useTextEditingController();
  final passwordController = useTextEditingController(text: '');

  // Se dispone automáticamente — no necesita dispose manual
  return Column(
    children: [
      TextField(controller: emailController),
      TextField(controller: passwordController, obscureText: true),
    ],
  );
}
```

### useAnimationController

```dart
Widget build(BuildContext context) {
  final controller = useAnimationController(
    duration: const Duration(milliseconds: 300),
    initialValue: 0,
  );

  final animation = useAnimation(
    CurvedAnimation(parent: controller, curve: Curves.easeInOut),
  );

  // controller.forward(), controller.reverse() en callbacks
  return FadeTransition(opacity: controller, child: child);
}
```

### useEffect — Efectos secundarios

```dart
Widget build(BuildContext context) {
  final userId = ref.watch(authProvider.select((s) => s.userId));

  // Se ejecuta cuando cambia userId
  useEffect(() {
    if (userId == null) return null;

    final subscription = someService.subscribe(userId);

    // Cleanup function (equivale a dispose)
    return subscription.cancel;
  }, [userId]); // dependencias

  // Sin dependencias = solo se ejecuta una vez (equivale a initState)
  useEffect(() {
    analyticsService.logScreenView('HomeScreen');
    return null;
  }, const []);
}
```

### useMemoized — Computaciones costosas

```dart
Widget build(BuildContext context) {
  final items = ref.watch(itemsProvider).valueOrNull ?? [];

  // Solo se recalcula cuando cambia items
  final sortedItems = useMemoized(
    () => [...items]..sort((a, b) => a.name.compareTo(b.name)),
    [items],
  );
}
```

### useRef — Referencia mutable sin rebuild

```dart
Widget build(BuildContext context) {
  // Para guardar valores que no deben causar rebuild
  final lastScrollPosition = useRef(0.0);
  final scrollController = useScrollController();

  useEffect(() {
    void listener() {
      lastScrollPosition.value = scrollController.offset;
    }
    scrollController.addListener(listener);
    return () => scrollController.removeListener(listener);
  }, const []);
}
```

### useScrollController / useFocusNode

```dart
Widget build(BuildContext context) {
  final scrollController = useScrollController();
  final searchFocus = useFocusNode();

  useEffect(() {
    // Auto-focus al entrar en pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchFocus.requestFocus();
    });
    return null;
  }, const []);
}
```

---

## HookConsumerWidget (Riverpod + Hooks)

Combinar Riverpod y flutter_hooks. **Usar siempre** cuando se necesitan ambos.

```dart
// ✅ Usar HookConsumerWidget cuando se necesiten hooks + providers
class SearchScreen extends HookConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hooks
    final searchController = useTextEditingController();
    final debouncedQuery = useDebounced(searchController.text, 300);

    // Riverpod
    final searchResults = ref.watch(searchResultsProvider(debouncedQuery));

    return Column(
      children: [
        TextField(
          controller: searchController,
          decoration: const InputDecoration(hintText: 'Buscar...'),
        ),
        searchResults.when(
          data: (results) => ResultsList(results: results),
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }
}
```

---

## Custom Hooks

### Patrón básico (función)

```dart
// Siempre exponer como función, no como clase directamente
T useDebounced<T>(T value, int milliseconds) {
  final state = useState(value);

  useEffect(() {
    final timer = Timer(
      Duration(milliseconds: milliseconds),
      () => state.value = value,
    );
    return timer.cancel;
  }, [value]);

  return state.value;
}
```

### Hook con múltiples retornos

```dart
typedef FormState = ({
  TextEditingController emailController,
  TextEditingController passwordController,
  ValueNotifier<bool> isPasswordVisible,
  ValueNotifier<bool> isSubmitting,
  bool isValid,
});

FormState useLoginForm() {
  final emailController = useTextEditingController();
  final passwordController = useTextEditingController();
  final isPasswordVisible = useState(false);
  final isSubmitting = useState(false);

  // Recalcular validez cuando cambian los campos
  final isValid = useMemoized(() {
    final email = emailController.text;
    final password = passwordController.text;
    return email.contains('@') && password.length >= 6;
  }, [emailController.text, passwordController.text]);

  // Escuchar cambios para triggear rebuild
  useListenable(emailController);
  useListenable(passwordController);

  return (
    emailController: emailController,
    passwordController: passwordController,
    isPasswordVisible: isPasswordVisible,
    isSubmitting: isSubmitting,
    isValid: isValid,
  );
}

// Uso
class LoginScreen extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = useLoginForm();

    return Column(
      children: [
        TextField(controller: form.emailController),
        TextField(
          controller: form.passwordController,
          obscureText: !form.isPasswordVisible.value,
        ),
        ElevatedButton(
          onPressed: form.isValid && !form.isSubmitting.value
              ? () => ref.read(authNotifierProvider.notifier).login(
                    form.emailController.text,
                    form.passwordController.text,
                  )
              : null,
          child: const Text('Iniciar Sesión'),
        ),
      ],
    );
  }
}
```

---

## Hooks Comunes del Proyecto

### usePagination

```dart
typedef PaginationState<T> = ({
  List<T> items,
  bool isLoadingMore,
  bool hasMore,
  VoidCallback loadMore,
});

PaginationState<T> usePagination<T>({
  required Future<List<T>> Function(int page) fetcher,
  int initialPage = 1,
}) {
  final items = useState<List<T>>([]);
  final page = useState(initialPage);
  final isLoading = useState(false);
  final hasMore = useState(true);

  Future<void> loadMore() async {
    if (isLoading.value || !hasMore.value) return;
    isLoading.value = true;
    try {
      final newItems = await fetcher(page.value);
      if (newItems.isEmpty) {
        hasMore.value = false;
      } else {
        items.value = [...items.value, ...newItems];
        page.value++;
      }
    } finally {
      isLoading.value = false;
    }
  }

  useEffect(() {
    loadMore();
    return null;
  }, const []);

  return (
    items: items.value,
    isLoadingMore: isLoading.value,
    hasMore: hasMore.value,
    loadMore: loadMore,
  );
}
```

### useAsyncAction

```dart
// Encapsula una acción async con loading/error state
typedef AsyncActionState<T> = ({
  Future<void> Function(T input) execute,
  bool isLoading,
  Object? error,
});

AsyncActionState<T> useAsyncAction<T>(
  Future<void> Function(T input) action,
) {
  final isLoading = useState(false);
  final error = useState<Object?>(null);

  Future<void> execute(T input) async {
    if (isLoading.value) return;
    isLoading.value = true;
    error.value = null;
    try {
      await action(input);
    } catch (e) {
      error.value = e;
    } finally {
      isLoading.value = false;
    }
  }

  return (
    execute: execute,
    isLoading: isLoading.value,
    error: error.value,
  );
}
```

### useOnMount / useOnUnmount

```dart
void useOnMount(VoidCallback callback) {
  useEffect(() {
    callback();
    return null;
  }, const []);
}

void useOnUnmount(VoidCallback callback) {
  useEffect(() => callback, const []);
}
```

---

## Anti-patrones

### ❌ Hook con demasiadas responsabilidades

```dart
// MAL: un hook que hace demasiado
SomeMegaState useMegaHook() {
  final user = useState<User?>(null);
  final products = useState<List<Product>>([]);
  final cart = useState<Cart>(Cart.empty());
  final notifications = useState<List<Notification>>([]);
  // ... 50 líneas más
}

// BIEN: separar por responsabilidad
UserState useCurrentUser() { ... }
CartState useCart() { ... }
```

### ❌ Usar hooks fuera de build()

```dart
// MAL
class MyWidget extends HookWidget {
  void _doSomething() {
    final state = useState(0); // ❌ No permitido fuera de build
  }
}
```

### ❌ Recrear objetos en cada build sin useMemoized

```dart
// MAL: se recrea en cada rebuild
Widget build(BuildContext context) {
  final items = ref.watch(itemsProvider).valueOrNull ?? [];
  final options = SearchOptions(items: items, maxResults: 10); // ❌

  return SearchWidget(options: options);
}

// BIEN
Widget build(BuildContext context) {
  final items = ref.watch(itemsProvider).valueOrNull ?? [];
  final options = useMemoized(
    () => SearchOptions(items: items, maxResults: 10),
    [items],
  );
}
```
