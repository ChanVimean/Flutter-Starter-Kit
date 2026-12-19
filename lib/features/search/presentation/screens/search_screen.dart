import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../../core/extensions/context_extension.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  static const _suggestions = [
    'Headphones',
    'Backpack',
    'Running shoes',
    'Smartwatch',
    'Accessories',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            TextField(
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: context.colors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionSpacing),
            Text('Popular searches', style: context.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.small),
            for (final suggestion in _suggestions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.trending_up_rounded),
                title: Text(suggestion),
              ),
          ],
        ),
      ),
    );
  }
}
