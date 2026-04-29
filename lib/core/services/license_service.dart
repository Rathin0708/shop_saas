import 'package:device_info_plus/device_info_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

class LicenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Future<String?> getDeviceId() async {
    if (Platform.isWindows) {
      WindowsDeviceInfo windowsInfo = await _deviceInfo.windowsInfo;
      return windowsInfo.deviceId;
    }
    // Add other platforms if needed
    return null;
  }

  Future<bool> validateLicense(String shopId, String deviceId) async {
    try {
      final doc = await _firestore.collection('shops').doc(shopId).get();
      if (!doc.exists) return false;

      final data = doc.data()!;
      final registeredDeviceId = data['deviceId'];
      final status = data['status'];
      final expiry = (data['expiry'] as Timestamp?)?.toDate();

      // 1. Check status
      if (status != 'active') return false;

      // 2. Check expiry
      if (expiry != null && expiry.isBefore(DateTime.now())) return false;

      // 3. Device Binding check
      if (registeredDeviceId == null) {
        // First time login - bind device
        await _firestore.collection('shops').doc(shopId).update({'deviceId': deviceId});
        return true;
      }

      return registeredDeviceId == deviceId;
    } catch (e) {
      return false;
    }
  }
}
