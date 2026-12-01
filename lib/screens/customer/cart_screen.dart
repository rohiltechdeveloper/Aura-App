import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/aura_buttons.dart';
import '../../widgets/brand_header.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final priceFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AuraColors.canvas,
      body: Column(
        children: [
          const BrandHeader(title: 'Shopping Bag', showBack: true, showLogo: false),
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
                            'MAISON ARCHIVE',
                            style: AuraTheme.sans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AuraColors.primary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            'Shopping Bag',
                            style: AuraTheme.serif(fontSize: 24, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AuraColors.primaryLight,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${app.cartTotalItems} Items',
                          style: AuraTheme.sans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AuraColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (app.cart.isEmpty)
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
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: AuraColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 32,
                              color: AuraColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your Bag is Empty',
                            style: AuraTheme.serif(fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Explore our archival collections to find your signature tailored pieces.',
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
                  else ...[
                    // Cart Items
                    ...app.cart.map((item) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AuraColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AuraColors.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 82,
                                  height: 104,
                                  child: item.imageUrl.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: item.imageUrl,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(color: AuraColors.surfaceContainer),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AuraTheme.serif(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Color: ${item.color}  •  Size: ${item.size}',
                                      style: AuraTheme.sans(
                                        fontSize: 12,
                                        color: AuraColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            _QtyBtn(
                                              icon: Icons.remove,
                                              onTap: () => app.updateCartQuantity(item.id, -1),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 10),
                                              child: Text(
                                                '${item.quantity}',
                                                style: AuraTheme.sans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            _QtyBtn(
                                              icon: Icons.add,
                                              onTap: () => app.updateCartQuantity(item.id, 1),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          priceFormat.format(item.price * item.quantity),
                                          style: AuraTheme.sans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => app.moveCartItemToWishlist(item),
                                          child: Text(
                                            'Move to Wishlist',
                                            style: AuraTheme.sans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AuraColors.primary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        GestureDetector(
                                          onTap: () => app.removeFromCart(item.id),
                                          child: Text(
                                            'Remove',
                                            style: AuraTheme.sans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AuraColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),

                    const SizedBox(height: 10),
                    // Promo Code
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AuraColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AuraColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Festive Promo Code (Try AURA10)',
                            style: AuraTheme.sans(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoController,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter code',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  final res = app.applyPromoCode(_promoController.text);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res.message)),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AuraColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Apply'),
                              ),
                            ],
                          ),
                          if (app.appliedPromo != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  app.appliedPromo!.label,
                                  style: AuraTheme.sans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AuraColors.success,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: app.removePromoCode,
                                  child: Text(
                                    'Remove',
                                    style: AuraTheme.sans(
                                      fontSize: 12,
                                      color: AuraColors.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    // Summary Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AuraColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AuraColors.border),
                      ),
                      child: Column(
                        children: [
                          _SummaryRow('Subtotal', priceFormat.format(app.cartSubtotal)),
                          if (app.discountValue > 0)
                            _SummaryRow(
                              'Promo Discount',
                              '-${priceFormat.format(app.discountValue)}',
                              color: AuraColors.success,
                            ),
                          _SummaryRow(
                            'Tamil Nadu Express Courier',
                            app.shippingCost == 0
                                ? 'FREE'
                                : priceFormat.format(app.shippingCost),
                            color: app.shippingCost == 0 ? AuraColors.success : null,
                          ),
                          const Divider(height: 20, color: AuraColors.border),
                          _SummaryRow(
                            'Total Payable',
                            priceFormat.format(app.cartTotal),
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AuraPrimaryButton(
                      title: 'Proceed to Checkout',
                      iconRight: Icons.arrow_forward,
                      onPressed: () => context.push('/checkout'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AuraColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AuraColors.border),
        ),
        child: Icon(icon, size: 15),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _SummaryRow(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AuraTheme.sans(
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? AuraColors.textPrimary : AuraColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AuraTheme.sans(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: color ?? AuraColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
