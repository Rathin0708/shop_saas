class BillItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final Map<String, dynamic> dynamicData;

  BillItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    this.dynamicData = const {},
  });

  double get total => price * quantity;
  double get profitMargin => 0; // Override in checkout using product data

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'dynamicData': dynamicData,
    };
  }

  factory BillItem.fromMap(Map<String, dynamic> map) {
    return BillItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      dynamicData: Map<String, dynamic>.from(map['dynamicData'] ?? {}),
    );
  }
}

class ServiceData {
  final String brand;
  final String model;
  final String serialNumber;
  final String problemTitle;
  final String problemDescription;
  final String technicianName;
  final String priority; // Low, Medium, High
  final String status; // Received, In-Progress, Ready, Delivered
  final DateTime? expectedDate;
  final Map<String, bool> checklist;
  final double advanceAmount;
  final double estimateAmount;

  ServiceData({
    this.brand = '',
    this.model = '',
    this.serialNumber = '',
    this.problemTitle = '',
    this.problemDescription = '',
    this.technicianName = '',
    this.priority = 'Medium',
    this.status = 'Received',
    this.expectedDate,
    this.checklist = const {},
    this.advanceAmount = 0.0,
    this.estimateAmount = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'brand': brand,
    'model': model,
    'serialNumber': serialNumber,
    'problemTitle': problemTitle,
    'problemDescription': problemDescription,
    'technicianName': technicianName,
    'priority': priority,
    'status': status,
    'expectedDate': expectedDate?.toIso8601String(),
    'checklist': checklist,
    'advanceAmount': advanceAmount,
    'estimateAmount': estimateAmount,
  };

  factory ServiceData.fromMap(Map<String, dynamic> map) {
    return ServiceData(
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      serialNumber: map['serialNumber'] ?? '',
      problemTitle: map['problemTitle'] ?? '',
      problemDescription: map['problemDescription'] ?? '',
      technicianName: map['technicianName'] ?? '',
      priority: map['priority'] ?? 'Medium',
      status: map['status'] ?? 'Received',
      expectedDate: map['expectedDate'] != null ? DateTime.tryParse(map['expectedDate']) : null,
      checklist: Map<String, bool>.from(map['checklist'] ?? {}),
      advanceAmount: (map['advanceAmount'] as num?)?.toDouble() ?? 0.0,
      estimateAmount: (map['estimateAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Bill {
  final String id;
  final List<BillItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final Map<String, double> extraCharges;
  final double totalAmount;
  final DateTime createdAt;
  final String? customerName;
  final String? customerPhone;
  final String shopType;
  final String paymentMethod;
  final ServiceData? serviceData; // Added for Service Centers

  Bill({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.extraCharges,
    required this.totalAmount,
    required this.createdAt,
    this.customerName,
    this.customerPhone,
    required this.shopType,
    this.paymentMethod = 'Cash',
    this.serviceData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((x) => x.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'extraCharges': extraCharges,
      'totalAmount': totalAmount,
      'createdAt': createdAt.toIso8601String(),
      'customerName': customerName,
      'customerPhone': customerPhone,
      'shopType': shopType,
      'paymentMethod': paymentMethod,
      'serviceData': serviceData?.toMap(),
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'] ?? '',
      items: (map['items'] as List?)
              ?.map((x) => BillItem.fromMap(Map<String, dynamic>.from(x)))
              .toList() ??
          [],
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (map['tax'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      extraCharges: (map['extraCharges'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), (v as num).toDouble())) ??
          {},
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      customerName: map['customerName'],
      customerPhone: map['customerPhone'],
      shopType: map['shopType'] ?? 'general',
      paymentMethod: map['paymentMethod'] ?? 'Cash',
      serviceData: map['serviceData'] != null ? ServiceData.fromMap(Map<String, dynamic>.from(map['serviceData'])) : null,
    );
  }
}
