/// Product data model matching Spring Boot ProductResponse.
class ProductModel {
  final int id;
  final String title;
  final String? description;
  final double price;
  final bool available;
  final DateTime? createdAt;
  final int? vendorId;
  final String? storeName;
  final int stockQuantity;
  final String? imageUrl;
  final double? mrp;
  final String? unit;
  final String? category;

  const ProductModel({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    required this.available,
    this.createdAt,
    this.vendorId,
    this.storeName,
    required this.stockQuantity,
    this.imageUrl,
    this.mrp,
    this.unit,
    this.category,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      available: json['available'] as bool? ?? true,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      vendorId: json['vendorId'] != null
          ? (json['vendorId'] is int ? json['vendorId'] as int : int.tryParse(json['vendorId'].toString()))
          : null,
      storeName: json['storeName'] as String?,
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      mrp: (json['mrp'] as num?)?.toDouble(),
      unit: json['unit'] as String?,
      category: json['category'] as String?,
    );
  }

  ProductModel copyWith({
    int? id,
    String? title,
    String? description,
    double? price,
    bool? available,
    DateTime? createdAt,
    int? vendorId,
    String? storeName,
    int? stockQuantity,
    String? imageUrl,
    double? mrp,
    String? unit,
    String? category,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      available: available ?? this.available,
      createdAt: createdAt ?? this.createdAt,
      vendorId: vendorId ?? this.vendorId,
      storeName: storeName ?? this.storeName,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      imageUrl: imageUrl ?? this.imageUrl,
      mrp: mrp ?? this.mrp,
      unit: unit ?? this.unit,
      category: category ?? this.category,
    );
  }

  /// Discount percentage computed from MRP vs selling Price.
  int get discountPercent {
    if (mrp != null && mrp! > price && mrp! > 0) {
      return (((mrp! - price) / mrp!) * 100).round();
    }
    return 0;
  }

  bool get isOutOfStock => stockQuantity <= 0 || !available;
}

/// Vendor storefront metadata matching Spring Boot VendorResponse.
class VendorModel {
  final int id;
  final String storeName;
  final String? location;
  final String? description;

  const VendorModel({
    required this.id,
    required this.storeName,
    this.location,
    this.description,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      storeName: json['storeName'] as String? ?? '',
      location: json['location'] as String?,
      description: json['description'] as String?,
    );
  }
}
