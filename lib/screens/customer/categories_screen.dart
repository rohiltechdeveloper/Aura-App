import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/category_tile.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<AppProvider>().categories;
    final heroCategory = categories.firstWhere(
      (c) => c.image != null,
      orElse: () => categories.first,
    );

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(title: 'Aura Collections', showBack: false, showLogo: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CONTEMPORARY & FESTIVE',
                    style: AuraTheme.sans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'All Categories',
                    style: AuraTheme.serif(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Explore our 10 curated collections designed for Indian silhouettes, festive elegance, and everyday comfort.',
                    style: AuraTheme.sans(
                      fontSize: 13,
                      color: AuraColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Featured Hero Category Card
                  GestureDetector(
                    onTap: () => context.push(
                      '/products?categoryId=${Uri.encodeComponent(heroCategory.slug)}&title=${Uri.encodeComponent(heroCategory.name)}',
                    ),
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AuraColors.border),
                        color: AuraColors.surfaceContainer,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (heroCategory.image != null)
                            CachedNetworkImage(
                              imageUrl: heroCategory.image!,
                              fit: BoxFit.cover,
                            ),
                          Container(
                            color: const Color.fromRGBO(40, 35, 38, 0.45),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AuraColors.primary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'FEATURED COLLECTION',
                                    style: AuraTheme.sans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  heroCategory.name,
                                  style: AuraTheme.serif(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '${heroCategory.itemCount} Designs Available ›',
                                  style: AuraTheme.sans(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Categories 2-column grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (_, idx) => CategoryTile(category: categories[idx]),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    'Subcategory Highlights',
                    style: AuraTheme.serif(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _SubcatGroup(
                    label: 'Dresses',
                    items: const [
                      ('Casual Dresses', 'casual-dresses', 'dresses'),
                      ('Maxi Dresses', 'maxi-dresses', 'dresses'),
                      ('Floral Dresses', 'floral-dresses', 'dresses'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SubcatGroup(
                    label: 'Bottomwear',
                    items: const [
                      ('Leggings', 'leggings', 'bottomwear'),
                      ('Palazzo', 'palazzo', 'bottomwear'),
                    ],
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

class _SubcatGroup extends StatelessWidget {
  final String label;
  final List<(String, String, String)> items;

  const _SubcatGroup({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AuraTheme.sans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AuraColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((sub) {
            return GestureDetector(
              onTap: () => context.push(
                '/products?categoryId=${Uri.encodeComponent(sub.$3)}&subcategoryId=${Uri.encodeComponent(sub.$2)}&title=${Uri.encodeComponent(sub.$1)}',
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AuraColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AuraColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      sub.$1,
                      style: AuraTheme.sans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 14, color: AuraColors.primary),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
