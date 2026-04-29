import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';

class ShopSettings {
  final String shopName;
  final String currencySymbol;
  final double taxPercentage;
  final String address;
  final String contact;
  final String receiptHeader;
  final String receiptFooter;
  final String? upiId;
  final bool showSavingsOnReceipt;

  ShopSettings({
    this.shopName = 'ShopOS Store',
    this.currencySymbol = '₹',
    this.taxPercentage = 0.0,
    this.address = '',
    this.contact = '',
    this.receiptHeader = 'Welcome to our store!',
    this.receiptFooter = 'Thank you for shopping with us!',
    this.upiId,
    this.showSavingsOnReceipt = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'shopName': shopName,
      'currencySymbol': currencySymbol,
      'taxPercentage': taxPercentage,
      'address': address,
      'contact': contact,
      'receiptHeader': receiptHeader,
      'receiptFooter': receiptFooter,
      'upiId': upiId,
      'showSavingsOnReceipt': showSavingsOnReceipt,
    };
  }

  factory ShopSettings.fromMap(Map<String, dynamic> map) {
    return ShopSettings(
      shopName: map['shopName'] ?? 'ShopOS Store',
      currencySymbol: map['currencySymbol'] ?? '₹',
      taxPercentage: (map['taxPercentage'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] ?? '',
      contact: map['contact'] ?? '',
      receiptHeader: map['receiptHeader'] ?? 'Welcome to our store!',
      receiptFooter: map['receiptFooter'] ?? 'Thank you for shopping with us!',
      upiId: map['upiId'],
      showSavingsOnReceipt: map['showSavingsOnReceipt'] ?? true,
    );
  }

  ShopSettings copyWith({
    String? shopName,
    String? currencySymbol,
    double? taxPercentage,
    String? address,
    String? contact,
    String? receiptHeader,
    String? receiptFooter,
    String? upiId,
    bool? showSavingsOnReceipt,
  }) {
    return ShopSettings(
      shopName: shopName ?? this.shopName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      taxPercentage: taxPercentage ?? this.taxPercentage,
      address: address ?? this.address,
      contact: contact ?? this.contact,
      receiptHeader: receiptHeader ?? this.receiptHeader,
      receiptFooter: receiptFooter ?? this.receiptFooter,
      upiId: upiId ?? this.upiId,
      showSavingsOnReceipt: showSavingsOnReceipt ?? this.showSavingsOnReceipt,
    );
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, ShopSettings>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<ShopSettings> {
  SettingsNotifier() : super(ShopSettings()) {
    loadSettings();
  }

  static const String _settingsBoxName = 'settings_box';

  Future<void> loadSettings() async {
    try {
      final box = await LocalDbService.openEncryptedBox(_settingsBoxName);
      final data = box.get('current_settings');
      if (data != null) {
        state = ShopSettings.fromMap(Map<String, dynamic>.from(data));
      }
    } catch (e) {
      // Use default settings
    }
  }

  Future<void> updateSettings(ShopSettings settings) async {
    try {
      final box = await LocalDbService.openEncryptedBox(_settingsBoxName);
      await box.put('current_settings', settings.toMap());
      state = settings;
    } catch (e) {
      // Handle error
    }
  }
}
