import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LocalDbService {
  static const String _encryptionKeyName = 'hive_encryption_key';
  static const _secureStorage = FlutterSecureStorage();

  static Future<void> init() async {
    await Hive.initFlutter();
    // Register Adapters here in the future
    // Hive.registerAdapter(ProductAdapter());
  }

  static Future<List<int>> _getOrCreateEncryptionKey() async {
    final encryptionKeyString = await _secureStorage.read(key: _encryptionKeyName);
    if (encryptionKeyString == null) {
      final key = Hive.generateSecureKey();
      await _secureStorage.write(
        key: _encryptionKeyName,
        value: base64UrlEncode(key),
      );
      return key;
    } else {
      return base64Url.decode(encryptionKeyString);
    }
  }

  static Future<Box<T>> openEncryptedBox<T>(String boxName) async {
    final encryptionKey = await _getOrCreateEncryptionKey();
    return await Hive.openBox<T>(
      boxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  static Future<Box<T>> openBox<T>(String boxName) async {
    return await Hive.openBox<T>(boxName);
  }
}
