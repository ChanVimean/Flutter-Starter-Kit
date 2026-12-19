import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../../core/extensions/context_extension.dart';

class DiscoveryScreen extends StatelessWidget {
  const DiscoveryScreen({super.key});

  static const _categories = [
    (label: 'Electronics', icon: Icons.devices_outlined),
    (label: 'Fashion', icon: Icons.checkroom_outlined),
    (label: 'Furniture', icon: Icons.chair_outlined),
    (label: 'Sports', icon: Icons.sports_basketball_outlined),
    (label: 'Beauty', icon: Icons.spa_outlined),
    (label: 'Accessories', icon: Icons.watch_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discovery')),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.medium,
            mainAxisSpacing: AppSpacing.medium,
            childAspectRatio: 1.3,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];

            return Card.outlined(
              margin: EdgeInsets.zero,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.medium,
                children: [
                  Icon(category.icon, size: 36, color: context.colors.primary),
                  Text(category.label, style: context.textTheme.titleSmall),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
