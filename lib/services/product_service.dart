import '../models/product_model.dart';

class ProductService {
  static List<ProductModel> filterProducts({
    required List<ProductModel> allProducts,
    String? categorySlug,
    String? subcategorySlug,
    String size = 'all',
    String color = 'all',
    String sort = 'featured',
  }) {
    Iterable<ProductModel> list = allProducts;

    if (categorySlug != null && categorySlug.isNotEmpty && categorySlug != 'all') {
      final catTarget = categorySlug.toLowerCase().trim();
      list = list.where((p) {
        if (catTarget == 'bottomwear') {
          return p.category == 'bottomwear' ||
              p.category == 'leggings' ||
              p.category == 'palazzo' ||
              p.categories.contains('bottomwear') ||
              p.categories.contains('leggings') ||
              p.categories.contains('palazzo');
        }
        if (catTarget == 'dresses') {
          return p.category == 'dresses' ||
              p.category == 'casual-dresses' ||
              p.category == 'maxi-dresses' ||
              p.category == 'floral-dresses' ||
              p.categories.contains('dresses') ||
              p.categories.contains('casual-dresses') ||
              p.categories.contains('maxi-dresses') ||
              p.categories.contains('floral-dresses');
        }
        return p.category == catTarget || p.categories.contains(catTarget);
      });
    }

    if (subcategorySlug != null && subcategorySlug.isNotEmpty && subcategorySlug != 'all') {
      final subTarget = subcategorySlug.toLowerCase().trim();
      list = list.where((p) => p.category == subTarget || p.categories.contains(subTarget));
    }

    if (size != 'all') {
      list = list.where((p) => p.sizes.contains(size));
    }

    if (color != 'all') {
      list = list.where(
        (p) => p.colors.any((c) => c.name.toLowerCase() == color.toLowerCase()),
      );
    }

    final result = list.toList();
    switch (sort) {
      case 'price-asc':
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price-desc':
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
        result.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
        break;
      case 'featured':
      default:
        break;
    }

    return result;
  }

  static List<ProductModel> searchProducts(List<ProductModel> products, String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return const [];
    return products.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.code.toLowerCase().contains(q) ||
          p.seoKeywords.toLowerCase().contains(q) ||
          p.colors.any((c) => c.name.toLowerCase().contains(q)) ||
          p.attributes.any((a) => a.value.toLowerCase().contains(q));
    }).toList();
  }
}
