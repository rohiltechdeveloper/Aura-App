class SubcategoryModel {
  final String id;
  final String name;
  final String slug;
  final int itemCount;

  const SubcategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.itemCount = 0,
  });

  SubcategoryModel copyWith({int? itemCount}) {
    return SubcategoryModel(
      id: id,
      name: name,
      slug: slug,
      itemCount: itemCount ?? this.itemCount,
    );
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final int displayOrder;
  final bool featured;
  final int itemCount;
  final String? image;
  final List<SubcategoryModel> subcategories;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.displayOrder,
    required this.featured,
    this.itemCount = 0,
    this.image,
    this.subcategories = const [],
  });

  CategoryModel copyWith({
    int? itemCount,
    String? image,
    List<SubcategoryModel>? subcategories,
  }) {
    return CategoryModel(
      id: id,
      name: name,
      slug: slug,
      description: description,
      displayOrder: displayOrder,
      featured: featured,
      itemCount: itemCount ?? this.itemCount,
      image: image ?? this.image,
      subcategories: subcategories ?? this.subcategories,
    );
  }
}
