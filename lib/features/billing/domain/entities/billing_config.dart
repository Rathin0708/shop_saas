import 'package:equatable/equatable.dart';

class BillingConfig extends Equatable {
  final String shopType;
  final String layout; // 'table', 'list', 'service', 'quick'
  final List<BillingField> fields;
  final Map<String, bool> features;
  final BillingLogic logic;
  final bool showCustomerInfo;
  final bool showStock;
  final bool allowDiscount;
  final List<String> extraCharges;

  const BillingConfig({
    required this.shopType,
    required this.layout,
    required this.fields,
    required this.features,
    required this.logic,
    this.showCustomerInfo = false,
    this.showStock = true,
    this.allowDiscount = false,
    this.extraCharges = const [],
  });

  const BillingConfig.simple({
    required this.shopType,
    this.showCustomerInfo = false,
    this.showStock = true,
    this.allowDiscount = false,
    this.extraCharges = const [],
  }) : layout = 'quick',
       fields = const [],
       features = const {},
       logic = const BillingLogic();

  factory BillingConfig.fromMap(Map<String, dynamic> map) {
    return BillingConfig(
      shopType: map['shopType'] ?? 'general',
      layout: map['layout'] ?? 'list',
      fields: (map['fields'] as List?)?.map((f) => BillingField.fromMap(Map<String, dynamic>.from(f))).toList() ?? [],
      features: Map<String, bool>.from(map['features'] ?? {}),
      logic: BillingLogic.fromMap(Map<String, dynamic>.from(map['logic'] ?? {})),
      showCustomerInfo: map['showCustomerInfo'] ?? false,
      showStock: map['showStock'] ?? true,
      allowDiscount: map['allowDiscount'] ?? false,
      extraCharges: (map['extraCharges'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shopType': shopType,
      'layout': layout,
      'fields': fields.map((f) => f.toMap()).toList(),
      'features': features,
      'logic': logic.toMap(),
      'showCustomerInfo': showCustomerInfo,
      'showStock': showStock,
      'allowDiscount': allowDiscount,
      'extraCharges': extraCharges,
    };
  }

  @override
  List<Object?> get props => [shopType, layout, fields, features, logic, showCustomerInfo, showStock, allowDiscount, extraCharges];
}

class BillingField extends Equatable {
  final String name;
  final String type; // 'text', 'number', 'dropdown', 'barcode', 'textarea'
  final List<String>? options; // for dropdown

  const BillingField({
    required this.name,
    required this.type,
    this.options,
  });

  factory BillingField.fromMap(Map<String, dynamic> map) {
    return BillingField(
      name: map['name'] ?? '',
      type: map['type'] ?? 'text',
      options: (map['options'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'options': options,
    };
  }

  @override
  List<Object?> get props => [name, type, options];
}

class BillingLogic extends Equatable {
  final String calculation; // e.g. "quantity * price"
  final List<String> extraCharges; // e.g. ["serviceCharge", "delivery"]

  const BillingLogic({
    this.calculation = "quantity * price",
    this.extraCharges = const [],
  });

  factory BillingLogic.fromMap(Map<String, dynamic> map) {
    return BillingLogic(
      calculation: map['calculation'] ?? "quantity * price",
      extraCharges: (map['extraCharges'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'calculation': calculation,
      'extraCharges': extraCharges,
    };
  }

  @override
  List<Object?> get props => [calculation, extraCharges];
}
