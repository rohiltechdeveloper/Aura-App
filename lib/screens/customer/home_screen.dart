import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final products = app.products;
    final categories = app.categories;
    final newArrivals = products.take(6).toList();
    final trending = products.where((p) => p.hasImage).skip(6).take(6).toList();

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(showBack: false, showLogo: true),
          Expanded(
            child: RefreshIndicator(
              color: AuraColors.primary,
              onRefresh: app.refreshProducts,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Editorial Hero Campaign Card
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        height: 360,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AuraColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: AuraBrand.heroImageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) =>
                                  Container(color: AuraColors.surfaceContainer),
                              errorWidget: (_, __, ___) =>
                                  Container(color: AuraColors.surfaceContainer),
                            ),
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color.fromRGBO(40, 35, 38, 0.15),
                                    Color.fromRGBO(40, 35, 38, 0.78),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Text(
                                      AuraBrand.heroBadge.toUpperCase(),
                                      style: AuraTheme.sans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Find Your',
                                    style: AuraTheme.serif(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'Everyday Icon.',
                                    style: AuraTheme.serif(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FontStyle.italic,
                                      color: const Color(0xFFFFCCD2),
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    AuraBrand.heroSubtitle,
                                    style: AuraTheme.sans(
                                      fontSize: 13,
                                      color: Colors.white.withValues(alpha: 0.9),
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  AuraPrimaryButton(
                                    title: 'Explore Collection',
                                    iconRight: Icons.arrow_forward,
                                    onPressed: () => context.push('/products'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. Curated Archives: Category Carousel
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CURATED ARCHIVES',
                                style: AuraTheme.sans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AuraColors.primary,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              Text(
                                'Shop by Category',
                                style: AuraTheme.serif(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => context.go('/categories'),
                            child: Text(
                              'View All ›',
                              style: AuraTheme.sans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AuraColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: 182,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: categories.length,
                        itemBuilder: (_, idx) => CategoryTile(
                          category: categories[idx],
                          horizontal: true,
                        ),
                      ),
                    ),

                    // 3. Editorial New Arrivals
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FESTIVE & DAILY 2026',
                                style: AuraTheme.sans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AuraColors.primary,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              Text(
                                'New Arrivals',
                                style: AuraTheme.serif(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => context.push('/products'),
                            child: Row(
                              children: [
                                Text(
                                  'View Lookbook',
                                  style: AuraTheme.sans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AuraColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward, size: 14),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: app.productsLoading && newArrivals.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: CircularProgressIndicator(color: AuraColors.primary),
                              ),
                            )
                          : ProductGrid(products: newArrivals),
                    ),

                    // 4. Editorial Promo Banner
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AuraColors.primary,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                                const SizedBox(width: 6),
                                Text(
                                  'TAMIL NADU EXPRESS',
                                  style: AuraTheme.sans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Festive Wardrobe Edit',
                              style: AuraTheme.serif(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Complimentary express shipping across Chennai, Coimbatore, Madurai, and all Tamil Nadu districts on orders above ₹999.',
                              style: AuraTheme.sans(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => context.push('/products'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AuraColors.textPrimary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Shop Festive Edit',
                                    style: AuraTheme.sans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward, size: 15),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 5. Trending Now
                    if (trending.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RUNWAY & STREET',
                              style: AuraTheme.sans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AuraColors.primary,
                                letterSpacing: 1.4,
                              ),
                            ),
                            Text(
                              'Trending Now',
                              style: AuraTheme.serif(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ProductGrid(products: trending),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
