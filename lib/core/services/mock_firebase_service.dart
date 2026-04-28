import '../errors/exceptions.dart';
import '../utils/device_utils.dart';

class MockFirebaseService {
  static MockFirebaseService? _instance;
  static MockFirebaseService get instance => _instance ??= MockFirebaseService._();
  
  MockFirebaseService._();
  
  bool _isInitialized = false;
  String? currentUserEmail; // Made public for wrapper access
  
  /// Initialize mock Firebase services
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Simulate initialization delay
    await Future.delayed(const Duration(milliseconds: 500));
    _isInitialized = true;
  }
  
  /// Mock user authentication
  bool get isUserAuthenticated => currentUserEmail != null;
  
  /// Mock sign in
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _ensureInitialized();
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock validation
    if (email.isEmpty || password.isEmpty) {
      throw const AuthenticationFailure('Email and password cannot be empty');
    }
    
    // Normalize inputs (trim whitespace)
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPassword = password.trim();
    
    print('DEBUG: Attempting login with email: "$normalizedEmail", password: "$normalizedPassword"');
    
    if (normalizedEmail == 'test@shop.com' && normalizedPassword == 'test123') {
      currentUserEmail = email;
      print('DEBUG: Login successful for test@shop.com');
    } else {
      print('DEBUG: Login failed - expected test@shop.com/test123, got $normalizedEmail/$normalizedPassword');
      throw const AuthenticationFailure('Invalid email or password');
    }
  }
  
  /// Mock sign out
  Future<void> signOut() async {
    await _ensureInitialized();
    currentUserEmail = null;
  }
  
  /// Mock shop data
  Future<Map<String, dynamic>> getShopData(String email) async {
    await _ensureInitialized();
    
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (email == 'test@shop.com') {
      // Get the actual device ID to avoid device mismatch
      final actualDeviceId = await DeviceUtils.getDeviceId();
      
      return {
        'id': 'shop_123',
        'email': email,
        'shopName': 'Test Shop',
        'ownerName': 'Test Owner',
        'features': ['dashboard', 'inventory', 'sales', 'reports', 'customers'],
        'licenseExpiry': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
        'deviceId': actualDeviceId, // Use actual device ID
        'createdAt': DateTime.now().toIso8601String(),
        'isActive': true,
      };
    }
    
    throw const ServerFailure('Shop not found', code: 'SHOP_NOT_FOUND');
  }
  
  /// Ensure service is initialized
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }
}
