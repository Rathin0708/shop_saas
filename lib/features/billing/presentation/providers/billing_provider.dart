import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';
import 'package:shop_managment_system/features/billing/domain/entities/bill.dart';
import 'package:shop_managment_system/features/billing/domain/entities/billing_config.dart';
import 'package:shop_managment_system/features/inventory/domain/entities/product.dart';
import 'package:shop_managment_system/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:shop_managment_system/features/customers/presentation/providers/customer_provider.dart';
import 'package:shop_managment_system/features/staff/presentation/providers/staff_provider.dart';

class BillingState {
  final List<BillItem> currentItems;
  final List<Bill> history;
  final BillingConfig? config;
  final bool isLoading;
  final double discountPercent;
  final double taxPercent;
  final Map<String, double> extraChargesValues;
  final String paymentMethod; // ← NEW: persisted per session
  final ServiceData? currentServiceData;

  BillingState({
    this.currentItems = const [],
    this.history = const [],
    this.config,
    this.isLoading = false,
    this.discountPercent = 0.0,
    this.taxPercent = 0.0,
    this.extraChargesValues = const {},
    this.paymentMethod = 'Cash',
    this.currentServiceData,
  });

  double get subtotal => currentItems.fold(0, (sum, item) => sum + item.total);
  double get discountAmount => subtotal * (discountPercent / 100);

  double get totalExtraCharges =>
      extraChargesValues.values.fold(0, (sum, val) => sum + val);

  double get taxableAmount =>
      (subtotal - discountAmount) + totalExtraCharges;
  double get taxAmount => taxableAmount * (taxPercent / 100);
  double get total => taxableAmount + taxAmount;

  BillingState copyWith({
    List<BillItem>? currentItems,
    List<Bill>? history,
    BillingConfig? config,
    bool? isLoading,
    double? discountPercent,
    double? taxPercent,
    Map<String, double>? extraChargesValues,
    String? paymentMethod,
    ServiceData? currentServiceData,
  }) {
    return BillingState(
      currentItems: currentItems ?? this.currentItems,
      history: history ?? this.history,
      config: config ?? this.config,
      isLoading: isLoading ?? this.isLoading,
      discountPercent: discountPercent ?? this.discountPercent,
      taxPercent: taxPercent ?? this.taxPercent,
      extraChargesValues: extraChargesValues ?? this.extraChargesValues,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      currentServiceData: currentServiceData ?? this.currentServiceData,
    );
  }
}

final billingProvider =
    StateNotifierProvider<BillingNotifier, BillingState>((ref) {
  return BillingNotifier(ref);
});

class BillingNotifier extends StateNotifier<BillingState> {
  final Ref _ref;
  BillingNotifier(this._ref) : super(BillingState()) {
    _init();
  }

  static const String _billsBoxName = 'bills_box';
  static const String _configKey = 'billing_config';

  Future<void> _init() async {
    await loadConfig();
    await loadHistory();
  }

  Future<void> loadConfig() async {
    try {
      final box = await LocalDbService.openEncryptedBox(_billsBoxName);
      final configData = box.get(_configKey);
      
      if (configData != null) {
        state = state.copyWith(config: BillingConfig.fromMap(Map<String, dynamic>.from(configData)));
      } else {
        await switchShopType('local_shop'); 
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> switchShopType(String type) async {
    final configs = {
      'hotel': const BillingConfig.simple(
          shopType: 'hotel',
          showCustomerInfo: true,
          showStock: true,
          allowDiscount: true,
          extraCharges: ['Service Charge', 'Labour', 'Delivery'],
        ),
        'service_center': const BillingConfig.simple(
          shopType: 'service_center',
          showCustomerInfo: true,
          showStock: false,
          allowDiscount: true,
          extraCharges: ['Diagnostic Fee', 'Spare Parts', 'Labour'],
        ),
      'super_market': const BillingConfig(
        shopType: 'super_market',
        layout: 'table',
        fields: [
          BillingField(name: 'barcode', type: 'barcode'),
          BillingField(name: 'batch', type: 'text'),
        ],
        features: {'gst': true, 'discount': true, 'barcode': true},
        logic: BillingLogic(),
      ),
      'computer_service': const BillingConfig(
        shopType: 'computer_service_center',
        layout: 'service',
        fields: [
          BillingField(name: 'serialNo', type: 'text'),
          BillingField(name: 'issue', type: 'textarea'),
          BillingField(name: 'warranty', type: 'dropdown', options: ['None', '3M', '6M', '1Y']),
        ],
        features: {'gst': true, 'discount': true, 'serviceDetails': true},
        logic: BillingLogic(extraCharges: ['Labor Charge', 'Part Cost']),
      ),
      'construction': const BillingConfig(
        shopType: 'construction',
        layout: 'table',
        fields: [
          BillingField(name: 'site', type: 'text'),
          BillingField(name: 'unit', type: 'dropdown', options: ['Kg', 'Ton', 'Units', 'SqFt']),
        ],
        features: {'gst': true, 'unitType': true},
        logic: BillingLogic(extraCharges: ['Delivery Charge']),
      ),
      'mobile_shop': const BillingConfig(
        shopType: 'mobile_shop',
        layout: 'list',
        fields: [
          BillingField(name: 'IMEI', type: 'text'),
          BillingField(name: 'color', type: 'text'),
          BillingField(name: 'warranty', type: 'dropdown', options: ['No', '6M', '1Y']),
        ],
        features: {'gst': true, 'discount': true, 'imei': true},
        logic: BillingLogic(),
      ),
      'wholesale': const BillingConfig(
        shopType: 'wholesale_market',
        layout: 'table',
        fields: [
          BillingField(name: 'weight', type: 'number'),
          BillingField(name: 'unit', type: 'dropdown', options: ['Kg', 'Bag', 'Box']),
        ],
        features: {'gst': true, 'discount': true, 'unitType': true},
        logic: BillingLogic(extraCharges: ['Loading', 'Unloading']),
      ),
      'electronics': const BillingConfig(
        shopType: 'electronics_shop',
        layout: 'table',
        fields: [
          BillingField(name: 'serialNo', type: 'text'),
          BillingField(name: 'model', type: 'text'),
        ],
        features: {'gst': true, 'discount': true, 'warranty': true},
        logic: BillingLogic(extraCharges: ['Installation']),
      ),
      'repair_service': const BillingConfig(
        shopType: 'repair_service_shop',
        layout: 'service',
        fields: [
          BillingField(name: 'deviceType', type: 'dropdown', options: ['Phone', 'Laptop', 'Watch', 'Other']),
          BillingField(name: 'repairDetails', type: 'textarea'),
        ],
        features: {'gst': true, 'serviceDetails': true},
        logic: BillingLogic(extraCharges: ['Service Fee']),
      ),
      'local_shop': const BillingConfig(
        shopType: 'local_shop',
        layout: 'list',
        fields: [
          BillingField(name: 'note', type: 'text'),
        ],
        features: {'discount': true},
        logic: BillingLogic(),
      ),
    };

    final selectedConfig = configs[type] ?? configs['local_shop']!;
    // FIX: update config in state FIRST, then build extraChargesValues from it
    state = state.copyWith(
      config: selectedConfig,
      taxPercent: selectedConfig.features['gst'] == true ? 18.0 : 0.0,
      discountPercent: 0.0,
      currentItems: [],
      extraChargesValues: {for (var e in selectedConfig.logic.extraCharges) e: 0.0},
    );
    await saveConfig(selectedConfig);
  }

  Future<void> saveConfig(BillingConfig config) async {
    final box = await LocalDbService.openEncryptedBox(_billsBoxName);
    await box.put(_configKey, config.toMap());
    state = state.copyWith(config: config);
  }

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true);
    try {
      final box = await LocalDbService.openEncryptedBox(_billsBoxName);
      final history = box.values
          .where((e) => e is Map && e['id'] != null && e['id'].toString().startsWith('BILL-'))
          .map((e) => Bill.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      state = state.copyWith(history: history, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void updateExtraCharge(String key, double value) {
    final newCharges = Map<String, double>.from(state.extraChargesValues);
    newCharges[key] = value;
    state = state.copyWith(extraChargesValues: newCharges);
  }

  void updateServiceData(ServiceData data) {
    state = state.copyWith(currentServiceData: data);
  }

  void removeItem(int index) {
    final newList = List<BillItem>.from(state.currentItems);
    newList.removeAt(index);
    state = state.copyWith(currentItems: newList);
  }

  void addItem(Product product, {Map<String, dynamic>? dynamicData}) {
    final existingIndex = state.currentItems.indexWhere((item) => item.productId == product.id);
    if (existingIndex != -1) {
      final existingItem = state.currentItems[existingIndex];
      final newList = List<BillItem>.from(state.currentItems);
      newList[existingIndex] = BillItem(
        productId: existingItem.productId,
        productName: existingItem.productName,
        price: existingItem.price,
        quantity: existingItem.quantity + 1,
        dynamicData: dynamicData ?? existingItem.dynamicData,
      );
      state = state.copyWith(currentItems: newList);
    } else {
      state = state.copyWith(currentItems: [
        ...state.currentItems,
        BillItem(
          productId: product.id,
          productName: product.name,
          price: product.sellingPrice,
          quantity: 1,
          dynamicData: dynamicData ?? {},
        ),
      ]);
    }
  }

  void updateItemData(String productId, Map<String, dynamic> data) {
    final newList = state.currentItems.map((item) {
      if (item.productId == productId) {
        return BillItem(
          productId: item.productId,
          productName: item.productName,
          price: item.price,
          quantity: item.quantity,
          dynamicData: {...item.dynamicData, ...data},
        );
      }
      return item;
    }).toList();
    state = state.copyWith(currentItems: newList);
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      state = state.copyWith(
        currentItems: state.currentItems.where((item) => item.productId != productId).toList(),
      );
      return;
    }
    final newList = state.currentItems.map((item) {
      if (item.productId == productId) {
        return BillItem(
          productId: item.productId,
          productName: item.productName,
          price: item.price,
          quantity: quantity,
          dynamicData: item.dynamicData,
        );
      }
      return item;
    }).toList();
    state = state.copyWith(currentItems: newList);
  }

  void setDiscount(double percent) => state = state.copyWith(discountPercent: percent);
  void setPaymentMethod(String method) => state = state.copyWith(paymentMethod: method);

  Future<Bill?> checkout({String? customerName, String? customerPhone, String? paymentMethod}) async {
    if (state.currentItems.isEmpty) return null;

    try {
      final bill = Bill(
        id: 'BILL-${DateTime.now().millisecondsSinceEpoch}',
        items: state.currentItems,
        subtotal: state.subtotal,
        tax: state.taxAmount,
        discount: state.discountAmount,
        extraCharges: state.extraChargesValues,
        totalAmount: state.total,
        createdAt: DateTime.now(),
        customerName: customerName,
        customerPhone: customerPhone,
        shopType: state.config?.shopType ?? 'general',
        paymentMethod: paymentMethod ?? state.paymentMethod,
        serviceData: state.currentServiceData,
      );

      final box = await LocalDbService.openEncryptedBox(_billsBoxName);
      await box.put(bill.id, bill.toMap());

      for (var item in state.currentItems) {
        try {
          final products = _ref.read(inventoryProvider).products;
          final product = products.firstWhere((p) => p.id == item.productId);
          // Only deduct if stock tracking exists
          if (product.stockQuantity > 0) {
            await _ref.read(inventoryProvider.notifier).updateProduct(
              product.copyWith(
                  stockQuantity: (product.stockQuantity - item.quantity).clamp(0, 999999)),
            );
          }
        } catch (_) {
          // Product may have been deleted; continue without crashing
        }
      }

      state = state.copyWith(
        currentItems: [],
        discountPercent: 0.0,
        paymentMethod: 'Cash',
        extraChargesValues: {for (var k in state.extraChargesValues.keys) k: 0.0},
        currentServiceData: null,
      );
      if (customerPhone != null && customerPhone.isNotEmpty) {
        final pMethod = paymentMethod ?? state.paymentMethod;
        _ref.read(customerProvider.notifier).recordPurchase(
              customerPhone,
              bill.totalAmount,
              isCredit: pMethod == 'Credit',
            );
      }

      final currentStaff = _ref.read(staffProvider).currentStaff;
      if (currentStaff != null) {
        _ref.read(staffProvider.notifier).recordSale(currentStaff.id, bill.totalAmount);
      }
      
      await loadHistory();
      return bill;
    } catch (e) {
      // Log the error for debugging; do not swallow silently
      // ignore: avoid_print
      print('[BillingProvider] Checkout error: $e');
      return null;
    }
  }
}
