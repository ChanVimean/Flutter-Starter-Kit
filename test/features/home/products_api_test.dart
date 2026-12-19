import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter_kit/core/core.dart';
import 'package:flutter_starter_kit/features/home/presentation/providers/product_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Products API', () {
    test('Fetch real products from Fake Store API', () async {
      // Validate environment
      AppConfig.validate();

      expect(AppConfig.enableApi, isTrue);

      // Initialize Riverpod
      final container = ProviderContainer.test();

      // Fetch products
      final products = await container.read(productsProvider.future);

      // Validate response
      expect(products, isNotEmpty);

      for (final product in products) {
        expect(product.id, greaterThan(0));
        expect(product.title, isNotEmpty);
        expect(product.price, greaterThanOrEqualTo(0));
        expect(product.category, isNotEmpty);
      }

      // Preview results
      debugPrint('Total products: ${products.length}');

      for (final product in products.take(5)) {
        debugPrint('------------------------------');
        debugPrint('ID: ${product.id}');
        debugPrint('Title: ${product.title}');
        debugPrint('Price: \$${product.price}');
        debugPrint('Category: ${product.category}');
        debugPrint('Rating: ${product.rating}');
      }
    }, skip: !const bool.fromEnvironment('RUN_LIVE_TESTS'));
  });
}
