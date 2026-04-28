import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import '../../core/errors/exceptions.dart';
import '../../core/constants/app_constants.dart';

class SignInUseCase {
  final AuthRepository _authRepository;

  SignInUseCase(this._authRepository);

  /// Sign in user with email and password
  Future<User> call(String email, String password) async {
    // Validate input
    if (email.isEmpty) {
      throw const ValidationFailure('Email cannot be empty');
    }
    if (password.isEmpty) {
      throw const ValidationFailure('Password cannot be empty');
    }
    if (password.length < AppConstants.minPasswordLength) {
      throw ValidationFailure('Password must be at least ${AppConstants.minPasswordLength} characters');
    }

    // Basic email validation
    if (!_isValidEmail(email)) {
      throw const ValidationFailure('Invalid email format');
    }

    try {
      final user = await _authRepository.signInWithEmailAndPassword(email, password);
      return user;
    } on AuthenticationFailure catch (e) {
      throw e;
    } on DeviceBindingFailure catch (e) {
      throw e;
    } catch (e) {
      throw AuthenticationFailure('Sign in failed: ${e.toString()}');
    }
  }

  /// Basic email validation
  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.');
  }
}
