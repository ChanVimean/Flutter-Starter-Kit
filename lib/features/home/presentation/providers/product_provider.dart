import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/product.dart';
import '../../domain/repository/product_repository.dart';

// Repository contract
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  throw UnimplementedError('ProductRepository has not been injected.');
});

// Products state
final productsProvider = FutureProvider<List<Product>>((ref) {
  if (!AppConfig.enableApi) {
    return const <Product>[];
  }

  final repository = ref.watch(productRepositoryProvider);

  return repository.getProducts();
}, retry: (retryCount, error) => null);
