import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import '../../core/errors/exceptions.dart';

class CheckFeatureAccessUseCase {
  final AuthRepository _authRepository;

  CheckFeatureAccessUseCase(this._authRepository);

  /// Check if current user has access to a specific feature
  Future<bool> call(String feature) async {
    try {
      // Get current user
      final user = await _authRepository.refreshUserData();
      
      if (user == null) {
        return false;
      }

      // Check feature access
      return user.hasAccess(feature);
    } catch (e) {
      return false;
    }
  }

  /// Check feature access with cached user (sync)
  bool checkCachedAccess(String feature) {
    try {
      final user = _authRepository.getCurrentUser();
      
      if (user == null) {
        return false;
      }

      return user.hasAccess(feature);
    } catch (e) {
      return false;
    }
  }

  /// Get all available features for current user
  Future<List<String>> getAvailableFeatures() async {
    try {
      final user = await _authRepository.refreshUserData();
      
      if (user == null) {
        return [];
      }

      return user.features;
    } catch (e) {
      return [];
    }
  }

  /// Get available features from cached user
  List<String> getCachedFeatures() {
    try {
      final user = _authRepository.getCurrentUser();
      
      if (user == null) {
        return [];
      }

      return user.features;
    } catch (e) {
      return [];
    }
  }

  /// Check if license is valid (not expired)
  Future<bool> isLicenseValid() async {
    try {
      final user = await _authRepository.refreshUserData();
      
      if (user == null) {
        return false;
      }

      return !user.isLicenseExpired;
    } catch (e) {
      return false;
    }
  }

  /// Check license validity from cached user
  bool isCachedLicenseValid() {
    try {
      final user = _authRepository.getCurrentUser();
      
      if (user == null) {
        return false;
      }

      return !user.isLicenseExpired;
    } catch (e) {
      return false;
    }
  }

  /// Get days until license expires
  Future<int> getDaysUntilExpiry() async {
    try {
      final user = await _authRepository.refreshUserData();
      
      if (user == null) {
        return 0;
      }

      return user.daysUntilExpiry;
    } catch (e) {
      return 0;
    }
  }

  /// Get days until expiry from cached user
  int getCachedDaysUntilExpiry() {
    try {
      final user = _authRepository.getCurrentUser();
      
      if (user == null) {
        return 0;
      }

      return user.daysUntilExpiry;
    } catch (e) {
      return 0;
    }
  }
}
