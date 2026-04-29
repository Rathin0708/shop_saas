import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class LocalDbService {
  static const String _internalBoxName = '_internal_vault';
  static const String _encryptionKeyName = 'hive_encryption_key';

  static Future<void> init() async {
    await Hive.initFlutter();
  }

  /// Gets or creates a 32-byte encryption key.
  /// For Windows stability, we store this in a standard Hive box.
  /// In a production environment with proper C++ tools, FlutterSecureStorage is preferred.
  static List<int>? _cachedEncryptionKey;

  static Future<List<int>> _getOrCreateEncryptionKey() async {
    if (_cachedEncryptionKey != null) return _cachedEncryptionKey!;
    
    final box = await Hive.openBox(_internalBoxName);
    final encryptionKeyString = box.get(_encryptionKeyName);
    
    if (encryptionKeyString == null) {
      final key = Hive.generateSecureKey();
      await box.put(_encryptionKeyName, base64UrlEncode(key));
      _cachedEncryptionKey = key;
      return key;
    } else {
      final key = base64Url.decode(encryptionKeyString as String);
      _cachedEncryptionKey = key;
      return key;
    }
  }

  /// Opens a box with AES encryption
  static Future<Box<T>> openEncryptedBox<T>(String boxName) async {
    final encryptionKey = await _getOrCreateEncryptionKey();
    return await Hive.openBox<T>(
      boxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  /// Opens a standard unencrypted box
  static Future<Box<T>> openBox<T>(String boxName) async {
    return await Hive.openBox<T>(boxName);
  }
}
