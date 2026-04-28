import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DeviceUtils {
  static String? _cachedDeviceId;
  
  /// Get unique device ID for Windows desktop
  static Future<String> getDeviceId() async {
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }
    
    try {
      final deviceInfo = DeviceInfoPlugin();
      
      if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        final combinedId = '${windowsInfo.computerName}-${windowsInfo.numberOfCores}-${windowsInfo.systemMemoryInMegabytes}';
        _cachedDeviceId = _hashString(combinedId);
      } else {
        // Fallback for other platforms
        final info = await deviceInfo.deviceInfo;
        _cachedDeviceId = _hashString(info.data.toString());
      }
      
      return _cachedDeviceId!;
    } catch (e) {
      // Final fallback - use a random but persistent ID
      _cachedDeviceId = _hashString(DateTime.now().toIso8601String());
      return _cachedDeviceId!;
    }
  }
  
  /// Hash a string using SHA256 for consistent device ID generation
  static String _hashString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  /// Check if current device matches the stored device ID
  static Future<bool> isDeviceMatch(String storedDeviceId) async {
    try {
      final currentDeviceId = await getDeviceId();
      return currentDeviceId == storedDeviceId;
    } catch (e) {
      return false;
    }
  }
  
  /// Get device information for logging/debugging
  static Future<Map<String, String>> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final info = <String, String>{};
    
    try {
      if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        info['platform'] = 'Windows';
        info['computerName'] = windowsInfo.computerName;
        info['numberOfProcessors'] = windowsInfo.numberOfCores.toString();
        info['systemMemoryInMegabytes'] = windowsInfo.systemMemoryInMegabytes.toString();
        info['systemEdition'] = windowsInfo.productName;
        info['systemVersion'] = '${windowsInfo.majorVersion}.${windowsInfo.minorVersion}';
        info['deviceId'] = await getDeviceId();
      }
    } catch (e) {
      info['error'] = e.toString();
    }
    
    return info;
  }
}
