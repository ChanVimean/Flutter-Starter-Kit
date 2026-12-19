import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../../core/extensions/context_extension.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const _items = [
    (name: 'Wireless Headphones', price: 89.99, quantity: 1),
    (name: 'Classic Backpack', price: 49.99, quantity: 2),
    (name: 'Running Shoes', price: 69.99, quantity: 1),
  ];

  @override
  Widget build(BuildContext context) {
    final subtotal = _items.fold<double>(
      0,
      (total, item) => total + item.price * item.quantity,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            // Cart items
            for (final item in _items)
              Card.outlined(
                margin: const EdgeInsets.only(bottom: AppSpacing.medium),
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag_outlined),
                  title: Text(item.name),
                  subtitle: Text('Quantity: ${item.quantity}'),
                  trailing: Text(
                    '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                    style: context.textTheme.titleSmall,
                  ),
                ),
              ),

            const SizedBox(height: AppSpacing.large),

            // Subtotal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal', style: context.textTheme.titleMedium),
                Text(
                  '\$${subtotal.toStringAsFixed(2)}',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.extraLarge),

            // Checkout
            const FilledButton(onPressed: null, child: Text('Checkout')),
          ],
        ),
      ),
    );
  }
}
