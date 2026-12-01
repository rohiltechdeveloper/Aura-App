class CartItemModel {
  final String id;
  final String productId;
  final String name;
  final String category;
  final double price;
  final double? originalPrice;
  final String color;
  final String size;
  final int quantity;
  final String imageUrl;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.color,
    required this.size,
    required this.quantity,
    required this.imageUrl,
  });

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      productId: productId,
      name: name,
      category: category,
      price: price,
      originalPrice: originalPrice,
      color: color,
      size: size,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'name': name,
        'category': category,
        'price': price,
        'originalPrice': originalPrice,
        'color': color,
        'size': size,
        'quantity': quantity,
        'imageUrl': imageUrl,
      };

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: (json['id'] ?? '').toString(),
      productId: (json['productId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      color: (json['color'] ?? 'Standard').toString(),
      size: (json['size'] ?? 'Free Size').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: (json['imageUrl'] ?? '').toString(),
    );
  }
}
