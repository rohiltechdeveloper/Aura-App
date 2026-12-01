import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/product_model.dart';
import '../providers/app_provider.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final double offsetTop;

  const ProductCard({
    super.key,
    required this.product,
    this.offsetTop = 0,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wishlisted = app.isWishlisted(product.id);
    final hasDiscount =
        product.originalPrice != null && product.originalPrice! > product.price;
    final priceFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        margin: EdgeInsets.only(top: offsetTop, bottom: 16),
        decoration: BoxDecoration(
          color: AuraColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AuraColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: AuraColors.textPrimary.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                  child: AspectRatio(
                    aspectRatio: 0.78,
                    child: product.primaryImage != null
                        ? CachedNetworkImage(
                            imageUrl: product.primaryImage!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: AuraColors.surfaceContainerLow,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: AuraColors.primary,
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) => _PlaceholderArt(product: product),
                          )
                        : _PlaceholderArt(product: product),
                  ),
                ),
                if (product.badge != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AuraColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        product.badge!.toUpperCase(),
                        style: AuraTheme.sans(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => app.toggleWishlist(product.id),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AuraColors.surface.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                        border: Border.all(color: AuraColors.border),
                      ),
                      child: Icon(
                        wishlisted ? Icons.favorite : Icons.favorite_border,
                        size: 16,
                        color: wishlisted ? AuraColors.primary : AuraColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Product Details
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.category.isNotEmpty)
                    Text(
                      product.category.replaceAll('-', ' ').toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuraTheme.sans(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AuraColors.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  const SizedBox(height: 3),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.serif(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AuraColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        priceFormat.format(product.price),
                        style: AuraTheme.sans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AuraColors.textPrimary,
                        ),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          priceFormat.format(product.originalPrice),
                          style: AuraTheme.sans(
                            fontSize: 11,
                            color: AuraColors.textMuted,
                          ).copyWith(decoration: TextDecoration.lineThrough),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderArt extends StatelessWidget {
  final ProductModel product;
  const _PlaceholderArt({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AuraColors.surfaceContainerLow,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.checkroom_outlined, size: 32, color: AuraColors.primary),
            const SizedBox(height: 6),
            Text(
              'AURA',
              style: AuraTheme.serif(
                fontSize: 12,
                color: AuraColors.textSecondary,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final String emptyMessage;
  final VoidCallback? onResetFilters;

  const ProductGrid({
    super.key,
    required this.products,
    this.emptyMessage = 'No products found.',
    this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        alignment: Alignment.center,
        child: Column(
          children: [
            const Icon(Icons.search_off_outlined, size: 44, color: AuraColors.textMuted),
            const SizedBox(height: 12),
            Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: AuraTheme.sans(
                fontSize: 14,
                color: AuraColors.textSecondary,
              ),
            ),
            if (onResetFilters != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onResetFilters,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AuraColors.primary,
                  side: const BorderSide(color: AuraColors.primary),
                ),
                child: const Text('Reset Filters'),
              ),
            ],
          ],
        ),
      );
    }

    final leftCol = <ProductModel>[];
    final rightCol = <ProductModel>[];
    for (int i = 0; i < products.length; i++) {
      if (i.isEven) {
        leftCol.add(products[i]);
      } else {
        rightCol.add(products[i]);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: leftCol.map((p) => ProductCard(product: p)).toList(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              const SizedBox(height: 16),
              ...rightCol.map((p) => ProductCard(product: p)),
            ],
          ),
        ),
      ],
    );
  }
}
