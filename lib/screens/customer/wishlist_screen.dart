import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';
import '../../widgets/brand_header.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final savedProducts =
        app.products.where((p) => app.wishlistIds.contains(p.id)).toList();
    final priceFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(title: 'Saved Pieces', showBack: false, showLogo: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRIVATE WISHLIST',
                            style: AuraTheme.sans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AuraColors.primary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            'Archival Selection',
                            style: AuraTheme.serif(fontSize: 22, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Text(
                        '${savedProducts.length} Saved',
                        style: AuraTheme.sans(
                          fontSize: 12,
                          color: AuraColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (savedProducts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                      decoration: BoxDecoration(
                        color: AuraColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AuraColors.border),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AuraColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.favorite_border,
                                size: 30, color: AuraColors.primary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your Wishlist is Empty',
                            style: AuraTheme.serif(fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Save your favorite tailored silhouettes and lookbook pieces to review anytime.',
                            textAlign: TextAlign.center,
                            style: AuraTheme.sans(
                              fontSize: 13,
                              color: AuraColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          AuraPrimaryButton(
                            title: 'Explore Collection',
                            onPressed: () => context.push('/products'),
                          ),
                        ],
                      ),
                    )
                  else
                    ...savedProducts.map((product) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => context.push('/product/${product.id}'),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 84,
                                    height: 106,
                                    child: product.primaryImage != null
                                        ? CachedNetworkImage(
                                            imageUrl: product.primaryImage!,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(color: AuraColors.surfaceContainer),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.category.toUpperCase(),
                                      style: AuraTheme.sans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AuraColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AuraTheme.serif(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      priceFormat.format(product.price),
                                      style: AuraTheme.sans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              app.addToCart(product, quantity: 1);
                                              app.toggleWishlist(product.id);
                                            },
                                            icon: const Icon(Icons.shopping_bag_outlined,
                                                size: 15),
                                            label: const Text('Move to Bag'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AuraColors.primary,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              padding: const EdgeInsets.symmetric(
                                                  vertical: 8),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          onPressed: () => app.toggleWishlist(product.id),
                                          icon: const Icon(Icons.delete_outline,
                                              color: AuraColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
