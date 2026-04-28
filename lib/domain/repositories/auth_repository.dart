import '../entities/user.dart';
import '../entities/shop.dart';
import '../../core/errors/exceptions.dart';

abstract class AuthRepository {
  /// Sign in with email and password
  Future<User> signInWithEmailAndPassword(String email, String password);

  /// Sign out current user
  Future<void> signOut();

  /// Get current authenticated user
  User? getCurrentUser();

  /// Get shop data for authenticated user
  Future<Shop> getShopData(String email);

  /// Check if user is authenticated
  bool get isAuthenticated;

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges;

  /// Reset password
  Future<void> resetPassword(String email);

  /// Create user account
  Future<User> createUserWithEmailAndPassword(String email, String password);

  /// Update user profile
  Future<User> updateUserProfile({
    String? displayName,
    String? photoUrl,
  });

  /// Refresh user data
  Future<User> refreshUserData();
}
