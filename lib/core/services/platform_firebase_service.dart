import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb;
import 'mock_firebase_service.dart';

/// Platform-specific Firebase service that automatically selects
/// the appropriate implementation based on the current platform
class PlatformFirebaseService {
  static PlatformFirebaseService? _instance;
  static PlatformFirebaseService get instance => _instance ??= PlatformFirebaseService._();
  
  late final _FirebaseServiceInterface _service;
  
  PlatformFirebaseService._() {
    // Select service based on platform
    if (_shouldUseMockService) {
      _service = _MockFirebaseServiceWrapper(MockFirebaseService.instance);
    } else {
      // For production with Firebase, we would need to create a FirebaseServiceWrapper
      // For now, we'll use mock for all platforms in this demo
      _service = _MockFirebaseServiceWrapper(MockFirebaseService.instance);
    }
  }
  
  /// Determine if we should use mock service
  bool get _shouldUseMockService {
    // Use mock for Windows desktop builds to avoid CMake issues
    if (defaultTargetPlatform == TargetPlatform.windows && !kIsWeb) {
      return true;
    }
    
    // Could add other conditions here as needed
    return false;
  }
  
  /// Initialize the appropriate service
  Future<void> initialize() async {
    await _service.initialize();
  }
  
  /// Get current user email
  String? get currentUserEmail => _service.currentUserEmail;
  
  /// Check if user is authenticated
  bool get isUserAuthenticated => _service.isUserAuthenticated;
  
  /// Sign in with email and password
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _service.signInWithEmailAndPassword(email, password);
  }
  
  /// Sign out
  Future<void> signOut() async {
    await _service.signOut();
  }
  
  /// Get shop data
  Future<Map<String, dynamic>> getShopData(String email) async {
    return await _service.getShopData(email);
  }
}

/// Common interface for both Firebase and mock services
abstract class _FirebaseServiceInterface {
  Future<void> initialize();
  String? get currentUserEmail;
  bool get isUserAuthenticated;
  Future<void> signInWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<Map<String, dynamic>> getShopData(String email);
}

/// Mock implementation of the interface
class _MockFirebaseServiceWrapper implements _FirebaseServiceInterface {
  final MockFirebaseService _service;
  
  _MockFirebaseServiceWrapper(this._service);
  
  @override
  Future<void> initialize() => _service.initialize();
  
  @override
  String? get currentUserEmail => _service.currentUserEmail;
  
  @override
  bool get isUserAuthenticated => _service.currentUserEmail != null;
  
  @override
  Future<void> signInWithEmailAndPassword(String email, String password) => 
      _service.signInWithEmailAndPassword(email, password);
  
  @override
  Future<void> signOut() => _service.signOut();
  
  @override
  Future<Map<String, dynamic>> getShopData(String email) => 
      _service.getShopData(email);
}
