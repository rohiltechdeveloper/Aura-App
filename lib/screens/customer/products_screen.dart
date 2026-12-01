import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/category_service.dart';
import '../../services/product_service.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  final String? categoryId;
  final String? subcategoryId;
  final String? title;

  const ProductsScreen({
    super.key,
    this.categoryId,
    this.subcategoryId,
    this.title,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late String _activeSubcategory;
  String _activeSort = 'featured';
  String _selectedSize = 'all';
  String _selectedColor = 'all';

  @override
  void initState() {
    super.initState();
    _activeSubcategory = widget.subcategoryId ?? 'all';
  }

  void _resetFilters() {
    setState(() {
      _selectedSize = 'all';
      _selectedColor = 'all';
      _activeSort = 'featured';
      _activeSubcategory = 'all';
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final categoryMeta = CategoryService.getCategoryBySlug(widget.categoryId);
    final displayTitle = widget.title ?? categoryMeta?.name ?? 'All Collections';

    final filtered = ProductService.filterProducts(
      allProducts: app.products,
      categorySlug: widget.categoryId,
      subcategorySlug: _activeSubcategory,
      size: _selectedSize,
      color: _selectedColor,
      sort: _activeSort,
    );

    final availableSizes = <String>{};
    final availableColors = <String>{};
    for (final p in app.products) {
      availableSizes.addAll(p.sizes);
      availableColors.addAll(p.colors.map((c) => c.name));
    }

    final activeFilterCount =
        (_selectedSize != 'all' ? 1 : 0) +
        (_selectedColor != 'all' ? 1 : 0) +
        (_activeSort != 'featured' ? 1 : 0);

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          BrandHeader(title: displayTitle, showBack: true, showLogo: false),
          Expanded(
            child: RefreshIndicator(
              color: AuraColors.primary,
              onRefresh: app.refreshProducts,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'AURA TAMIL NADU EDIT',
                          style: AuraTheme.sans(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AuraColors.primary,
                            letterSpacing: 1.4,
                          ),
                        ),
                        Text(
                          '${filtered.length} Designs',
                          style: AuraTheme.sans(
                            fontSize: 12,
                            color: AuraColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayTitle,
                      style: AuraTheme.serif(fontSize: 26, fontWeight: FontWeight.w700),
                    ),
                    if (categoryMeta != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        categoryMeta.description,
                        style: AuraTheme.sans(
                          fontSize: 13,
                          color: AuraColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),

                    // Subcategory Tabs
                    if (categoryMeta != null && categoryMeta.subcategories.isNotEmpty) ...[
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _SubcatChip(
                              label: 'All ${categoryMeta.name}',
                              active: _activeSubcategory == 'all',
                              onTap: () => setState(() => _activeSubcategory = 'all'),
                            ),
                            ...categoryMeta.subcategories.map(
                              (sub) => _SubcatChip(
                                label: sub.name,
                                active: _activeSubcategory == sub.slug,
                                onTap: () => setState(() => _activeSubcategory = sub.slug),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Filter & Sort Ribbon
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          GestureDetector(
                            onTap: () => _openFilterSheet(
                              context,
                              availableSizes.toList(),
                              availableColors.toList(),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: activeFilterCount > 0
                                    ? AuraColors.primaryLight
                                    : AuraColors.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: activeFilterCount > 0
                                      ? AuraColors.primary
                                      : AuraColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.tune,
                                    size: 15,
                                    color: activeFilterCount > 0
                                        ? AuraColors.primary
                                        : AuraColors.textPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Filter${activeFilterCount > 0 ? ' ($activeFilterCount)' : ''}',
                                    style: AuraTheme.sans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: activeFilterCount > 0
                                          ? AuraColors.primary
                                          : AuraColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_activeSort == 'featured') {
                                  _activeSort = 'price-asc';
                                } else if (_activeSort == 'price-asc') {
                                  _activeSort = 'price-desc';
                                } else if (_activeSort == 'price-desc') {
                                  _activeSort = 'newest';
                                } else {
                                  _activeSort = 'featured';
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: _activeSort != 'featured'
                                    ? AuraColors.primaryLight
                                    : AuraColors.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _activeSort != 'featured'
                                      ? AuraColors.primary
                                      : AuraColors.border,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Sort: ${_sortLabel(_activeSort)}',
                                style: AuraTheme.sans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _activeSort != 'featured'
                                      ? AuraColors.primary
                                      : AuraColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    ProductGrid(
                      products: filtered,
                      emptyMessage: 'No garments match the current filters.',
                      onResetFilters: _resetFilters,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(String sort) {
    switch (sort) {
      case 'price-asc':
        return 'Price: Low-High';
      case 'price-desc':
        return 'Price: High-Low';
      case 'newest':
        return 'Newest';
      default:
        return 'Featured';
    }
  }

  void _openFilterSheet(
    BuildContext context,
    List<String> sizes,
    List<String> colors,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AuraColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Filter Pieces', style: AuraTheme.serif(fontSize: 20)),
                        TextButton(
                          onPressed: () {
                            _resetFilters();
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            'Reset All',
                            style: AuraTheme.sans(
                              color: AuraColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (sizes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text('Size', style: AuraTheme.sans(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['all', ...sizes].map((s) {
                          final active = _selectedSize == s;
                          return ChoiceChip(
                            label: Text(s == 'all' ? 'All Sizes' : s),
                            selected: active,
                            selectedColor: AuraColors.primaryLight,
                            onSelected: (_) {
                              setState(() => _selectedSize = s);
                              setSheetState(() {});
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    if (colors.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Color', style: AuraTheme.sans(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['all', ...colors].map((c) {
                          final active = _selectedColor == c;
                          return ChoiceChip(
                            label: Text(c == 'all' ? 'All Colors' : c),
                            selected: active,
                            selectedColor: AuraColors.primaryLight,
                            onSelected: (_) {
                              setState(() => _selectedColor = c);
                              setSheetState(() {});
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SubcatChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SubcatChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AuraColors.primary : AuraColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? AuraColors.primary : AuraColors.border,
          ),
        ),
        child: Text(
          label,
          style: AuraTheme.sans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AuraColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
