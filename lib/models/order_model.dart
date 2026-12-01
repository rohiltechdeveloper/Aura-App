class OrderItemModel {
  final String name;
  final String size;
  final String color;
  final double price;
  final int qty;
  final String imageUrl;

  const OrderItemModel({
    required this.name,
    required this.size,
    required this.color,
    required this.price,
    required this.qty,
    required this.imageUrl,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      name: (map['name'] ?? '').toString(),
      size: (map['size'] ?? '').toString(),
      color: (map['color'] ?? '').toString(),
      price: (map['price'] as num?)?.toDouble() ?? 0,
      qty: (map['qty'] as num?)?.toInt() ?? 1,
      imageUrl: (map['imageUrl'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'size': size,
        'color': color,
        'price': price,
        'qty': qty,
        'imageUrl': imageUrl,
      };
}

class OrderModel {
  final String id;
  final String date;
  final String status;
  final int statusStep;
  final String estimatedDelivery;
  final double total;
  final double subtotal;
  final double shipping;
  final double discount;
  final List<OrderItemModel> items;
  final Map<String, dynamic> shippingDetails;
  final String paymentMethod;
  final String trackingNumber;
  final String carrier;
  final String customerEmail;
  final String customerId;
  final String createdAt;

  const OrderModel({
    required this.id,
    required this.date,
    required this.status,
    required this.statusStep,
    required this.estimatedDelivery,
    required this.total,
    required this.subtotal,
    required this.shipping,
    required this.discount,
    required this.items,
    required this.shippingDetails,
    required this.paymentMethod,
    required this.trackingNumber,
    required this.carrier,
    required this.customerEmail,
    required this.customerId,
    required this.createdAt,
  });

  factory OrderModel.fromMap(String docId, Map<String, dynamic> data) {
    final List<OrderItemModel> parsedItems = [];
    if (data['items'] is List) {
      for (final i in data['items'] as List) {
        if (i is Map) {
          parsedItems.add(OrderItemModel.fromMap(Map<String, dynamic>.from(i)));
        }
      }
    }

    return OrderModel(
      id: (data['id'] ?? docId).toString(),
      date: (data['date'] ?? '').toString(),
      status: (data['status'] ?? 'Processing').toString(),
      statusStep: (data['statusStep'] as num?)?.toInt() ?? 1,
      estimatedDelivery: (data['estimatedDelivery'] ?? '2–3 Business Days across Tamil Nadu').toString(),
      total: (data['total'] as num?)?.toDouble() ?? 0,
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0,
      shipping: (data['shipping'] as num?)?.toDouble() ?? 0,
      discount: (data['discount'] as num?)?.toDouble() ?? 0,
      items: parsedItems,
      shippingDetails: data['shippingDetails'] is Map
          ? Map<String, dynamic>.from(data['shippingDetails'] as Map)
          : const {},
      paymentMethod: (data['paymentMethod'] ?? '').toString(),
      trackingNumber: (data['trackingNumber'] ?? '').toString(),
      carrier: (data['carrier'] ?? 'BlueDart Express (Tamil Nadu Fleet)').toString(),
      customerEmail: (data['customerEmail'] ?? '').toString(),
      customerId: (data['customerId'] ?? '').toString(),
      createdAt: (data['createdAt'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'status': status,
        'statusStep': statusStep,
        'estimatedDelivery': estimatedDelivery,
        'total': total,
        'subtotal': subtotal,
        'shipping': shipping,
        'discount': discount,
        'items': items.map((e) => e.toMap()).toList(),
        'shippingDetails': shippingDetails,
        'paymentMethod': paymentMethod,
        'trackingNumber': trackingNumber,
        'carrier': carrier,
        'customerEmail': customerEmail,
        'customerId': customerId,
        'createdAt': createdAt,
      };
}
