# Repository Pattern — Referencia Completa

## Tabla de Contenidos
1. [Filosofía](#filosofía)
2. [Interface en Domain Layer](#interface)
3. [Implementación en Data Layer](#implementacion)
4. [Datasources](#datasources)
5. [Modelos vs Entidades](#modelos-vs-entidades)
6. [Manejo de Errores con Either](#either)
7. [Inyección de Dependencias (get_it)](#di)
8. [Caché local](#cache)

---

## Filosofía

```
Presentation → Domain ← Data
                ↑
            Repository (interface)
                ↑
       RepositoryImpl (implementación)
           ↓          ↓
    RemoteDatasource  LocalDatasource
```

**Reglas de Dependencia (Uncle Bob):**
- Domain NO conoce Data ni Presentation
- Data implementa interfaces de Domain
- Presentation solo habla con Domain (a través de providers/notifiers)

---

## Interface (Domain Layer)

```dart
// features/products/domain/repositories/product_repository.dart
import 'package:fpdart/fpdart.dart';
import '../entities/product.dart';
import '../../../../core/errors/failures.dart';

/// Contrato que define las operaciones del dominio.
/// Pure Dart — sin imports de Flutter, Dio, Firebase, etc.
abstract interface class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({
    String? categoryId,
    int page = 1,
  });

  Future<Either<Failure, Product>> getProductById(String id);

  Future<Either<Failure, Product>> createProduct(Product product);

  Future<Either<Failure, Product>> updateProduct(Product product);

  Future<Either<Failure, Unit>> deleteProduct(String id);

  /// Stream para actualizaciones en tiempo real
  Stream<Either<Failure, List<Product>>> watchProducts();
}
```

---

## Implementación (Data Layer)

```dart
// features/products/data/repositories/product_repository_impl.dart
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../datasources/product_local_datasource.dart';
import '../models/product_model.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/network_info.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required this.remoteDatasource,
    required this.localDatasource,
    required this.networkInfo,
  });

  final ProductRemoteDatasource remoteDatasource;
  final ProductLocalDatasource localDatasource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    String? categoryId,
    int page = 1,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final models = await remoteDatasource.getProducts(
          categoryId: categoryId,
          page: page,
        );
        // Cachear resultado
        await localDatasource.cacheProducts(models);
        // Convertir modelos a entidades de dominio
        return Right(models.map((m) => m.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } on UnauthorizedException {
        return const Left(AuthFailure('Sesión expirada'));
      }
    } else {
      // Fallback a caché local
      try {
        final cached = await localDatasource.getCachedProducts();
        if (cached.isEmpty) {
          return const Left(CacheFailure('Sin conexión y sin datos en caché'));
        }
        return Right(cached.map((m) => m.toEntity()).toList());
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    try {
      final model = await remoteDatasource.getProductById(id);
      return Right(model.toEntity());
    } on NotFoundException {
      return const Left(NotFoundFailure('Producto no encontrado'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      await remoteDatasource.deleteProduct(id);
      await localDatasource.removeProduct(id);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Stream<Either<Failure, List<Product>>> watchProducts() {
    return remoteDatasource.watchProducts().map(
      (models) => Right<Failure, List<Product>>(
        models.map((m) => m.toEntity()).toList(),
      ),
    ).handleError(
      (error) => Left<Failure, List<Product>>(
        ServerFailure(error.toString()),
      ),
    );
  }
}
```

---

## Datasources

### Remote Datasource

```dart
// features/products/data/datasources/product_remote_datasource.dart
import 'package:dio/dio.dart';
import '../models/product_model.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';

abstract interface class ProductRemoteDatasource {
  Future<List<ProductModel>> getProducts({String? categoryId, int page = 1});
  Future<ProductModel> getProductById(String id);
  Future<ProductModel> createProduct(ProductModel model);
  Future<void> deleteProduct(String id);
  Stream<List<ProductModel>> watchProducts();
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  const ProductRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<List<ProductModel>> getProducts({
    String? categoryId,
    int page = 1,
  }) async {
    try {
      final response = await dio.get(
        ApiEndpoints.products,
        queryParameters: {
          if (categoryId != null) 'category_id': categoryId,
          'page': page,
          'limit': 20,
        },
      );
      final data = response.data['data'] as List;
      return data.map((json) => ProductModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  void _handleDioError(DioException e) {
    switch (e.response?.statusCode) {
      case 401:
        throw const UnauthorizedException();
      case 404:
        throw const NotFoundException();
      case >= 500:
        throw ServerException(
          e.response?.data?['message'] as String? ?? 'Error del servidor',
        );
      default:
        throw ServerException(e.message ?? 'Error de red');
    }
  }
}
```

### Local Datasource (Hive / SharedPreferences)

```dart
// features/products/data/datasources/product_local_datasource.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';
import '../../../../core/errors/exceptions.dart';

abstract interface class ProductLocalDatasource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
  Future<void> removeProduct(String id);
}

class ProductLocalDatasourceImpl implements ProductLocalDatasource {
  const ProductLocalDatasourceImpl({required this.prefs});

  final SharedPreferences prefs;

  static const _key = 'CACHED_PRODUCTS';

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    final json = jsonEncode(products.map((p) => p.toJson()).toList());
    await prefs.setString(_key, json);
  }

  @override
  Future<List<ProductModel>> getCachedProducts() {
    final json = prefs.getString(_key);
    if (json == null) throw const CacheException('No hay datos en caché');
    final list = jsonDecode(json) as List;
    return Future.value(
      list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  @override
  Future<void> removeProduct(String id) async {
    final cached = await getCachedProducts();
    final updated = cached.where((p) => p.id != id).toList();
    await cacheProducts(updated);
  }
}
```

---

## Modelos vs Entidades

```dart
// ENTIDAD (domain layer) — Pure Dart, inmutable, sin JSON
// features/products/domain/entities/product.dart
import 'package:freezed_annotation/freezed_annotation.dart';
part 'product.freezed.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required double price,
    required String categoryId,
    String? imageUrl,
    @Default(false) bool isAvailable,
  }) = _Product;
}

// MODELO (data layer) — con JSON serialization
// features/products/data/models/product_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/product.dart';
part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
class ProductModel with _$ProductModel {
  const ProductModel._();

  const factory ProductModel({
    required String id,
    required String name,
    required double price,
    @JsonKey(name: 'category_id') required String categoryId,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'is_available') @Default(false) bool isAvailable,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  /// Convierte a entidad de dominio
  Product toEntity() => Product(
        id: id,
        name: name,
        price: price,
        categoryId: categoryId,
        imageUrl: imageUrl,
        isAvailable: isAvailable,
      );

  /// Crea modelo desde entidad (para operaciones de escritura)
  factory ProductModel.fromEntity(Product entity) => ProductModel(
        id: entity.id,
        name: entity.name,
        price: entity.price,
        categoryId: entity.categoryId,
        imageUrl: entity.imageUrl,
        isAvailable: entity.isAvailable,
      );
}
```

---

## Manejo de Errores con Either

```dart
// core/errors/failures.dart
import 'package:freezed_annotation/freezed_annotation.dart';
part 'failures.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const factory Failure.server(String message) = ServerFailure;
  const factory Failure.cache(String message) = CacheFailure;
  const factory Failure.auth(String message) = AuthFailure;
  const factory Failure.notFound(String message) = NotFoundFailure;
  const factory Failure.network() = NetworkFailure;
  const factory Failure.unknown(String message) = UnknownFailure;
}

// Uso en UI con switch exhaustivo
ref.watch(productsNotifierProvider).whenData((products) {
  // ...
});

// O manejar el Either directamente
final result = await productRepository.getProducts();
result.fold(
  (failure) => switch (failure) {
    ServerFailure(:final message) => showError(message),
    AuthFailure() => context.go('/login'),
    NetworkFailure() => showOfflineToast(),
    _ => showError('Algo salió mal'),
  },
  (products) => setState(() => this.products = products),
);
```

---

## Inyección de Dependencias (get_it)

```dart
// core/di/injection.dart
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  sl.registerLazySingleton<Dio>(() => _createDio());

  // Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // Features: Products
  _registerProducts();
}

void _registerProducts() {
  // Datasources
  sl.registerLazySingleton<ProductRemoteDatasource>(
    () => ProductRemoteDatasourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ProductLocalDatasource>(
    () => ProductLocalDatasourceImpl(prefs: sl()),
  );

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDatasource: sl(),
      localDatasource: sl(),
      networkInfo: sl(),
    ),
  );
}

Dio _createDio() {
  final dio = Dio(BaseOptions(
    baseUrl: const String.fromEnvironment('API_BASE_URL'),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));

  dio.interceptors.addAll([
    AuthInterceptor(),
    LogInterceptor(requestBody: true, responseBody: true),
  ]);

  return dio;
}
```

Exponer repositorio como provider para Riverpod:

```dart
// features/products/presentation/providers/product_repository_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/di/injection.dart';
import '../../domain/repositories/product_repository.dart';

part 'product_repository_provider.g.dart';

@Riverpod(keepAlive: true)
ProductRepository productRepository(Ref ref) => sl<ProductRepository>();
```
