import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/product_service.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _quickCategories = [
    ('Kurta Sets', 'kurta-sets'),
    ('Tops', 'tops'),
    ('Office Wear', 'office-wear'),
    ('College Wear', 'college-wear'),
    ('Dresses', 'dresses'),
    ('Bottomwear', 'bottomwear'),
    ('Shawls', 'shawls'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<AppProvider>().products;
    final results = ProductService.searchProducts(products, _query);

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(title: 'Search Catalog', showBack: true, showLogo: false),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AuraColors.surface,
              border: Border(bottom: BorderSide(color: AuraColors.border)),
            ),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AuraColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: AuraColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search kurtas, dresses, tops, fabrics, SKU...',
                        hintStyle: AuraTheme.sans(fontSize: 13, color: AuraColors.textMuted),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      child: const Icon(Icons.close, size: 18, color: AuraColors.textSecondary),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _query.trim().isEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Browse by Collection',
                          style: AuraTheme.serif(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _quickCategories.map((c) {
                            return GestureDetector(
                              onTap: () => context.push(
                                '/products?categoryId=${Uri.encodeComponent(c.$2)}&title=${Uri.encodeComponent(c.$1)}',
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 9),
                                decoration: BoxDecoration(
                                  color: AuraColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: AuraColors.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.local_offer_outlined,
                                        size: 13, color: AuraColors.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      c.$1,
                                      style: AuraTheme.sans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.auto_awesome,
                                  size: 22, color: AuraColors.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Live Firebase Catalog',
                                      style: AuraTheme.sans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${products.length} authentic handcrafted creations ready for express delivery in Tamil Nadu.',
                                      style: AuraTheme.sans(
                                        fontSize: 12,
                                        color: AuraColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Found ${results.length} ${results.length == 1 ? 'creation' : 'creations'} for "$_query"',
                          style: AuraTheme.sans(
                            fontSize: 13,
                            color: AuraColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ProductGrid(
                          products: results,
                          emptyMessage:
                              'No garments matched "$_query". Try searching for tops, kurtas, or colors.',
                          onResetFilters: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
