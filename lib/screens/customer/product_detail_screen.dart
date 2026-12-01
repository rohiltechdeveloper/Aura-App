import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../models/product_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_selectors.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _selectedColor = '';
  String _selectedSize = '';
  int _quantity = 1;
  int _activeSlide = 0;
  final _pincodeController = TextEditingController(text: '600040');
  String _deliveryStatus =
      'Express delivery available for Chennai & Tamil Nadu (600040)';

  @override
  void dispose() {
    _pincodeController.dispose();
    super.dispose();
  }

  void _verifyPincode() {
    final pin = _pincodeController.text.trim();
    setState(() {
      if (pin.length == 6) {
        _deliveryStatus =
            'Express 2-day delivery verified for Tamil Nadu PIN ($pin)';
      } else {
        _deliveryStatus = 'Please enter a valid 6-digit Indian PIN code.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    ProductModel? product;
    for (final p in app.products) {
      if (p.id == widget.productId) {
        product = p;
        break;
      }
    }

    if (product == null) {
      return Scaffold(
        backgroundColor: AuraColors.canvas,
        body: Column(
          children: [
            const BrandHeader(title: 'Garment', showBack: true, showLogo: false),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 44, color: AuraColors.primary),
                    const SizedBox(height: 10),
                    Text('Product Not Found', style: AuraTheme.serif(fontSize: 20)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Return to Catalog'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_selectedColor.isEmpty && product.colors.isNotEmpty) {
      _selectedColor = product.colors.first.name;
    }
    if (_selectedSize.isEmpty && product.sizes.isNotEmpty) {
      _selectedSize = product.sizes.first;
    }

    final wishlisted = app.isWishlisted(product.id);
    final hasDiscount =
        product.originalPrice != null && product.originalPrice! > product.price;
    final priceFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    final similarProducts = app.products
        .where((p) =>
            p.id != product!.id &&
            (p.category == product.category ||
                p.categories.contains(product.category)))
        .take(4)
        .toList();

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          BrandHeader(title: product.name, showBack: true, showLogo: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Carousel
                  SizedBox(
                    height: 410,
                    child: Stack(
                      children: [
                        if (product.images.isNotEmpty)
                          PageView.builder(
                            itemCount: product.images.length,
                            onPageChanged: (idx) => setState(() => _activeSlide = idx),
                            itemBuilder: (_, idx) => CachedNetworkImage(
                              imageUrl: product!.images[idx],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (_, __) =>
                                  Container(color: AuraColors.surfaceContainerLow),
                            ),
                          )
                        else
                          Container(
                            color: AuraColors.surfaceContainerLow,
                            child: const Center(
                              child: Icon(Icons.checkroom_outlined,
                                  size: 56, color: AuraColors.primary),
                            ),
                          ),
                        Positioned(
                          top: 14,
                          right: 14,
                          child: Column(
                            children: [
                              _CircleIconButton(
                                icon: wishlisted ? Icons.favorite : Icons.favorite_border,
                                color: wishlisted ? AuraColors.primary : AuraColors.textPrimary,
                                onTap: () => app.toggleWishlist(product!.id),
                              ),
                              const SizedBox(height: 10),
                              _CircleIconButton(
                                icon: Icons.share_outlined,
                                onTap: () => Share.share(
                                  '${product!.name} — Aura Clothing Tamil Nadu Collection.',
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (product.images.length > 1)
                          Positioned(
                            bottom: 14,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                product.images.length,
                                (i) => Container(
                                  width: _activeSlide == i ? 18 : 7,
                                  height: 7,
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  decoration: BoxDecoration(
                                    color: _activeSlide == i
                                        ? AuraColors.primary
                                        : Colors.white.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.category.isNotEmpty)
                          Text(
                            product.category.replaceAll('-', ' ').toUpperCase(),
                            style: AuraTheme.sans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AuraColors.primary,
                              letterSpacing: 1.2,
                            ),
                          ),
                        const SizedBox(height: 6),
                        Text(
                          product.name,
                          style: AuraTheme.serif(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              priceFormat.format(product.price),
                              style: AuraTheme.sans(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (hasDiscount) ...[
                              const SizedBox(width: 10),
                              Text(
                                priceFormat.format(product.originalPrice),
                                style: AuraTheme.sans(
                                  fontSize: 15,
                                  color: AuraColors.textMuted,
                                ).copyWith(decoration: TextDecoration.lineThrough),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AuraColors.primaryLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${product.discountPercent}% OFF',
                                  style: AuraTheme.sans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AuraColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Inclusive of all taxes',
                          style: AuraTheme.sans(
                            fontSize: 12,
                            color: AuraColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),

                        if (product.colors.isNotEmpty) ...[
                          Text(
                            'Color: $_selectedColor',
                            style: AuraTheme.sans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ColorSwatchSelector(
                            colors: product.colors,
                            selectedColor: _selectedColor,
                            onSelect: (c) => setState(() => _selectedColor = c),
                          ),
                          const SizedBox(height: 18),
                        ],

                        if (product.sizes.isNotEmpty) ...[
                          Text(
                            'Select Size',
                            style: AuraTheme.sans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizeSelector(
                            sizes: product.sizes,
                            selectedSize: _selectedSize,
                            onSelect: (s) => setState(() => _selectedSize = s),
                          ),
                          const SizedBox(height: 18),
                        ],

                        // Quantity Selector
                        Row(
                          children: [
                            Text(
                              'Quantity',
                              style: AuraTheme.sans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              decoration: BoxDecoration(
                                color: AuraColors.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AuraColors.border),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: _quantity > 1
                                        ? () => setState(() => _quantity--)
                                        : null,
                                    icon: const Icon(Icons.remove, size: 16),
                                    constraints: const BoxConstraints(
                                        minWidth: 36, minHeight: 36),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      '$_quantity',
                                      style: AuraTheme.sans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => setState(() => _quantity++),
                                    icon: const Icon(Icons.add, size: 16),
                                    constraints: const BoxConstraints(
                                        minWidth: 36, minHeight: 36),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Delivery Pincode Check
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tamil Nadu Express Delivery Check',
                                style: AuraTheme.sans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _pincodeController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 10),
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    onPressed: _verifyPincode,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AuraColors.primary,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Verify'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _deliveryStatus,
                                style: AuraTheme.sans(
                                  fontSize: 12,
                                  color: AuraColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Accordions
                        if (product.description.isNotEmpty)
                          AccordionItem(
                            title: 'Design Notes & Silhouette',
                            initiallyExpanded: true,
                            child: Text(
                              product.description,
                              style: AuraTheme.sans(
                                fontSize: 13,
                                color: AuraColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        if (product.attributes.isNotEmpty)
                          AccordionItem(
                            title: 'Garment Specifications',
                            child: Column(
                              children: product.attributes
                                  .map((attr) => Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              attr.label,
                                              style: AuraTheme.sans(
                                                fontSize: 13,
                                                color: AuraColors.textSecondary,
                                              ),
                                            ),
                                            Text(
                                              attr.value,
                                              style: AuraTheme.sans(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ),
                        if (similarProducts.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text(
                            'You May Also Like',
                            style: AuraTheme.serif(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ProductGrid(products: similarProducts),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Add to Bag Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AuraColors.surface,
              border: Border(top: BorderSide(color: AuraColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total',
                        style: AuraTheme.sans(
                          fontSize: 11,
                          color: AuraColors.textSecondary,
                        ),
                      ),
                      Text(
                        priceFormat.format(product.price * _quantity),
                        style: AuraTheme.sans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AuraPrimaryButton(
                      title: 'Add to Bag',
                      iconRight: Icons.shopping_bag_outlined,
                      onPressed: () {
                        app.addToCart(
                          product!,
                          colorName: _selectedColor,
                          sizeName: _selectedSize,
                          quantity: _quantity,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AuraColors.textPrimary,
                            content: Text('${product.name} added to Shopping Bag'),
                            action: SnackBarAction(
                              label: 'VIEW BAG',
                              textColor: const Color(0xFFFFCCD2),
                              onPressed: () => context.push('/cart'),
                            ),
                          ),
                        );
                      },
                    ),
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

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    this.color = AuraColors.textPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AuraColors.surface.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          border: Border.all(color: AuraColors.border),
        ),
        child: Icon(icon, size: 19, color: color),
      ),
    );
  }
}
