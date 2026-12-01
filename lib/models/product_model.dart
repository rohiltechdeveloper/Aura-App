class ProductColor {
  final String name;
  final String hex;

  const ProductColor({required this.name, required this.hex});
}

class ProductAttribute {
  final String label;
  final String value;

  const ProductAttribute({required this.label, required this.value});
}

class ProductModel {
  final String id;
  final String name;
  final String shortName;
  final String code;
  final String description;
  final String category;
  final List<String> categories;
  final String? subcategory;
  final double price;
  final double? originalPrice;
  final int discountPercent;
  final List<String> images;
  final String? primaryImage;
  final bool hasImage;
  final List<ProductColor> colors;
  final List<String> sizes;
  final int? stock;
  final bool inStock;
  final List<ProductAttribute> attributes;
  final String? badge;
  final bool isNew;
  final String status;
  final String seoKeywords;

  const ProductModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.code,
    required this.description,
    required this.category,
    required this.categories,
    this.subcategory,
    required this.price,
    this.originalPrice,
    required this.discountPercent,
    required this.images,
    this.primaryImage,
    required this.hasImage,
    required this.colors,
    required this.sizes,
    this.stock,
    required this.inStock,
    required this.attributes,
    this.badge,
    required this.isNew,
    required this.status,
    required this.seoKeywords,
  });

  factory ProductModel.fromFirestore(String docId, Map<String, dynamic> data) {
    final List<String> imageList = [];
    final Set<String> seenUrls = {};

    void addValidUrl(dynamic url) {
      if (url is String) {
        final trimmed = url.trim();
        if (trimmed.startsWith('http') && !seenUrls.contains(trimmed)) {
          seenUrls.add(trimmed);
          imageList.add(trimmed);
        }
      }
    }

    addValidUrl(data['image']);

    if (data['images'] is List) {
      for (final img in data['images'] as List) {
        addValidUrl(img);
      }
    }

    if (data['colorImages'] is Map) {
      for (final val in (data['colorImages'] as Map).values) {
        if (val is Map) {
          addValidUrl(val['front']);
          addValidUrl(val['quality']);
          addValidUrl(val['side']);
          addValidUrl(val['back']);
        }
      }
    }

    if (data['variants'] is Map) {
      for (final v in (data['variants'] as Map).values) {
        if (v is Map && v['images'] is Map) {
          final imgs = v['images'] as Map;
          addValidUrl(imgs['front']);
          addValidUrl(imgs['quality']);
          addValidUrl(imgs['side']);
          addValidUrl(imgs['back']);
        }
      }
    }

    final List<ProductColor> formattedColors = [];
    if (data['colorHex'] is Map) {
      (data['colorHex'] as Map).forEach((key, val) {
        final hexStr = (val is String && val.startsWith('#')) ? val : '#B51F4B';
        formattedColors.add(ProductColor(name: key.toString(), hex: hexStr));
      });
    } else if (data['colors'] is List) {
      for (final c in data['colors'] as List) {
        formattedColors.add(ProductColor(name: c.toString(), hex: '#B51F4B'));
      }
    }

    final double price = _toDouble(data['price']) ?? 0;
    final double? mrp = _toDouble(data['mrp']) ?? _toDouble(data['originalPrice']);
    final double? originalPrice = (mrp != null && mrp > price) ? mrp : null;
    final int discountPercent = (originalPrice != null && originalPrice > 0)
        ? (((originalPrice - price) / originalPrice) * 100).round()
        : 0;

    final int? stock = _toInt(data['stock']);
    final bool inStock = stock != null ? stock > 0 : true;

    String categoryKey = (data['category'] ?? '').toString().toLowerCase().trim();
    String? subcategoryName;
    if (categoryKey == 'leggings') {
      subcategoryName = 'Leggings';
    } else if (categoryKey == 'palazzo') {
      subcategoryName = 'Palazzo';
    } else if (categoryKey == 'casual-dresses') {
      subcategoryName = 'Casual Dresses';
    } else if (categoryKey == 'maxi-dresses') {
      subcategoryName = 'Maxi Dresses';
    } else if (categoryKey == 'floral-dresses') {
      subcategoryName = 'Floral Dresses';
    }

    final List<String> categories = [];
    if (data['categories'] is List) {
      for (final c in data['categories'] as List) {
        if (c is String && c.trim().isNotEmpty) {
          categories.add(c.toLowerCase().trim());
        }
      }
    }
    if (categoryKey.isNotEmpty && !categories.contains(categoryKey)) {
      categories.add(categoryKey);
    }

    final List<ProductAttribute> attributes = [];
    if (data['fabric'] != null && data['fabric'].toString().isNotEmpty) {
      attributes.add(ProductAttribute(label: 'Fabric', value: data['fabric'].toString()));
    }
    if (data['neck'] != null && data['neck'].toString().isNotEmpty) {
      attributes.add(ProductAttribute(label: 'Neckline', value: data['neck'].toString()));
    }
    final sleeves = [data['sleeveLength'], data['sleeveStyling']]
        .where((e) => e != null && e.toString().isNotEmpty)
        .map((e) => e.toString())
        .join(' / ');
    if (sleeves.isNotEmpty) {
      attributes.add(ProductAttribute(label: 'Sleeves', value: sleeves));
    }
    if (data['fit'] != null && data['fit'].toString().isNotEmpty) {
      attributes.add(ProductAttribute(label: 'Fit', value: data['fit'].toString()));
    }
    if (data['technique'] != null &&
        data['technique'].toString().isNotEmpty &&
        data['technique'].toString() != 'Not Applicable') {
      attributes.add(ProductAttribute(label: 'Craft / Pattern', value: data['technique'].toString()));
    }
    final codeVal = (data['code'] ?? data['partNo'] ?? '').toString();
    if (codeVal.isNotEmpty) {
      attributes.add(ProductAttribute(label: 'SKU / Code', value: codeVal));
    }

    final isNew = data['isNew'] == true;
    final String? badge = data['badge']?.toString() ??
        (isNew ? 'New' : (stock != null && stock > 0 && stock < 3 ? 'Low Stock' : null));

    return ProductModel(
      id: docId,
      name: (data['name'] ?? 'Aura Clothing Piece').toString(),
      shortName: (data['name'] ?? 'Aura Clothing Piece').toString(),
      code: codeVal,
      description: (data['description'] ?? data['seoDesc'] ?? '').toString(),
      category: categoryKey,
      categories: categories,
      subcategory: subcategoryName,
      price: price,
      originalPrice: originalPrice,
      discountPercent: discountPercent,
      images: imageList,
      primaryImage: imageList.isNotEmpty ? imageList.first : null,
      hasImage: imageList.isNotEmpty,
      colors: formattedColors,
      sizes: data['sizes'] is List
          ? (data['sizes'] as List).map((e) => e.toString()).toList()
          : const [],
      stock: stock,
      inStock: inStock,
      attributes: attributes,
      badge: badge,
      isNew: isNew,
      status: (data['status'] ?? 'active').toString(),
      seoKeywords: (data['seoKeywords'] ?? '').toString(),
    );
  }

  static double? _toDouble(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString());
  }

  static int? _toInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString());
  }
}
