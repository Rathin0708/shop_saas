class Product {
  final String id;
  final String name;
  final double purchasePrice;
  final double sellingPrice;
  final int stockQuantity;
  final String category;
  final String? barcode;

  Product({
    required this.id,
    required this.name,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.stockQuantity,
    required this.category,
    this.barcode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'stockQuantity': stockQuantity,
      'category': category,
      'barcode': barcode,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      purchasePrice: (map['purchasePrice'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (map['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: (map['stockQuantity'] as num?)?.toInt() ?? 0,
      category: map['category'] ?? '',
      barcode: map['barcode'],
    );
  }

  Product copyWith({
    String? id,
    String? name,
    double? purchasePrice,
    double? sellingPrice,
    int? stockQuantity,
    String? category,
    String? barcode,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      category: category ?? this.category,
      barcode: barcode ?? this.barcode,
    );
  }
}
