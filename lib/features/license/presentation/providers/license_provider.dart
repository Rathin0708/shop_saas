import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shop_managment_system/core/services/license_service.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';

enum LicenseStatus { checking, valid, expired, unauthorized, none }

class LicenseState {
  final LicenseStatus status;
  final Map<String, dynamic>? licenseData;
  final String? errorMessage;

  LicenseState({
    this.status = LicenseStatus.checking,
    this.licenseData,
    this.errorMessage,
  });

  LicenseState copyWith({
    LicenseStatus? status,
    Map<String, dynamic>? licenseData,
    String? errorMessage,
  }) {
    return LicenseState(
      status: status ?? this.status,
      licenseData: licenseData ?? this.licenseData,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final licenseServiceProvider = Provider((ref) => LicenseService());

final licenseControllerProvider = StateNotifierProvider<LicenseController, LicenseState>((ref) {
  final service = ref.watch(licenseServiceProvider);
  return LicenseController(service);
});

class LicenseController extends StateNotifier<LicenseState> {
  final LicenseService _service;
  static const String _licenseBoxName = 'license_box';
  static const String _licenseKey = 'current_license';

  LicenseController(this._service) : super(LicenseState()) {
    checkLocalLicense();
  }

  Future<void> checkLocalLicense() async {
    state = state.copyWith(status: LicenseStatus.checking);
    try {
      final box = await LocalDbService.openEncryptedBox(_licenseBoxName);
      final data = box.get(_licenseKey);

      if (data == null) {
        state = state.copyWith(status: LicenseStatus.none);
        return;
      }

      final licenseMap = Map<String, dynamic>.from(data);
      final expiry = licenseMap['expiry'] as DateTime?;

      if (expiry != null && expiry.isBefore(DateTime.now())) {
        state = state.copyWith(status: LicenseStatus.expired, licenseData: licenseMap);
      } else {
        state = state.copyWith(status: LicenseStatus.valid, licenseData: licenseMap);
      }
    } catch (e) {
      state = state.copyWith(status: LicenseStatus.none, errorMessage: e.toString());
    }
  }

  Future<bool> validateAndActivate(String shopId, String email) async {
    state = state.copyWith(status: LicenseStatus.checking);
    final deviceId = await _service.getDeviceId();
    
    if (deviceId == null) {
      state = state.copyWith(status: LicenseStatus.unauthorized, errorMessage: 'Could not identify device');
      return false;
    }

    final isValid = await _service.validateLicense(shopId, deviceId);
    
    if (isValid) {
      // In a real app, you'd fetch the full shop data here
      final mockLicense = {
        'shopId': shopId,
        'email': email,
        'deviceId': deviceId,
        'status': 'active',
        'expiry': DateTime.now().add(const Duration(days: 30)),
        'features': ['billing', 'inventory', 'customers'],
      };

      final box = await LocalDbService.openEncryptedBox(_licenseBoxName);
      await box.put(_licenseKey, mockLicense);
      
      state = state.copyWith(status: LicenseStatus.valid, licenseData: mockLicense);
      return true;
    } else {
      state = state.copyWith(status: LicenseStatus.unauthorized, errorMessage: 'License invalid or device mismatch');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final box = await LocalDbService.openEncryptedBox(_licenseBoxName);
      await box.delete(_licenseKey);
      state = state.copyWith(status: LicenseStatus.none, licenseData: null);
    } catch (e) {
      // Handle error
    }
  }
}
