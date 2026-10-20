/// Order item data model matching Spring Boot OrderItemResponse.
class OrderItemModel {
  final int id;
  final int productId;
  final String productTitle;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final String fulfillmentStatus;
  final String? imageUrl;

  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    required this.fulfillmentStatus,
    this.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      productId: json['productId'] is int ? json['productId'] as int : int.parse(json['productId'].toString()),
      productTitle: json['productTitle'] as String? ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0.0,
      fulfillmentStatus: json['fulfillmentStatus'] as String? ?? 'PROCESSING',
      imageUrl: json['imageUrl'] as String?,
    );
  }

  OrderItemModel copyWith({
    int? id,
    int? productId,
    String? productTitle,
    double? unitPrice,
    int? quantity,
    double? lineTotal,
    String? fulfillmentStatus,
    String? imageUrl,
  }) {
    return OrderItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      lineTotal: lineTotal ?? this.lineTotal,
      fulfillmentStatus: fulfillmentStatus ?? this.fulfillmentStatus,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// Order data model matching Spring Boot OrderResponse.
class OrderModel {
  final int id;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;
  final double total;
  final String? razorpayOrderId;
  final String? razorpayKeyId;
  final int? amountInPaise;

  const OrderModel({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.items,
    required this.total,
    this.razorpayOrderId,
    this.razorpayKeyId,
    this.amountInPaise,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return OrderModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      status: json['status'] as String? ?? 'PENDING_PAYMENT',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      items: rawItems.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>)).toList(),
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      razorpayOrderId: json['razorpayOrderId'] as String?,
      razorpayKeyId: json['razorpayKeyId'] as String?,
      amountInPaise: (json['amountInPaise'] as num?)?.toInt(),
    );
  }

  OrderModel copyWith({
    int? id,
    String? status,
    DateTime? createdAt,
    List<OrderItemModel>? items,
    double? total,
    String? razorpayOrderId,
    String? razorpayKeyId,
    int? amountInPaise,
  }) {
    return OrderModel(
      id: id ?? this.id,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      total: total ?? this.total,
      razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
      razorpayKeyId: razorpayKeyId ?? this.razorpayKeyId,
      amountInPaise: amountInPaise ?? this.amountInPaise,
    );
  }

  bool get isPaymentPending => status == 'PENDING_PAYMENT';
  bool get isPaymentFailed => status == 'PAYMENT_FAILED';
  bool get isPlaced => status == 'PLACED';
}
