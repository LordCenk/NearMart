/// Item in the customer shopping cart matching Spring Boot CartItemResponse.
class CartItemModel {
  final int productId;
  final String productTitle;
  final double price;
  final int quantity;
  final double lineTotal;
  final int availableStock;
  final String? imageUrl;

  const CartItemModel({
    required this.productId,
    required this.productTitle,
    required this.price,
    required this.quantity,
    required this.lineTotal,
    required this.availableStock,
    this.imageUrl,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'] is int ? json['productId'] as int : int.parse(json['productId'].toString()),
      productTitle: json['productTitle'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0.0,
      availableStock: (json['availableStock'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}

/// Customer cart matching Spring Boot CartResponse.
class CartModel {
  final int? cartId;
  final List<CartItemModel> items;
  final double total;

  const CartModel({
    this.cartId,
    required this.items,
    required this.total,
  });

  factory CartModel.empty() => const CartModel(items: [], total: 0.0);

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return CartModel(
      cartId: json['cartId'] is int
          ? json['cartId'] as int
          : (json['cartId'] != null ? int.tryParse(json['cartId'].toString()) : null),
      items: rawItems.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>)).toList(),
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }

  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);

  int quantityFor(int productId) {
    for (final item in items) {
      if (item.productId == productId) return item.quantity;
    }
    return 0;
  }
}
