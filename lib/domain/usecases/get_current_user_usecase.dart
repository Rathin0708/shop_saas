import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import '../../core/errors/exceptions.dart';

class GetCurrentUserUseCase {
  final AuthRepository _authRepository;

  GetCurrentUserUseCase(this._authRepository);

  /// Get current authenticated user
  Future<User?> call() async {
    try {
      return await _authRepository.refreshUserData();
    } catch (e) {
      // If refresh fails, try to get cached user
      return _authRepository.getCurrentUser();
    }
  }

  /// Get current user without refresh (cached version)
  User? getCachedUser() {
    try {
      return _authRepository.getCurrentUser();
    } catch (e) {
      return null;
    }
  }

  /// Check if user is authenticated
  bool isAuthenticated() {
    try {
      return _authRepository.isAuthenticated;
    } catch (e) {
      return false;
    }
  }
}
