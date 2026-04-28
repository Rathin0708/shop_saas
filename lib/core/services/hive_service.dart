import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class HiveService {
  static HiveService? _instance;
  static HiveService get instance => _instance ??= HiveService._();
  
  HiveService._();
  
  bool _isInitialized = false;
  
  /// Initialize Hive with encryption
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Get application documents directory
      final appDocumentDir = await getApplicationDocumentsDirectory();
      final hiveDir = Directory('${appDocumentDir.path}/hive');
      
      // Create directory if it doesn't exist
      if (!await hiveDir.exists()) {
        await hiveDir.create(recursive: true);
      }
      
      // Initialize Hive
      Hive.init(hiveDir.path);
      
      // Generate encryption key from app constant
      final keyBytes = utf8.encode(AppConstants.encryptionKey);
      final key = sha256.convert(keyBytes).bytes;
      
      // Open encrypted boxes
      await _openEncryptedBox(AppConstants.userBox, key);
      await _openEncryptedBox(AppConstants.licenseBox, key);
      await _openEncryptedBox(AppConstants.settingsBox, key);
      
      _isInitialized = true;
    } catch (e) {
      throw CacheFailure('Failed to initialize Hive: ${e.toString()}');
    }
  }
  
  /// Open an encrypted box
  Future<void> _openEncryptedBox(String boxName, List<int> encryptionKey) async {
    try {
      if (!Hive.isBoxOpen(boxName)) {
        await Hive.openBox(boxName, encryptionCipher: HiveAesCipher(encryptionKey));
      }
    } catch (e) {
      throw CacheFailure('Failed to open box $boxName: ${e.toString()}');
    }
  }
  
  /// Store data in a box
  Future<void> storeData(String boxName, String key, dynamic value) async {
    await _ensureInitialized();
    
    try {
      final box = Hive.box(boxName);
      await box.put(key, value);
    } catch (e) {
      throw CacheFailure('Failed to store data in $boxName: ${e.toString()}');
    }
  }
  
  /// Retrieve data from a box
  T? retrieveData<T>(String boxName, String key) {
    _ensureInitializedSync();
    
    try {
      final box = Hive.box(boxName);
      return box.get(key) as T?;
    } catch (e) {
      throw CacheFailure('Failed to retrieve data from $boxName: ${e.toString()}');
    }
  }
  
  /// Delete data from a box
  Future<void> deleteData(String boxName, String key) async {
    await _ensureInitialized();
    
    try {
      final box = Hive.box(boxName);
      await box.delete(key);
    } catch (e) {
      throw CacheFailure('Failed to delete data from $boxName: ${e.toString()}');
    }
  }
  
  /// Clear all data in a box
  Future<void> clearBox(String boxName) async {
    await _ensureInitialized();
    
    try {
      final box = Hive.box(boxName);
      await box.clear();
    } catch (e) {
      throw CacheFailure('Failed to clear box $boxName: ${e.toString()}');
    }
  }
  
  /// Check if key exists in box
  bool containsKey(String boxName, String key) {
    _ensureInitializedSync();
    
    try {
      final box = Hive.box(boxName);
      return box.containsKey(key);
    } catch (e) {
      throw CacheFailure('Failed to check key in $boxName: ${e.toString()}');
    }
  }
  
  /// Get all keys in a box
  List<dynamic> getAllKeys(String boxName) {
    _ensureInitializedSync();
    
    try {
      final box = Hive.box(boxName);
      return box.keys.toList();
    } catch (e) {
      throw CacheFailure('Failed to get keys from $boxName: ${e.toString()}');
    }
  }
  
  /// Close all boxes
  Future<void> close() async {
    try {
      await Hive.close();
      _isInitialized = false;
    } catch (e) {
      throw CacheFailure('Failed to close Hive: ${e.toString()}');
    }
  }
  
  /// Ensure Hive is initialized (async version)
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }
  
  /// Ensure Hive is initialized (sync version)
  void _ensureInitializedSync() {
    if (!_isInitialized) {
      throw CacheFailure('Hive is not initialized. Call initialize() first.');
    }
  }
  
  /// Compact all boxes to reduce storage size
  Future<void> compact() async {
    await _ensureInitialized();
    
    try {
      for (final boxName in [AppConstants.userBox, AppConstants.licenseBox, AppConstants.settingsBox]) {
        final box = Hive.box(boxName);
        await box.compact();
      }
    } catch (e) {
      throw CacheFailure('Failed to compact Hive boxes: ${e.toString()}');
    }
  }
}
