import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/theme.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Refresh products
  Future<void> _refresh() async {
    try {
      await ref.refresh(productsProvider.future).then<void>((_) {});
    } catch (_) {
      // Error state is handled by the provider.
    }
  }

  // Local filtering
  List<Product> _filterProducts(List<Product> products, String? category) {
    final query = _query.trim().toLowerCase();

    return products.where((product) {
      final matchesSearch = product.title.toLowerCase().contains(query);

      final matchesCategory = category == null || product.category == category;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);

    return Scaffold(
      body: SafeArea(
        child: products.when(
          loading: _buildLoading,
          error: (error, stackTrace) => _buildError(),
          data: _buildContent,
        ),
      ),
    );
  }

  // Main content
  Widget _buildContent(List<Product> products) {
    final categories = products
        .map((product) => product.category)
        .toSet()
        .toList();

    final selectedCategory = categories.contains(_selectedCategory)
        ? _selectedCategory
        : null;

    final filtered = _filterProducts(products, selectedCategory);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Header and search
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.large,
                children: [_buildHeader(filtered.length), _buildSearch()],
              ),
            ),
          ),

          // Categories
          if (categories.isNotEmpty)
            SliverToBoxAdapter(
              child: _buildCategories(categories, selectedCategory),
            ),

          // Products
          if (filtered.isEmpty)
            SliverFillRemaining(hasScrollBody: false, child: _buildEmpty())
          else
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisExtent: 290,
                  crossAxisSpacing: AppSpacing.medium,
                  mainAxisSpacing: AppSpacing.medium,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final product = filtered[index];

                  return ProductCard(
                    key: ValueKey(product.id),
                    product: product,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // Header
  Widget _buildHeader(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.extraSmall,
      children: [
        Text(
          'Products',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '$count ${count == 1 ? 'product' : 'products'}',
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // Search
  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: (value) {
        setState(() => _query = value);
      },
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: context.colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // Category filters
  Widget _buildCategories(List<String> categories, String? selectedCategory) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Row(
        spacing: AppSpacing.small,
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selectedCategory == null,
            showCheckmark: false,
            onSelected: (_) {
              setState(() => _selectedCategory = null);
            },
          ),
          for (final category in categories)
            ChoiceChip(
              label: Text(category),
              selected: selectedCategory == category,
              showCheckmark: false,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = selected ? category : null;
                });
              },
            ),
        ],
      ),
    );
  }

  // Loading state
  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  // Empty state
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.medium,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: context.colors.onSurfaceVariant,
          ),
          Text(
            AppConfig.enableApi ? 'No products found' : 'API is disabled',
            style: context.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  // Error state
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.large,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: context.colors.error,
            ),
            Text(
              'Unable to load products.',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge,
            ),
            FilledButton.icon(
              onPressed: () => ref.invalidate(productsProvider),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
