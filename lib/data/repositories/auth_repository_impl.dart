import 'dart:async';
import '../../domain/entities/user.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/errors/exceptions.dart';
import '../../core/services/firebase_service_wrapper.dart';
import '../../core/services/hive_service.dart';
import '../../core/utils/device_utils.dart';
import '../../core/constants/app_constants.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseServiceWrapper _firebaseService;
  final HiveService _hiveService;

  AuthRepositoryImpl({
    required FirebaseServiceWrapper firebaseService,
    required HiveService hiveService,
  })  : _firebaseService = firebaseService,
        _hiveService = hiveService;

  @override
  Future<User> signInWithEmailAndPassword(String email, String password) async {
    try {
      // Sign in with Firebase
      await _firebaseService.signInWithEmailAndPassword(email, password);

      // Get shop data from Firestore
      final shopDataMap = await _firebaseService.getShopData(email);
      final shopData = Shop.fromJson(shopDataMap);
      
      // Create domain User entity
      final user = User(
        id: shopData.id,
        email: shopData.email,
        displayName: shopData.ownerName,
        lastLoginAt: DateTime.now(),
        createdAt: shopData.createdAt,
        isActive: shopData.isActive,
        features: shopData.features,
        licenseExpiry: shopData.licenseExpiry,
        deviceId: shopData.deviceId,
        isEmailVerified: true,
      );

      // Validate device binding
      await _validateDeviceBinding(shopData.deviceId);

      // Save user data locally
      await _saveUserLocally(user);

      return user;
    } on AuthenticationFailure catch (e) {
      throw e;
    } on DeviceBindingFailure catch (e) {
      throw e;
    } catch (e) {
      throw AuthenticationFailure('Sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      // Sign out from Firebase
      await _firebaseService.signOut();

      // Clear local data
      await _clearLocalData();
    } catch (e) {
      throw AuthenticationFailure('Sign out failed: ${e.toString()}');
    }
  }

  @override
  User? getCurrentUser() {
    try {
      // Try to get from local cache
      final cachedUser = _getCachedUser();
      if (cachedUser != null) {
        // Validate cached user
        if (_isUserValid(cachedUser)) {
          return cachedUser;
        } else {
          // Clear invalid cached data
          _clearLocalData();
        }
      }

      // Get from Firebase
      if (!_firebaseService.isUserAuthenticated) {
        return null;
      }

      // For wrapper service, we need to fetch shop data
      // This is async, so we return null for now and let the caller use refreshUserData
      return null;
    } catch (e) {
      throw AuthenticationFailure('Failed to get current user: ${e.toString()}');
    }
  }

  @override
  Future<Shop> getShopData(String email) async {
    try {
      // Get shop data from service
      final shopDataMap = await _firebaseService.getShopData(email);
      
      return Shop.fromJson(shopDataMap);
    } on ServerFailure catch (e) {
      throw AuthenticationFailure('Failed to fetch shop data: ${e.message}');
    } catch (e) {
      throw AuthenticationFailure('Failed to fetch shop data: ${e.toString()}');
    }
  }

  @override
  bool get isAuthenticated {
    try {
      // Check Firebase auth state
      if (!_firebaseService.isUserAuthenticated) {
        return false;
      }

      // Check local cache
      final cachedUser = _getCachedUser();
      if (cachedUser == null) {
        return false;
      }

      // Validate cached user
      return _isUserValid(cachedUser);
    } catch (e) {
      return false;
    }
  }

  @override
  Stream<User?> get authStateChanges {
    // For simplified implementation, return a stream that checks auth state periodically
    return Stream.periodic(const Duration(seconds: 1), (_) async {
      if (!_firebaseService.isUserAuthenticated) {
        await _clearLocalData();
        return null;
      }

      try {
        final email = _firebaseService.currentUserEmail;
        if (email == null) return null;

        // Get shop data
        final shopData = await getShopData(email);
        
        // Create domain User entity
        final user = User(
          id: shopData.id,
          email: shopData.email,
          displayName: shopData.ownerName,
          lastLoginAt: DateTime.now(),
          createdAt: shopData.createdAt,
          isActive: shopData.isActive,
          features: shopData.features,
          licenseExpiry: shopData.licenseExpiry,
          deviceId: shopData.deviceId,
          isEmailVerified: true,
        );

        // Validate device binding
        await _validateDeviceBinding(shopData.deviceId);

        // Save user data locally
        await _saveUserLocally(user);

        return user;
      } catch (e) {
        // If there's an error, sign out
        await signOut();
        return null;
      }
    }).asyncMap((future) => future);
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      // Mock implementation - in real Firebase, this would send reset email
      throw const AuthenticationFailure('Please contact administrator to reset password');
    } catch (e) {
      throw AuthenticationFailure('Password reset failed: ${e.toString()}');
    }
  }

  @override
  Future<User> createUserWithEmailAndPassword(String email, String password) async {
    try {
      // Mock implementation - in real Firebase, this would create user
      throw const AuthenticationFailure('Please contact administrator to create new account');
    } catch (e) {
      throw AuthenticationFailure('User creation failed: ${e.toString()}');
    }
  }

  @override
  Future<User> updateUserProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      // Mock implementation - in real Firebase, this would update profile
      final user = await refreshUserData();
      return user.copyWith(displayName: displayName);
    } catch (e) {
      throw AuthenticationFailure('Profile update failed: ${e.toString()}');
    }
  }

  @override
  Future<User> refreshUserData() async {
    try {
      final email = _firebaseService.currentUserEmail;
      if (email == null) {
        throw const AuthenticationFailure('No authenticated user found');
      }

      // Get fresh shop data
      final shopData = await getShopData(email);

      // Create updated user entity
      final user = User(
        id: shopData.id,
        email: shopData.email,
        displayName: shopData.ownerName,
        lastLoginAt: DateTime.now(),
        createdAt: shopData.createdAt,
        isActive: shopData.isActive,
        features: shopData.features,
        licenseExpiry: shopData.licenseExpiry,
        deviceId: shopData.deviceId,
        isEmailVerified: true,
      );

      // Save updated data locally
      await _saveUserLocally(user);

      return user;
    } catch (e) {
      throw AuthenticationFailure('Failed to refresh user data: ${e.toString()}');
    }
  }

  /// Validate device binding
  Future<void> _validateDeviceBinding(String storedDeviceId) async {
    if (storedDeviceId.isEmpty) return;

    final currentDeviceId = await DeviceUtils.getDeviceId();
    if (currentDeviceId != storedDeviceId) {
      throw const DeviceBindingFailure(
        'Device mismatch. This license is bound to another device.',
        code: 'DEVICE_MISMATCH',
      );
    }
  }

  /// Save user data locally using Hive
  Future<void> _saveUserLocally(User user) async {
    try {
      await _hiveService.storeData(
        AppConstants.userBox,
        AppConstants.userEmailKey,
        user.email,
      );
      await _hiveService.storeData(
        AppConstants.licenseBox,
        AppConstants.userFeaturesKey,
        user.features,
      );
      await _hiveService.storeData(
        AppConstants.licenseBox,
        AppConstants.licenseExpiryKey,
        user.licenseExpiry.toIso8601String(),
      );
      await _hiveService.storeData(
        AppConstants.licenseBox,
        AppConstants.deviceIdKey,
        user.deviceId,
      );
      await _hiveService.storeData(
        AppConstants.settingsBox,
        AppConstants.isLoggedInKey,
        true,
      );
    } catch (e) {
      throw CacheFailure('Failed to save user data locally: ${e.toString()}');
    }
  }

  /// Get cached user from local storage
  User? _getCachedUser() {
    try {
      final email = _hiveService.retrieveData<String>(
        AppConstants.userBox,
        AppConstants.userEmailKey,
      );
      
      if (email == null) return null;

      final features = _hiveService.retrieveData<List<String>>(
        AppConstants.licenseBox,
        AppConstants.userFeaturesKey,
      ) ?? [];

      final expiryString = _hiveService.retrieveData<String>(
        AppConstants.licenseBox,
        AppConstants.licenseExpiryKey,
      );
      
      final deviceId = _hiveService.retrieveData<String>(
        AppConstants.licenseBox,
        AppConstants.deviceIdKey,
      ) ?? '';

      if (expiryString == null) return null;

      final expiryDate = DateTime.parse(expiryString);

      return User(
        id: '', // We don't store ID locally
        email: email,
        features: features,
        licenseExpiry: expiryDate,
        deviceId: deviceId,
        createdAt: DateTime.now(), // Default value
      );
    } catch (e) {
      return null;
    }
  }

  /// Check if user is still valid (not expired, etc.)
  bool _isUserValid(User user) {
    if (user.isLicenseExpired) return false;
    return true;
  }

  /// Clear all local data
  Future<void> _clearLocalData() async {
    try {
      await _hiveService.clearBox(AppConstants.userBox);
      await _hiveService.clearBox(AppConstants.licenseBox);
      await _hiveService.storeData(
        AppConstants.settingsBox,
        AppConstants.isLoggedInKey,
        false,
      );
    } catch (e) {
      // Ignore errors during cleanup
    }
  }

  /// Dispose resources
  void dispose() {
    // No resources to dispose in simplified version
  }
}
