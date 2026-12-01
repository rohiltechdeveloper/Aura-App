import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../models/category_model.dart';

class CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final bool horizontal;

  const CategoryTile({
    super.key,
    required this.category,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          '/products?categoryId=${Uri.encodeComponent(category.slug)}&title=${Uri.encodeComponent(category.name)}',
        );
      },
      child: Container(
        width: horizontal ? 136 : null,
        margin: horizontal ? const EdgeInsets.only(right: 12) : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: AuraColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AuraColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
              child: SizedBox(
                height: horizontal ? 112 : 130,
                width: double.infinity,
                child: category.image != null
                    ? CachedNetworkImage(
                        imageUrl: category.image!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AuraColors.surfaceContainerLow),
                        errorWidget: (_, __, ___) => _CatPlaceholder(),
                      )
                    : _CatPlaceholder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.serif(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AuraColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${category.itemCount} Designs',
                    style: AuraTheme.sans(
                      fontSize: 11,
                      color: AuraColors.textSecondary,
                    ),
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

class _CatPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AuraColors.surfaceContainer,
      child: const Center(
        child: Icon(Icons.auto_awesome, color: AuraColors.primary, size: 28),
      ),
    );
  }
}
