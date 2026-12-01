import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_provider.dart';

class BrandHeader extends StatelessWidget {
  final String? title;
  final bool showBack;
  final bool showLogo;
  final bool showSearch;
  final bool showWishlist;
  final bool showCart;

  const BrandHeader({
    super.key,
    this.title,
    this.showBack = false,
    this.showLogo = true,
    this.showSearch = true,
    this.showWishlist = true,
    this.showCart = true,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cartCount = app.cartTotalItems;
    final wishlistCount = app.wishlistIds.length;

    return Container(
      color: AuraColors.canvas,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: const BoxDecoration(
            color: AuraColors.canvas,
            border: Border(
              bottom: BorderSide(color: AuraColors.border, width: 1),
            ),
          ),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  icon: const Icon(Icons.arrow_back, size: 22, color: AuraColors.textPrimary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              if (showLogo) ...[
                Image.asset(
                  AuraBrand.logoAsset,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Text(
                    AuraBrand.name,
                    style: AuraTheme.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AuraColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'AURA',
                  style: AuraTheme.serif(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AuraColors.textPrimary,
                    letterSpacing: 2,
                  ),
                ),
              ] else if (title != null)
                Expanded(
                  child: Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.serif(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AuraColors.textPrimary,
                    ),
                  ),
                ),
              if (showLogo) const Spacer(),
              if (showSearch)
                IconButton(
                  onPressed: () => context.push('/search'),
                  icon: const Icon(Icons.search_outlined, size: 22, color: AuraColors.textPrimary),
                  tooltip: 'Search',
                ),
              if (showWishlist)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () => context.go('/wishlist'),
                      icon: const Icon(Icons.favorite_border, size: 21, color: AuraColors.textPrimary),
                      tooltip: 'Wishlist',
                    ),
                    if (wishlistCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 16,
                          height: 16,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AuraColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$wishlistCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              if (showCart)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () => context.push('/cart'),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 21, color: AuraColors.textPrimary),
                      tooltip: 'Shopping Bag',
                    ),
                    if (cartCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 16,
                          height: 16,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AuraColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$cartCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
