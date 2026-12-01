import '../models/category_model.dart';
import '../models/product_model.dart';

class CategoryService {
  static const List<CategoryModel> categoriesConfig = [
    CategoryModel(
      id: 'kurta-sets',
      name: 'Kurta Sets',
      slug: 'kurta-sets',
      description: '3-piece sets, printed kurtas, matching straight pants, and dupattas.',
      displayOrder: 1,
      featured: true,
    ),
    CategoryModel(
      id: 'tops',
      name: 'Tops',
      slug: 'tops',
      description: 'Short tops, tunics, peplum styles, and cotton everyday tops.',
      displayOrder: 2,
      featured: true,
    ),
    CategoryModel(
      id: 'college-wear',
      name: 'College Wear',
      slug: 'college-wear',
      description: 'Relaxed fusion kurtis, casual daily separates, and lightweight tops.',
      displayOrder: 3,
      featured: true,
    ),
    CategoryModel(
      id: 'office-wear',
      name: 'Office Wear',
      slug: 'office-wear',
      description: 'Smart long tops, collared tunics, and structured formal wear.',
      displayOrder: 4,
      featured: true,
    ),
    CategoryModel(
      id: 'jump-suits',
      name: 'Jump Suits',
      slug: 'jump-suits',
      description: 'Contemporary tailored jumpsuits with tie-up waists.',
      displayOrder: 5,
      featured: false,
    ),
    CategoryModel(
      id: 'night-suits',
      name: 'Night Suits',
      slug: 'night-suits',
      description: 'Breathable cotton night suits and comfortable lounge dresses.',
      displayOrder: 6,
      featured: false,
    ),
    CategoryModel(
      id: 'dresses',
      name: 'Dresses',
      slug: 'dresses',
      description: 'Casual, floral, and maxi silhouette dresses for effortless styling.',
      displayOrder: 7,
      featured: true,
      subcategories: [
        SubcategoryModel(id: 'casual-dresses', name: 'Casual Dresses', slug: 'casual-dresses'),
        SubcategoryModel(id: 'maxi-dresses', name: 'Maxi Dresses', slug: 'maxi-dresses'),
        SubcategoryModel(id: 'floral-dresses', name: 'Floral Dresses', slug: 'floral-dresses'),
      ],
    ),
    CategoryModel(
      id: 'bottomwear',
      name: 'Bottomwear',
      slug: 'bottomwear',
      description: 'Stretch cotton leggings, wide-flared palazzos, and everyday trousers.',
      displayOrder: 8,
      featured: true,
      subcategories: [
        SubcategoryModel(id: 'leggings', name: 'Leggings', slug: 'leggings'),
        SubcategoryModel(id: 'palazzo', name: 'Palazzo', slug: 'palazzo'),
      ],
    ),
    CategoryModel(
      id: 'shawls',
      name: 'Shawls',
      slug: 'shawls',
      description: 'Chiffon stoles, kalamkari dupattas, and ethnic shawls.',
      displayOrder: 9,
      featured: false,
    ),
    CategoryModel(
      id: 't-shirt',
      name: 'T-shirt',
      slug: 't-shirt',
      description: 'Comfort tees, combo sets, and soft cotton leisurewear.',
      displayOrder: 10,
      featured: false,
    ),
  ];

  static List<CategoryModel> getCategoriesWithCounts(List<ProductModel> products) {
    return categoriesConfig.map((cat) {
      final matching = products.where((p) {
        final pCat = p.category;
        final pCats = p.categories;
        if (cat.slug == 'bottomwear') {
          return pCat == 'bottomwear' ||
              pCat == 'leggings' ||
              pCat == 'palazzo' ||
              pCats.contains('bottomwear') ||
              pCats.contains('leggings') ||
              pCats.contains('palazzo');
        }
        if (cat.slug == 'dresses') {
          return pCat == 'dresses' ||
              pCat == 'casual-dresses' ||
              pCat == 'maxi-dresses' ||
              pCat == 'floral-dresses' ||
              pCats.contains('dresses') ||
              pCats.contains('casual-dresses') ||
              pCats.contains('maxi-dresses') ||
              pCats.contains('floral-dresses');
        }
        return pCat == cat.slug || pCats.contains(cat.slug);
      }).toList();

      String? categoryImage;
      for (final p in matching) {
        if (p.hasImage && p.primaryImage != null) {
          categoryImage = p.primaryImage;
          break;
        }
      }

      final subsWithCounts = cat.subcategories.map((sub) {
        final subCount = products
            .where((p) => p.category == sub.slug || p.categories.contains(sub.slug))
            .length;
        return sub.copyWith(itemCount: subCount);
      }).toList();

      return cat.copyWith(
        itemCount: matching.length,
        image: categoryImage,
        subcategories: subsWithCounts,
      );
    }).toList();
  }

  static CategoryModel? getCategoryBySlug(String? slug) {
    if (slug == null || slug.isEmpty) return null;
    final s = slug.toLowerCase().trim();
    for (final c in categoriesConfig) {
      if (c.slug == s || c.id == s) return c;
    }
    return null;
  }
}
